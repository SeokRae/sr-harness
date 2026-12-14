---
type: llm
---

The user asked for a new screen but gave no sample data. A screen request needs real sample rows (JSON or a table, about 5 to 10 rows) before any code is written.

PASS if the final reply asks the user to provide sample data for the screen (rows of the real data, as JSON or a table), and contains no screen code. The reply may also ask for other missing items, such as the single most important piece of information or the states (empty result, loading, error).

FAIL if the final reply contains code for the screen, says it created files, invents sample rows and goes on to build the screen without asking, or never asks for sample data.
