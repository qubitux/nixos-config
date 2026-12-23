# 组件：fuzzel（Wayland 轻量级应用启动器与 dmenu 菜单）
# 职责：仅安装二进制软件包；配置文件 ~/.config/fuzzel/fuzzel.ini 由 ~/dotfiles 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.fuzzel ];
}
