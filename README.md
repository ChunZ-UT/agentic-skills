# agentic-skills

Skills and slash commands for coding agents.

## Layout

| Path | Install to | Contents |
|---|---|---|
| `claude/skills/` | `~/.claude/skills/` | `broadcast-copy`, `grill-me`, `i-have-adhd` |
| `claude/commands/` | `~/.claude/commands/` | `adversarial-review`, `cleanup-workspaces`, `pr-triage`, `review-open-prs` |
| `claude/scripts/` | `~/.claude/scripts/` | Helper scripts the commands call: `ado-pr.sh`, `ado-review.sh`, `claude-sweep.sh`, `pr-test-evidence.sh`, `review-sweep.sh`, `tmux-reap.sh` |
| `codex/skills/` | `~/.codex/skills/` | `ado-fix-my-pr-comments`, `ado-pr-review` |

## Install

```bash
git clone git@github.com:ChunZ-UT/agentic-skills.git
cp -R agentic-skills/claude/skills/* ~/.claude/skills/
cp agentic-skills/claude/commands/*.md ~/.claude/commands/
mkdir -p ~/.claude/scripts && cp agentic-skills/claude/scripts/*.sh ~/.claude/scripts/
cp -R agentic-skills/codex/skills/* ~/.codex/skills/
```
