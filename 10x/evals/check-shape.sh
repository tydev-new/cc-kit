#!/bin/sh
# Deterministic shape checks for the Explore and Plan eval.
# Usage: check-shape.sh explore FILE | check-shape.sh plan FILE | check-shape.sh trail FILE
# Prints one line per check: "PASS <id> <text>" or "FAIL <id> <text>".
# Exit 0 when every check passes, 1 when any check fails, 2 on a usage error.
# Reads only the file you name. It never reads secrets and never uses the network.
# Explore and plan modes read agent-summary.md when you pass that file: they
# score the Project in 30 seconds walkthrough or the Slice board section.
# A standalone extract still works. Trail mode already reads agent-summary.md.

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

# When the file is a full agent-summary.md, score only the relevant section.
# A standalone walkthrough or board extract is scored as a whole.
extract_walkthrough() {
  awk '
    function stripped() {
      line = $0
      gsub(/[*_`]/, "", line)
      sub(/^[ \t>-]+/, "", line)
      return line
    }
    {
      s = stripped()
    }
    !on && (index(s, "Project in 30 seconds") == 1 || index(s, "Product:") == 1) { on=1 }
    on { print }
    on && index(s, "Code pointers:") == 1 { exit }
  ' "$1"
}

extract_board() {
  awk '
    /^## Slice board/ { on=1 }
    on && /^## / && !/^## Slice board/ { exit }
    on { print }
  ' "$1"
}

# J1: flag internal-code-looking tokens outside Verify blocks and Code pointers
# lines. A token is two or more capital letters then digits (WMS1, SYS2),
# with an optional hyphen (RMA-000001), or a snake_case field name
# (unknown_reason).
check_jargon() {
  awk '
    /^\*\*Verify:\*\*/ { skip=1; next }
    skip && /^\*\*/ { skip=0 }
    skip { next }
    {
      plain = $0
      gsub(/[*`]/, "", plain)
      sub(/^[ \t>-]+/, "", plain)
      if (index(plain, "Code pointers:") == 1) next
      if (plain ~ /[A-Z][A-Z]+-?[0-9]/) { bad=1; exit }
      if (plain ~ /[a-z]+_[a-z0-9_]+/) { bad=1; exit }
    }
    END { exit bad ? 1 : 0 }
  ' "$1"
}

case "$mode" in
explore)
  extracted=$(mktemp)
  extract_walkthrough "$file" > "$extracted"
  if [ -s "$extracted" ]; then file="$extracted"; fi
  order=$(awk '
    BEGIN { n = split("Product|Workflow|Today\047s task|Inputs|What the code does|Output|What we found|Code pointers", w, "|") }
    { line = $0; gsub(/[*_`]/, "", line); sub(/^[ \t>-]+/, "", line)
      for (i = 1; i <= n; i++) if (index(line, w[i] ":") == 1) printf "%s|", w[i] }
  ' "$file")
  want="Product|Workflow|Today's task|Inputs|What the code does|Output|What we found|Code pointers|"
  [ "$order" = "$want" ]; report E1 $? "The eight labels appear once each, in order, with What we found before Code pointers"
  ! has "slice [123]|we should build|i recommend|proposal" "$file"; report E2 $? "Explore does not propose fixes or rank slices"
  [ "$(grep -Ec '[0-9][0-9,.]*' "$file")" -ge 3 ]; report E3 $? "Findings cite checked numbers or record ids"
  has "unknown|not confirmed|to confirm|not known|assum|inferr?ed|infer|appears? to" "$file"; report E4 $? "Observations are separated from what is unknown or inferred"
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
  # E6: What we found must name an as-of moment and must not label check types aloud.
  awk '
    BEGIN { on=0 }
    { line=$0; gsub(/[*_`]/, "", line); sub(/^[ 	>-]+/, "", line) }
    index(line, "What we found:")==1 { on=1; sub(/^What we found:[ 	]*/, "", line) }
    on && index(line, "Code pointers:")==1 { exit }
    on { body = body "\n" line }
    END {
      low = tolower(body)
      if (low !~ /as[ -]of/) exit 1
      if (low ~ /time:/) exit 1
      if (low ~ /state:/) exit 1
      if (low ~ /consistency:/) exit 1
      if (low ~ /identity:/) exit 1
      if (low ~ /completeness:/) exit 1
      exit 0
    }
  ' "$file"; report E6 $? "What we found names the as-of moment and does not label check types"
  check_jargon "$file"; report J1 $? "No internal-code-looking tokens appear outside Verify and Code pointers"
  rm -f "$extracted"
  ;;
plan)
  extracted=$(mktemp)
  extract_board "$file" > "$extracted"
  if [ -s "$extracted" ]; then file="$extracted"; fi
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
  check_jargon "$file"; report J1 $? "No internal-code-looking tokens appear outside Verify and Code pointers"
  rm -f "$extracted"
  ;;
