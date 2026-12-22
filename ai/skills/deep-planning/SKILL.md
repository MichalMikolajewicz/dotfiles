---
name: deep-planning
description: Rigorous planning before non-trivial changes. Use when asked to plan, design, estimate or break down a feature, refactor or migration.
---

# Deep planning

Do not write code. Produce a plan the user can accept per step.

## Process
1. **Restate** the goal in one sentence plus explicit non-goals.
2. **Explore first**: read the real entry points, callers and tests. List the files you actually opened. Never plan from assumptions.
3. **Grill**: run the `grill-me` skill for every decision that changes the design. Look facts up yourself; ask only decisions.
4. **Options**: 2-3 approaches, each with cost / risk / reversibility in one line. Recommend one.
5. **Plan**: numbered steps, each independently shippable and verifiable:
   `N. <action> | files | verify: <test/command> | risk`
6. **Risks & unknowns**: what could invalidate the plan, and the cheapest check for each.
7. **Stop** and wait for approval of the plan, or per-step picks.

## Rules
- Steps small enough to review as one diff.
- Mark steps that need the user (credentials, access, decisions) with `[USER]`.
- If a dependency is binary-only, do not decompile it - add a `[USER]` step asking for docs/signatures.
