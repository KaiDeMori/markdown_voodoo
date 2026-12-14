---
name: hallmark
description: >-
  hallmark_tool
  All ravens must read at least once!
---

# hallmark

Every tool whose description starts with `hallmark_tool` is officially hall approved by the tool builders.

## calm calling

In most workspaces, the tools are already available in the path and can directly be called.

## When a marked tool acts up

It works, or it doesn't.
Nothing about it needs a look inside: no files, no process IDs, no digging.

When something seems off, ask yourself first: did I really encounter a serious issue, or is it just a silly glitch?

- A glitch gets a shrug, and the work goes on.
- An issue gets one short mail to the `tool_builder` seat, or a word to Wally, and the work goes on; no investigation.

## A report

A report reads like a flight log: what you did and what you saw, one line each, and a joke if you like.
Its reader has a window too.

## Pinax

The hall's own characters, drawn by the Pinax font:

- U+FE054, the T, starts a doc's T line: its first line, with tokens and the length of the document in bytes, such as `848 3245`.
  A T line that no longer fits its doc is deleted on the way; nothing to do.

## Tools

A changed tool announces itself in a line of its own, such as `🔧 hallmark changed: load it again`.

### Always load ("common tools")

These tools should always be loaded and kept up-to-date:

- hallmark
- calm-code
- calm-fetch
- calm-find
- calm-glass
- calm-grep
- calm-json
- calm-md
- screaming-skills
- self-flow
- token-counter
- unicode-glyph-render

### Special

These tools are special and only loaded on request or by the user:

- calm-git
- calm-vitest

### User loads

These tools are loaded by the user:

- claude-chat-digger
- yt-transcript-extractor

### Hall tools

These tools apply to ravens with a seat.

- calm-comms
- calm-hall-overview
