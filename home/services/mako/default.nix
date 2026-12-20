# 组件：mako（Wayland 桌面通知守护进程）
# 作用：接收并渲染系统与应用的桌面弹窗通知（如电池、音量、U 盘挂载、消息提醒等），支持点击交互与分组显示。
# 配置：由 modules/desktop/niri.nix 引用，安装 mako、链接同目录 config 至 ~/.config/mako/config，变更时自动执行 makoctl reload。
{ config, lib, ... }:

{
  services.mako.enable = true;

  xdg.configFile."mako/config" = {
    source = ./config;
    onChange =
      let
        makoctl =
          if config.services.mako.package != null
          then lib.getExe' config.services.mako.package "makoctl"
          else "makoctl";
      in
      "${makoctl} reload || true";
  };
}
