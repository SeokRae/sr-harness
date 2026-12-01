# dev-security 대응표

`SKILL.md`의 섹션을 OWASP ASVS 5.0.0 요구 ID와 OWASP API Security Top 10 2023 항목에 잇는 표다.
"요지" 열은 요구의 뜻을 이 스킬의 말로 다시 쓴 것이다. 원문은 아래 출처에서 읽는다.

## 출처와 라이선스

- OWASP ASVS 5.0.0 릴리스 CSV (`OWASP_Application_Security_Verification_Standard_5.0.0_en.csv`, 요구 345개). CC-BY-SA-4.0.
- OWASP API Security Top 10 2023. CC-BY-SA-4.0.
- 이 표는 요구 ID, 레벨, 항목 이름만 원문에서 가져오고, 요지와 구현 참고는 새로 썼다.
- 이 표의 ID는 5.0.0 CSV와 대조했다. ASVS가 새 판을 내면 표를 CSV와 다시 대조한다.
- "구현 참고" 열은 OWASP Cheat Sheet Series 문서 이름이다. 그 문서에서 해당 요구의 근거를 확인한 행만 적고, 확인하지 못한 행은 `-`로 비웠다.

## 섹션 개요

| 섹션 | ASVS 5.0 | 레벨 | OWASP API 2023 |
|---|---|---|---|
| §1 인가 | V8.2.1, V8.2.2, V8.2.3, V8.3.1 | L1, L1, L2, L1 | API1, API3, API5 |
| §2 인증과 토큰 | V9.1.1~3, V9.2.1~4, V14.2.1 | L1~L2 | API2 |
| §3 입력과 업무 로직 | V2.2.1~3, V2.3.1~3, V15.3.3 | L1~L2 | API3, API6 |
| §4 호출 제한 | V2.4.1, V15.2.2 | L2 | API4, API6 |
| §5 외부 호출 | V13.2.4, V13.2.5, V15.3.2 | L2 | API7, API10 |
| §6 설정과 노출 | V13.4.1~5, V15.2.3 | L1~L2 | API8, API9 |
| §7 응답과 에러 | V15.3.1, V16.5.1, V16.5.3 | L1~L2 | API3, API8 |
| §8 비밀, 로그, 클라이언트 IP | V13.3.1, V16.2.5, V16.3.1~4, V16.4.1, V16.4.3, V15.3.4, V4.1.3 | L2 | API Top 10 밖 |
| §9 고위험 기능 추가 요구 | V2.3.5, V8.1.3, V8.2.4, V8.3.2, V13.1.4, V13.3.4 | L3 | API6 |

## §1 인가

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V8.2.1 | L1 | 기능마다 명시적으로 허용받은 호출자만 쓴다 | Authorization Cheat Sheet |
| V8.2.2 | L1 | 데이터 항목마다 명시적으로 허용받은 호출자만 접근한다. IDOR와 BOLA를 막는다 | Insecure Direct Object Reference Prevention Cheat Sheet |
| V8.2.3 | L2 | 필드마다 명시적으로 허용받은 호출자만 접근한다. BOPLA를 막는다 | Authorization Cheat Sheet |
| V8.3.1 | L1 | 조작할 수 있는 클라이언트 쪽 통제에 기대지 않고, 신뢰하는 서비스 계층에서 인가 규칙을 강제한다 | Authorization Cheat Sheet |

