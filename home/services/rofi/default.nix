# 组件：rofi（原生 Wayland 应用启动器与 dmenu 菜单，v2.1+ 内置 Wayland layer-shell 支持）
# 作用：承接 Waybar 左上角应用启动器，支持左侧软件分类栏、鼠标滚轮流畅滚动、细滚动条、单击即启动与点击外部任意处关闭。
# 配置：由 home/default.nix 引用，安装 rofi 与独立 rofi-lua 运行时，并原样链接 launcher.rasi 与单文件分类脚本 rofi-apps-cat.lua。
{ config, pkgs, ... }:

let
  rofiThemePath = "${config.xdg.stateHome}/waybar/rofi-theme.rasi";
  luaEnv = pkgs.lua5_4.withPackages (ps: [ ps.luafilesystem ]);
  # 暴露独立命令名 rofi-lua，避免与 home/packages/neovim.nix 的 lua51Packages.lua 发生 bin/lua 冲突
  rofiLua = pkgs.runCommand "rofi-lua" { } ''
    mkdir -p "$out/bin"
    ln -s "${luaEnv}/bin/lua" "$out/bin/rofi-lua"
  '';
in
{
  home.packages = [
    pkgs.rofi
    rofiLua
  ];

  xdg.configFile = {
    "rofi/config.rasi".text = ''
      ${builtins.replaceStrings [ "@ROFI_THEME_PATH@" ] [ rofiThemePath ] (builtins.readFile ./config.rasi)}
    '';
    "rofi/launcher.rasi".source = ./launcher.rasi;
    "rofi/scripts/rofi-apps-cat.lua" = {
      source = ./scripts/rofi-apps-cat.lua;
      executable = true;
    };
  };
}
