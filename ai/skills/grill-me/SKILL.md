---
name: grill-me
description: Interview the user in rounds until a plan, design or blocked problem is fully specified. Use when stuck, when a dependency is binary-only, when requirements are ambiguous, or when asked to "grill" a plan.
---

# Grill

Adapted from the `grilling` skill in github.com/mattpocock/skills (MIT).

Treat the topic as a tree of decisions; each decision unlocks the ones that depend on it.

## Each round
1. Ask every question whose prerequisites are settled, together, as a numbered list.
2. Each question: one-line title, 2-4 lettered options (`a)`..`d)`, `d` = other), and `-> recommended: b` so that replying "yes" accepts it.
3. Wait for answers. Then recompute: questions that depended on open answers move into the next round.

## Facts vs decisions
- Facts (what a file contains, what a method signature is, what the repo does): look them up with read/search tools; do not ask.
- Decisions, preferences, access, anything only the user knows: ask.
- Source or docs for a dependency unavailable: that is a question for the user (options: paste the signature, link the docs, point at the repo, other).

## Finish
Stop when no open questions remain and nothing was silently assumed. Summarise the agreed decisions in <=5 lines, then wait for a go-ahead before changing anything.
