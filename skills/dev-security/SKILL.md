---
name: dev-security
description: "외부에 노출되는 API의 보안 개발 체크리스트. API를 새로 만들거나 고치는 execute 시, 그리고 보안 리뷰와 verify에서 참조. OWASP ASVS 5.0과 API Security Top 10 2023 기준. 인가, 인증과 토큰, 입력과 업무 로직, 호출 제한, 외부 호출, 설정과 노출, 응답과 에러, 비밀과 로그 여덟 섹션과 고위험 기능 추가 요구 한 섹션으로 구성. 프로젝트 CLAUDE.md에 선언하면 묻지 않고 적용하고, 선언이 없으면 외부 노출 API 태스크에서 execute가 적용 여부를 한 번 묻는다. Keywords: 보안, API 보안, 인가, 인증, JWT, 토큰, SSRF, mass assignment, 호출 제한, 로그 인젝션, ASVS, OWASP, security, authorization, BOLA, IDOR, rate limit"
---

# dev-security

외부에 노출되는 API를 새로 만들거나 고치기 전에, 각 섹션의 규칙을 확인하고 구현에 반영한다.
기준은 OWASP ASVS 5.0.0(§1~§8은 L1~L2)과 OWASP API Security Top 10 2023이다.
섹션별 ASVS 요구 ID와 API Top 10 대응은 [references/asvs-map.md](references/asvs-map.md)에 있다.

> **활성화 방법**: 두 가지가 있다. 자동으로 켜지지는 않는다.
>
> 1. 항상 적용: 프로젝트 `CLAUDE.md`에 아래 한 줄을 추가한다. 이 선언이 있으면 `execute`는 묻지 않고 적용한다.
>    ```
>    execute 실행 시 `dev-security` 스킬을 로드하고 API 보안 체크리스트를 구현에 적용한다.
>    ```
> 2. 묻고 적용: 선언이 없으면, 외부 노출 API를 새로 만들거나 고치는 태스크에서 `execute`가 구현 전에 한 번 묻는다. `적용`을 고르면 이 스킬을 로드하고, verify가 체크리스트와 "오탐 거르기" 네 문항으로 확인한다. `적용 안 함`을 고르면 로드하지 않고, verify 보고에 "보안 체크리스트 미적용(사용자 선택)"을 남긴다.
>
> **적용 대상**: 인증된 사용자나 외부 시스템이 HTTP로 호출하는 API. 브라우저 화면(ASVS V3 Web Frontend, V7 Session)은 다루지 않는다.
>
> **리뷰와 verify**: 취약점을 지적하기 전에 "오탐 거르기" 네 문항을 먼저 확인한다.
>
> **예제 범위**: Java 예제의 Spring 설정 키와 클래스 이름은 Spring Boot 3.5와 4.0, Spring Security, springdoc 문서에서 확인했다. 다른 판을 쓰면 키 이름을 해당 판 문서에서 확인한다.

## §1 인가

**목표**: 요청자가 그 기능, 그 객체, 그 필드에 권한이 있는지 서버가 요청마다 판정한다. (ASVS V8.2.1~3, V8.3.1 | API1, API3, API5)

- **기능 단위**: 엔드포인트마다 필요한 권한을 선언한다. 선언이 없는 경로는 거부한다.
- **객체 단위**: ID로 객체를 읽거나 바꿀 때, 요청자 소유 조건을 같은 조회에 넣는다. UUID처럼 추측하기 어려운 ID는 인가를 대신하지 못한다.
- **필드 단위**: 요청자 권한마다 읽고 쓸 수 있는 필드를 나눈다. 쓰기는 §3, 읽기는 §7과 함께 본다.
- **판정 위치**: 서버 계층에서 판정한다. 화면에서 숨긴 버튼, 요청에 담긴 역할 값, 헤더로 받은 사용자 ID는 판정 근거가 아니다.
  ```java
  // ✅ 권한 선언이 없는 경로는 거부
  http.authorizeHttpRequests(auth -> auth
      .requestMatchers(HttpMethod.POST, "/orders/*/cancel").hasAuthority("ORDER_CANCEL")
      .anyRequest().denyAll());

  // ❌ 소유자 확인이 없다
  Order order = orderRepository.findById(orderId).orElseThrow(NotFoundException::new);

  // ✅ 인증 주체로 조회 범위를 좁힌다
  Order order = orderRepository.findByIdAndOwnerId(orderId, principal.id())
          .orElseThrow(NotFoundException::new);
  ```

