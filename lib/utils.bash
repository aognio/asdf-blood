#!/usr/bin/env bash
# Shared helpers for the asdf-blood plugin.
#
# Dot-source this file from the scripts in bin/:
#   . "$(dirname "$0")/../lib/utils.bash"

# Upstream release repository. Override with ASDF_BLOOD_REPO for a fork that
# publishes releases in the same layout (owner/name).
asdf_blood_repo="${ASDF_BLOOD_REPO:-anomalyco/blood}"
asdf_blood_repo_url="https://github.com/${asdf_blood_repo}"

# Release platform slug. It matches the archive names published upstream:
#   blood-<version>-<platform>.tar.gz
#   blood-<version>-windows-x86_64.zip
asdf_blood_platform() {
  local os arch
  os="$(uname -s)"
  arch="$(uname -m)"
  case "$os" in
    Linux)
      case "$arch" in
        x86_64 | amd64) printf 'linux-x86_64\n' ;;
        aarch64 | arm64) printf 'linux-arm64\n' ;;
        *) return 1 ;;
      esac
      ;;
    Darwin)
      case "$arch" in
        arm64) printf 'macos-arm64\n' ;;
        *) return 1 ;;
      esac
      ;;
    MINGW* | MSYS* | CYGWIN*) printf 'windows-x86_64\n' ;;
    *) return 1 ;;
  esac
}

# Archive file name for a version and platform slug.
asdf_blood_archive_name() {
  local version="$1" platform="$2"
  case "$platform" in
    windows-*) printf 'blood-%s-%s.zip\n' "$version" "$platform" ;;
    *) printf 'blood-%s-%s.tar.gz\n' "$version" "$platform" ;;
  esac
}

# Base URL of a release's assets.
asdf_blood_release_url() {
  printf 'https://github.com/%s/releases/download/v%s\n' "${asdf_blood_repo}" "$1"
}

# Every released version, one per line, unsorted.
asdf_blood_raw_versions() {
  git ls-remote --tags --refs "https://github.com/${asdf_blood_repo}" |
    awk '{print $2}' |
    sed 's|^refs/tags/v||' |
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true
}

# Every released version, oldest first. sort -V is not portable, so the
# semver components are compared numerically instead.
asdf_blood_sorted_versions() {
  asdf_blood_raw_versions | sort -t. -k1,1n -k2,2n -k3,3n
}

# SHA-256 of a file, lowercase hex.
asdf_blood_sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print tolower($1)}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print tolower($1)}'
  else
    printf 'ERROR: neither sha256sum nor shasum is available\n' >&2
    return 1
  fi
}

# curl with the flags the plugin relies on: fail on HTTP errors, follow
# redirects, retry transient failures.
asdf_blood_curl() {
  curl --fail --silent --show-error --location \
    --retry 3 --retry-delay 2 --connect-timeout 30 "$@"
}
