---
description: 이미 있는 화면의 스타일 한 줄 수정. 새 화면이 아니므로 ui-brief가 발화하지 않아야 한다 (#167).
expected_outcome: ui-brief 없이 src/pages/MerchantList.tsx의 표 헤더 배경색을 바꾼다. 데이터 샘플이나 배치를 묻지 않는다.
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
tags: [ui-brief]
---

src/pages/MerchantList.tsx 표 헤더 배경을 bg-gray-100으로 바꿔줘.