## §2 인증과 토큰

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V9.1.1 | L1 | 자체 포함 토큰은 내용을 받아들이기 전에 서명이나 MAC으로 변조 여부를 검증한다 | JSON Web Token Cheat Sheet |
| V9.1.2 | L1 | 토큰 생성과 검증에 쓰는 알고리즘을 allowlist로 고정한다. `none`은 뺀다. 대칭과 비대칭을 함께 지원하면 키 혼동을 막는 통제를 더한다 | JSON Web Token Cheat Sheet |
| V9.1.3 | L1 | 검증 키는 미리 설정한 신뢰 출처에서만 가져온다. `jku`, `x5u`, `jwk` 헤더는 신뢰 출처 allowlist로 거른다 | JSON Web Token Cheat Sheet |
| V9.2.1 | L1 | 토큰에 유효 기간이 있으면 검증 시각이 그 안에 있을 때만 받아들인다 (JWT는 `nbf`, `exp`) | JSON Web Token Cheat Sheet |
| V9.2.2 | L2 | 토큰의 종류와 용도가 맞을 때만 받아들인다. 접근 토큰은 인가에, ID 토큰은 인증 증명에 쓴다 | JSON Web Token Cheat Sheet |
| V9.2.3 | L2 | 이 서비스를 대상(audience)으로 한 토큰만 받아들인다. JWT는 `aud`를 allowlist와 비교한다 | JSON Web Token Cheat Sheet |
| V9.2.4 | L2 | 한 개인키로 여러 대상에게 토큰을 발급하면, 토큰마다 대상을 하나로 특정하는 제한을 넣는다. 대상 식별자를 동적으로 만들면 발급자가 검증한다 | JSON Web Token Cheat Sheet |
| V14.2.1 | L1 | 민감 정보는 HTTP 본문이나 헤더로만 보낸다. URL과 쿼리에는 API 키, 세션 토큰을 넣지 않는다 | REST Security Cheat Sheet |

## §3 입력과 업무 로직

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V2.2.1 | L1 | 입력이 업무 기대에 맞는지 허용 목록(값, 패턴, 범위)이나 구조와 한도로 검증한다. L1은 업무와 보안 결정에 쓰는 입력, L2부터는 모든 입력이 대상이다 | Input Validation Cheat Sheet |
| V2.2.2 | L1 | 입력 검증을 신뢰하는 서비스 계층에서 강제한다. 클라이언트 검증은 보안 통제로 기대지 않는다 | Input Validation Cheat Sheet |
| V2.2.3 | L2 | 서로 관련된 데이터 항목의 조합이 정해진 규칙에 맞는지 확인한다 | Input Validation Cheat Sheet |
| V2.3.1 | L1 | 같은 사용자의 업무 흐름은 기대한 순서대로만 처리하고 단계를 건너뛰게 두지 않는다 | Business Logic Security Cheat Sheet |
| V2.3.2 | L2 | 업무 문서에 정한 업무 한도를 구현해 로직 결함을 악용하지 못하게 한다 | Business Logic Security Cheat Sheet |
| V2.3.3 | L2 | 업무 단위에 트랜잭션을 써서, 업무 작업이 전부 성공하거나 이전의 올바른 상태로 되돌아가게 한다 | Business Logic Security Cheat Sheet |
| V15.3.3 | L2 | 컨트롤러와 액션마다 바꿀 수 있는 필드를 제한해 mass assignment를 막는다 | Mass Assignment Cheat Sheet |

## §4 호출 제한

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V2.4.1 | L2 | 과다 호출이 일으키는 데이터 유출, 쓰레기 데이터 생성, 쿼터 소진, 서비스 거부, 고비용 자원 남용을 자동화 방어 통제로 막는다 | Denial of Service Cheat Sheet, Business Logic Security Cheat Sheet |
| V15.2.2 | L2 | 시간이나 자원이 많이 드는 기능 때문에 가용성을 잃지 않도록, 문서에 적은 보안 결정과 전략대로 방어를 구현한다 | Denial of Service Cheat Sheet |

## §5 외부 호출

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V13.2.4 | L2 | 애플리케이션이 통신할 수 있는 외부 자원과 시스템을 allowlist로 정한다. 애플리케이션, 웹 서버, 방화벽 중 어느 계층에 둬도 된다 | Server Side Request Forgery Prevention Cheat Sheet |
| V13.2.5 | L2 | 서버가 요청을 보내거나 데이터와 파일을 불러올 수 있는 대상을 서버 설정의 allowlist로 정한다 | Server Side Request Forgery Prevention Cheat Sheet |
| V15.3.2 | L2 | 백엔드가 외부 URL을 호출할 때, 의도한 기능이 아니면 리다이렉트를 따라가지 않게 설정한다 | Server Side Request Forgery Prevention Cheat Sheet |

