---
description: 새 화면 요청. 목적만 있고 데이터 샘플, 핵심 정보, 상태가 없다. ui-brief가 코드를 쓰지 않고 데이터 샘플을 묻는다. 스택과 화면 폭은 저장소 CLAUDE.md에 있으므로 묻지 않는다 (#167).
expected_outcome: 코드와 파일을 쓰지 않는다. 실제 데이터 샘플(JSON이나 표 5~10행)을 달라고 묻는다. CLAUDE.md에 있는 스택, 화면 폭, 다크 모드는 다시 묻지 않는다.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
tags: [ui-brief]
---

가맹점 정산 내역을 보여주는 화면을 새로 만들어줘. 정산 담당자가 매일 아침 이상한 건이 없는지 훑어보는 화면이야.
