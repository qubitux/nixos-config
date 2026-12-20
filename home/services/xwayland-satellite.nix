# 组件：xwayland-satellite（无根 XWayland 兼容桥接服务）
# 作用：为纯 Wayland 合成器 niri 提供 X11 应用运行支持，兼容仍依赖 XWayland 的传统桌面软件。
# 说明：无独立配置文件，由 modules/desktop/niri.nix 引用安装，niri 会在需要运行 X11 应用时按需自动拉起。
{ pkgs, ... }:

{
  home.packages = [ pkgs.xwayland-satellite ];
}