trail)
  awk '/^## Need your decision$/{on=1; next} on && /^## /{exit} on' "$file" > /tmp/cc-kit-needs-$$
  t1=1
  if grep -Eq '^## Need your decision$' "$file"; then
    pos_b=$(grep -nE '^\*\*Blocker(:\*\*|\*\*)' /tmp/cc-kit-needs-$$ | head -n1 | cut -d: -f1)
    pos_a=$(grep -nE '^\*\*Clarification questions(:\*\*|\*\*)' /tmp/cc-kit-needs-$$ | head -n1 | cut -d: -f1)
    pos_s=$(grep -nE '^\*\*Assumptions to confirm(:\*\*|\*\*)' /tmp/cc-kit-needs-$$ | head -n1 | cut -d: -f1)
    if [ -n "$pos_b" ] && [ -n "$pos_a" ] && [ -n "$pos_s" ] &&
       [ "$pos_b" -lt "$pos_a" ] && [ "$pos_a" -lt "$pos_s" ]; then
      t1=0
    fi
  fi
  report T1 $t1 "The Need your decision section uses Blocker, Clarification questions, and Assumptions to confirm, in that order"
  awk -v askf="/tmp/cc-kit-ask-$$" -v assumf="/tmp/cc-kit-assum-$$" '
    function rest(line) {
      sub(/^\*\*[^*]+\*\*:?[[:space:]]*/, "", line)
      return line
    }
    /^\*\*Clarification questions(:\*\*|\*\*)/ {
      sec="ask"
      line=rest($0)
      if (line ~ /[^[:space:]]/) print line > askf
      next
    }
    /^\*\*Assumptions to confirm(:\*\*|\*\*)/ {
      sec="assum"
      line=rest($0)
      if (line ~ /[^[:space:]]/) print line > assumf
      next
    }
    /^\*\*/ { sec=""; next }
    sec=="ask" { print > askf }
    sec=="assum" { print > assumf }
  ' /tmp/cc-kit-needs-$$
  t2=0
  if [ -s /tmp/cc-kit-assum-$$ ] && grep -Eiq '(^|[^A-Za-z])(cents|units)([^A-Za-z]|$)' /tmp/cc-kit-assum-$$; then
    t2=1
  fi
  rm -f /tmp/cc-kit-ask-$$ /tmp/cc-kit-assum-$$
  report T2 $t2 "A cents or units question, if present, is under Clarification questions, not Assumptions to confirm"
  # T3: each Blocker and Clarification questions item is one direct question ending with ?
  awk '
    function rest(line) {
      sub(/^\*\*[^*]+\*\*:?[[:space:]]*/, "", line)
      return line
    }
    function empty_label(s) {
      return s ~ /^(None|Nothing)\.?$/
    }
    function add_item(kind, text,    ntext) {
      ntext = text
      sub(/^[[:space:]]*[-*][[:space:]]+/, "", ntext)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", ntext)
      if (ntext == "" || empty_label(ntext)) return
      nitems++
      items[nitems] = ntext
      kinds[nitems] = kind
    }
    /^\*\*Blocker(:\*\*|\*\*)/ { sec="blocker"; add_item("blocker", rest($0)); next }
    /^\*\*Clarification questions(:\*\*|\*\*)/ { sec="ask"; add_item("ask", rest($0)); next }
    /^\*\*Assumptions to confirm(:\*\*|\*\*)/ { sec="assum"; next }
    /^\*\*/ { sec=""; next }
    sec=="ask" || sec=="blocker" { add_item(sec, $0) }
    END {
      for (i = 1; i <= nitems; i++) {
        text = items[i]
        okq = (text ~ /\?$/)
        head = text
        sub(/\?$/, "", head)
        if (!okq || index(head, "?")) exit 1
      }
      exit 0
    }
  ' /tmp/cc-kit-needs-$$; t3=$?
  rm -f /tmp/cc-kit-needs-$$
  report T3 $t3 "Each item under Blocker and Clarification questions is one direct question, ending with a question mark"
  # T4: the Explore run's trail entry has the full five-type audit with counts.
  awk '
    /^## Trail$/ { trail=1; next }
    trail && /^## / { trail=0 }
    trail && /\*\*[0-9][0-9]:[0-9][0-9] \/10x-build\*\*/ {
      if (body != "") { trail=0; next }
      on=1
      next
    }
    trail && on && /\*\*[0-9][0-9]:[0-9][0-9] \/10x-/ { on=0; next }
    trail && on { body = body "\n" $0 }
    END {
      low = tolower(body)
      n = split("time: state: consistency: identity: completeness:", labels, " ")
      for (i = 1; i <= n; i++) {
        lab = labels[i]
        p = index(low, lab)
        if (!p) exit 1
        rest = substr(low, p + length(lab))
        # text after this label, up to the next type label or the end, must include a count
        split("time: state: consistency: identity: completeness:", others, " ")
        cut = length(rest) + 1
        for (j = 1; j <= 5; j++) {
          if (others[j] == lab) continue
          q = index(rest, others[j])
          if (q && q < cut) cut = q
        }
        chunk = substr(rest, 1, cut - 1)
        if (chunk !~ /[0-9]/) exit 1
      }
      exit 0
    }
  ' "$file"; report T4 $? "The trail Explore entry names all five check types and includes a count for each"
  check_jargon "$file"; report J1 $? "No internal-code-looking tokens appear outside Verify and Code pointers"
  ;;
*)
  echo "Usage: check-shape.sh explore|plan|trail FILE" >&2
  exit 2
  ;;
esac
exit $fail
