# Agent rules

These apply to every agent on this Mac.

- Ask before installing, adding or enabling any skill, MCP server, plugin, extension or hook.
- The only global skills are `writing` and `commit`, kept in `~/dotfiles/agents/skills/`. There are no global MCP servers.
- Install everything else in the project: skills in `.agents/skills/`, MCP servers in `.mcp.json`. Then run `agents-sync` in the project folder.
- Ideally there is no need to keep any memory. Never use the memory built into a tool, and keep no global memory. If something is still worth remembering, write it in a `MEMORY.md` file: at the project root if it concerns one project, in `~/code/work/` if it applies across work, or in `~/code/personal/` if it applies across personal projects. At the start of a task, read the `MEMORY.md` files that apply and check anything that looks stale against the code.
- Do any new work in a git worktree inside the same repo. Claude Code creates it under `.claude/worktrees/`, and every other agent under `.agents/worktrees/`, whatever a tool's own setting says. If the session already runs in a worktree, use it.
