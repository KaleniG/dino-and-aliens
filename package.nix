{ lib
, stdenvNoCC
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
, wine ? winePackages.stable
, cabextract
, coreutils
, curl
, findutils
, gnugrep
, libnotify
, systemd
  # Where the game is installed to, e.g. "$HOME/Games/dino". null: ~/.local/share/dino-and-aliens/wine
, wineFolder ? null
}:

let
  entry = {
    desktopName = "Dino and Aliens";
    comment = "Puzzles and action, from 2004";
    exec = "dino-and-aliens";
    icon = "dino-and-aliens";
    categories = [ "Game" ];
  };

  wrapperArgs = [
    "--set" "DINO_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [ wine cabextract coreutils curl findutils gnugrep libnotify systemd ])
  ] ++ lib.optionals (wineFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export DINO_PREFIX="''${DINO_PREFIX:-${wineFolder}}"''
  ];
in
stdenvNoCC.mkDerivation {
  pname = "dino-and-aliens";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./dino-and-aliens ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem (entry // { name = "dino-and-aliens"; startupWMClass = "dinoandaliens.exe"; }))
    # The launcher is a window of another program; this hidden entry gives it the same icon.
    (makeDesktopItem (entry // { name = "dino-and-aliens-launcher"; startupWMClass = "launch.exe"; noDisplay = true; }))
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 dino-and-aliens $out/bin/dino-and-aliens
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/dino-and-aliens.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/dino-and-aliens ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Setup and launcher for Dino and Aliens (NevoSoft, 2004) under Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/dino-and-aliens";
    license = lib.licenses.mit;
    mainProgram = "dino-and-aliens";
    platforms = [ "x86_64-linux" ];
  };
}
