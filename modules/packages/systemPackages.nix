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
    google-chrome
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
  # 允许运行未 patch 的第三方通用 Linux 动态链接二进制；
  # 注：Waybar C11 工具（~/.local/bin/waybar-*）由 Nix gcc-wrapper 编译自带 RUNPATH，
  # 其编译期依赖与运行时共享库 GC-root 均已收敛至 home/develop/waybar.nix，无需在此重复声明。
  programs.nix-ld.enable = true;
}