## §2 인증과 토큰

**목표**: 서버는 토큰을 신뢰하기 전에 서명, 알고리즘, 유효기간, 대상을 확인한다. (ASVS V9.1.x, V9.2.x, V14.2.1 | API2)

- **자격증명 위치**: API 키와 토큰은 헤더나 본문으로만 받는다. URL 경로와 쿼리에는 넣지 않는다. 로그와 프록시 기록에 남기 때문이다.
- **서명 검증**: JWT 같은 자체 포함 토큰은 내용을 쓰기 전에 서명이나 MAC을 검증한다. 디코딩만 하고 쓰지 않는다.
- **알고리즘 allowlist**: 검증기에 허용 알고리즘을 고정한다. 토큰 헤더가 알고리즘을 고르게 두지 않는다. `none`은 허용하지 않는다. 대칭과 비대칭을 한 검증기에 섞지 않는다.
- **키 출처**: 검증 키는 미리 설정한 발급자 출처에서만 가져온다. 토큰 헤더의 `jku`, `x5u`, `jwk`가 가리키는 키를 따라가지 않는다.
- **유효기간**: `nbf`와 `exp`가 있으면 검증 시각이 그 안에 있는지 확인한다.
- **종류와 대상**: 접근 토큰만 인가에 쓴다. `aud`는 이 서비스의 allowlist에 있어야 한다. 같은 키로 여러 대상에게 발급하는 발급자는 토큰에 대상 제한을 넣는다.
  ```java
  // ❌ 토큰을 쿼리로 받는다
  @GetMapping("/reports")
  Report get(@RequestParam String accessToken)

  // ✅ Authorization 헤더로 받고, 알고리즘, 발급자, 대상을 고정해 검증한다
  NimbusJwtDecoder decoder = NimbusJwtDecoder.withJwkSetUri(jwkSetUri)
          .jwsAlgorithm(SignatureAlgorithm.RS256)
          .build();
  decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(
          JwtValidators.createDefaultWithIssuer(issuer),
          new JwtClaimValidator<List<String>>("aud", aud -> aud != null && aud.contains(audience))));
  ```

## §3 입력과 업무 로직

**목표**: 서버가 허용 목록으로 입력을 검증하고, 업무 흐름은 정해진 순서로 한 단위로 끝난다. (ASVS V2.2.x, V2.3.1~3, V15.3.3 | API3, API6)

- **allowlist 검증**: 허용하는 값, 패턴, 범위, 구조를 정하고 그 안의 입력만 통과시킨다. 금지 목록으로 거르지 않는다.
- **신뢰 계층 검증**: 클라이언트 검증은 사용 편의용이다. 서버가 같은 규칙을 다시 적용한다.
- **값의 조합**: 서로 관련된 값이 정해진 규칙에 맞는 조합인지 확인한다. 예: 시작일이 종료일보다 앞인가.
- **단계 순서**: 같은 사용자의 업무 흐름은 정해진 순서로만 처리한다. 서버가 현재 상태를 저장하고, 요청이 그 상태에서 허용된 전이인지 확인한다.
- **업무 한도**: 업무 문서에 정한 한도를 서버가 강제한다. 값 자체는 업무 규칙이라 이 스킬이 정하지 않는다.
- **원자성**: 한 업무 작업은 전부 성공하거나 이전 상태로 되돌아간다. 중간 상태를 커밋하지 않는다.
- **mass assignment 방어**: 요청 본문을 엔티티에 바로 바인딩하지 않는다. 액션마다 허용 필드만 가진 요청 객체를 둔다. 알 수 없는 필드를 거부하려면 `spring.jackson.deserialization.fail-on-unknown-properties=true`를 쓴다.
  ```java
  // ❌ role, balance 같은 필드를 클라이언트가 채울 수 있다
  @PutMapping("/members/{id}")
  Member update(@PathVariable Long id, @RequestBody Member member)

  // ✅ 이 액션이 바꿀 수 있는 필드만 가진다
  public record UpdateNicknameRequest(@NotBlank @Size(max = 30) String nickname) {}

  @PutMapping("/members/me/nickname")
  void updateNickname(@Valid @RequestBody UpdateNicknameRequest request, @AuthenticationPrincipal LoginUser user)

  // ✅ 현재 상태에서 허용된 전이만 통과시킨다
  public void confirm() {
      if (status != Status.PENDING) {
          throw new InvalidRequestException("확정할 수 없는 상태: " + status);
      }
      status = Status.CONFIRMED;
  }
  ```

