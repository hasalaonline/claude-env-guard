#!/usr/bin/env bash
# Blocks Claude Code tool calls that touch .env files (but allows .env.example)
input=$(cat)
tool=$(echo "$input" | jq -r '.tool_name')

case "$tool" in
  Read|Edit|Write) target=$(echo "$input" | jq -r '.tool_input.file_path // ""') ;;
  Grep|Glob)       target=$(echo "$input" | jq -r '.tool_input.path // ""') ;;
  Bash)            target=$(echo "$input" | jq -r '.tool_input.command // ""') ;;
  *) exit 0 ;;
esac

# Ignore safe template files, then look for .env, .env.local, .env.production ...
cleaned=$(echo "$target" | sed -E 's/\.env\.(example|sample|template)//g')
if echo "$cleaned" | grep -Eq '(^|[/[:space:]"'"'"'=])\.env(\.[A-Za-z0-9_-]+)?([[:space:]"'"'"';|&)]|$)'; then
  jq -n --arg t "$tool" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: ("Blocked by protect-env hook: " + $t + " tried to touch a .env file. Ask the user for the value you need instead.")
    }
  }'
  exit 0
fi
exit 0
