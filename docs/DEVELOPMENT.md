# Development

```bash
git clone https://github.com/Daaboulex/aioncore-nix
cd aioncore-nix
nix build
./result/bin/aioncore --version
```

The flake follows `nixos-unstable`. It is built on the
[Nix Packaging Standard](https://github.com/Daaboulex/nix-packaging-standard),
whose base module `flake.nix` imports.

## Checks

`flake.nix` declares one smoke check (`smoke`), which runs `aioncore --version`
and `aioncore capabilities` from the built package. `nix flake check` builds
and verifies it alongside standard conformance, formatting, and lint checks.

The CI workflow is [.github/workflows/ci.yml](../.github/workflows/ci.yml).

## Upstream

| | |
|---|---|
| Project | [iOfficeAI/AionCore](https://github.com/iOfficeAI/AionCore) |
| License | Apache-2.0 |
| Tracked | GitHub releases |

What is tracked is configured in [.github/update.json](../.github/update.json).
The pinned version lives in [package.nix](../package.nix) with `hash` for the
source archive and `cargoHash` for vendored Cargo dependencies.
