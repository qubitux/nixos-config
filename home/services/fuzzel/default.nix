# 组件：fuzzel（Wayland 轻量级应用启动器与 dmenu 菜单）
# 作用：提供快速搜索与启动桌面应用的弹窗菜单（niri Mod+D 居中唤起，Waybar 左上角与 USB 菜单锚定下拉唤起）。
# 配置：由 modules/desktop/niri.nix 引用，安装 fuzzel 并在 [main] 下自动注入与 Waybar 同步的昼夜柔和配色文件。
{ config, ... }:

let
  fuzzelThemePath = "${config.xdg.stateHome}/waybar/fuzzel-theme.ini";
in
{
  programs.fuzzel.enable = true;

  xdg.configFile."fuzzel/fuzzel.ini".text = ''
    [main]
    include=${fuzzelThemePath}
    ${builtins.readFile ./fuzzel.ini}
  '';
}
