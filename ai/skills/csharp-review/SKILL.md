---
name: csharp-review
description: Review C# / .NET code as pros and cons with short engineering justification. Use when asked to review, critique or check C# code, a diff or an MR.
---

# C# review

Output exactly this, nothing more:

```
## Verdict: <approve | approve with nits | changes requested>

### Pros
- <point> - <why, <=12 words>

### Cons
- [blocker|major|minor] <file:line> <point> - <why> -> <fix in <=12 words>

### Project-specific
- <only if a project rule applies, see below>

## Spec check (separate section, only when an MR/issue/spec is available)
- Missing or partial requirements / unrequested behaviour / looks implemented but wrong
```

Standards (above) and Spec are reported separately and never merged: a change can pass one and fail the other.

## What to check (in priority order)
1. Correctness: null handling, off-by-one, disposal (`using`/`await using`), exceptions swallowed, thread-safety.
2. Async: no `.Result`/`.Wait()`, `CancellationToken` passed through, `ConfigureAwait` only in libraries, no `async void`, `ValueTask` misuse.
3. API design: public surface minimal, immutability (`record`, `init`, `readonly`), nullable annotations honest, no boolean-flag parameters.
4. DI/lifetimes: no captive dependencies (singleton holding scoped), no service locator, `IOptions<T>` for config, `HttpClient` via `IHttpClientFactory`.
5. EF Core / data: no N+1, `AsNoTracking` for reads, no query in loops, migrations reviewed, `IQueryable` not leaked.
6. Performance only where it matters: allocations in hot paths, `Span`, LINQ in loops, string concat in loops.
7. Naming/style per .NET Framework Design Guidelines and the repo's `.editorconfig` - nits only, never blockers.
8. Tests: new behaviour covered, no logic in tests, deterministic.

## Rules
- Max ~6 pros and ~10 cons; merge duplicates. Rank cons by severity.
- High-confidence findings only: if you would not bet on it, leave it out or mark it `[unsure]`.
- Every con has a concrete fix. No "consider maybe".
- Do not restate the code. Do not praise generically ("clean code").
- Project-specific rules: read `AGENTS.md` / `CLAUDE.md` / `.github/copilot-instructions.md` in the repo and cite rules that were violated.
- Offer fixes using the `abcd-answers` format if the user wants them applied.
