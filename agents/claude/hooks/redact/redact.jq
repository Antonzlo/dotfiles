# Mask secrets in every string of a JSON value; cap strings when $cap > 0.
# ponytail: regex list, not a real detector; add patterns as new token formats show up.
def redact:
  gsub("(?<p>github_pat_|gh[pousr]_|glpat-|xox[abprs]-|sk-ant-[a-z0-9]+-|sk-|AKIA|ASIA)[A-Za-z0-9_-]{4,}"; "\(.p)<REDACTED>")
  | gsub("(?<p>[a-z][a-z0-9+.-]*://[^:/@\\s]+:)[^@\\s]+@"; "\(.p)<REDACTED>@")
  | gsub("(?<p>eyJ[A-Za-z0-9_-]{8,}\\.)[A-Za-z0-9_-]{8,}\\.[A-Za-z0-9_-]+"; "\(.p)<REDACTED>")
  | gsub("(?<p>-----BEGIN [A-Z ]*PRIVATE KEY-----)[^\\n]*(\\n[^-][^\\n]*)*"; "\(.p) <REDACTED>")
  | gsub("(?<p>(pass(word)?|passwd|secret|token|api[_-]?key|apikey|auth|bearer|access[_-]?key)[\"']?\\s*[:=]\\s*[\"']?)(?<v>[^<\"'\\s,;&]{6,})"; "\(.p)\(if (.v | test("[0-9]")) or (.v | length) >= 20 then "<REDACTED>" else .v end)"; "i")
  | gsub("(?<p>Authorization:\\s*(Bearer|Basic|token)\\s+)\\S+"; "\(.p)<REDACTED>"; "i")
  | gsub("(?<p>X-Api-(Key|Secret):\\s*)[^\\s\"]+"; "\(.p)<REDACTED>"; "i");

def cap($n):
  if $n > 0 and length > $n
  then .[0:$n] + "\n[output truncated at \($n) chars by redact hook]"
  else . end;

walk(if type == "string" then redact | cap($cap) else . end)
