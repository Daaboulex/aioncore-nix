{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  makeBinaryWrapper,
  perl,
  pkg-config,
  bzip2,
  glib,
  libgit2,
  nodejs_24,
  pandoc,
  sqlite,
  xz,
  xdg-utils,
  zlib,
  zstd,
  versionCheckHook,
}:

let
  version = "0.2.2";
in
rustPlatform.buildRustPackage {
  pname = "aioncore";
  inherit version;

  src = fetchFromGitHub {
    owner = "iOfficeAI";
    repo = "AionCore";
    tag = "v${version}";
    hash = "sha256-mcGOHIbQiOA/BfyLLYO2z3cLig+gFKCWDjkjVrMHz9k=";
  };

  cargoHash = "sha256-O8+RntrQmyaKWAGcem4hbPRPejWqOSnWMX71OX0+yNE=";

  # why: the default mode downloads a Node built for other distributions, whose loader NixOS does not have
  postPatch = ''
    substituteInPlace crates/aionui-app/src/cli.rs \
      --replace-fail 'default_value_t = ManagedResourcesModeArg::Download' \
        'default_value_t = ManagedResourcesModeArg::Bundled' \
      --replace-fail $'Cli::parse_from(["aioncore"]);\n        assert_eq!(cli.managed_resources_mode, ManagedResourcesModeArg::Download);' \
        $'Cli::parse_from(["aioncore"]);\n        assert_eq!(cli.managed_resources_mode, ManagedResourcesModeArg::Bundled);'
  '';

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    perl
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    bzip2
    libgit2
    sqlite
    xz
    zlib
    zstd
  ];

  cargoBuildFlags = [
    "-p"
    "aionui-app"
  ];

  # why: tests write a script and start it, and a test in another thread that starts a program then holds the file open
  useNextest = true;

  postInstall = ''
    node=$(sed -n 's/^const MANAGED_NODE_VERSION: &str = "\(.*\)";$/\1/p' crates/aionui-runtime/src/node_runtime/managed.rs)
    if [ "''${node%%.*}" != "${lib.versions.major nodejs_24.version}" ]; then
      echo "aioncore: upstream runs its agents on Node ''${node:-unknown}, and the package brings ${nodejs_24.version}" >&2
      exit 1
    fi
    bundled=$out/bin/managed-resources/node/node-v$node-linux-${
      {
        x86_64 = "x64";
        aarch64 = "arm64";
      }
      .${stdenv.hostPlatform.parsed.cpu.name}
    }
    mkdir -p "$bundled"
    ln -s ${nodejs_24}/{bin,lib} "$bundled"
    wrapProgram $out/bin/aioncore --suffix PATH : ${
      lib.makeBinPath [
        glib
        pandoc
        xdg-utils
      ]
    }
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  postInstallCheck = ''
    HOME=$TMPDIR/home $out/bin/aioncore prepare-managed-resources --bundle-out "$TMPDIR/exported"
  '';

  meta = with lib; {
    description = "Local runtime backend service powering AionUi";
    homepage = "https://github.com/iOfficeAI/AionCore";
    changelog = "https://github.com/iOfficeAI/AionCore/releases/tag/v${version}";
    license = licenses.asl20;
    mainProgram = "aioncore";
  };
}
