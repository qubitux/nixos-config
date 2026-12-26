# home-manager 模块汇总：home/ 下的每个 *.nix 都是一个 home-manager 模块。
{ ... }:

{
  imports = [
    ./packages/lazygit.nix
    ./packages/neovim.nix
    ./packages/emacs.nix
    ./packages/zsh.nix
    ./packages/pnpm.nix
    ./packages/antigravity-cli.nix
    ./packages/codex.nix
    ./packages/cc-switch.nix
    ./packages/tmux.nix
    ./packages/hugo.nix
    ./packages/chezmoi.nix
    ./packages/starship.nix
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
    ./develop/lua.nix
    ./develop/waybar.nix
    # user services
    ./services/swaybg.nix
    ./services/waybar
    ./services/rofi
    ./services/gammastep
    # 注：niri 配套组件（fuzzel/mako/swayidle/swaylock/udiskie/xwayland-satellite）
    # 由 modules/desktop/niri.nix 通过 home-manager.users.xiaoqu.imports 引用。
    # internationality
    ./i18n.nix
  ];
}
