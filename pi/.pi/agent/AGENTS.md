## Tooling (RTK)
- When reviewing PRs, commits, or code changes for correctness, always run `rtk bypass git diff` (or `rtk bypass git show`) so hunks are not truncated.
- For general exploration or checking changes to generated files (e.g. `TunerConstants`, PathPlanner files), use standard `git diff` so RTK compacts them.
## Delegation
- Decide whether to delegate before you read any code.
- Broad searches (where something is handled, every caller of a function): launch a `scout`.
- A change that touches more than three files: launch a `worker` with the goal; don't read those files first.
- `worker` launches default to an isolated git worktree (clean tree required — commit or stash first). Land its work with the patch path in the result (`git apply <path>` from the worktree diffs dir or handoff manifest) or cherry-pick the kept branch; pass `worktree: false` only when a single worker must edit the shared checkout.
- Independent parts: one subagent each, launched in parallel.
- A quick lookup in one file or a one-line edit: do it yourself.
- Don't redo a subagent's work to check it; read only the lines its report cites.
- You keep the decisions and write the final answer.
## Review
If you deem a change large/important enough to necessitate a review, run a reviewer subagent(s).
