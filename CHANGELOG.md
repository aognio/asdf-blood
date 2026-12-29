# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Nothing yet.

## [0.1.1] - 2026-12-29

### Added

- GitHub Actions smoke tests that install the latest Blood release through asdf
  and check the `blood` shim on Linux x86-64 and macOS arm64.

### Fixed

- The installation example now uses the published plugin URL.

## [0.1.0] - 2026-12-27

First release of the plugin.

### Added

- `bin/list-all`: every Blood release, oldest first. The versions are read
  from the upstream tags with `git ls-remote`, so no API rate limit applies,
  and sorted with a portable numeric sort instead of `sort -V`.
- `bin/download`: downloads the prebuilt toolchain for the host platform
  (`macos-arm64`, `linux-x86_64`, `linux-arm64`), verifies it against the
  `SHA256SUMS.txt` of the same release before a single byte is unpacked, and
  stages the unpacked toolchain so a failed install leaves nothing behind.
- `bin/install`: lays the toolchain out as
  `$ASDF_INSTALL_PATH/bin/{blood, blood-dev, std-store/}` — the sealed
  standard library sits beside the compiler, as Blood requires — and
  smoke-tests `blood --version`.
- `bin/latest-stable`: the newest release, with an optional prefix query
  such as `asdf latest blood 0.0`.
- `bin/list-bin-paths`: `bin`, so asdf shims `blood` and `blood-dev`.
- `bin/exec-env`: `ASDF_BLOOD_TOOLCHAIN=local` becomes `BLOOD_TOOLCHAIN=local`
  for every shim, so the asdf selected compiler wins over the `toolchain:`
  pin of a project manifest.
- `bin/list-legacy-filenames` and `bin/parse-legacy-file`: a `.blood-version`
  file, for projects that pin the compiler the way asdf pins tools.
- `bin/help.overview`, `bin/help.deps` and `bin/help.links`: the output of
  `asdf help blood`.
- `Makefile` targets: `help`, `syntax`, `lint`, `test`, `install`, `list` and
  `clean`.
- `README.md`: the installation, the toolchain layout, the two Blood specific
  constraints and the development workflow.

[Unreleased]: https://github.com/aognio/asdf-blood/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/aognio/asdf-blood/releases/tag/v0.1.1
[0.1.0]: https://github.com/aognio/asdf-blood/commit/aa4e875b6d55a6dad0f9b1e1eebb1038a05f7a76
