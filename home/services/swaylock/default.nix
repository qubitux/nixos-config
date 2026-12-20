# 组件：swaylock（Wayland 锁屏工具）
# 作用：锁定当前图形会话并验证用户密码，可由 niri 快捷键（Super+Alt+L）、waybar 电源菜单或 swayidle 空闲策略触发。
# 配置：由 modules/desktop/niri.nix 引用，链接同目录 config 至 ~/.config/swaylock/config（PAM 认证由系统级 programs.niri.enable 提供）。
{ ... }:

{
  programs.swaylock.enable = true;

  xdg.configFile."swaylock/config".source = ./config;
}
