{ ... }:
{
  flake.modules.homeManager.apps =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      cfg = config.myHome.desktop.apps.t3code;

      # T3 ships its own chrome-headless-shell, which is linked against the
      # usual distro browser libraries. nix-ld is enabled system-wide but only
      # provides a minimal set, so give T3's launchers a NIX_LD_LIBRARY_PATH
      # that covers the headless shell. Scoped to T3 instead of polluting
      # programs.nix-ld.libraries with browser dependencies.
      browserLibs = with pkgs; [
        alsa-lib
        at-spi2-core
        dbus
        expat
        glib
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        nspr
        nss
        systemd
      ];

      t3code = pkgs.symlinkJoin {
        name = "t3code-with-preview-browser";
        paths = [
          # Put OpenCode on T3 Code's PATH so it can control it. Codex is
          # disabled because this setup only uses OpenCode as the provider.
          (pkgs.t3code.override {
            enableOpencode = true;
            enableCodex = false;
          })
        ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          for program in t3 t3code-desktop; do
            mv "$out/bin/$program" "$out/bin/.$program-unwrapped"
            makeWrapper "$out/bin/.$program-unwrapped" "$out/bin/$program" \
              --suffix NIX_LD_LIBRARY_PATH : "${lib.makeLibraryPath browserLibs}"
          done
        '';
      };
    in
    with lib;
    {
      options.myHome.desktop.apps.t3code = with lib; {
        enable = mkEnableOption "Enable T3 Code";
      };
      config = mkIf cfg.enable {
        home.packages = with pkgs; [
          t3code
          d2 # elk built in
          #jre_headless # only if you want --layout=elk
          antigravity

        ];
        programs.antigravity-cli.enable = true;
      };
    };
}
