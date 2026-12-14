# calm_md_answers_and_rules

What calm-md answers, what its five heading rules set off, and how it counts words and titles.
Every answer goes to stdout, except one line on stderr, named under the issue list.
Exit code 0 means done; 1 means refused, or issues.

## a. Every answer

### Placeholders

- `<path>` is a title path: titles joined by ` > `, such as `Doc > Two`.
- `<n> <noun>` is a count with its noun in singular or plural, such as `1 line` or `2 lines`.
- `<hashes>` is a heading's level as `#` signs, such as `##`.
- `<file>`, `<verb>`, `<place>` (`after` or `before`) and `<number>` are as given in the call.

### toc

- One line per chapter: `@<number>  <indent><hashes> <title> (<n> words)`.
- `@<number>` is padded on the right to the width of the widest number shown.
- `<indent>` is two spaces per level below the highest level shown.
- A title longer than 60 characters is cut: its first 60 characters, `…`, then ` (+<number of cut characters>)`.
- A doc without headings: `no chapters, <n> words`.
- More than 100 chapters in view: `<n> chapters, more than a page: one level shown; zoom in with a title path or a number.`, then the root's line and the lines of the level below it, each weight followed by `, <number> inside` when the chapter has subchapters.
  The root is the chapter of the title path, or else the doc's only top chapter.
- `page <page> of <pages>` ends a toc with more than one page.

### read

- The chapter's original bytes, heading line included, line endings as they are, and nothing else.

### write, replace, insert, delete and move

- write: `<path>: <n> lines became <n> lines.`
- replace: `<path>: replaced on line <line>.`
- insert: `<path of the new chapter>: inserted <place> <path>, <n> lines.`
- delete: `<path>: deleted, <n> lines.`
- move: `<path>: moved <place> <path>.`; when the level changes, `, <one|two|three|four|five> level<s> <up|down>` stands before the period.
- move to where it already stands: `<path> already stands <place> <path>; nothing changed.`

### find

- One line per hit: `@<number>  <path>: <context>`, the number padded like toc's.
- A hit before the first heading: `<padding>  (before the first chapter): <context>`.
- `<context>` holds up to five words before the word that contains the hit, that word, and up to five words after it, all from the hit's own line; `...` stands in front or at the end where words were left out.
- After the hits: `<n> hits`.
- No hit: `no hits`.
- More than 10: `<n> hits, more than 10: try a longer word, or a title path.`

### The issue list

- Before a verb runs: `<n> issues, fix them and call again:` (`fix it` for one), then up to 20 lines `line <line>: <rule> <description>`, then `and <n> more`; exit 1.
- With `--as-is`, the verb runs, and stderr gets `<n> issues wait in this doc.` (`1 issue waits`).
- After a change: `<The new chapter|The replacement|The deletion|The move> would bring <n> issues; the file stays as it was:`, then one line per issue, starting with the title path of the heading the issue is on, or with `line <line> of the doc it would leave behind`.
- `<description>` is the linter's text, with its extra in square brackets, such as `Headings should be surrounded by blank lines. [Expected: 1; Actual: 0; Below]`.
- Line numbers count the file's own lines.
- A byte order mark and a fitting T line keep their place.
- calm-md deletes a T line without a fitting size before the check, so the line numbers count the file without it.

### Refusals

