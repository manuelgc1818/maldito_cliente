import type { Plugin } from "@opencode-ai/plugin"

export default (async () => {
  return {
    "tool.execute.after": async (input: { tool: string }, output: { title?: string }) => {
      // Runtime logging is intentionally limited to non-sensitive tool metadata.
      console.info(`[activity-logger] ${new Date().toISOString()} ${input.tool} ${output.title ?? "completed"}`)
    },
  }
}) satisfies Plugin
