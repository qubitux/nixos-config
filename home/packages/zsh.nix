# zsh 配套二进制工具（系统级 programs.zsh.enable 保留在 modules/base.nix）。
# ~/.zshrc、starship.toml 与 sheldon 插件配置均由 ~/dotfiles/zsh 管理。
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    starship
    sheldon
  ];
}
