# Settings shared by every machine.
{ config, pkgs, ... }:

{
  imports = [
    ./desktop-hyprland.nix
    ./boot-minegrub.nix
    ./home-manager.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # Boot (bootloader is in boot-minegrub.nix)
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Networking: NetworkManager. Pick Wi-Fi from the network icon in the top bar
  # (Wayle), or run `nmtui` in a terminal.
  networking.networkmanager.enable = true;

  # Locale
  time.timeZone = "Europe/Oslo";
  i18n.defaultLocale = "en_US.UTF-8";
  services.xserver.xkb = {
    layout = "no";
    variant = "";
  };
  console.keyMap = "no";

  # Printing
  services.printing.enable = true;

  # Sound
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # User
  users.users."e" = {
    isNormalUser = true;
    description = "Emil Djupvik";
    extraGroups = [ "wheel" "networkmanager" "docker" ];
  };

  # Docker
  virtualisation.docker.enable = true;

  # Enable direnv so nix shells are loaded automatically
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  # Mosquitto MQTT broker
  services.mosquitto = {
    enable = true;
    listeners = [{
      address = "127.0.0.1";
      port = 1883;
      acl = [ "pattern readwrite #" ];
      omitPasswordAuth = true;
      settings.allow_anonymous = true;
    }];
  };

  # Programs
  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
    vim
    git
    google-chrome
    claude-code
    vscode
    terminator
    spotify
    prusa-slicer
    gh
    ansible
    docker
    ssh-copy-id
    mosquitto

    # Python packages must be bundled with the interpreter via withPackages;
    # listing python3Packages.foo here on its own isn't visible to `python3`.
    (python3.withPackages (p: with p; [
      pip
      ipython
      numpy
    ]))
    uv
  ];

  # Lets prebuilt binaries run on NixOS, e.g. pip/uv wheels with compiled code
  # (numpy, pandas, torch, ...) and the Python builds uv downloads.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++
      zlib
      openssl
      libffi
      glib
      libGL
    ];
  };
}
