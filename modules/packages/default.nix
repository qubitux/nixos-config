# 系统软件模块：系统包、zsh、npm、GnuPG。
{ ... }:

{
  imports = [
    ./systemPackages.nix
    ./gnupg.nix
    ./kitty.nix
    ./mihomo.nix
    ./easytier.nix
  ];
}
