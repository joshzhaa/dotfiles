{ config, inputs, ... }: {

  flake.nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
    modules = with config.flake.nixosModules; [
      host-laptop
      host-laptop-hardware
    ];
  };

  flake.nixosModules.host-laptop =
    { pkgs, ... }:
    {
      imports = with config.flake.nixosModules; [
        headless-packages
        desktop-packages
        terminal-nixos
        locale
        sound
        sway
        nix
      ];

      environment.systemPackages = with pkgs; [ prismlauncher ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking = {
        hostName = "laptop";
        networkmanager.enable = true;
        nameservers = [ "1.1.1.1" ];
      };

      services.printing = {
        # Enable CUPS to print document
        enable = true;
        drivers = with pkgs; [
          cups-filters
          cups-browsed
        ];
      };
      # enabling automatic printer discovery
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      # Define a user account.
      users.users."ssol" = {
        isNormalUser = true;
        description = "ssol";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
        shell = pkgs.zsh;
      };

      programs.chromium.enable = true;

      fonts.packages = with pkgs.nerd-fonts; [
        jetbrains-mono
      ];

      system.stateVersion = "26.05";
    };
}
