# 组件：swaybg（Wayland 桌面壁纸守护进程）
# 作用：在 Wayland 图形会话启动后为桌面渲染并保持背景壁纸（默认读取 ~/Pictures/wallpaper.jpg，fill 填充模式）。
# 说明：无独立配置文件，通过命令行参数控制，以 systemd 用户服务随 graphical-session.target 启动。
{ config, pkgs, lib, ... }:

let
  wallpaper = "${config.home.homeDirectory}/Pictures/wallpaper.jpg";
in
{
  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper daemon for Wayland";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Install.WantedBy = [ "graphical-session.target" ];
    Service = {
      ExecStart = "${lib.getExe pkgs.swaybg} --image ${wallpaper} --mode fill";
      Restart = "on-failure";
    };
  };
}
