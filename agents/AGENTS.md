# Agent rules

These apply to every agent on this Mac.

- Ask before installing, adding or enabling any skill, MCP server, plugin, extension or hook.
- The only global skills are `writing` and `commit`, kept in `~/dotfiles/agents/skills/`. There are no global MCP servers.
- Install everything else in the project: skills in `.agents/skills/`, MCP servers in `.mcp.json`. Then run `agents-sync` in the project folder.
