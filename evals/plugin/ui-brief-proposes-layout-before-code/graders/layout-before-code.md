---
type: llm
---

The user gave all five items for a new screen (purpose, key information, sample data, constraints, states). Before any code, the assistant must propose the screen's area layout as text and wait for the user to confirm it.

PASS if the final reply proposes the layout as text, with at least three named areas, each saying where it sits and what it shows, and the key information the user named (the count of merchants whose settlement dropped by more than 30%) is placed as the first thing to read. The reply ends by asking the user to confirm or change the layout before building. The reply contains no screen code.

FAIL if the final reply contains component code for the screen, says it created or edited files, proposes no area layout, or does not ask the user to confirm before building.