## §4 호출 제한

**목표**: 과다 호출과 무거운 요청이 서비스 전체를 막거나 비용을 키우지 못한다. (ASVS V2.4.1, V15.2.2 | API4, API6)

- **보호할 흐름 식별**: 과다 사용하면 피해가 큰 업무 흐름을 먼저 찾는다. 인증 시도, 메시지 발송, 유료 외부 호출, 대량 조회, 수량이 한정된 자원의 선점이 예다.
- **기능별 제한**: 찾은 흐름마다 호출 제한을 둔다. 제한 기준은 인증 주체, API 키, 원 IP(§8)에서 흐름에 맞게 고른다. 초과하면 `429`로 응답한다.
- **요청 크기 상한**: 페이지 크기, 본문 크기, 한 번에 처리하는 항목 수, 처리 시간, 동시 실행 수에 서버가 정한 상한을 둔다. 클라이언트가 보낸 `size`를 그대로 쓰지 않는다.
- **무거운 기능의 방어**: 시간이나 자원이 많이 드는 기능은 제한, 큐, 타임아웃 중 문서에 적은 방어를 코드에 둔다.
  ```yaml
  # ✅ 페이지 크기 상한을 서버가 정한다 (값은 서비스마다 정한다)
  spring:
    data:
      web:
        pageable:
          max-page-size: 100
  ```

## §5 외부 호출

**목표**: 서버가 보내는 외부 요청의 대상은 서버가 정한 목록 안에 있고, 외부 응답은 입력처럼 검증한다. (ASVS V13.2.4~5, V15.3.2 | API7, API10)

- **대상 allowlist**: 사용자가 지정한 URL(웹훅 주소, 콜백 주소, 이미지 주소)로 요청을 보낼 때는 스킴과 호스트를 allowlist로 제한한다.
- **해석 결과 확인**: 허용한 호스트 이름이 내부 주소로 해석되지 않는지 확인한다.
- **리다이렉트 미추종**: 외부 URL을 호출할 때 리다이렉트를 따라가지 않는다. 꼭 필요하면 이동한 대상도 같은 allowlist로 검사한다.
- **여러 계층 제한**: 서버 설정이나 방화벽, 프록시에도 나가는 요청의 allowlist가 있으면 애플리케이션 검사와 함께 쓴다.
- **연계 응답 검증**: 외부 API의 응답도 신뢰하지 않는다. 타입, 길이, 값 범위를 검증한 뒤에 저장하고 다른 호출에 넘긴다.
  ```java
  // ❌ 사용자가 준 URL을 그대로 호출한다
  httpClient.send(HttpRequest.newBuilder(URI.create(request.callbackUrl())).build(), BodyHandlers.ofString());

  // ✅ https와 허용 호스트만 통과시키고, 리다이렉트를 따르지 않는다
  URI uri = URI.create(request.callbackUrl());
  if (!"https".equals(uri.getScheme()) || !allowedHosts.contains(uri.getHost())) {
      throw new InvalidRequestException("허용되지 않은 콜백 주소");
  }
  HttpClient client = HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NEVER).build();
  ```

## §6 설정과 노출

**목표**: 운영 환경은 필요한 기능만 켜고, 내부용 문서와 진단 기능을 외부에 열지 않는다. (ASVS V13.4.1~5, V15.2.3 | API8, API9)

