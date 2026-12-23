# 组件：mako（Wayland 桌面通知守护进程）
# 职责：仅安装二进制软件包；配置 ~/.config/mako/config 与 systemd 用户服务由 ~/dotfiles 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.mako ];
}
