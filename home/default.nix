# home-manager 模块汇总：home/ 下的每个 *.nix 都是一个 home-manager 模块。
{ ... }:

{
  imports = [
    ./packages/lazygit.nix
    ./packages/neovim.nix
    ./packages/emacs.nix
    ./packages/zsh.nix
    ./packages/pnpm.nix
    ./packages/clash-verge-rev.nix
    ./packages/antigravity-cli.nix
    ./packages/codex.nix
    ./packages/cc-switch.nix
    # user develop tools
    ./develop/cpp.nix
    ./develop/go.nix
    ./develop/haskell.nix
    ./develop/nix.nix
    ./develop/rust.nix
    ./develop/python.nix
    ./develop/nodejs.nix
    ./develop/zig.nix
    ./develop/shell.nix
    # user services
    ./services/swaybg.nix
    ./services/waybar.nix
    ./services/wofi.nix
    ./services/mako.nix
    ./services/emacs.nix
    # internationality
    ./i18n.nix
  ];
}
