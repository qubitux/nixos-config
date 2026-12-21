# 组件：rofi（原生 Wayland 应用启动器与 dmenu 菜单，v2.1+ 内置 Wayland layer-shell 支持）
# 作用：承接 Waybar 左上角应用启动器，支持鼠标滚轮逐行流畅滚动、细滚动条、单击即启动与点击外部任意处关闭。
# 配置：由 home/default.nix 引用，安装 rofi 并生成 ~/.config/rofi/config.rasi（与 Waybar 共享昼夜柔和毛玻璃主题）。
{ config, pkgs, ... }:

let
  rofiThemePath = "${config.xdg.stateHome}/waybar/rofi-theme.rasi";
in
{
  home.packages = [ pkgs.rofi ];

  xdg.configFile."rofi/config.rasi".text = ''
    ${builtins.replaceStrings [ "@ROFI_THEME_PATH@" ] [ rofiThemePath ] (builtins.readFile ./config.rasi)}
  '';
}
