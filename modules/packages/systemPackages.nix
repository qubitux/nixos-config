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
  programs.nix-ld = {
    enable = true;
    # 为家目录/跨平台原生二进制提供动态共享库并固定 Nix GC-root（防止 nix-collect-garbage 回收后失效）：
    # - ~/dotfiles/waybar/src 编译安装到 ~/.local/bin/ 的 waybar-calendar-panel（农历日历与多媒体控制面板）
    # - ~/dotfiles/waybar/src 编译安装到 ~/.local/bin/ 的 waybar-autohide（顶边悬停自动隐藏守护进程）
    libraries = with pkgs; [
      gtk3
      gtk-layer-shell
      glib
      cairo
      gdk-pixbuf
    ];
  };
}
