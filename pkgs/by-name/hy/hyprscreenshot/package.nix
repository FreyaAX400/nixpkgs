{
  lib,
  gcc16Stdenv,
  cmake,
  makeBinaryWrapper,
  pkg-config,
  cairo,
  gtest,
  hyprtoolkit,
  hyprutils,
  libdrm,
  libnotify,
  libpng,
  libxkbcommon,
  pixman,
  tesseract5,
  wl-clipboard,
  # for OCR, e.g. [ "jpn" ]. There is always english
  ocrLanguages ? [ ],
  fetchFromGitHub,
}:
let
  tesseract = tesseract5.override { enableLanguages = lib.unique ([ "eng" ] ++ ocrLanguages); };
in
gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprscreenshot";
  version = "0.1.0"; # Replace with the exact tag version

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprscreenshot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EuAXaDaZKIhgbDkSTRe5HjBANTQlgZPzIkAJ7zqvdDE=";
  };

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    cairo
    gtest
    hyprtoolkit
    hyprutils
    libdrm
    libpng
    libxkbcommon
    pixman
  ];

  strictDeps = true;

  postInstall = ''
    wrapProgram $out/bin/hyprscreenshot \
      --suffix PATH : ${
        lib.makeBinPath [
          libnotify
          wl-clipboard
        ]
      }
  '';

  # it's loaded while running, so the fixup would remove it
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [ tesseract ]} $out/bin/.hyprscreenshot-wrapped
  '';

  passthru = { inherit tesseract; };

  meta = {
    homepage = "https://github.com/hyprwm/hyprscreenshot";
    description = "Screenshot utility for Wayland compositors";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    mainProgram = "hyprscreenshot";
    maintainers = with lib.maintainers; [ FreyaAX400 ];
    teams = [ lib.teams.hyprland ];
  };
})
