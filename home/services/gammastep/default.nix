# 组件：gammastep（Wayland 屏幕色温调节守护进程）
# 职责：仅安装二进制软件包；配置 ~/.config/gammastep/config.ini 与 systemd 用户服务由 ~/dotfiles 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.gammastep ];
}