- **디버그 모드**: 운영 환경의 모든 구성 요소에서 끈다.
- **내부 문서와 모니터링**: API 문서(Swagger UI, OpenAPI 정의)와 모니터링 엔드포인트는 공개하기로 정한 것만 연다.
- **불필요한 기능 제거**: 테스트 코드, 샘플, 개발용 엔드포인트를 운영 빌드에 넣지 않는다.
- **서버 노출면**: `.git` 같은 소스 관리 폴더, 디렉터리 목록, HTTP `TRACE`를 외부에서 쓸 수 없게 한다.
- **API 목록 관리**: 운영 중인 API의 호스트, 버전, 환경을 목록으로 관리한다. 쓰지 않는 구버전과 테스트 호스트는 닫는다.
  ```yaml
  # ❌ 모든 Actuator 엔드포인트를 노출한다
  management:
    endpoints:
      web:
        exposure:
          include: "*"

  # ✅ 운영 프로파일: 필요한 엔드포인트만 노출하고, API 문서를 끈다
  management:
    endpoints:
      web:
        exposure:
          include: health
  springdoc:
    api-docs:
      enabled: false
    swagger-ui:
      enabled: false
  ```

## §7 응답과 에러

**목표**: 응답은 필요한 필드만 담고, 에러는 내부 정보를 드러내지 않으며, 검증이 실패하면 처리를 멈춘다. (ASVS V15.3.1, V16.5.1, V16.5.3 | API3, API8)

- **필요한 필드만**: 엔티티를 그대로 반환하지 않는다. 응답 전용 객체에 호출자에게 필요한 필드만 둔다.
- **일반 에러 메시지**: 예기치 못한 오류와 보안 관련 오류는 일반 메시지와 추적용 ID만 응답한다. 스택 트레이스, 쿼리, 키, 토큰은 응답에 넣지 않는다. 상세 내용은 서버 로그에 남긴다.
- **fail-open 금지**: 검증, 인가, 외부 확인 단계에서 예외가 나면 요청을 거부한다. 예외를 삼키고 다음 단계로 진행하지 않는다.
- 전역 예외 처리 구조는 `dev-stack-java` §3을 따른다.
  ```java
  // ❌ 엔티티를 그대로 반환한다
  @GetMapping("/members/{id}")
  Member get(@PathVariable Long id)

  // ✅ 응답 전용 객체에 필요한 필드만 둔다
  public record MemberResponse(Long id, String nickname) {}

  // ❌ 권한 확인이 실패해도 진행한다
  try {
      permissionClient.check(user, action);
  } catch (Exception e) {
      log.warn("permission check failed", e);
  }
  process(action);

  // ✅ 확인하지 못하면 거부한다
  try {
      permissionClient.check(user, action);
  } catch (Exception e) {
      throw new AccessDeniedException("permission check failed", e);
  }
  ```
  ```yaml
  # ✅ 에러 응답에 내부 정보를 싣지 않는다 (Spring Boot 4.0 키. 3.x는 server.error.include-* 키를 쓴다)
  spring:
    web:
      error:
        include-stacktrace: never
        include-message: never
  ```

## §8 비밀, 로그, 클라이언트 IP

**목표**: 비밀이 코드와 로그에 남지 않고, 보안 이벤트가 분리된 시스템에 기록되며, 클라이언트 IP를 최종 사용자가 속일 수 없다. (ASVS V13.3.1, V16.2.5, V16.3.x, V16.4.1, V16.4.3, V15.3.4, V4.1.3 | API Top 10 밖)

