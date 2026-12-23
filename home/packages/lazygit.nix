# lazygit 二进制软件包；配置文件 ~/.config/lazygit/config.yml 由 ~/dotfiles/lazygit 管理。
{ pkgs, ... }:

{
  home.packages = [ pkgs.lazygit ];
}
