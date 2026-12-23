# niri 系统级配置：构建安装 niri、注册 Wayland 会话与 PAM 集成，
# 并引用 niri 配套的用户级桌面二进制模块（各模块仅安装二进制，所有配置与 systemd 服务由 ~/dotfiles 管理）。
{ ... }:

{
  # 构建并安装 niri（Wayland 合成器）。
  programs.niri.enable = true;

  # 引用 niri 依赖的用户级组件二进制（配置 ~/.config/niri/* 及各服务配置均由 ~/dotfiles/apply.sh 管理）。
  home-manager.users.xiaoqu = { ... }: {
    imports = [
      ../../home/services/fuzzel
      ../../home/services/mako
      ../../home/services/swayidle
      ../../home/services/swaylock
      ../../home/services/udiskie
      ../../home/services/xwayland-satellite.nix
    ];
  };
}
