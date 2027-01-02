#!/usr/bin/env bash
# Smoke test for the Erlang student container. From languages/erlang/, inside it:
#   bash .devcontainer/smoke-test.sh
# Exits 0 if every check passes, and 1 otherwise. A failed check shows its full output.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

EXPECTED=29.2.1
failed=0

# check <label> <text the output must contain> <command...>
check() {
  local label=$1 expected=$2 output
  shift 2
  if output=$("$@" 2>&1) && [[ $output == *"$expected"* ]]; then
    echo "  PASS  $label"
  else
    echo "  FAIL  $label"
    printf '%s\n' "${output:-(no output)}" | sed 's/^/        /'
    failed=$((failed + 1))
  fi
}

version() { cat "$(erl -noshell -eval 'io:put_chars(code:root_dir()), halt().')/releases/29/OTP_VERSION"; }
ask_03() { printf 'strip("a /* b */ c").\nq().\n' | ./ask --solution 01/03; }

# These use the reference solutions, so your own work isn't read or changed.
echo "=== Erlang student container ==="
check "Erlang is version $EXPECTED" "$EXPECTED" version
check "exercise 01/01 passes with its solution" "tests pass." ./check --solution 01/01
check "all of aspect 01 passes with its solutions" "10 of 10 exercises pass." ./check --solution 01
check "./ask answers a question" "\"a  c\"" ask_03
check "several machines find each other (08/03)" "tests pass." ./check --solution 08/03
echo

if [ "$failed" -gt 0 ]; then
  echo "$failed of 5 checks failed."
  exit 1
fi
echo "All 5 checks passed. Start with 01-say-what-you-expect/README.md."
