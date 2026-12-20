# niri 配置：系统级构建并安装 niri，并通过 home-manager 从 GitHub 仓库拉取
# 配置文件到 ~/.config/niri，支持本地随时编辑并直接通过 git 同步更新。
# 配套用户级桌面组件由 home/services/ 下各模块自行安装与配置，此处仅做引用。
{ pkgs, ... }:

let
  # 请将此处替换为你自己的 niri 配置 GitHub 仓库地址（推荐使用 SSH 地址以便直接 git push）
  # 仓库根目录应包含 config.kdl（参考 home/packages/emacs.nix 与 neovim.nix 的结构）。
  niriRepoUrl = "git@github.com:qubitux/niri-config.git";
in
{
  # 构建并安装 niri（Wayland 合成器）。
  programs.niri.enable = true;

  # 引用 niri 依赖的用户级组件（安装与配置由各组件模块自行管理，niri 不负责下载），
  # 并在首次激活时从 GitHub 克隆可写的 niri 配置仓库到 ~/.config/niri。
  home-manager.users.xiaoqu = { config, lib, ... }: {
    imports = [
      ../../home/services/fuzzel
      ../../home/services/mako
      ../../home/services/swayidle
      ../../home/services/swaylock
      ../../home/services/udiskie
      ../../home/services/xwayland-satellite.nix
    ];

    home.activation.cloneNiriConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export PATH="${pkgs.netcat-openbsd}/bin:${pkgs.coreutils}/bin:/run/current-system/sw/bin:$PATH"
      NIRI_DIR="${config.home.homeDirectory}/.config/niri"
      REPO_URL="${niriRepoUrl}"
      SSH_KEY="${config.home.homeDirectory}/.ssh/id_rsa"

      # 配置 SSH 强制非交互式运行（参考 home/packages/emacs.nix 与 neovim.nix）
      export GIT_SSH_COMMAND="${pkgs.openssh}/bin/ssh -i $SSH_KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null -o BatchMode=yes"

      if [ ! -d "$NIRI_DIR/.git" ]; then
        echo "正在克隆 niri 配置仓库到 $NIRI_DIR ..."
        TMP_DIR="$(mktemp -d)"
        if ${pkgs.git}/bin/git clone "$REPO_URL" "$TMP_DIR"; then
          if [ -e "$NIRI_DIR" ]; then
            BACKUP_DIR="$NIRI_DIR.backup.$(date +%Y%m%d%H%M%S)"
            echo "检测到旧的 $NIRI_DIR（非 git 仓库），已备份至 $BACKUP_DIR ..."
            mv "$NIRI_DIR" "$BACKUP_DIR"
          fi
          mkdir -p "$(dirname "$NIRI_DIR")"
          mv "$TMP_DIR" "$NIRI_DIR"
        else
          rm -rf "$TMP_DIR"
          echo "警告：克隆 $REPO_URL 失败，已保留现有 $NIRI_DIR（请检查仓库地址、SSH 密钥或网络）。"
        fi
      else
        echo "检测到 $NIRI_DIR 已是 git 仓库，跳过克隆。"
      fi
    '';
  };
}
