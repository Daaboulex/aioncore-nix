{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  perl,
  pkg-config,
  bzip2,
  libgit2,
  sqlite,
  xz,
  zlib,
  zstd,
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

  nativeBuildInputs = [
    cmake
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

  # Tests spawn local servers/subprocesses outside sandboxed build assumptions.
  doCheck = false;

  meta = with lib; {
    description = "Local runtime backend service powering AionUi";
    homepage = "https://github.com/iOfficeAI/AionCore";
    changelog = "https://github.com/iOfficeAI/AionCore/releases/tag/v${version}";
    license = licenses.asl20;
    mainProgram = "aioncore";
  };
}
