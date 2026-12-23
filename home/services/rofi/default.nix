# 组件：rofi（原生 Wayland 应用启动器与 dmenu 菜单）
# 职责：仅安装 rofi 二进制软件包；配置文件（config.rasi / launcher.rasi）与分类脚本均由 ~/dotfiles/waybar/rofi 管理。
# 依赖：分类启动脚本 rofi-apps-cat 所需的 Lua 5.4 + luafilesystem（lua5.4）由 home/develop/lua.nix 提供。
{ pkgs, ... }:

{
  home.packages = [ pkgs.rofi ];
}
