# 组件：gammastep（Wayland 屏幕色温调节守护进程）
# 作用：根据昼夜时间自动平滑调整屏幕色温与亮度，减少夜间蓝光以护眼。
# 配置：由 home/default.nix 引用，安装 gammastep、链接同目录 config.ini 至 ~/.config/gammastep/config.ini，
#       并以 systemd 用户服务随 graphical-session.target 启动。
{ pkgs, lib, ... }:

{
  home.packages = [ pkgs.gammastep ];

  xdg.configFile."gammastep/config.ini".source = ./config.ini;

  systemd.user.services.gammastep = {
    Unit = {
      Description = "Color temperature adjustment tool for Wayland";
      Documentation = "man:gammastep(1)";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      X-Restart-Triggers = [ "${./config.ini}" ];
    };

    Service = {
      ExecStart = "${lib.getExe pkgs.gammastep}";
      Restart = "on-failure";
      RestartSec = 3;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
