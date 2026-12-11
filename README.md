# agentic-skills

Skills and slash commands for coding agents.

## Layout

| Path | Install to | Contents |
|---|---|---|
| `claude/skills/` | `~/.claude/skills/` | `broadcast-copy`, `grill-me`, `i-have-adhd` |
| `claude/commands/` | `~/.claude/commands/` | `adversarial-review`, `cleanup-workspaces`, `pr-triage`, `review-open-prs` |
| `codex/skills/` | `~/.codex/skills/` | `ado-fix-my-pr-comments`, `ado-pr-review` |

## Install

```bash
git clone git@github.com:ChunZ-UT/agentic-skills.git
cp -R agentic-skills/claude/skills/* ~/.claude/skills/
cp agentic-skills/claude/commands/*.md ~/.claude/commands/
cp -R agentic-skills/codex/skills/* ~/.codex/skills/
```
