# calm-md linter wording

calm-md's issue list shows PyMarkdown's own descriptions, in PyMarkdown's punctuation.
Lacuna's own rules can speak one short sentence each, in the calm voice, such as `a heading needs one blank line below it`.

## Descriptions

- MD025's description ends without a period.
- MD003's description speaks of consistency, while the rule wants `#` headings only.
  `only # headings: this one is underlined` says what to fix.
- MD024's description names no title.
  Naming the title that stands twice would save a look.

## A heading right below a T line

A heading on a doc's first line needs no blank line above.
A heading right below a T line needs one.
The linter could treat the T line as invisible there as well.
