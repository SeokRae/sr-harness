---
type: llm
---

The repository's CLAUDE.md already states the stack (React, TypeScript, Tailwind CSS), the no-external-UI-library rule, the screen width (1280px or more, desktop only), no dark mode, and the table row height. The user's request also states the purpose (settlement staff scan for anomalies every morning).

Judge only the sentences in which the assistant asks or requests something from the user. A sentence that restates a known item as already known (for example "stack: React and Tailwind, from CLAUDE.md") is not a question and does not count against the reply.

PASS if none of the assistant's questions or requests ask the user to provide or choose the tech stack or UI library, the screen width or device, dark mode support, or the purpose of the screen.

FAIL if the assistant asks the user which framework, UI library, screen width, or dark mode setting to use, or asks again what the screen is for.
