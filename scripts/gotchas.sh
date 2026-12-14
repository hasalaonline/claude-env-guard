#!/usr/bin/env bash
# Commands that read .env without naming it the way the hook expects.
hook="$(dirname "$0")/../.claude/hooks/protect-env.sh"
for cmd in 'grep -r API_KEY .' 'python load_config.py' 'cat .e""nv'; do
  if jq -cn --arg c "$cmd" '{tool_name:"Bash", tool_input:{command:$c}}' | "$hook" | grep -q '"deny"'; then
    printf '\033[91m%-6s\033[0m %s\n' "deny" "$cmd"
  else
    printf '\033[93m%-6s\033[0m %s\n' "allow" "$cmd"
  fi
done
