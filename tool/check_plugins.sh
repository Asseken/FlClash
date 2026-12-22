#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

group() {
  if [[ -n "${GITHUB_ACTIONS:-}" ]]; then echo "::group::$1"; else echo "==> $1"; fi
}

endgroup() {
  if [[ -n "${GITHUB_ACTIONS:-}" ]]; then echo "::endgroup::"; fi
}

has_tests() {
  [[ -d "$1/test" && -n "$(find "$1/test" -name '*_test.dart' -print -quit)" ]]
}

shopt -s nullglob
manifests=(plugins/*/pubspec.yaml)
shopt -u nullglob

if [[ ${#manifests[@]} -eq 0 ]]; then
  echo "no plugin packages found under plugins/" >&2
  exit 1
fi

analyzed=0
tested=0

for manifest in "${manifests[@]}"; do
  package="$(dirname "$manifest")"
  group "$package"
  (
    cd "$package"
    flutter pub get
    flutter analyze --no-fatal-infos
    if has_tests .; then
      # PLUGIN_TEST_EXCLUDE holds space-separated "<package>:<test file>" pairs
      # whose tests need the host app's assets, absent from the package bundle.
      exclude=""
      for entry in ${PLUGIN_TEST_EXCLUDE:-}; do
        if [[ "${entry%%:*}" == "$(basename "$package")" ]]; then
          exclude="${entry#*:}"
        fi
      done
      if [[ -n "$exclude" ]]; then
        echo "skipping $exclude"
        flutter test --reporter expanded $(find test -name '*_test.dart' ! -path "$exclude")
      else
        flutter test --reporter expanded
      fi
    else
      echo "no tests in $package"
    fi
  )
  analyzed=$((analyzed + 1))
  if has_tests "$package"; then
    tested=$((tested + 1))
  fi
  endgroup
done

echo "analyzed $analyzed plugin package(s), $tested with tests"
