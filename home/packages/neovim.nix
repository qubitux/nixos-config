# neovim 配置：home-manager 管理。
# 从 quhongbin/MyLazyVim 拉取配置，链接到 ~/.config/nvim。
{ pkgs, config, lib, ... }:

{
  # lazyvim needed modules
  home.packages = with pkgs; [
    neovim
    # ripgrepwas installed by modules/packages/systemPackages.nix
    lua51Packages.lua
    # fd# was installed by modules/packages/systemPackages.nix

    # C Compiler has been installed by another nix file home/develop/cpp.nix
    # curl # was installed by modules/packages/systemPackages.nix
  ];

  # lazyvim configuration from my github
  home.activation.cloneLazyvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="/run/current-system/sw/bin:$PATH"
    NEOVIM_DIR="$HOME/.config/nvim"
    REPO_URL="git@github.com:qubitux/MyLazyVim.git"
    SSH_KEY="${config.home.homeDirectory}/.ssh/id_rsa"

    # 核心修复：配置 SSH 强制非交互式运行
    export GIT_SSH_COMMAND="${pkgs.openssh}/bin/ssh -i $SSH_KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null -o BatchMode=yes"

    if [ ! -d "$NEOVIM_DIR" ]; then
      echo "正在克隆 Lazyvim 配置仓库到 $NEOVIM_DIR ..."
      ${pkgs.git}/bin/git clone "$REPO_URL" "$NEOVIM_DIR"
    else
      echo "检测到 $NEOVIM_DIR 已存在，跳过克隆。"
    fi
  '';
}
