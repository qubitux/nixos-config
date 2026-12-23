# 组件：swaylock（Wayland 锁屏工具）
# 职责：仅安装二进制软件包；配置 ~/.config/swaylock/config 由 ~/dotfiles 管理（PAM 由系统级 programs.niri.enable 提供）。
{ pkgs, ... }:

{
  home.packages = [ pkgs.swaylock ];
}