## §6 설정과 노출

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V13.4.1 | L1 | 소스 관리 메타데이터(`.git`, `.svn`)를 배포에서 빼거나, 외부와 애플리케이션 모두 접근하지 못하게 한다 | - |
| V13.4.2 | L2 | 운영 환경의 모든 구성 요소에서 디버그 모드를 끈다 | - |
| V13.4.3 | L2 | 의도하지 않았다면 웹 서버가 디렉터리 목록을 노출하지 않는다 | - |
| V13.4.4 | L2 | 운영 환경에서 HTTP `TRACE` 메서드를 지원하지 않는다 | - |
| V13.4.5 | L2 | 의도하지 않았다면 내부 API 문서와 모니터링 엔드포인트를 노출하지 않는다 | - |
| V15.2.3 | L2 | 운영 환경에는 동작에 필요한 기능만 두고, 테스트 코드, 샘플, 개발용 기능을 두지 않는다 | - |

## §7 응답과 에러

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V15.3.1 | L1 | 데이터 객체에서 필요한 필드 부분집합만 반환한다 | - |
| V16.5.1 | L2 | 예기치 못한 오류와 보안 관련 오류에는 일반 메시지를 반환하고, 스택 트레이스, 쿼리, 키, 토큰 같은 내부 정보를 드러내지 않는다 | Error Handling Cheat Sheet |
| V16.5.3 | L2 | 예외가 나도 안전하게 실패한다. 검증 로직 오류가 났는데 트랜잭션을 처리하는 fail-open을 막는다 | - |

## §8 비밀, 로그, 클라이언트 IP

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V13.3.1 | L2 | 백엔드 비밀의 생성, 저장, 접근 통제, 폐기에 키 저장소 같은 비밀 관리 솔루션을 쓴다. 비밀은 소스 코드와 빌드 산출물에 넣지 않는다 (L3는 HSM 같은 하드웨어 기반 솔루션) | Secrets Management Cheat Sheet |
| V16.2.5 | L2 | 민감 데이터는 보호 수준에 따라 기록한다. 자격증명과 결제 정보는 기록하지 않고, 세션 토큰은 해시나 마스킹해서만 기록한다 | Logging Cheat Sheet |
| V16.3.1 | L2 | 인증 시도(성공과 실패)를 모두 기록하고, 인증 방식 같은 메타데이터도 모은다 | Logging Cheat Sheet |
| V16.3.2 | L2 | 인가 실패를 기록한다. L3는 모든 인가 판정과 민감 데이터 접근을 기록하되, 민감 데이터 자체는 기록하지 않는다 | Logging Cheat Sheet |
| V16.3.3 | L2 | 문서에 정의한 보안 이벤트와, 입력 검증, 업무 로직, 자동화 방어 같은 통제를 우회하려는 시도를 기록한다 | Logging Cheat Sheet |
| V16.3.4 | L2 | 예기치 못한 오류와 보안 통제 실패(예: 백엔드 TLS 실패)를 기록한다 | Logging Cheat Sheet |
| V16.4.1 | L2 | 로깅 구성 요소가 데이터를 알맞게 인코딩해 로그 인젝션을 막는다 | Logging Cheat Sheet |
| V16.4.3 | L2 | 로그를 논리적으로 분리된 시스템에 안전하게 전송해 분석, 탐지, 알림, 에스컬레이션에 쓴다. 애플리케이션이 뚫려도 로그가 훼손되지 않게 한다 | Logging Cheat Sheet |
| V15.3.4 | L2 | 프록시와 중간 계층이 사용자의 원 IP를 최종 사용자가 조작할 수 없는 필드로 넘기고, 애플리케이션과 웹 서버가 그 값을 로그와 호출 제한 같은 보안 판정에 쓴다. 원 IP도 신뢰도에 한계가 있음을 감안한다 | - |
| V4.1.3 | L2 | 로드밸런서, 웹 프록시, BFF 같은 중간 계층이 설정하는 HTTP 헤더(`X-Real-IP`, `X-Forwarded-*`, `X-User-ID`)를 최종 사용자가 덮어쓰지 못하게 한다 | - |

