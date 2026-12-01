#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

excluded_package=''
if [[ $# -gt 0 ]]; then
  if [[ $# -ne 2 ]]; then
    echo "usage: $0 [--exclude package]" >&2
    exit 2
  fi
  if [[ "$1" != '--exclude' || ! "$2" =~ ^[a-z0-9_]+$ ]]; then
    echo "usage: $0 [--exclude package]" >&2
    exit 2
  fi
  excluded_package="$2"
  if [[ ! -f "plugins/$excluded_package/pubspec.yaml" ]]; then
    echo "unknown plugin package: $excluded_package" >&2
    exit 2
  fi
fi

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
skipped=0

for manifest in "${manifests[@]}"; do
  package="$(dirname "$manifest")"
  if [[ "$(basename "$package")" == "$excluded_package" ]]; then
    echo "skipping excluded package: $package"
    skipped=$((skipped + 1))
    continue
  fi
  group "$package"
  (
    cd "$package"
    flutter pub get
    flutter analyze --no-fatal-infos
    if has_tests .; then
      flutter test --reporter expanded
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

echo "analyzed $analyzed plugin package(s), $tested with tests, $skipped excluded"