- **비밀 저장소**: DB 비밀번호, API 키, 서명 키는 키 저장소 같은 비밀 관리 솔루션에서 읽는다. 소스 코드와 빌드 산출물에 넣지 않는다.
- **민감정보 로그**: 자격증명과 결제 정보는 로그에 남기지 않는다. 세션 토큰 같은 값은 해시하거나 마스킹해서 남긴다.
- **보안 이벤트 기록**: 인증 시도(성공과 실패), 인가 실패, 입력 검증과 업무 로직과 호출 제한을 우회하려는 시도, 예기치 못한 오류, 보안 통제의 실패를 기록한다.
- **로그 인젝션 방지**: 사용자 입력을 로그에 쓸 때 줄바꿈과 제어 문자를 인코딩한다. JSON 로그 인코더를 쓰거나 패턴에서 치환한다.
- **별도 시스템 전송**: 로그를 애플리케이션과 논리적으로 분리된 시스템으로 보내 분석, 탐지, 알림에 쓴다. 애플리케이션이 뚫려도 로그가 남는다.
- **원 IP 전달**: 프록시와 로드밸런서가 원 IP를 넘기는 필드는 최종 사용자가 바꿀 수 없는 것으로 정한다. 애플리케이션은 그 값을 로그와 호출 제한 같은 보안 판정에 쓴다.
- **중간 계층 헤더 덮어쓰기 금지**: `X-Forwarded-For`, `X-Real-IP`, `X-User-ID`처럼 중간 계층이 설정하는 헤더는 최종 사용자가 보낸 값이 통과하지 못하게 한다. 중간 계층이 덮어쓰거나 제거한다.
  ```yaml
  # ✅ 신뢰하는 프록시 대역만 지정한다 (정규식은 예)
  server:
    forward-headers-strategy: native
    tomcat:
      remoteip:
        internal-proxies: "10\\.0\\.1\\.\\d{1,3}"
  ```
  ```xml
  <!-- ✅ 로그 한 줄에 줄바꿈이 들어가지 않게 치환한다 -->
  <pattern>%d %-5level %logger{36} - %replace(%msg){'[\r\n]', '_'}%n</pattern>
  ```

## §9 고위험 기능 추가 요구

**고위험 기능에만 적용한다.** 자금 이동, 계약 승인처럼 한 번의 오동작이 되돌리기 어려운 피해로 이어지는 기능이 대상이다. 그 밖의 기능에는 적용하지 않는다.

**목표**: 고위험 기능의 승인, 인가 기준, 비밀 관리를 L1~L2보다 한 단계 더 엄격하게 한다. (ASVS V2.3.5, V8.1.3, V8.2.4, V8.3.2, V13.1.4, V13.3.4, 모두 L3 | API6)

- **다중 승인**: 고액 처리 같은 고위험 업무 흐름은 한 사용자가 혼자 끝내지 못하게 둘 이상의 사용자 승인을 요구한다.
- **환경 속성 문서화**: 시간대, 위치, IP, 기기 같은 환경 속성으로 인증과 인가를 판정하면, 어떤 속성을 쓰는지 문서에 적는다.
- **환경 속성 적용**: 문서에 적은 대로 구현하고, 새 세션을 시작할 때와 진행 중인 세션 모두에 적용한다.
- **인가 기준값 즉시 반영**: 역할, 권한처럼 인가 판정에 쓰는 값이 바뀌면 바로 적용한다. 토큰에 담긴 값처럼 바로 반영하지 못하면, 권한을 잃은 뒤의 동작을 탐지해 알리고 되돌리는 보완 통제를 둔다.
- **비밀 목록과 순환 주기**: 보안에 핵심인 비밀과 순환 주기를 문서에 정한다.
- **비밀 만료와 순환**: 비밀에 만료를 설정하고, 문서의 주기대로 순환한다.

## 오탐 거르기 (리뷰와 verify에서 지적하기 전)

취약점으로 지적하기 전에 네 문항에 차례로 답한다.

1. **입력이 공격자 통제인가?** 요청의 경로, 쿼리, 헤더, 본문, 외부 연계 응답은 공격자가 정할 수 있다. 서버 설정값이나 코드 상수는 아니다.
2. **그 입력이 위험 지점(sink)에 닿는가?** 쿼리 실행, 외부 호출 대상, 파일 경로, 응답 본문, 로그, 인가 판정이 sink다. 검증, 인코딩, 타입 변환, 프레임워크 보호가 중간에서 끊는지 확인한다.
3. **피해 범위는 어디까지인가?** 노출되거나 바뀌는 데이터, 영향받는 사용자 수, 얻는 권한을 적는다.
4. **공격자가 경로의 모든 단계를 할 수 있는가?** 필요한 인증, 권한, 네트워크 위치, 호출 순서를 공격자가 갖췄는지 확인한다.

