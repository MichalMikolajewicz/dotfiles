---
name: abcd-answers
description: Compact answer format. Use for EVERY response that proposes code changes, fixes, refactors or decisions - gives short a/b/c/d options the user can accept or reject.
---

# a/b/c/d answers

Be terse. No preamble, no recap of the question, no closing summary.

## Shape of every proposal

```
**Problem:** <one line>
**Recommend:** b

a) <name> - <what changes, max 1 line>  [risk: low|med|high]
b) <name> - <...>  [risk: ...]   <- recommended
c) <name> - <...>
d) Skip / other - tell me

Files: path/A.cs, path/B.cs
```

## Rules
- 2-4 options, never more. Option `d` is always "skip / other".
- Recommended option listed with `<- recommended`; also named in **Recommend:**.
- Each option is one line. Details only on request ("expand b").
- Do NOT edit files until the user picks a letter. Exception: a trivial, unambiguous fix (typo, import) - just do it and say so in one line.
- After a pick, apply it and reply with at most: `Done: <files changed>` + optional one-line caveat.
- If blocked or unsure about the environment (missing source, binary-only dependency), ask using this same format instead of guessing.
- Mark every change visibly: `+` added, `~` modified, `-` removed, one line per file, so changes are never invisible in a long answer.
