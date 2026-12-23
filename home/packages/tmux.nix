# tmux 二进制软件包；配置文件 ~/.config/tmux/tmux.conf 由 ~/dotfiles/tmux 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.tmux ];
}
