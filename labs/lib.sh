#!/usr/bin/env bash
# Shared helpers for lab verify scripts. Usage: source ../lib.sh
CTX="${CTX:-kind-sandbox}"
k() { kubectl --context "$CTX" "$@"; }
PASS=0; FAIL=0

# check "description" command...   (command passes when it exits 0)
check() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then
    printf '  \033[32mPASS\033[0m  %s\n' "$desc"; PASS=$((PASS+1))
  else
    printf '  \033[31mFAIL\033[0m  %s\n' "$desc"; FAIL=$((FAIL+1))
  fi
}

# jsonpath_eq <kubectl args...> -- <expected>
jp_eq() {
  local args=() expected
  while [ "$1" != "--" ]; do args+=("$1"); shift; done
  shift; expected="$1"
  [ "$(k "${args[@]}" 2>/dev/null)" = "$expected" ]
}

summary() {
  echo; echo "  $PASS passed, $FAIL failed"
  [ "$FAIL" -eq 0 ]
}
