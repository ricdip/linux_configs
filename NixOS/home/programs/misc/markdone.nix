{ pkgs, lib, ... }:
let
  version = "0.8.2";

  # Libraries markdone loads at runtime via dlopen (NOT DT_NEEDED):
  # autoPatchelfHook can't detect them on its own -> they go in runtimeDependencies.
  # - vulkan-loader/wayland/libxkbcommon/libGL: winit + wgpu
  # - fontconfig: fontique does dlopen("libfontconfig.so.1"); without it,
  #   it falls back to /usr/share/fonts (nonexistent on NixOS) -> no glyphs.
  # - dbus: rfd (file dialog) does dlopen("libdbus-1.so") to talk to
  #   xdg-desktop-portal; without it "Save as"/"Export PDF" open no
  #   popup (and the zenity fallback isn't in PATH).
  dlopenLibs = [
    pkgs.vulkan-loader
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.libGL
    (lib.getLib pkgs.fontconfig)
    (lib.getLib pkgs.dbus)
  ];

  markdone = pkgs.stdenv.mkDerivation {
    pname = "markdone";
    inherit version;

    # Prebuilt binary from the Releases page (no Rust compilation).
    src = pkgs.fetchurl {
      url = "https://github.com/bitblaster/markdone/releases/download/v${version}/markdone-v${version}-x86_64-unknown-linux-gnu.tar.gz";
      hash = "sha256-+cccnqSgzBPyyf0PHRC3A/U9G2Y/TMLT8TyovWGGRVg=";
    };

    dontConfigure = true;
    dontBuild = true;

    nativeBuildInputs = [
      pkgs.autoPatchelfHook
      pkgs.makeWrapper
    ];

    # DT_NEEDED (libraries linked at compile-time): resolved by autoPatchelf. stdenv.cc.cc.lib -> libgcc_s/libstdc++.
    buildInputs = dlopenLibs ++ [ pkgs.stdenv.cc.cc.lib ];

    # dlopen'd (invisible to patchelf): added to the RUNPATH.
    runtimeDependencies = dlopenLibs;

    installPhase = ''
      runHook preInstall
      bin=$(find . -type f -name markdone | head -n1)
      if [ -z "$bin" ]; then
        echo "'markdone' executable not found in the archive. Contents:"
        find . -maxdepth 2 -type f
        exit 1
      fi
      install -Dm755 "$bin" $out/bin/markdone
      runHook postInstall
    '';

    # Wrapper:
    # - lavapipe (software Vulkan): this hardware can't run wgpu/vello on the GPU.
    #   Remove WGPU_BACKEND/VK_ICD_FILENAMES when running on a modern GPU.
    # - chromium: markdone prints the PDF headless via a Chromium-family
    #   browser; provided here without installing it system-wide.
    postFixup = ''
      lvp=$(echo ${pkgs.mesa}/share/vulkan/icd.d/lvp_icd.*.json)
      wrapProgram $out/bin/markdone \
        --set WGPU_BACKEND vulkan \
        --set VK_ICD_FILENAMES "$lvp" \
        --prefix PATH : ${lib.makeBinPath [ pkgs.chromium ]}
    '';

    meta = {
      description = "Native Markdown editor with live inline rendering";
      homepage = "https://github.com/bitblaster/markdone";
      mainProgram = "markdone";
    };
  };
in
{
  home.packages = [ markdone ];

  # Hardened config, managed by Home Manager (read-only symlink in the Nix store).
  # NOTE: being immutable, "Edit -> Preferences" in the app won't persist:
  # to change settings, edit this block and run `just switch`.
  xdg.configFile."markdone/config.toml".text = ''
    # Managed by Home Manager (home/programs/misc/markdone.nix) - do not edit by hand.

    [font]
    family = "Noto Sans"
    code_family = "JetBrains Mono"
    size = 18.0

    [editor]
    full_width = false
    max_width = 1200
    line_numbers = true
    git_diff = true

    [files]
    on_external_change = "ask"
    check_on_focus = true
    autosave = false

    [spelling]
    # Off: enabling it downloads dictionaries from GitHub (LibreOffice) if they
    # aren't already present on the system. Set enabled = true if you want them.
    enabled = false
    languages = ["it_IT", "en_US"]

    [network]
    # HARDENING: no unsolicited network calls.
    # - github = false: doesn't read .git/config nor call api.github.com.
    # - check_updates = false: no GitHub ping at startup (and the self-install
    #   would be blocked by the read-only Nix store anyway).
    github = false
    check_updates = false

    [theme]
    dark = "dracula"
    light = "catppuccin-latte"
    mode = "dark"
    follow_system = false
  '';
}
