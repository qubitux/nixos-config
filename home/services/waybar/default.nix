# 组件：waybar（Wayland 顶部状态栏）
# 职责：仅安装 waybar 二进制软件包；配置文件、主题、脚本、C11 源码与 systemd 用户服务均由 ~/dotfiles/waybar 管理。
# 说明：C11 辅助工具（waybar-calendar-panel / waybar-autohide）的编译环境在 flake.nix（devShells.waybar），
#       运行时动态库与 GC-root 由 modules/packages/systemPackages.nix 的 programs.nix-ld.libraries 统一提供。
{ pkgs, ... }:

{
  home.packages = [ pkgs.waybar ];
}
