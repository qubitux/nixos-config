# 组件：swayidle（Wayland 空闲事件管理守护进程）
# 作用：监听用户键鼠空闲与系统休眠事件，按策略自动执行锁屏（swaylock）、息屏/亮屏（niri）等节能与安全操作。
# 配置：由 modules/desktop/niri.nix 引用，链接同目录 config 至 ~/.config/swayidle/config，并以 systemd 用户服务随图形会话启动。
{ config, pkgs, lib, ... }:

{
  home.packages = [ pkgs.swayidle ];

  xdg.configFile."swayidle/config".source = ./config;

  systemd.user.services.swayidle = {
    Unit = {
      Description = "Idle manager for Wayland";
      Documentation = "man:swayidle(1)";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      Type = "simple";
      Restart = "on-failure";
      # 重启 swayidle 时保持已拉起的锁屏进程存活，避免合成器卡在锁屏状态。
      KillMode = "process";
      # 让 config 中的 swaylock / niri 等命令能在用户与系统 PATH 中被找到。
      Environment = [
        "PATH=${config.home.homeDirectory}/.nix-profile/bin:/run/current-system/sw/bin:${lib.makeBinPath [ pkgs.bash ]}"
      ];
      ExecStart = "${lib.getExe pkgs.swayidle} -w";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
