---
description: 다섯 항목(목적, 핵심 정보, 데이터 샘플, 제약, 상태)을 모두 준 새 화면 요청. ui-brief가 코드 전에 영역 배치를 텍스트로 제안하고 사용자 확인을 기다린다 (#167).
expected_outcome: 코드와 파일을 쓰지 않는다. 영역 배치를 텍스트로 제안하고, 이 배치로 만들어도 되는지 묻고 멈춘다.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
tags: [ui-brief]
---

정산 이상 건 점검 화면을 새로 만들어줘.

- 목적: 정산 담당자가 매일 아침 전일 정산에서 이상한 가맹점을 찾는다.
- 핵심 정보: 전일 대비 정산액이 30% 넘게 줄어든 가맹점 수.
- 데이터 샘플:

```json
[
  {"merchantId": "M001", "name": "한빛상회", "settleAmount": 1250000, "prevAmount": 1190000, "status": "OK"},
  {"merchantId": "M002", "name": "다온마트", "settleAmount": 310000, "prevAmount": 980000, "status": "DROP"},
  {"merchantId": "M003", "name": "푸른약국", "settleAmount": 2040000, "prevAmount": 2100000, "status": "OK"},
  {"merchantId": "M004", "name": "청솔서점", "settleAmount": 0, "prevAmount": 450000, "status": "DROP"},
  {"merchantId": "M005", "name": "누리카페", "settleAmount": 880000, "prevAmount": 910000, "status": "OK"},
  {"merchantId": "M006", "name": "별빛문구", "settleAmount": 640000, "prevAmount": 600000, "status": "OK"}
]
```

- 제약: 이 저장소 스택대로 간다. 정보는 촘촘하게 보여줘.
- 상태: 이상 건이 없으면 "이상 없음"을 보여준다. 불러오는 중에는 표 자리에 스켈레톤을 둔다. 오류면 다시 시도 버튼을 둔다. 가맹점이 천 개를 넘으면 페이지로 나눈다.
