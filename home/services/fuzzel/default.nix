# 组件：fuzzel（Wayland 轻量级应用启动器）
# 作用：提供快速搜索与启动桌面应用的弹窗菜单，由 niri 绑定快捷键（Mod+D）唤起。
# 配置：由 modules/desktop/niri.nix 引用，安装 fuzzel 并链接同目录下的 fuzzel.ini 至 ~/.config/fuzzel/fuzzel.ini。
{ ... }:

{
  programs.fuzzel.enable = true;

  xdg.configFile."fuzzel/fuzzel.ini".source = ./fuzzel.ini;
}
