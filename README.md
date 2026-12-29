# asdf-blood

An [asdf](https://asdf-vm.com) plugin for [Blood](https://blood-lang.org), the
memory-safe systems language from [anomalyco](https://github.com/anomalyco).

The plugin installs the official prebuilt toolchains that upstream publishes on
GitHub. Every archive is verified against the `SHA256SUMS.txt` file of its
release before a single byte is unpacked.

## Requirements

| Dependency | Why |
|---|---|
| `git` | listing the released versions |
| `curl` | downloading a release |
| `tar` / `unzip` | unpacking a release |
| `sha256sum` or `shasum` | verifying a release |
| `clang` 16+ and `lld` | linking native programs (`blood build`, `blood run`, `blood test`) |
| `wasm-ld` | building WebAssembly targets |

Upstream publishes prebuilt archives for `macos-arm64`, `linux-x86_64` and
`linux-arm64`. Other platforms have no archive and cannot be installed by this
plugin.

## Install

```sh
asdf plugin add blood https://github.com/aognio/asdf-blood.git
# or, from a local checkout:
asdf plugin add blood /path/to/asdf-blood

asdf list all blood
asdf install blood latest
asdf set blood latest        # writes .tool-versions
```

`asdf install blood 0.0.24` installs an exact release.

## Usage

```sh
blood --version
blood new hello && cd hello
blood check
blood test
blood build
blood run
```

The agent skill that upstream ships with the toolchain is installed to
`$ASDF_INSTALL_PATH/share/skill/SKILL.md`.

## How the toolchain is laid out

```
$ASDF_INSTALL_PATH/
├── bin/
│   ├── blood          the compiler
│   ├── blood-dev      the development compiler
│   └── std-store/     the sealed standard library
└── share/             migration notes and the agent skill
```

The `std-store` folder has to sit **beside** the `blood` executable: the
compiler mounts the sealed standard library from the `std-store` directory next
to its own binary, and refuses to resolve `std` when it is missing. Upstream's
own installer keeps `blood` and `std-store/` siblings for the same reason, so
the plugin reproduces that layout inside `bin/`.

## Version selection and Blood's own toolchain pins

asdf chooses the compiler through `.tool-versions` (or the `.blood-version`
file this plugin adds). Blood has a second, independent mechanism: a project
can pin a compiler with the `toolchain:` key of `package.blood` or
`workspace.blood`.

When a project pins a version that differs from the running one, Blood
downloads that toolchain into `~/.blood/toolchains/` and re-executes it, which
bypasses the asdf selection. To keep the asdf selected compiler, set:

```sh
export ASDF_BLOOD_TOOLCHAIN=local
```

The plugin's `bin/exec-env` turns that variable into `BLOOD_TOOLCHAIN=local`
for every shim. `BLOOD_TOOLCHAIN` set directly in your shell always wins.

`blood update` and `blood toolchain install` manage `~/.blood` and are
independent of asdf. With this plugin, install new compilers with
`asdf install blood <version>` instead.

## Notes

- Blood is early pre-alpha. Upstream makes no compatibility promises before
  1.0, so the versions in this plugin are not interchangeable.
- Each installed version takes about 260 MB, most of it the sealed standard
  library.
- The compiler keeps its build cache in `~/.cache/blood`, shared by every
  installed version.

## Links

- Website: <https://blood-lang.org>
- Upstream repository: <https://github.com/anomalyco/blood>
- Releases: <https://github.com/anomalyco/blood/releases>
- Changelog: [CHANGELOG.md](CHANGELOG.md)

## Development

```sh
make help     # list the targets
make syntax   # bash -n over every script
make lint     # shellcheck over every script
make test     # asdf plugin test blood . "blood --version"
make install  # add this checkout to the local asdf
```

`make test` installs a toolchain, so it downloads about 140 MB.

## License

MIT License - Copyright (c) 2026 Antonio Ognio

Made with ❤️ from 🇵🇪. El Perú es clave 🔑.
