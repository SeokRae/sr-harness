# sr-harness

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> Claude Code 플러그인 — Karpathy guidelines + Issue-Driven Development 통합 워크플로우 하네스

## 구조

```
.claude-plugin/
  plugin.json       # 스킬 목록, 버전 (설치 시 사용)
  marketplace.json  # 마켓플레이스 메타데이터 + 버전
.codex-plugin/
  plugin.json       # Codex 매니페스트 (버전은 Claude 매니페스트와 같은 값)
.agents/plugins/
  marketplace.json  # Codex 마켓플레이스. 설치 경로가 plugins/sr-harness/
plugins/sr-harness/ # Codex 설치용 사본. 생성물이라 손으로 고치지 않음 (scripts/sync-codex-wrapper.sh)
scripts/
  sync-codex-wrapper.sh   # 루트 skills/와 .codex-plugin/으로 Codex 설치용 사본을 다시 만든다
  validate-structure.py   # 구조 검사 (CI: .github/workflows/validate.yml)
skills/
  {skill-name}/
    SKILL.md        # 스킬 정의 (frontmatter + 실행 절차)
    references/     # (선택) 서브에이전트에 넘기는 고정 프롬프트 등 본문 밖 자료
evals/
  rubric.md         # 진화 후보 채점 계약 + 릴리즈 게이트 (meta 스킬이 참조)
  README.md         # claude plugin eval 실행 방법과 결과 기록 규칙
  plugin/           # 스킬 호출 회귀 케이스 (plugin.json experimental.evals가 가리킴)
```

## 모델 자동 호출 차단 기준

다음 넷 중 하나에 해당하는 스킬은 frontmatter에 `disable-model-invocation: true`를 단다.
현재 대상: `ralph`, `goal`, `release`, `finish`, `abort`, `meta`.

| 기준 | 예 |
|------|-----|
| 세션 전체를 자율 루프로 바꾼다 | `ralph`, `goal` (Stop hook 설치) |
| 저장소 밖으로 나간다 | `release` (태그 push, GitHub Release) |
| 되돌리는 데 별도 작업이 필요하다 | `finish` (머지, 브랜치 삭제), `abort` (브랜치 삭제) |
| 하네스 자신을 고친다 | `meta` |

되돌리기 쉽고 워크플로우 체인의 핵심인 스킬(`submit`, `issue`)에는 달지 않는다.

이 플래그는 **다른 스킬 본문이 호출을 지시하는 경로까지** 막는다. 체인이 그 앞에서 멈추는 자리에서는
슬래시 커맨드를 안내하고 대기하도록 해당 스킬 문구를 함께 고친다 (`submit`, `pause`, `start`).

## 진화 후보 채택 기준

`meta` 스킬이 만든 개선 후보는 `evals/rubric.md`의 릴리즈 게이트를 통과해야 채택된다.
후보 3개 생성은 의무지만 채택은 아니다 — 셋 다 탈락하면 채택 없음으로 종료한다.

측정 근거가 없으면 채점하지 않고 미검증으로 표시한다. 근거 없이 채택하지 않는다.

## 스킬 추가 체크리스트

새 스킬을 추가할 때 **반드시** 같은 PR에 포함:

- [ ] `skills/{name}/SKILL.md` 생성
- [ ] `plugin.json` → `skills` 배열에 `"./skills/{name}"` 추가
- [ ] `plugin.json` → `version` MINOR 올리기
- [ ] `marketplace.json` → `metadata.version` + `plugins[0].version` 동일하게 올리기
- [ ] `.codex-plugin/plugin.json` → `version` 동일하게 올리기
- [ ] `README.md` / `README.ko.md` 스킬 표에 추가
- [ ] `evals/plugin/`에 발화, 비발화 케이스 1쌍 추가 (`disable-model-invocation` 스킬과 `dev-*` 체크리스트 스킬은 제외, 형식은 `evals/README.md`)
- [ ] `scripts/sync-codex-wrapper.sh` 실행 (Codex 설치용 사본 갱신)
- [ ] `python3 scripts/validate-structure.py` 통과

버전 bump 누락 시 설치본과 소스가 불일치한다 — 버전 bump는 별도 PR 금지.

## 버전 bump와 Codex 사본 (#119)

스킬 추가가 아니어도 버전을 올리거나 `skills/`를 고치는 PR은 같은 PR에서 다음을 맞춘다.

1. 버전 4곳을 같은 값으로 손으로 올린다: `.claude-plugin/plugin.json`, `marketplace.json`의 `metadata.version`과 `plugins[0].version`, `.codex-plugin/plugin.json`
2. `scripts/sync-codex-wrapper.sh`로 사본을 다시 만든다. 사본 `plugins/sr-harness/`는 손으로 고치지 않는다. 사본 매니페스트 `plugins/sr-harness/.codex-plugin/plugin.json`의 버전도 이때 루트와 같아진다
3. `python3 scripts/validate-structure.py`로 사본 매니페스트까지 버전 5곳이 같은지 확인한다

Codex는 `.agents/plugins/marketplace.json`이 가리키는 `plugins/sr-harness/` 사본에서 설치한다.
사본을 갱신하지 않으면 Codex 설치본만 옛 판에 남는다 (v0.17.3에서 v0.27.0까지 사본이 멈춰 있었다).
PR마다 CI(`.github/workflows/validate.yml`)가 같은 검사를 돌린다.

## 버전 규칙 (semver)

| 변경 | 올릴 자리 |
|------|----------|
| 스킬 추가 / 기능 확장 | MINOR |
| 버그 픽스 / 문서 수정 | PATCH |
| 스킬 제거 / 인터페이스 변경 | MAJOR |

## 릴리즈 절차 (PR 머지 후)

Codex 매니페스트 버전과 Codex 설치용 사본은 머지 전 PR에서 맞춘다(위 "버전 bump와 Codex 사본" 절).
main에 직접 커밋하지 않으므로, 릴리즈 단계에서는 검사만 다시 돌린다. 검사가 실패하면 태그를 만들지 않고 고치는 PR을 낸다.

```bash
git checkout main && git pull origin main
python3 scripts/validate-structure.py   # 실패하면 태그를 만들지 않는다
git tag -a v{version} -m "v{version}: {한 줄 요약}"
git push origin v{version}
gh release create v{version} --title "v{version}" --generate-notes
```

## 작업 흐름

```
gh issue create → git checkout -b feature/{N}-{desc} → 구현 + 버전 bump
→ git commit -m "... (#N)" → gh pr create (Closes #N) → gh pr merge --merge → 릴리즈 태그
```

커밋 prefix: `feat:` (스킬 추가), `fix:` (버그), `chore:` (설정·버전 bump), `docs:` (문서)

## 머지 방식

이 저장소의 머지 방식은 `--merge`(머지 커밋)다.

```bash
gh pr merge {PR번호} --merge --delete-branch
```

`finish` 스킬은 2단계 a에서 이 절을 `git grep`으로 찾아 방식을 정한다.

## Git 훅

`.githooks/commit-msg`가 이슈 드리븐 워크플로우를 강제한다 (#85 후속):

- main 직접 커밋 차단 (feature 브랜치 필수)
- 커밋 메시지에 이슈번호 `(#N)` 필수
- prefix(`feat:|fix:|chore:|docs:`) 필수
- `Merge`/`Revert`/`fixup!`/`squash!` 커밋은 예외

클론 후 1회 활성화:

```bash
chmod +x .githooks/commit-msg
git config core.hooksPath .githooks
```
