{
  autoPatchelfHook,
  cairo,
  dbus,
  fetchurl,
  requireFile,
  fontconfig,
  freetype,
  glib,
  gtk3,
  lib,
  libGL,
  libdrm,
  libkrb5,
  libsForQt5,
  libsecret,
  libunwind,
  libxkbcommon,
  makeWrapper,
  openssl,
  stdenv,
  unzip,
  # xorg libraries
  libICE,
  libSM,
  libX11,
  libXau,
  libxcb,
  libXext,
  libXi,
  libXrender,
  xcbutilimage,
  xcbutilkeysyms,
  xcbutilrenderutil,
  xcbutilwm,
  zlib,
}:
let
  idaRun = "ida-pro_91_x64linux.run";
  idaPatch = "kg_patch/linux original + patched/patched/libida.so";
in
stdenv.mkDerivation rec {
  pname = "ida-pro";
  version = "9.1sp1";

  src = requireFile {
    name = "ida.zip";
    sha256 = "19qf2jz3b8fzn16adgdzl4csv89xlbad88xlx8q36d24nr47hshp";
    message = ''
      please download and run `nix-store --add-fixed sha256 ~/Downloads/ida_pro/ida.zip`
    '';
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
    autoPatchelfHook
    libsForQt5.wrapQtAppsHook
  ];

  dontUnpack = false;

  # Add everything to the RPATH, in case IDA decides to dlopen things.
  runtimeDependencies = [
    cairo
    dbus
    fontconfig
    freetype
    glib
    gtk3
    libdrm
    libGL
    libkrb5
    libsecret
    libsForQt5.qtbase
    libunwind
    libxkbcommon
    openssl
    stdenv.cc.cc
    # xorg libraries.
    libICE
    libSM
    libX11
    libXau
    libxcb
    libXext
    libXi
    libXrender
    xcbutilimage
    xcbutilkeysyms
    xcbutilrenderutil
    xcbutilwm
    zlib
  ];
  buildInputs = runtimeDependencies;

  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/opt
    mkdir -p $out/.local/share/applications

    # IDA depends on quite some things extracted by the runfile, so first extract everything
    # into $out/opt, then remove the unnecessary files and directories.
    IDADIR=$out/opt

    # The installer doesn't honor `--prefix` in all places,
    # thus needing to set `HOME` here.
    HOME=$out

    # Invoke the installer with the dynamic loader directly, avoiding the need
    # to copy it to fix permissions and patch the executable.
    ls -lah
    ldd ${idaRun}
    $(cat $NIX_CC/nix-support/dynamic-linker) $(pwd)/${idaRun} \
      --mode unattended --prefix $IDADIR

    # Copy the exported libraries to the output.
    cp "${idaPatch}" $out/lib/
    cp "${idaPatch}" $out/opt/
    sha256sum $out/lib/libida.so
    # cp $IDADIR/libida.so $out/lib

    # Some libraries come with the installer.
    addAutoPatchelfSearchPath $IDADIR

    for bb in ida assistant; do
      wrapProgram $IDADIR/$bb \
        --prefix QT_PLUGIN_PATH : $IDADIR/plugins/platforms
      ln -s $IDADIR/$bb $out/bin/$bb
    done

    # runtimeDependencies don't get added to non-executables, and openssl is needed
    #  for cloud decompilation
    # patchelf --add-needed libcrypto.so $IDADIR/libida.so

    mv $out/.local/share $out
    rm -r $out/.local

    runHook postInstall
  '';

  meta = with lib; {
    description = "Freeware version of the world's smartest and most feature-full disassembler";
    homepage = "https://hex-rays.com/ida-free/";
    changelog = "https://hex-rays.com/products/ida/news/";
    license = licenses.unfree;
    mainProgram = "ida";
    maintainers = with maintainers; [ msanft ];
    platforms = [ "x86_64-linux" ]; # Right now, the installation script only supports Linux.
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
