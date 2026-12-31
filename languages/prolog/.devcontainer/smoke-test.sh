#!/usr/bin/env bash
# Smoke test for the Prolog student container. From languages/prolog/, inside it:
#   bash .devcontainer/smoke-test.sh
# Exits 0 if every check passes, and 1 otherwise. A failed check shows its full output.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

EXPECTED=11.0.4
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

ask_01() { printf 'teaches(ada, X).\nhalt.\n' | ./ask --solution 01/01; }

# These use the reference solutions, so your own work isn't read or changed.
echo "=== Prolog student container ==="
check "SWI-Prolog is version $EXPECTED" "version $EXPECTED" swipl --version
check "exercise 01/01 passes with its solution" "tests pass." ./check --solution 01/01
check "exercise 06/02 passes, with the constraint library" "tests pass." ./check --solution 06/02
check "exercise 08/10 passes with its solution" "tests pass." ./check --solution 08/10
check "the capstone's milestone 7 passes with its solution" "tests pass." ./check --solution capstone/7
check "./ask answers a question" "X = logic" ask_01
echo

if [ "$failed" -gt 0 ]; then
  echo "$failed of 6 checks failed."
  exit 1
fi
echo "All 6 checks passed. Start with 01-facts-rules-and-queries/README.md."
