{
  pkgs,
  lib ? pkgs.lib,
  buildFHSEnv ? pkgs.buildFHSEnv,
  writeScript ? pkgs.writeScript,
  stdenv,
  callPackage,
  fetchurl,
  python,
}:
let

  # libxml2_13 = pkgs.libxml2.overrideAttrs rec {
  #   version = "2.13.8";
  #   src = fetchurl {
  #     url = "mirror://gnome/sources/libxml2/${lib.versions.majorMinor version}/libxml2-${version}.tar.xz";
  #     hash = "sha256-J3KUyzMRmrcbK8gfL0Rem8lDW4k60VuyzSsOhZoO6Eo=";
  #   };
  # };
  binjaPath = /nix/store/7j6xpnfhislqzr9wgrwpadbbxm28r6jp-binaryninja_linux_dev_personal.zip;
  binaryNinja =
    with pkgs;
    stdenv.mkDerivation rec {
      version = "5.1.8104";
      pname = "binary-ninja";
      # src = /nix/store/a0hgfba2ppclbvshv1rwgjraikspa17q-binary-linux-personal.zip;

      # src = /nix/store/jqxdryfvxg9picz380wdkpwf9w3vi4jd-binaryninja_linux_dev_personal.zip; # /nix/store/zkcalrkagpxrrrf6bf40k0dp3ad21vc0-binaryninja_personal_linux.zip;
      src =
        if builtins.pathExists binjaPath then
          binjaPath
        else
          builtins.error ''
            Please download and run `nix-store --add-fixed sha256 ~/Downloads/binaryninja_linux_dev_personal.zip` and to run this flake with --impure.
          '';

      # desktopItems = [
      #   (makeDesktopItem {
      #     name = pname;
      #     desktopName = "binaryninja";
      #     exec = "binaryninja";
      #     icon = pname;
      #     categories = ["Utility"];
      #   })
      # ];

      nativeBuildInputs = with pkgs.xorg; [
        pkg-config
        autoPatchelfHook
        copyDesktopItems
        dbus
        fontconfig
        glib
        libGL
        makeWrapper
        # libxml2_13
        libxml2
        libxmlxx
        # FIXME: This is literally all of qt6.full, which was removed. Not all of
        #        these are necessary, but I don't know which arent.
        qt6.qt3d
        qt6.qt5compat
        qt6.qtcharts
        qt6.qtconnectivity
        qt6.qtdatavis3d
        qt6.qtdeclarative
        qt6.qtdoc
        qt6.qtgraphs
        qt6.qtgrpc
        qt6.qthttpserver
        qt6.qtimageformats
        qt6.qtlanguageserver
        qt6.qtlocation
        qt6.qtlottie
        qt6.qtmultimedia
        qt6.qtmqtt
        qt6.qtnetworkauth
        qt6.qtpositioning
        qt6.qtsensors
        qt6.qtserialbus
        qt6.qtserialport
        qt6.qtshadertools
        qt6.qtspeech
        qt6.qtquick3d
        qt6.qtquick3dphysics
        qt6.qtquickeffectmaker
        qt6.qtquicktimeline
        qt6.qtremoteobjects
        qt6.qtsvg
        qt6.qtscxml
        qt6.qttools
        qt6.qttranslations
        qt6.qtvirtualkeyboard
        qt6.qtwebchannel
        qt6.qtwebengine
        qt6.qtwebsockets
        qt6.qtwebview

        # The below *are* necessary.
        qt6.qtbase
        qt6.wrapQtAppsHook

        stdenv.cc.cc.lib
        unzip
        wayland
        xorg.libXi
        libXcursor
        xorg.libXrender
      ];

      installPhase = ''
        runHook preInstall
        mkdir -p $out/bin
        mkdir -p $out/opt
        cp -r * $out/opt
        chmod +x $out/opt/binaryninja
        install -Dm644 ./docs/img/logo.png $out/share/icons/hicolor/512x512/apps/${pname}.png
        makeWrapper $out/opt/binaryninja \
          $out/bin/binaryninja \
          --prefix "QT_QPA_PLATFORM_PLUGIN_PATH" ":" "$out/opt/" \
          --set LD_LIBRARY_PATH $out/opt:$NIX_LD_LIBRARY_PATH
          # --prefix "QT_XKB_CONFIG_ROOT" ":" "${xkeyboard_config}/share/X11/xkb"\
          # --prefix "QT_DEBUG_PLUGINS" ":" "1" \
        runHook postInstall
      '';

      meta = with lib; {
        homepage = "binary.ninja";
        description = "Reverse Engineering in Style";
        platforms = platforms.linux;
        license = licenses.unfree;
        sourceProvenance = with sourceTypes; [ binaryNativeCode ];
      };
    };
  myPython = python;
in
buildFHSEnv {
  name = "binaryninja";
  targetPkgs =
    pkgs: with pkgs; [
      dbus
      fontconfig
      freetype
      libGL
      # libxml2_13
      libxml2
      libxmlxx
      libxkbcommon
      # python311
      (myPython.withPackages (
        ps: with ps; [
          pypresence
          z3-solver
          frida-python
          frida-tools
          # angr # marked as broken 3:
          # Sidekick-related dependencies
          requests
          pygments
          networkx
          intervaltree
          numpy
          torch
          scikit-learn
          (callPackage ./pyjarowinkler.nix { python = myPython; })
          markdown
          watchdog
          pydantic
          arrow
          jsonschema
          accelerate
          transformers
          tiktoken
          (callPackage ./markdown-it-py.nix { python = myPython; })
        ]
      ))
      # frida-tools
      z3

      xorg.libX11
      xorg.libxcb
      xorg.xcbutilimage
      xorg.xcbutilkeysyms
      xorg.xcbutilrenderutil
      xorg.xcbutilwm
      wayland
      zlib
      gdb
    ];
  runScript = writeScript "binaryninja.sh" ''
    set -e
    exec "${binaryNinja}/bin/binaryninja"
    # exec "/opt/binaryninja/binaryninja"
  '';
  meta = {
    description = "BinaryNinja";
    platforms = [ "x86_64-linux" ];
  };
}
