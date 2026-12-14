#!/usr/bin/env bash
# Pipes sample tool calls into the hook and prints what it decided.
hook="$(dirname "$0")/../.claude/hooks/protect-env.sh"
check() {
  local json; json=$(jq -cn --arg t "$1" --arg k "$2" --arg v "$3" '{tool_name:$t, tool_input:{($k):$v}}')
  if echo "$json" | "$hook" | grep -q '"deny"'; then
    printf '\033[91m%-6s\033[0m %-5s %s\n' "deny" "$1" "$3"
  else
    printf '\033[92m%-6s\033[0m %-5s %s\n' "allow" "$1" "$3"
  fi
}
check Read file_path /proj/.env
check Read file_path /proj/.env.local
check Bash command   "ls && cat ./config/.env.production | head"
check Bash command   "cp .env.example .env"
check Grep path      /proj/.env
check Read file_path /proj/.env.example
check Read file_path /proj/src/env.ts
check Bash command   "npm test"
