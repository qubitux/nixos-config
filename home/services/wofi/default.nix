# 组件：wofi（Wayland GTK 应用启动器与 dmenu 菜单）
# 作用：提供应用搜索启动器，并作为 dmenu 弹窗后端供 waybar 电源菜单（power.sh）与 U 盘选择菜单（usb.sh）调用。
# 配置：由 home/default.nix 引用，安装 wofi 并链接同目录 config 与 style.css 至 ~/.config/wofi/。
{ ... }:

{
  programs.wofi = {
    enable = true;
    style = ./style.css;
  };

  xdg.configFile."wofi/config".source = ./config;
}
