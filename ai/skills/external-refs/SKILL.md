---
name: external-refs
description: Where shared/core code lives outside the current repo or workspace folder. Use BEFORE grepping broadly for a method, type or project that is not found in the current folder.
---

# External references

Do not grep the whole disk or every workspace folder to find "core" code. Look it up here first,
then read only the named path.

Edit the table below (this is the single place to maintain it).

| Name | Path | Entry points / notes |
|---|---|---|
| Core | `~/src/Core` | `Core.Common/` helpers, `Core.Data/Repositories/` |
| (add more) | | |

## Rules
- Resolve a symbol by opening the exact path above, searching only inside that project.
- Path missing on this machine -> ask the user (a/b/c/d), do not search elsewhere.
- Multi-root workspace: every folder is accessible; address them by absolute path.
