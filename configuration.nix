# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./boot.nix
      ./desktop.nix
      ./fingerprint.nix
      ./discord.nix
      ./neovim.nix
      ./voxtype.nix
      ./suspend-debug.nix
      ./windows-vm.nix
    ];

  networking.hostName = "phillip"; # Define your hostname.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  # enables a different setup: standalone wpa_supplicant management. It isn’t a master Wi-Fi
  # switch. NetworkManager handles Wi-Fi itself, so you should leave that line commented.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "ctrl:nocaps";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."lee" = {
    isNormalUser = true;
    description = "lee";
    # "input" lets DankMaterialShell use its evdev backend; without it DMS
    # logs a permissions warning and falls back to the sysfs backend.
    extraGroups = [ "networkmanager" "wheel" "input" ];
    shell = pkgs.fish;
    packages = with pkgs; [];
  };

  # Let the wheel group use sudo without a password prompt. This is the
  # declarative equivalent of adding NOPASSWD in visudo; hand edits to
  # /etc/sudoers are discarded on every activation, because NixOS regenerates
  # it from the Nix store.
  security.sudo.wheelNeedsPassword = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Flakes. Needed because voxtype is not in nixpkgs and is installed from
  # upstream's own flake; flake.lock pins it and its transitive inputs.
  # nix-command is the modern CLI (nix build / nix flake), which flakes assume.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # My user gets packages above too. Neat! Some scoping I should probs figure out.
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    git
    delta
    htop
    tmux
    firefox
    tailscale
    python314Packages.pip
    docker
    usbutils
    coreutils
    zip
    ast-grep
    openssl
    pciutils
    pcsc-tools
    libnotify
    just
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  programs.git.enable = true;
  programs.git.config = {
    core.pager = "delta";
    delta.side-by-side = true;
  };

  # Fish shell enabled
  programs.fish.enable = true;

  # List services that you want to enable:

  services.openssh.enable = true;
  services.resolved.enable = true;
  services.tailscale.enable = true;
  services.udisks2.enable = true;
  services.pcscd.enable = true;
  # Restore daemon access whenever the AU9540 re-enumerates, including after suspend.
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="058f", ATTR{idProduct}=="9540", GROUP="pcscd", MODE="0660"
  '';
  services.fwupd.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
