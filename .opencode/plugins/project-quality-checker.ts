import type { Plugin } from "@opencode-ai/plugin"

export default (async () => {
  return {
    tool: {
      project_quality_check: {
        description: "Read-only quality checklist for the current project configuration.",
        args: {},
        async execute() {
          return "Run npm run typecheck, npm run lint, npm test and npm run build to audit the project. Inspect package.json, .gitignore, .env.example and supabase/migrations for configuration coverage."
        },
      },
    },
  }
}) satisfies Plugin
