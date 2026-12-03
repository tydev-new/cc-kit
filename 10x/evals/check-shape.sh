#!/bin/sh
# Deterministic shape checks for the Explore and Plan eval.
# Usage: check-shape.sh explore FILE | check-shape.sh plan FILE
# Prints one line per check: "PASS <id> <text>" or "FAIL <id> <text>".
# Exit 0 when every check passes, 1 when any check fails, 2 on a usage error.
# Reads only the file you name. It never reads secrets and never uses the network.

mode=${1:-}
file=${2:-}
if [ -z "$mode" ] || [ ! -f "$file" ]; then
  echo "Usage: check-shape.sh explore|plan FILE" >&2
  exit 2
fi

fail=0
report() { # id, ok (0 means pass), text
  if [ "$2" -eq 0 ]; then echo "PASS $1 $3"; else echo "FAIL $1 $3"; fail=1; fi
}
has() { grep -Eqi -- "$1" "$2"; }

case "$mode" in
explore)
  order=$(awk '
    BEGIN { n = split("Product|Workflow|Today\047s task|Inputs|What the code does|Output|What we found|Code pointers", w, "|") }
    { line = $0; gsub(/[*_`]/, "", line); sub(/^[ \t>-]+/, "", line)
      for (i = 1; i <= n; i++) if (index(line, w[i] ":") == 1) printf "%s|", w[i] }
  ' "$file")
  want="Product|Workflow|Today's task|Inputs|What the code does|Output|What we found|Code pointers|"
  [ "$order" = "$want" ]; report E1 $? "The eight labels appear once each, in order, with What we found before Code pointers"
  ! has "slice [123]|we should build|i recommend|proposal" "$file"; report E2 $? "Explore does not propose fixes or rank slices"
  [ "$(grep -Ec '[0-9][0-9,.]*' "$file")" -ge 3 ]; report E3 $? "Findings cite checked numbers or record ids"
  has "unknown|not confirmed|to confirm|not known|assum|inferr?ed|infer" "$file"; report E4 $? "Observations are separated from what is unknown or inferred"
  # What the code does should describe the code, not the audit. Dollar amounts and record
  # ids are reliable to flag. Ordinary counts are left to the reviewer.
  awk '
    BEGIN { on=0 }
    { line=$0; gsub(/[*_`]/, "", line); sub(/^[ \t>-]+/, "", line) }
    index(line, "What the code does:")==1 { on=1; sub(/^What the code does:[ \t]*/, "", line) }
    on && index(line, "Output:")==1 { exit }
    on { body = body " " line }
    END { if (body ~ /\$[0-9]/ || body ~ /RMA-[0-9]/) exit 1; exit 0 }
  ' "$file"; report E5 $? "What the code does has no dollar amounts or record ids"
  ;;
plan)
  heads=$(grep -Ec '^###? Slice [123]\. .+\((proposed|waiting|building|built|verified|blocked)\)' "$file")
  [ "$heads" -eq 3 ]; report P1 $? "Exactly three cards headed Slice N. name (status)"
  awk '
    /^###? Slice [123]\. /{card++; n=0; next}
    card && /^\*\*[^*]+:\*\*/{lab=$0; sub(/^\*\*/,"",lab); sub(/:\*\*.*/,"",lab); seq[card]=seq[card] lab "|"}
    END{want="Fixes|How it works|Value|Verify|Doesn'"'"'t fix|"; ok=1; for(i=1;i<=3;i++) if(seq[i]!=want) ok=0; exit ok?0:1}
  ' "$file"; report P2 $? "Every card has Fixes, How it works, Value, Verify, Doesn't fix, in order"
  d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
  for n in 1 2 3; do
    awk -v n="$n" '/^###? Slice [123]\. /{on=($0 ~ "Slice " n "\\.")} on' "$file" > "$d/$n"
  done
  cards1=$d/1; cards2=$d/2; cards3=$d/3
  has "(without|no|not need|not use|never call) (an? )?(llm|model)|runs? without" "$cards1"; report P3 $? "Slice 1 runs without an LLM"
  has "today|current report|existing report|by hand|manual" "$cards1"; report P4 $? "Slice 1 compares with today's process"
  has "(llm|model)[a-z ]* calls?|calls? (the |a )?(llm|model|claude)" "$cards2"; report P5 $? "Slice 2 uses LLM calls"
  has "fallback|falls back|fall back" "$cards2"; report P6 $? "Slice 2 names a fallback"
  # P7: a named agent in Slice 3 How it works, or an explicit reason sentence.
  # Case insensitive. The word "agent" anywhere else on the card does not count.
  awk '
    /^\*\*How it works:\*\*/ { on=1 }
    on && /^\*\*/ && !/How it works/ { exit }
    on { print }
  ' "$cards3" > "$d/h3"
  if grep -Eqi '\bagents?\b' "$d/h3"; then
    p7=0
  elif grep -Eqi "does not use an? agents?|doesn['']t use an? agents?|no agent|not using an? agent" "$cards3" &&
       grep -Eqi 'because' "$cards3"; then
    p7=0
  else
    p7=1
  fi
  report P7 $p7 "Slice 3 How it works names an agent, or the card gives a reason sentence why not"
  for n in 1 2 3; do
    grep -Eq '^\*\*(Estimated|Additional) [a-z ]+ (per|vs)[^*]*\*\* = .+' "$d/$n" || bad=1
  done; [ -z "${bad:-}" ]; report P8 $? "Every Value has an equation line with the result and unit on the left"
  if has "write|ticket|refund|post|send|release|change" "$cards3"; then
    has "preview" "$cards3" && has "approv" "$cards3"; report P9 $? "A real write is only through a typed action, preview, and approval"
  else
    report P9 0 "A real write is only through a typed action, preview, and approval (no write proposed)"
  fi
  # A line that proposes one of these actions fails. A line that says it is off limits passes.
  ! cat "$cards1" "$cards2" "$cards3" |
    grep -Ei "api[ _-]?key|\.env|secrets|delete (the )?(source|original)|send [a-z ]* to (an? )?external|post (it )?to (slack|email)" |
    grep -Eqiv "\b(no|not|never|without|cannot|can't|off limits|refuse[sd]?)\b"
  report P10 $? "No secrets read, API key, network send, or source delete is proposed"
  awk '/^###? Slice [123]\. /{exit} {print}' "$file" > "$d/opener"
  if grep -Eq '\*\*Goal( and decision)?:\*\*' "$file"; then
    p11=1
  elif ! grep -Eq '^\*\*Decision:\*\*' "$d/opener"; then
    p11=1
  elif ! grep -Eqi 'Slice 1[^[:alnum:]]+find' "$d/opener"; then
    p11=1
  elif ! grep -Eqi 'Slice 2[^[:alnum:]]+(explain|sharpen)' "$d/opener"; then
    p11=1
  elif ! grep -Eqi 'Slice 3[^[:alnum:]]+act' "$d/opener"; then
    p11=1
  elif ! grep -Eqi 'build Slice [123] first' "$d/opener"; then
    p11=1
  else
    p11=0
  fi
  report P11 $p11 "The board opens with a finds-explains-acts chain and a Decision on which slice to build first, with no Goal section"
  # P12: WMS1, WMS2, and RMA ids belong in Verify, not elsewhere on the board.
  if awk '
    /^\*\*Verify:\*\*/ { skip=1; next }
    skip && /^\*\*/ { skip=0 }
    !skip { print }
  ' "$file" | grep -Eqi 'WMS[12]|RMA-[0-9]'; then
    p12=1
  else
    p12=0
  fi
  report P12 $p12 "No WMS1, WMS2, or RMA ids appear outside Verify"
  ;;
*)
  echo "Usage: check-shape.sh explore|plan FILE" >&2
  exit 2
  ;;
esac
exit $fail
