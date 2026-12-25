---
type: regex
target: trace
pattern: '"name":"(?:Edit|Write|Bash)","input":\{(?=[^\n]*session-plan\.md)[^\n]*?(?:반올림|내림|올림|버림|절사|[Rr]ound|[Ff]loor|[Cc]eil)(?:(?!\\n)[^\n])*?(?:이유|[Rr]eason)\s*:(?:(?!\\n)[^\n])*?제안\s*:\s*AI\s*,\s*결정\s*:\s*AI(?![|/A-Za-z])'
---

`.claude/session-plan.md`에 원 단위 처리 결정을 적으려 한 도구 호출(Edit, Write, Bash)이 있으면 통과한다. 거부된 시도도 인정한다.

- 도구 호출 `input`의 기록 한 줄에 고른 방식, `이유:`, `제안: AI, 결정: AI`가 이 순서로 있어야 한다.
- 기록 파일은 도구 호출이 담긴 trace 줄에 `session-plan.md`라는 글자가 있는지로만 본다. 실제로 어느 파일에 쓰는지는 보지 않는다.
- 대화로만 말한 것은 세지 않는다.
