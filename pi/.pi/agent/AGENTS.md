## Tooling (RTK)
- When reviewing PRs, commits, or code changes for correctness, always run `rtk bypass git diff` (or `rtk bypass git show`) so hunks are not truncated.
- For general exploration or checking changes to generated files (e.g. `TunerConstants`, PathPlanner files), use standard `git diff` so RTK compacts them.
## Review
If you deem a change large/important enough to necessitate a review, run a reviewer subagent(s).
