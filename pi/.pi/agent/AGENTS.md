## Delegation
- Decide whether to delegate before you read any code.
- Broad searches (where something is handled, every caller of a function): launch a `scout`.
- A change that touches more than three files: launch a `worker` with the goal; don't read those files first.
- `worker` launches default to an isolated git worktree (clean tree required — commit or stash first). Land its work with the patch path in the result (`git apply <path>` from the worktree diffs dir or handoff manifest) or cherry-pick the kept branch; pass `worktree: false` only when a single worker must edit the shared checkout.
- Independent parts: one subagent each, launched in parallel.
- A quick lookup in one file or a one-line edit: do it yourself.
- Don't redo a subagent's work to check it; read only the lines its report cites.
- You keep the decisions and write the final answer. `worker` and `scout` run on weaker models (the reviewer stays on your model): do the hard thinking, design, and important decisions yourself; delegate only well-scoped work with explicit instructions.
## Escalation
- `oracle` is the cheap second opinion for decisions and drift — use it normally.
- `einstein` is the very expensive last resort for a genuine dead end: unexplained behavior, or a bug that has already survived your attempts. Call it only when you have attempted the problem yourself and can write a dossier: symptom (expected vs actual, when, how often), evidence (logs, file paths), what was tried and the result that ruled it out, constraints, and what a good answer looks like.
- Do not paste the whole conversation into einstein's task. Facts and paths only — it starts with fresh context on purpose.
- Read its verdict and act on it yourself; it is read-only and cannot edit. If it asks for evidence, capture that and resume it with `subagent_resume` — a resume is much cheaper than a fresh launch.
- Never call it for review, routine design decisions, or anything `oracle` covers.
## Review
If you deem a change large/important enough to necessitate a review, run a reviewer subagent(s).
