#!/usr/bin/env bash
# Smoke test for the Haskell student container. From languages/haskell/, inside it:
#   bash .devcontainer/smoke-test.sh
# Exits 0 if every check passes, and 1 otherwise. A failed check shows its full output.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

EXPECTED_GHC=9.10.3
failed=0
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work"' EXIT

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

libraries_ready() {
  cat haskell-course.cabal cabal.project | cmp - "${COURSE_BUILD_DIR:-dist-newstyle}/libraries-ready" &&
    echo ready
}

# Test the reference solution from a temporary folder, so your own work isn't touched.
exercise_01() {
  mkdir "$work/A01" &&
    cp 01-*/exercises/01-*/.solutions/solution.hs "$work/A01/Ex01FirstEquations.hs" &&
    ./check --from "$work" 01/01
}

echo "=== Haskell student container ==="
check "GHC is version $EXPECTED_GHC" "$EXPECTED_GHC" "ghc-$EXPECTED_GHC" --numeric-version
check "cabal runs" "cabal-install version" cabal --version
check "GHC evaluates 1 + 2" "3" "ghc-$EXPECTED_GHC" -e "1 + 2"
check "the test libraries are built" "ready" libraries_ready
check "exercise 01/01 passes with its solution" "All 4 tests pass." exercise_01
echo

if [ "$failed" -gt 0 ]; then
  echo "$failed of 5 checks failed."
  exit 1
fi
echo "All 5 checks passed. Start with 01-programs-as-equations/README.md."
