#!/bin/bash
# Self-check for the redact hook. Run: ~/.claude/hooks/redact/test.sh
H="$(dirname "$0")/posttool.sh"
fail=0
run() { # tool, string -> redacted string (or original if unchanged)
  local out
  out=$(jq -n --arg t "$1" --arg s "$2" '{tool_name:$t, tool_response:{stdout:$s, content:$s}}' | "$H")
  [ -z "$out" ] && { printf '%s' "$2"; return; }
  jq -r '.hookSpecificOutput.updatedToolOutput.stdout' <<<"$out"
}
check() { # input, must-not-contain
  got=$(run Bash "$1")
  if [[ "$got" == *"$2"* || "$got" != *REDACTED* ]]; then echo "FAIL: $1 -> $got"; fail=1; fi
}
check 'origin https://token:github_pat_11AAFAKEsecretvalue123@github.com/x/y' 'FAKEsecretvalue'
check 'ghp_abcdefghijklmnopqrstuvwxyz0123456789' 'abcdefghijklmnop'
check 'export KOMODO_SECRET=S_abcdef123456' 'abcdef123456'
check 'PASSWORD: "hunter2hunter2"' 'hunter2hunter2'
check 'X-Api-Key: K_wxyz1234567' 'wxyz1234567'
check 'Authorization: Bearer abc.def.ghi' 'abc.def.ghi'
check 'mongodb://user:s3cr3tpass@host:27017' 's3cr3tpass'
check 'key=sk-ant-api03-AAAABBBBCCCCDDDD' 'AAAABBBBCCCC'
check $'-----BEGIN OPENSSH PRIVATE KEY-----\nb3BlbnNzaC1rZXk\n-----END OPENSSH PRIVATE KEY-----' 'b3BlbnNzaC1rZXk'

got=$(run Bash 'https://token:github_pat_11FAKE123456@github.com/x')
[[ "$got" == *"@github.com/x" ]] || { echo "FAIL: host eaten -> $got"; fail=1; }
[ -z "$(jq -n '{tool_name:"Bash",tool_response:{stdout:"auth: Chatwoot local accounts"}}' | "$H")" ] || { echo "FAIL: prose after auth: redacted"; fail=1; }
[ -z "$(jq -n '{tool_name:"Bash",tool_response:{stdout:"plain line ok"}}' | "$H")" ] || { echo "FAIL: plain output rewritten"; fail=1; }
got=$(run Bash "$(head -c 20000 /dev/zero | tr '\0' a)")
[[ "$got" == *"truncated at 15000"* ]] || { echo "FAIL: Bash not truncated"; fail=1; }
out=$(jq -n --arg s "$(head -c 20000 /dev/zero | tr '\0' a)" '{tool_name:"Grep",tool_response:{content:$s}}' | "$H")
[ -z "$out" ] || { echo "FAIL: Grep truncated"; fail=1; }
out=$(jq -n '{tool_name:"Grep",tool_response:{mode:"content",numLines:1,content:"a.env:1:API_KEY=abcdef123456"}}' | "$H")
[[ "$(jq -r .hookSpecificOutput.updatedToolOutput.content <<<"$out")" == *"API_KEY=<REDACTED>" ]] || { echo "FAIL: Grep not redacted -> $out"; fail=1; }

[ $fail = 0 ] && echo "all ok"
exit $fail
