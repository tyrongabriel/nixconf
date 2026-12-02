{ self, ... }:
{
  flake.modules.nixos.host_yoga =
    { lib, pkgs, ... }:
    with lib;
    {
      #system = "x86_64-linux";
      #specialArgs = { inherit inputs; };
      imports = with self.modules.nixos; [
        core
        desktop
        user_tyron
        user_deploy
      ];
      config = {
        environment.systemPackages = with pkgs; [
          qemu_kvm
          OVMF
          virt-manager
          swtpm # only if testing TPM
          virtiofsd # optional shared folders
        ];

        users.users.tyron.extraGroups = [ "libvirtd" ];
        virtualisation.libvirtd.enable = true;

        networking.hostName = "yoga";
        deployment = {
          targetHost = "yoga.netbird.cloud";
          targetUser = "deploy";
          # sshOptions = [
          #   "-i"
          #   "/home/tyron/.ssh/id_ed25519"
          # ];
          allowLocalDeployment = true;
          tags = [
            "dev"
            "desktop"
          ];
        };
        time.timeZone = lib.mkDefault "Europe/Vienna";

        # Sops
        myNixos.sops = {
          sopsFile = ./secrets/secrets.yaml;
          users.tyron.sopsSecretsFile = ./secrets/users/tyron.yaml;
        };

        # Config
        myNixos.users.tyron.homeManager = {
          enable = true;
          tags = [
            "dev"
            "desktop"
          ];
          extraImports = [
            self.modules.homeManager.yoga_tyron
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
        system.stateVersion = "26.05";
      };
    };
}
