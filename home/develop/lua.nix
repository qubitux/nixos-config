# Lua 5.4 开发与脚本运行时（含 luafilesystem 扩展）
#
# 使用方模块说明：
# - home/services/rofi（~/dotfiles/waybar/rofi/scripts/rofi-apps-cat）：
#   通过 `lua5.4` + `lfs`（luafilesystem）扫描 .desktop 应用并驱动 Rofi 分类应用启动器。
#
# 说明：
# - 为避免与 home/packages/neovim.nix 安装的 Lua 5.1（bin/lua、bin/luac）发生路径冲突，
#   这里以标准跨发行版命令名 `lua5.4` / `luac5.4` 暴露可执行文件。
{ pkgs, ... }:

let
  lua54Env = pkgs.lua5_4.withPackages (ps: [
    ps.luafilesystem # 供 Rofi 分类启动器（rofi-apps-cat.lua）遍历目录与解析符号链接
  ]);

  lua54Bins = pkgs.runCommand "lua5.4-env" { } ''
    mkdir -p "$out/bin"
    ln -s "${lua54Env}/bin/lua"  "$out/bin/lua5.4"
    ln -s "${lua54Env}/bin/luac" "$out/bin/luac5.4"
  '';
in
{
  home.packages = [ lua54Bins ];
}
