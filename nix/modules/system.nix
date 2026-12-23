{
  lib,
  config,
  pkgs,
  ...
}:
# checks dependency of xterm (e.g)
# nix why-depends /run/current-system (which xterm) 
# or 
# nix-locate -w xterm

# TODO docker has not enough priviledges for idea
# TODO when closing intellij or postman, they are closing in some incorrect state that i have to kill background process via ps aux after closing the window

{
  system.stateVersion = "26.05";
  nixpkgs.config.allowUnfree = true; # allow unfree packages
  nixpkgs.config.permittedInsecurePackages = [
                "electron-39.8.10"
                 "openssl-1.1.1w" # sublimetext4 uses it still
                 "docker-28.5.2"

              ];



         
  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  boot.loader = {
    # DO NOT REMOVE
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };

    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
    };
  };

  services = {
    gvfs.enable = true;
    cron.enable = true;
    udisks2.enable = true; # automounting of the usb devices (helpful for zmk keyboard auto mount)
  };
  networking.firewall.allowedUDPPorts = [ 51820 ];

  environment.sessionVariables = rec {
    PATH = [
      "$HOME/rev/tools"
      "$ANDROID_HOME/build-tools/36.0.0"
    ];

    _JAVA_AWT_WM_NOREPARENTING = 1;

    # default apps
    TERMINAL = "kitty";
    BROWSER = "google-chrome-stable";
    ANDROID_DEBUG_KEYSTORE_PASS = "android";
  };
  services.avahi = {
  enable = true;
  nssmdns4 = true;
};

xdg.mime = {
  enable = true;
  defaultApplications = {
    "inode/directory" = [ "org.kde.dolphin.desktop" ];
  };
};

  ### SYSTEM PACKAGES ###
  programs = {
    # file manager
    xfconf.enable = true;
    xonsh.enable = true;
  };

  documentation.doc.enable = false;
  environment.systemPackages = with pkgs; [
    xmodmap # remaps fn keys
    xev # checks key presses on x server
    wev # checks key presses on wayland
    gvfs # provides smb backend
    kdePackages.dolphin

    udiskie # front-end for udisks2

    nh # nix os helper
    nix-index # files database for nix os

    pulseaudio # audio

    # general apps
    kitty
    google-chrome
  ];

  services.xserver.excludePackages = [ pkgs.xterm ];
}
