---
name: calm-find
description: >-
  hallmark_tool
  A calm find: what kinds of files a folder holds, where they are, and what one of them would cost a window.
  Use when a raven wants to know what is in a folder, where its images, markdown or source are, or how heavy a file is before reading it.
---

# calm-find

```
calm-find [folder]
calm-find <kind> [folder]
calm-find what <file>
```

Start zoomed out, and zoom in only when the answer asks for it:

1. `calm-find [folder]` answers "What is in here?", such as `skills/: 45 markdown · 72 source · 24 images`.
2. `calm-find <kind> [folder]` answers "Where are they?", such as `skills/calm-find/calm_find.sh`.
3. `calm-find what <file>` answers "Is it too much?", such as `png, 1932×1912` or `markdown, 1846 tokens`.

- The kinds: `markdown`, `source` (code, scripts and html), `text` (txt, json, csv and the like), `images` (png, jpg, gif, webp, svg), `pdf`, and `other`.
- The map goes one level down: `here` for the folder's own files, then one line per subfolder, counted as a whole, with nothing inside it named; at most 20 lines.
- A subfolder with nothing counted gets a word instead: `empty` when it holds nothing, `only folders` when it holds folders but no files, `only noisy` when its files all sit in noisy folders, and `noisy` for a noisy folder itself.
- A kind's list holds at most 20 paths, then `and N more`; the folder goes in front of every path.
- In a list of markdown, source or text, a file's tokens stand in front while its T line, see hallmark, still fits the doc's size: `󾁔468 ./INDEX.md`. Nothing is counted on the way, and a T line without a fitting size is deleted.
- `what` tells one fact, the one the kind is about: an image's resolution, a text's token count, or `small` below 4 KB. A pdf gets what it deserves.
- A token count sends the file to Anthropic, through the token counter.
- Noisy folders are not entered: `.git`, `.venv`, `node_modules`, `__pycache__`, `.pytest_cache` and `.pytest_tmp`.
- A folder given to calm-find is entered, noisy or not.
- The limits are the variables at the top of `calm_find.sh`.

'nough said.
