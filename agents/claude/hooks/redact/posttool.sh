#!/bin/bash
# PostToolUse hook (Bash, Grep): mask secrets in tool output before the model sees it.
# Bash output is also capped at 15000 chars. Emits updatedToolOutput only on change.
F="$(dirname "$0")/redact.jq"
in=$(cat)
tool=$(jq -r '.tool_name // ""' <<<"$in")
cap=0; [ "$tool" = Bash ] && cap=15000

resp=$(jq -c '.tool_response // empty' <<<"$in")
[ -z "$resp" ] && exit 0
new=$(jq -c --argjson cap "$cap" -f "$F" <<<"$resp") || exit 0
[ "$new" = "$resp" ] && exit 0

jq -n --argjson r "$new" '{hookSpecificOutput: {hookEventName: "PostToolUse", updatedToolOutput: $r}}'
