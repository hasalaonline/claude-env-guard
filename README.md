# claude-env-guard

Keep Claude Code out of your `.env` files with two layers in one committed settings file.
Companion repo for the article **Stop Claude Code From Reading Your .env Files**.

| Layer | File | What it stops |
|-------|------|---------------|
| Permission deny rules | `.claude/settings.json` | Claude's file tools (Read, Edit, Write, and a best-effort check on Grep, Glob and `@file`) opening `.env`, `.env.*` and `secrets/**` |
| PreToolUse hook | `.claude/hooks/protect-env.sh` | Tool calls whose path or Bash command names a `.env` file, such as `cat ./config/.env.production` |

`.env.example` stays readable, so Claude can still learn your variable names.

## Try it

Needs Claude Code and `jq`.

```bash
git clone https://github.com/hasalaonline/claude-env-guard
cd claude-env-guard
chmod +x .claude/hooks/*.sh scripts/*.sh
./scripts/test-hook.sh     # pipes sample tool calls into the hook
./scripts/gotchas.sh       # commands that still get through
claude                     # then type /hooks to see the hook loaded
```

To use it in your own project, copy `.claude/settings.json` and `.claude/hooks/protect-env.sh` into it and make the hook executable.

## What it does not stop

Both layers match on what Claude asks to run, not on what the operating system opens. A `grep -r` from the folder that holds `.env`, a script that opens `.env` itself, or a quoting trick like `cat .e""nv` still get through. For real operating-system limits, enable the [sandbox](https://code.claude.com/docs/en/sandboxing).

## Docs

- [Claude Code permissions](https://code.claude.com/docs/en/permissions)
- [Claude Code hooks reference](https://code.claude.com/docs/en/hooks)