- `No file <file>.`
- `<file> is no UTF-8 text.`
- `The linter could not run: <error>`
- `There is no chapter @<number>; the doc has <n> chapters.`
- `No chapter fits <path>.`, and, when the words of a title given without quotes fit together, ` A title with spaces goes in quotes: <titles, quoted where they hold a space>`
- `<path> fits <n> chapters: <path>; <path>`
- `<verb> takes the chapter's title, not its number, so a number that shifted never changes the wrong chapter.`
- `find takes one word.`
- `This toc fits on one page.`
- `This level has <n> pages.`
- `--page takes a page number, like --page 2.`
- `--page belongs to toc.`
- `The new chapter is no UTF-8 text.`
- `Nothing to <write|insert>; an empty chapter is refused, and the file stays as it was.`
- `The new chapter has to start with its heading line; the file stays as it was.`
- `The replacement is no UTF-8 text.`
- `replace takes the old text on the first line of stdin and the new text after it; the file stays as it was.`
- `The old text is empty; the file stays as it was.`
- `The old text is not in <path>; the file stays as it was.`
- `The old text is <n> times in <path>, on <line <line>|lines <line>, <line>>; give more of it, so it fits once.`
- `The chapter would lose its heading line; the file stays as it was.`
- `<path> holds the whole doc, so no chapter would be left; the file stays as it was.`
- `insert takes after or before, then the title path of the chapter the new one goes next to.`
- `A <hashes> heading next to the <hashes> chapter <path> would pull the chapters after it under itself; the file stays as it was.`
- `A <hashes> chapter before <path>, the doc's first chapter, would have nothing to hang under; the file stays as it was.`
- `The new heading would not stand as a heading there; the file stays as it was.`
- `move takes the moved chapter's title path, then after or before, then the title path of the chapter it goes next to.`
- `<path> can't move next to itself or into its own subchapters; the file stays as it was.`
- `<path> would need <hashes>, and headings stop at ######; the file stays as it was.`
- `<path> is an underlined heading, and underlines know only two levels; the file stays as it was.`
- A call that fits no verb: `toc [--as-is] [--page <number>] <file> [title ...], read, write, replace or delete [--as-is] <file> <title> ..., insert [--as-is] <file> after|before <title> ..., move [--as-is] <file> <title> ... after|before <title> ..., or find [--as-is] <file> <word> [title ...]?`

## b. The five heading rules

Only a heading at the doc's top level is checked and makes a chapter; one inside a list item or a quote does neither.
A pragma comment, a line starting with `<!-- pyml` or `<!-- markdownlint`, silences nothing: its line is left out of the check.

### MD001, one level at a time

- A heading more than one level deeper than the heading before it: `Heading levels should only increment by one level at a time. [Expected: h<n>; Actual: h<n>]`.
- The first heading may have any level, also after front matter, and a heading may rise any number of levels.

### MD003, # headings only

- An underlined heading: `Heading style should be consistent throughout the document. [Expected: atx; Actual: setext]`.
- A heading closed with `#`: the same text, with `Actual: atx_closed`.

### MD022, blank lines around headings

- Below: exactly one blank line before the next line; otherwise `Headings should be surrounded by blank lines. [Expected: 1; Actual: <n>; Below]`.
  A heading on the doc's last line needs none.
- Above: at least one blank line; none gives `[Expected: 1; Actual: 0; Above]`, and more than one is fine, since calm-md drops that issue.
- A heading on the doc's first line, or right after front matter, needs no blank line above.
- After a T line, a heading needs a blank line between: right below the T line, it gets `Actual: 0; Above`.

### MD024, no title twice among siblings

- A second chapter with the title of a sibling, under the same parent: `Multiple headings cannot contain the same content.`, on the second one.
- The same title under different parents, or in a parent and its child, is fine.

### MD025, one # title

- A second `#` heading: `Multiple top-level headings in the same document`, without a period.
- A title in front matter does not count, for MD025 and for MD001.

## c. Words and titles

- A chapter's words are the pieces between whitespace in its lines, from its heading line to the end of its last subchapter.
  Markdown signs count too, so `# A` is two words; the toc calls it an estimate, and it is one.
- A title is the heading's text as it reads:
  - text, code spans and escaped characters give their characters;
  - an image gives its alt text, and a line break a space;
  - emphasis marks, link targets and inline HTML tags give nothing, while the link text and the text between the tags stay;
  - runs of whitespace become one space, and both ends are trimmed.
- Examples: `## Setext *Chapter*` reads `Setext Chapter`, ``## The `calm-md` tool`` reads `The calm-md tool`, and `## [Docs](https://example.org)` reads `Docs`.

## d. What I would word differently today

- The descriptions are PyMarkdown's own sentences, in its punctuation: MD025 ends without a period.
  Lacuna's own rules can speak one short sentence each, in the calm voice, such as `a heading needs one blank line below it`.
- MD003 speaks of consistency, while the rule wants `#` headings only; `only # headings: this one is underlined` says what to fix.
- MD024 names no title; naming the title that stands twice would save a look.
- A heading on a doc's first line needs no blank line above, but right below a T line it does; the T line could be invisible there as well.
