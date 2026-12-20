# 系统级安装的软件包。
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim # 编辑器，避免无编辑器可用
    wget
    curl
    git
    kitty
    xwayland-satellite
    wl-clipboard
    brightnessctl         # waybar called for brightness screen
    playerctl             # waybar called for music
    google-chrome
    wireplumber 	  # waybar called for audio
    networkmanagerapplet  # waybar called for network
    pkg-config
    libnotify            # notify lib
    libtool
    unzip
    netcat-openbsd	# nc proxy
    ripgrep     # rg command
    fd          # find file command
    bat         # instead of cat,more highlight,line number etc
    fzf         # associate ctrl+r to find command fuzzy in history ; ctrl+t look for files fuzzy; alt+c look for directories fuzzy and enter
  ];
  environment.variables = {
    EDITOR = "vim";
    VISUAL = "vim";
  };
  programs.nix-ld.enable = true;
}
