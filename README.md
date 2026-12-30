# AionCore (Nix)

A Nix flake that builds [AionCore](https://github.com/iOfficeAI/AionCore) from
source. AionCore is the local Rust runtime backend service powering AionUi.

The flake declares two systems, `x86_64-linux` and `aarch64-linux`, and exposes
the `aioncore` executable along with an overlay providing `pkgs.aioncore`.

## Install

Add as a flake input:

```nix
{
  inputs.aioncore = {
    url = "github:Daaboulex/aioncore-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Then enable the overlay and install the package:

```nix
{
  nixpkgs.overlays = [ inputs.aioncore.overlays.default ];
  environment.systemPackages = [ pkgs.aioncore ];
}
```

Without the overlay, the package is also available as
`inputs.aioncore.packages.<system>.default`.

## Usage

Check version, capabilities, and runtime diagnostics:

```bash
aioncore --version
aioncore capabilities
aioncore doctor
```

The package brings the Node its agents and `npx` tools run on, `pandoc` for
turning Word files into Markdown, and the commands that open a folder in the
file manager. Upstream's own default downloads a Node that NixOS cannot start;
`--managed-resources-mode download` still asks for that one.

## Known limits

- Only `x86_64-linux` and `aarch64-linux` are declared.

## More

- [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md): building from a clone, the smoke
  check, and how upstream versions are tracked

## License

This packaging flake is [MIT](./LICENSE) licensed. Upstream
[AionCore](https://github.com/iOfficeAI/AionCore) is licensed under the
Apache-2.0 License.
