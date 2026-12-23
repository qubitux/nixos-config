# 组件：swayidle（Wayland 空闲事件管理守护进程）
# 职责：仅安装二进制软件包；配置 ~/.config/swayidle/config 与 systemd 用户服务由 ~/dotfiles 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.swayidle ];
}
