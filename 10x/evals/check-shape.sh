#!/bin/sh
# Deterministic shape checks for the Explore and Plan eval.
# Usage: check-shape.sh explore FILE | check-shape.sh plan FILE | check-shape.sh trail FILE
# Prints one line per check: "PASS <id> <text>" or "FAIL <id> <text>".
# Exit 0 when every check passes, 1 when any check fails, 2 on a usage error.
# Reads only the file you name. It never reads secrets and never uses the network.

mode=${1:-}
file=${2:-}
if [ -z "$mode" ] || [ ! -f "$file" ]; then
  echo "Usage: check-shape.sh explore|plan|trail FILE" >&2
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
  uses_model() { grep -Eqi '(llm|model)[a-z ]* calls?|calls? (the |a )?(llm|model|claude)' "$1"; }
  how_of() {
    awk '
      /^\*\*How it works:\*\*/ { on=1 }
      on && /^\*\*/ && !/How it works/ { exit }
      on { print }
    ' "$1"
  }
  uses_agent() { how_of "$1" | grep -Eqi '\bagents?\b'; }
  has_fallback() { grep -Eqi 'fallback|falls back|fall back' "$1"; }
  # P3: a deterministic fallback exists for any model or agent slice.
  p3=0
  for n in 1 2 3; do
    if uses_model "$d/$n" || uses_agent "$d/$n"; then
      has_fallback "$d/$n" || p3=1
    fi
  done
  report P3 $p3 "A deterministic fallback exists for any model or agent slice"
  has "today|current report|existing report|by hand|manual" "$cards1"; report P4 $? "Slice 1 compares with today's process"
  # P5: per-method requirements, wherever that method is used.
  p5=0
  for n in 1 2 3; do
    if uses_model "$d/$n"; then
      grep -Eqi 'validat|checks? that|cited evidence|quote appears|unsupported' "$d/$n" || p5=1
      grep -Eqi 'labeled set|labelled set' "$d/$n" || p5=1
    fi
    if uses_agent "$d/$n"; then
      grep -Eqi 'scratch( copy| workspace)' "$d/$n" || p5=1
      grep -Eqi 'limit' "$d/$n" || p5=1
      grep -Eqi 'preview' "$d/$n" && grep -Eqi 'approv' "$d/$n" || p5=1
      grep -Eqi 'reviewer' "$d/$n" || p5=1
    fi
    if ! uses_model "$d/$n" && ! uses_agent "$d/$n"; then
      grep -Eqi 'tests?' "$d/$n" || p5=1
      grep -Eqi 'hand-check|hand check' "$d/$n" || p5=1
    fi
  done
  report P5 $p5 "Each method on the board meets its requirements: tests and a hand-check for plain code; validation, a fallback, and a labeled set for LLM calls; scratch copy, limits, preview and approval, and a reviewer for agents"
  # P6: the Decision line names the value-for-risk tradeoff.
  awk '/^###? Slice [123]\. /{exit} {print}' "$file" > "$d/opener"
  if grep -Eqi 'value' "$d/opener" && grep -Eqi 'risk' "$d/opener"; then
    p6=0
  else
    p6=1
  fi
  report P6 $p6 "The Decision line names the value-for-risk tradeoff"
  # P7: a higher slice that does not use a model or agent gives a reason sentence.
  p7=0
  for n in 2 3; do
    if uses_model "$d/$n" || uses_agent "$d/$n"; then
      continue
    fi
    if grep -Eqi 'because' "$d/$n" &&
       grep -Eqi "does not use (an? )?(llm|model|agent)|doesn['']t use (an? )?(llm|model|agent)|no (llm|model|agent)|not using (an? )?(llm|model|agent)" "$d/$n"; then
      :
    else
      p7=1
    fi
  done
  report P7 $p7 "A higher slice that does not use a model or agent gives a one-sentence reason"
  for n in 1 2 3; do
    grep -Eq '^\*\*(Estimated|Additional) [a-z ]+ (per|vs)[^*]*\*\* = .+' "$d/$n" || bad=1
  done; [ -z "${bad:-}" ]; report P8 $? "Every Value has an equation line with the result and unit on the left"
  p9=0
  proposed=
  for n in 1 2 3; do
    if grep -Eqi 'typed action|written only to a stub|write to a stub' "$d/$n" ||
       grep -Eqi '\bticket' "$d/$n"; then
      proposed=1
      grep -Eqi 'preview' "$d/$n" && grep -Eqi 'approv' "$d/$n" || p9=1
    fi
  done
  if [ -n "$proposed" ]; then
    report P9 $p9 "A real write is only through a typed action, preview, and approval"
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
trail)
  # The latest /10x-build trail entry, newest first, up to the next command heading.
  awk '
    /^\*\*[0-9][0-9]:[0-9][0-9] \/10x-/ {
      if (on) exit
      if ($0 ~ /\/10x-build\*\*/) on=1
    }
    on { print }
  ' "$file" > /tmp/cc-kit-trail-$$
  if ! [ -s /tmp/cc-kit-trail-$$ ]; then
    report T1 1 "The latest /10x-build trail entry includes Ask the client"
    rm -f /tmp/cc-kit-trail-$$
  else
    grep -Eq '^Ask the client:' /tmp/cc-kit-trail-$$
    report T1 $? "The latest /10x-build trail entry includes Ask the client"
    rm -f /tmp/cc-kit-trail-$$
  fi
  ;;
*)
  echo "Usage: check-shape.sh explore|plan|trail FILE" >&2
  exit 2
  ;;
esac
exit $fail