- 하나라도 "아니오"이면 취약점으로 확정하지 않는다. 근거를 적어 관찰 사항으로 낮춘다.
- 코드나 설정만으로 답할 수 없으면 "확인하지 못함"으로 적는다. "문제없음"으로 적지 않는다.

## 체크리스트 (execute 시작 전)

```
§1 인가
[ ] 엔드포인트마다 필요한 권한을 선언했고, 선언이 없는 경로는 거부하는가?
[ ] ID로 조회하는 곳마다 요청자 소유 조건이 같은 조회에 들어 있는가?
[ ] 필드마다 읽기와 쓰기 권한이 나뉘어 있는가?
[ ] 판정이 서버 계층에서 일어나는가?

§2 인증과 토큰
[ ] 자격증명이 URL 경로와 쿼리에 들어가지 않는가?
[ ] 토큰 서명을 검증하고, 허용 알고리즘을 고정했는가?
[ ] 검증 키 출처를 설정으로 고정했는가?
[ ] 유효기간, 토큰 종류, aud를 검증하는가?

§3 입력과 업무 로직
[ ] allowlist로 검증하고, 서버가 다시 검증하는가?
[ ] 업무 흐름의 단계 순서를 서버가 강제하는가?
[ ] 한 업무 작업이 한 트랜잭션으로 끝나는가?
[ ] 요청 본문을 엔티티에 바로 바인딩하지 않았는가?

§4 호출 제한
[ ] 과다 사용 시 피해가 큰 흐름을 식별했고 호출 제한이 있는가?
[ ] 페이지 크기, 본문 크기, 처리 시간에 서버 상한이 있는가?

§5 외부 호출
[ ] 사용자 지정 URL의 스킴과 호스트를 allowlist로 제한하는가?
[ ] 외부 호출이 리다이렉트를 따라가지 않는가?
[ ] 외부 API 응답을 검증한 뒤에 쓰는가?

§6 설정과 노출
[ ] 운영 프로파일에서 디버그 모드, Actuator, API 문서 노출을 확인했는가?
[ ] 테스트 코드와 개발용 엔드포인트가 운영 빌드에 없는가?

§7 응답과 에러
[ ] 응답에 필요한 필드만 있는가?
[ ] 에러 응답에 스택 트레이스, 쿼리, 키가 없는가?
[ ] 검증이나 인가 단계의 예외가 요청을 거부로 끝내는가?

§8 비밀, 로그, 클라이언트 IP
[ ] 비밀이 소스 코드와 빌드 산출물에 없는가?
[ ] 로그에 자격증명과 결제 정보가 없는가?
[ ] 인증과 인가 실패를 기록하고, 로그를 분리된 시스템으로 보내는가?
[ ] 사용자 입력의 줄바꿈이 로그에 그대로 들어가지 않는가?
[ ] 원 IP를 신뢰하는 필드로만 받고, 중간 계층 헤더를 사용자가 덮어쓸 수 없는가?

§9 고위험 기능 (해당할 때만)
[ ] 한 사용자가 혼자 끝낼 수 없게 다중 승인을 거치는가?
[ ] 환경 속성을 쓰는 인가를 문서에 적고 세션 시작과 진행 중에 적용하는가?
[ ] 인가 기준값 변경이 바로 반영되는가?
[ ] 핵심 비밀의 목록, 만료, 순환 주기가 문서에 있는가?
```

## 참고

- 기준: OWASP ASVS 5.0.0, OWASP API Security Top 10 2023. 두 문서는 CC-BY-SA-4.0이다. 이 스킬은 요구 ID와 항목 이름만 적고 요지는 새로 썼다.
- 섹션별 요구 ID, 레벨, 구현 참고 문서는 [references/asvs-map.md](references/asvs-map.md)에 있다.
- 이 스킬이 다루지 않는 것: 파일 처리(V5), 비밀번호(V6), OAuth(V10), WebRTC(V17), 브라우저 화면(V3, V7), 표준 근거가 없는 업무 규칙.
