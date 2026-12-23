# Pi config — what's managed where

`~/.pi/agent` is a symlink to this directory (`dotfiles/pi/.pi/agent`), shared
by every machine. All extensions are installed **imperatively** and loaded at
**runtime** from this directory — none of them are compiled into the pi-bolt
binary by Nix.

## Extensions

| Extension | Install source | Where it lives |
| --- | --- | --- |
| `@juicesharp/rpiv-ask-user-question` | `pi install npm:@juicesharp/rpiv-ask-user-question` | declared in `settings.json` `packages`, installed into `npm/` |
| `pi-context-view` | `pi install npm:pi-context-view` | declared in `settings.json` `packages`, installed into `npm/` |
| `pi-subagents` | `pi install npm:pi-subagents` | declared in `settings.json` `packages`, installed into `npm/` |
| `worktree-workers` | custom, tracked here | `extensions/worktree-workers.ts` |
| `pixtuoid` | managed by pixtuoid (Sources panel connect/disconnect) | `extensions/pixtuoid.ts` (gitignored) |

`npm/` is gitignored (including its generated `package.json` and `bun.lock`),
but the `packages` list in `settings.json` is tracked: on a fresh machine Pi
re-installs the declared packages on the next start (or `/reload`). On a
Pi-Bolt executable without npm available, Pi installs them with the bun
package manager built into the executable — no Node.js needed either way.

### worktree-workers

Defaults `worker` launches to isolated git worktrees. It hooks `tool_call` for
`subagent` and `subagent_workflow` and sets `worktree: true` whenever a
`worker` is involved (including `tasks[]` in parallel launches), unless the
caller passed an explicit `worktree`. Reviewers and scouts stay in the shared
checkout. pi-subagents requires a clean tree for worktree launches — commit or
stash first.

### pixtuoid

`extensions/pixtuoid.ts` is written by the pixtuoid app (not by hand; the
`.lock` file is alongside it) and is gitignored. It is an observe-only bridge:
on `session_start`/`session_shutdown` it forwards the event type, session
file/id, cwd, and process pid to `pixtuoid-hook` (baked in as
`/run/current-system/sw/bin/pixtuoid-hook`). It never sends prompts,
messages, tool args/results, or model output, and never gates tools. Running
sessions must restart or `/reload` to pick up changes.

The old `rtk` Pi extension was removed; `rtk` is still on `PATH` via Nix but is
no longer wired into Pi.

## Non-vanilla settings

### Defaults (`settings.json`)

Provider `opencode-go`, model `opencode-go/deepseek-v4.1-flash`, thinking
`high`; theme `dark`.

### Subagent model routing (`settings.json` → `subagents`)

- `defaultModel`: `opencode-go/deepseek-v4.1-flash`.
- `agentOverrides.<agent>` pins a model/thinking level per role:
  - `worker`, `scout` → `opencode-go/subq-savant-1.4-free` (free), thinking `high`
  - `reviewer` → `opencode-go/deepseek-v4.1-flash`, thinking `high`
  - `oracle` → `openrouter/~anthropic/claude-sonnet-latest`, thinking `high`
  - `einstein` → `openrouter/~anthropic/claude-sonnet-latest`, `fast: false`,
    `toolBudget: { soft: 20, hard: 40, block: "*" }`
- `agentOverridesByProvider.<provider>.<agent>` layers role fields for launches
  whose **parent** model uses that provider (merges over `agentOverrides`).
  `openrouter.scout` is set to `opencode-go/deepseek-v4.1-flash`, so `scout`
  calls launched by `einstein` (the only subagent role on `openrouter`) get
  the stronger model, while scouts from the main agent or `reviewer` (parent
  provider `opencode-go`) stay free.

Caveat: the provider-scoped override keys on the parent's *provider*, not the
parent agent. If `einstein` ever moves off `openrouter`, its scouts silently
fall back to the free model — then change the provider key, or switch to a
dedicated scout variant agent in `agents/` (e.g. `scout-deep.md` with `model`
in frontmatter, referenced from `agents/einstein.md` via `allowedAgents`).

