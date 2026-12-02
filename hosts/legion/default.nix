{ self, ... }:
{
  flake.modules.nixos.host_legion =
    { lib, pkgs, ... }:
    let
      deployTags = [
        "dev"
        "desktop"
      ];
      tags = [
        "dev"
        "desktop"
      ];
    in
    with lib;
    {
      #system = "x86_64-linux";
      #specialArgs = { inherit inputs; };
      imports = with self.modules.nixos; [
        core
        desktop
        user_tyron
        user_deploy
        dev
      ];
      config = {

        # Deployment
        networking.hostName = "legion";
        deployment = {
          targetHost = "legion.netbird.cloud"; # "192.168.8.172";
          targetUser = "deploy";
          allowLocalDeployment = true;
          tags = [ ] ++ deployTags;
        };

        # Sops
        myNixos.sops = {
          sopsFile = ./secrets/secrets.yaml;
          users.tyron.sopsSecretsFile = ./secrets/users/tyron.yaml;
        };

        # Config
        myNixos.users.tyron.homeManager = {
          enable = true;
          tags = [ ] ++ tags;
          extraImports = [
            self.modules.homeManager.legion_tyron
          ];
        };

        myNixos.ssh = {
          enable = mkForce true;
          fail2ban = mkForce true;
        };

        myNixos.storagebox = {
          enable = true;
          server = "u596626-sub3.your-storagebox.de";
          # Sub-accounts expose their own username as share, not "backup"
          share = "u596626-sub3";
          mountPoint = "/mnt/storagebox";
          user = "tyron";
          autoMount = true;
          idleTimeout = "600s";
        };

        hardware.facter.reportPath = ./facter.json;
        hardware.graphics.extraPackages = with pkgs; [
          intel-media-driver # ← iHD VA-API driver for the UHD 630
        ];
        system.stateVersion = "25.11";
      };
    };
}