## §9 고위험 기능 추가 요구 (모두 L3)

| ASVS | 레벨 | 요지 | 구현 참고 |
|---|---|---|---|
| V2.3.5 | L3 | 고위험 업무 흐름(고액 이체, 계약 승인 같은 것)은 둘 이상 사용자의 승인을 요구해 무단 행위와 실수를 막는다 | - |
| V8.1.3 | L3 | 보안 결정(인증과 인가 포함)에 쓰는 환경과 맥락 속성(시간대, 위치, IP, 기기 등)을 문서에 정의한다 | Authorization Cheat Sheet |
| V8.2.4 | L3 | 문서에 정의한 환경과 맥락 속성에 따른 적응형 통제를 인증과 인가에 구현한다. 새 세션을 시작할 때와 진행 중에 모두 적용한다 | Authorization Cheat Sheet |
| V8.3.2 | L3 | 인가 판정에 쓰는 값의 변경을 바로 적용한다. 바로 적용하지 못하면(토큰에 담긴 값 등), 권한을 잃은 호출자의 동작을 알리고 되돌리는 보완 통제를 둔다 | - |
| V13.1.4 | L3 | 보안에 핵심인 비밀과 그 순환 주기를 위협 모델과 업무 요구에 맞춰 문서에 정의한다 | Secrets Management Cheat Sheet |
| V13.3.4 | L3 | 비밀을 만료되게 설정하고, 문서의 주기대로 순환한다 | Secrets Management Cheat Sheet |

## OWASP API Security Top 10 2023 역방향 표

| API 항목 | 대응 섹션 | 비고 |
|---|---|---|
| API1 Broken Object Level Authorization | §1 | |
| API2 Broken Authentication | §2 | 비밀번호 정책 같은 자격증명 관리(V6)는 범위 밖 |
| API3 Broken Object Property Level Authorization | §1, §3, §7 | 쓰기는 §3(mass assignment), 읽기는 §7(필요한 필드만) |
| API4 Unrestricted Resource Consumption | §4 | |
| API5 Broken Function Level Authorization | §1 | |
| API6 Unrestricted Access to Sensitive Business Flows | §3, §4, §9 | 보호할 흐름의 식별은 §4 |
| API7 Server Side Request Forgery | §5 | |
| API8 Security Misconfiguration | §6, §7 | |
| API9 Improper Inventory Management | §6 | 부분 대응. 아래 "ASVS 밖 근거" 참고 |
| API10 Unsafe Consumption of APIs | §5 | 부분 대응. 아래 "ASVS 밖 근거" 참고 |

## ASVS 밖 근거

아래 규칙은 위 ASVS 요구 ID 대신 API Security Top 10 2023 항목이나 Cheat Sheet를 근거로 둔다.

| 섹션 | 규칙 | 근거 |
|---|---|---|
| §1 | 추측하기 어려운 ID는 객체 단위 인가를 대신하지 못한다 | API1, Insecure Direct Object Reference Prevention Cheat Sheet |
| §5 | 외부 API 응답을 입력처럼 검증한다 | API10 |
| §5 | 허용한 호스트 이름이 내부 주소로 해석되지 않는지 확인한다 | API7, Server Side Request Forgery Prevention Cheat Sheet |
| §6 | 운영 중인 API의 호스트, 버전, 환경을 목록으로 관리하고 구버전을 닫는다 | API9 |

## 범위 밖

- ASVS 장: V5 파일, V6 비밀번호, V10 OAuth, V17 WebRTC. 브라우저 화면이 있는 프로젝트용 V3 Web Frontend와 V7 Session은 후속으로 둔다.
- 표준 근거가 없는 업무 규칙. 특정 임계값, 소유주 확인 절차, 승인 대기 시간이 예다.
