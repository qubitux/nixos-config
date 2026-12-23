# 组件：udiskie（可移动存储设备自动挂载守护进程）
# 职责：仅安装二进制软件包；配置 ~/.config/udiskie/config.yml 与 systemd 用户服务由 ~/dotfiles 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.udiskie ];
}
