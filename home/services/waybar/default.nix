# 组件：waybar（Wayland 顶部状态栏）
# 职责：仅安装 waybar 二进制软件包；配置文件、主题、脚本、C11 源码与 systemd 用户服务均由 ~/dotfiles/waybar 管理。
# 说明：C11 辅助工具（waybar-calendar-panel / waybar-autohide / waybar-tray-panel）的编译依赖库、
#       PKG_CONFIG_PATH、运行时库 GC-root 与 Waybar 运行时模块工具均模块化配置在 home/develop/waybar.nix。
{ pkgs, ... }:

{
  home.packages = [ pkgs.waybar ];
}