### Custom agents (`agents/`, tracked)

The rest of the subagent roles are builtins from `pi-subagents`.

- `einstein.md` — last-resort deep problem solver for genuine dead ends
  (not review or routine decisions; `oracle` covers those). Read-only
  (`acceptanceRole: read-only`); tools `read, grep, find, ls, bash,
  contact_supervisor, subagent`; `allowedAgents: scout`, `maxSubagentDepth: 1`;
  `systemPromptMode: replace`; `inheritProjectContext: true`,
  `inheritSkills: false`; fresh context by default; thinking `high`, not fast.
  Its system prompt enforces dossier-first work, verify-before-theorizing,
  evidence-vs-inference separation, a stop rule, and a fixed report format
  (Verdict / Evidence chain / Ranked hypotheses / Ruled out / Decisive next
  step / What I could not confirm).
- `reviewer.md` — review specialist for diffs, plans, solutions, codebase
  health, and PR/issue validation. Read-only; tools `read, grep, find, ls,
  watchdog_diff, bash, contact_supervisor`; `systemPromptMode: replace`;
  `inheritProjectContext: true`, `inheritSkills: false`; thinking `high`.
  Requires labeled evidence (`source: run|source|unverified`), P0/P1/P2
  findings with path:line, and a `BLOCK`/`OK`/`OK with notes` merge verdict.

### `AGENTS.md` (global instructions)

- Delegation: decide delegation before reading code; broad searches → `scout`;
  changes touching >3 files → `worker` (worktree default, land via patch path
  or kept branch, `worktree: false` only when the shared checkout is required);
  independent parts in parallel; don't redo subagent work.
- Escalation: `oracle` for cheap second opinions; `einstein` only as a last
  resort with a written dossier (symptom, evidence, what was tried, constraints,
  acceptance criteria), fresh context, read-only, resume via `subagent_resume`
  rather than relaunching; never use it for review or `oracle`-level questions.
- Review: run a `reviewer` for changes large/important enough.

### `models.json` (custom providers/models, tracked)

- `opencode-go/minimax-m4` — hand-added model entry working around Pi-Bolt's
  client-version catalog snapshot; see `TODO.md` for removal criteria.
- `ninfer` — local OpenAI-compatible endpoint `http://127.0.0.1:8080/v1`,
  `qwen4-35b-a3b` (reasoning, 524288 context/maxTokens), `apiKey` not needed,
  `supportsDeveloperRole: false`.
- `ninfer-remote` — same model against `http://100.72.125.9:8080/v1`.

`TODO.md` tracks the `minimax-m4` workaround removal.

### Tracked vs local state

Tracked in this repo: `.gitignore`, `AGENTS.md`, `TODO.md`, `settings.json`,
`models.json`, `agents/*.md`, `extensions/worktree-workers.ts`,
`pi-subagents/last-seen-version.json` (version-notice bookkeeping), and this
README.

Gitignored / per-machine: `auth.json`, `models-store.json`, `trust.json`
(currently trusts `/home/max/pi` and `/home/max/pixtuoid`), `sessions/`,
`cache/`, `missions/`, `npm/`, `bin/`, and `extensions/pixtuoid.ts(.lock)`.

## Updating

```sh
pi install npm:pi-context-view@latest      # re-install / bump a package
```

`pi install` updates both `settings.json` `packages` and `npm/package.json`.
`extensions/pixtuoid.ts` is refreshed from pixtuoid's Sources panel.

## Note on the pi-bolt binary

On odin the `pi-bolt` executable is installed by `~/nixos`
(`modules/optional/pi-bolt.nix`), which now only provides `pkgs.pi-bolt`
(the binary/runtime); plugins come from this directory at runtime. Version
pinning for the binary is covered in `TODO.md`.
