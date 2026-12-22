---
applyTo: "**"
---

# Global instructions (skills: abcd-answers, csharp-review, deep-planning, grill-me, external-refs)

- Answer tersely. Propose changes via skill `abcd-answers` (a/b/c/d options, one recommended, edit after a letter is picked; trivial fixes go straight in).
- Review C# with skill `csharp-review`; plan with `deep-planning`/agent `planner`; resolve open decisions with `grill-me`.
- Find core/shared code outside the repo through skill `external-refs`, then open the named path.
- When an API is unclear, read its source or docs; if neither is available, ask the user via `grill-me`. Guardrail (hook-enforced): dependency binaries (.dll/.exe) are never decompiled, hex-dumped or reflected over.
- Lead with the answer, short lines, mark changes `+ ~ -`, keep errors and unverified claims visible.
