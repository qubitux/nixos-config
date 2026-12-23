# neovim 与插件运行时依赖；~/.config/nvim 配置由 ~/dotfiles/nvim 管理。
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    neovim
    # ripgrep was installed by modules/packages/systemPackages.nix
    lua51Packages.lua
    # fd was installed by modules/packages/systemPackages.nix
    # C Compiler has been installed by home/develop/cpp.nix
  ];
}
