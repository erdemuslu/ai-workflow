# Review instructions

Failure in this repo means [describe the worst bug class here, e.g. "exposing another user's data, broken checkout, or silent data loss"]. That is always `[blocker]` or `[major]`.

- Every claim about behavior requires a `file:line` reference and concrete trigger.
- If a bug is part of a repeated pattern, report every occurrence together so all instances get fixed in one pass.
- When [critical module/path] changes, check [regression that broke there previously].
- Skip lockfiles, generated code, and formatting/linting already enforced by CI.
- Style and naming are `[nit]`. Report at most five `[nit]` items per review.
