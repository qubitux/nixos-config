# 组件：swaybg（Wayland 桌面壁纸守护进程）
# 职责：仅安装二进制软件包；systemd 用户服务由 ~/dotfiles/swaybg 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.swaybg ];
}
