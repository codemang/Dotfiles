---
name: improve-code
description: Improve the code in terms of quality and efficiency.
---

*Improve ONLY the code changes found in this branch.*

1. Read `~/.claude/skills/improve-code/principles.md`. It is the source of truth for what good code looks like.
2. If `~/.claude/skills/review-like-me/` exists: for concrete sub-rules, real examples from past reviews, and how conflicting rules are resolved, read the relevant sections of `~/.claude/skills/review-like-me/principles.md`. Where it conflicts with `principles.md`, `principles.md` wins.
3. If that directory exists and the repo has a section in `~/.claude/skills/review-like-me/repos.md`, read it and apply its conventions.
4. Walk the branch's diff against these principles and fix what you find. Apply nit-level fixes silently. When a fix has multiple reasonable approaches with different trade-offs, lay them out and ask.
