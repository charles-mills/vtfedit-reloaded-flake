{
  fetchurl,
  lib,
  runtimeShell,
  stdenvNoCC,
  unzip,
  wineWow64Packages,
}:

let
  wine = wineWow64Packages.stable;
in
stdenvNoCC.mkDerivation rec {
  pname = "vtfedit-reloaded";
  version = "2.1.10";

  src = fetchurl {
    url = "https://github.com/Sky-rym/VTFEdit-Reloaded/releases/download/${version}/VTFEdit_Reloaded_v${version}.zip";
    hash = "sha256-myIaPz4AUCJ19e2nkwXsS8sAMtx5BWIM0C1PdJkrpNc=";
  };

  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    appdir="$out/share/vtfedit-reloaded"

    mkdir -p "$appdir" "$out/bin" "$out/share/applications"
    cp -R \
      "DevIL.dll" \
      "Microsoft.WindowsAPICodePack.dll" \
      "Microsoft.WindowsAPICodePack.Shell.dll" \
      "Microsoft.WindowsAPICodePack.Shell.xml" \
      "Microsoft.WindowsAPICodePack.xml" \
      "VTFCmd.exe" \
      "VTFEdit Reloaded.exe" \
      "VTFLib.dll" \
      "$appdir/"

    cat > "$out/bin/vtfedit-reloaded" <<'EOF'
    #!@shell@
    set -euo pipefail

    app_root="''${XDG_DATA_HOME:-$HOME/.local/share}/vtfedit-reloaded"
    app_dir="$app_root/app"
    version_file="$app_root/.version"
    store_app="@appdir@"
    version="@version@"

    if [ ! -r "$version_file" ] || [ "$(cat "$version_file")" != "$version" ]; then
      rm -rf "$app_dir"
      mkdir -p "$app_dir"
      cp -R "$store_app"/. "$app_dir"/
      chmod -R u+rwX "$app_dir"
      printf '%s\n' "$version" > "$version_file"
    fi

    export WINEPREFIX="''${WINEPREFIX:-$app_root/wineprefix}"
    export WINEDEBUG="''${WINEDEBUG:--all}"

    if [ -n "''${VTFEDIT_DPI:-}" ]; then
      @wine@ reg add 'HKCU\Control Panel\Desktop' /v LogPixels /t REG_DWORD /d "$VTFEDIT_DPI" /f >/dev/null
    fi

    if [ -n "''${VTFEDIT_WINE_GRAPHICS:-}" ]; then
      @wine@ reg add 'HKCU\Software\Wine\Drivers' /v Graphics /t REG_SZ /d "$VTFEDIT_WINE_GRAPHICS" /f >/dev/null
      @wineserver@ -k || true
    fi

    exec @wine@ "$app_dir/VTFEdit Reloaded.exe" "$@"
    EOF
    substituteInPlace "$out/bin/vtfedit-reloaded" \
      --replace-fail '@shell@' '${runtimeShell}' \
      --replace-fail '@appdir@' "$appdir" \
      --replace-fail '@version@' "$version" \
      --replace-fail '@wine@' '${lib.getExe wine}' \
      --replace-fail '@wineserver@' '${wine}/bin/wineserver'
    chmod +x "$out/bin/vtfedit-reloaded"

    cat > "$out/bin/vtfcmd-reloaded" <<'EOF'
    #!@shell@
    set -euo pipefail

    app_root="''${XDG_DATA_HOME:-$HOME/.local/share}/vtfedit-reloaded"
    mkdir -p "$app_root"
    export WINEPREFIX="''${WINEPREFIX:-$app_root/wineprefix}"
    export WINEDEBUG="''${WINEDEBUG:--all}"
    exec @wine@ "@appdir@/VTFCmd.exe" "$@"
    EOF
    substituteInPlace "$out/bin/vtfcmd-reloaded" \
      --replace-fail '@shell@' '${runtimeShell}' \
      --replace-fail '@appdir@' "$appdir" \
      --replace-fail '@wine@' '${lib.getExe wine}'
    chmod +x "$out/bin/vtfcmd-reloaded"

    cat > "$out/share/applications/vtfedit-reloaded.desktop" <<EOF
    [Desktop Entry]
    Type=Application
    Name=VTFEdit Reloaded
    Comment=View and edit Valve VTF and VMT texture files
    Exec=vtfedit-reloaded %f
    Terminal=false
    Categories=Graphics;2DGraphics;
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Tool for viewing and editing Valve VTF and VMT texture files";
    homepage = "https://github.com/Sky-rym/VTFEdit-Reloaded";
    license = with lib.licenses; [
      gpl2Plus
      lgpl21Plus
    ];
    mainProgram = "vtfedit-reloaded";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
