{ lib, pkgs, config, ... }:
{
# multiple version manager. even if home/packages/pnpm.nix has a nodejs
  home.packages = with pkgs; [
    fnm
    # 前端项目 LSP 服务器（配合 Doom Emacs lsp-mode）
    typescript
    typescript-language-server     # JS / TS / JSX / TSX LSP
    vscode-langservers-extracted   # HTML / CSS / SCSS / JSON / ESLint LSP
  ];
  # 如果用 zsh，取消下面两行注释：
   programs.zsh.initContent = ''
     eval "$(fnm env --use-on-cd)"
   '';
  # 在激活阶段自动安装 Node.js
  home.activation.installNodeViaFnm = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export FNM_DIR="${config.home.homeDirectory}/.local/share/fnm"

    if [ ! -d "$FNM_DIR/node-versions" ] || [ -z "$(ls -A "$FNM_DIR/node-versions" 2>/dev/null)" ]; then
      echo "Install Node.js LTS... by fnm"
      $DRY_RUN_CMD ${pkgs.fnm}/bin/fnm install --lts
      $DRY_RUN_CMD ${pkgs.fnm}/bin/fnm default lts-latest
    else
      echo "检测到 fnm 已安装 Node.js，跳过自动安装。"
    fi
  '';
}
