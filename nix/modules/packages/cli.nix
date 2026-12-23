{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:

{
  # newest upstream claude-code, not whatever nixos-26.05 happens to ship
  # bump with: just claude
  nixpkgs.overlays = [
    (self: super: {
      # pkgs = super, otherwise pkgs.claude-code inside the file resolves back
      # to this overlay's own output and recurses infinitely
      claude-code = super.callPackage ../../custom/claude-code/default.nix { pkgs = super; };
    })
  ];

  environment.systemPackages = with pkgs; [
    git
    just
    stow

    wget
    curl
    busybox

    eza # ls
    bat # cat 
    ripgrep # faster grep


    # terminal navigation
    yazi
    zoxide # cd
    fzf # fuzzy finder
    tree

    # file management utils
    p7zip # 7z
    unzip
    unrar

    # system info
    lshw
    inxi

    # extra tools
    yt-dlp # audio and video downloader
    claude-code
  ];
}
