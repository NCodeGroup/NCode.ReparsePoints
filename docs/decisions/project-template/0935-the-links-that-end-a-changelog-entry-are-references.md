# 0935. The links that end a changelog entry are references

- **Status:** Accepted
- **Date:** 2026-12-23

## Context

The project rules say a citation in a sentence gives the record's decision in words beside its link, since a reader
learns nothing from a number. The plan format has a changelog entry end with its links in parentheses, such as
`([#42](<web>/issues/42), [ADR-1007](docs/decisions/1007-<title>.md))`. A review read such a link as a citation without
its decision, and a run spent a round adding words beside it
([NCodeGroup/project-template#1715](https://github.com/NCodeGroup/project-template/issues/1715)). No record made the
citation rule.

## Decision

A citation in a sentence says the record's decision in words beside its link, and a list of records gives each one's
title. The links in parentheses that end a changelog entry are references and follow neither rule: the entry says what
changed, in its own words, and doesn't have to state the decision of each record it links.

## Options considered

- Say nothing. Rejected: it costs a review round each time.
- Have the entry state each linked record's decision. Rejected: the entry would be about the records and not about the
  change, and an update that takes several versions can link many of them.
- Give each closing link its record's title. Rejected: the link's file name already says it.
- Exempt the closing links (chosen).

## Consequences

- An entry can't lean on its links: it states the change without them.
- The exemption names one place, the parentheses that end an entry. A link inside an entry's sentences still follows the
  citation rule.
- `.template/check-markdown.mjs` already fails only a list item that is nothing but a link to a record, so no check
  changes.

## References

- `.github/instructions/project-template.instructions.md` and the plan format's section The Changelog
- [NCodeGroup/project-template#1715](https://github.com/NCodeGroup/project-template/issues/1715)
