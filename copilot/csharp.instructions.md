---
description: 'C# conventions'
applyTo: '**/*.cs'
---

# C#

- Follow the repo `.editorconfig` over anything below.
- File-scoped namespaces; `is null` / `is not null`; `nameof` over string literals; pattern matching and switch expressions where clearer.
- PascalCase public, camelCase private/locals, `I` prefix for interfaces. Honest nullable annotations; null-check at public entry points only.
- `async` all the way: no `.Result`/`.Wait()`, pass `CancellationToken`, no `async void`.
- DI: constructor injection, no service locator, no singleton capturing scoped services.
- Review comments: high-confidence only, each with a concrete fix.
- Read an unclear dependency API from its source or docs, or ask the user (grill-me). Dependency binaries (.dll/.exe) are never decompiled (hook-enforced).
