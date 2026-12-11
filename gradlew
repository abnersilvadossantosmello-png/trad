#!/usr/bin/env sh
# Linux/macOS convenience launcher. The Windows build is provided by gradlew.bat.
set -eu
ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
GRADLE_VERSION="8.13"
if ! command -v gradle >/dev/null 2>&1; then
  echo "Gradle $GRADLE_VERSION is required on this host. On Windows, use gradlew.bat." >&2
  exit 1
fi
exec gradle -p "$ROOT_DIR" "$@"
