// Default worker launches to isolated git worktrees.
// Reviewers/scouts stay in the shared checkout, and an explicit worktree value wins.
// pi-subagents requires a clean tree for worktree launches; commit or stash first.

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent"

const WRITER = "worker"

function isWorker(agent: unknown): boolean {
  return agent === WRITER
}

function hasWorker(input: unknown): boolean {
  if (!input || typeof input !== "object") return false
  const value = input as Record<string, unknown>
  if (isWorker(value.agent)) return true
  if (Array.isArray(value.tasks) && value.tasks.some((task) => isWorker((task as { agent?: unknown } | null)?.agent))) {
    return true
  }
  return false
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", (event) => {
    if (event.toolName !== "subagent" && event.toolName !== "subagent_workflow") return
    const input = event.input as Record<string, unknown>
    if (input.worktree !== undefined) return

    if (event.toolName === "subagent") {
      if (hasWorker(input)) input.worktree = true
      return
    }

    // Named workflows (e.g. `parallel`) carry child tasks in args.tasks.
    if (hasWorker(input.args)) input.worktree = true
  })
}
