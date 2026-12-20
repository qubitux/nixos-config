# 组件：udiskie（可移动存储设备自动挂载守护进程）
# 作用：监听 U 盘、移动硬盘等热插拔设备，自动完成挂载并通过 mako 发送通知，配合 waybar/scripts/usb.sh 快速打开挂载目录。
# 配置：由 modules/desktop/niri.nix 引用，启用用户级守护进程并链接同目录 config.yml 至 ~/.config/udiskie/config.yml（依赖系统级 udisks2）。
{ pkgs, lib, ... }:

{
  home.packages = [ pkgs.udiskie ];

  services.udiskie = {
    enable = true;
    # waybar 当前未启用系统托盘模块（已通过 scripts/usb.sh 显示挂载状态），
    # 设为 never 避免 systemd 单元强依赖 tray.target 而无法启动。
    tray = "never";
  };

  xdg.configFile."udiskie/config.yml".source = lib.mkForce ./config.yml;
}
