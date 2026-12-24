# Review instructions

Failure in this repo means [the worst thing a bug can cause here, for example "a client sees another client's data", "an event is lost or processed twice", "a migration locks a hot table"]. That is always Important.

- A claim about behaviour needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- When [this part] changes, check [what broke there last time].
- Skip lockfiles, generated code and anything CI already checks.
- Style and naming are a Nit. Report five of those at most.
