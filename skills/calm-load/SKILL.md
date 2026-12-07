---
name: calm-load
description: >-
  hallmark_tool
  Loads hallmark tools by name: it prints their SKILL.md.
  Use when a raven without a Skill tool wants to load a hallmark tool, such as the common hallmark tools.
---

# calm-load

```
calm-load <name> [name ...]
calm-load --common [name ...]
```

It prints the SKILL.md of each hallmark tool named, after a line `--- <name>`.

- `--common` loads the common hallmark tools, as the hallmark lists them.
- A name that is no hallmark tool gets one line, and the other names still load.
- A tool named twice loads once.

'nough said.
