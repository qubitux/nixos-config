{ pkgs, config, lib, ... }:
{
	programs.emacs ={
		enable = true;
	};

  # Org-mode LaTeX 公式预览（支持中文 XeLaTeX + dvisvgm）与 kitty-graphics.el 终端图片渲染依赖
  home.packages = with pkgs; [
    imagemagick # 提供 magick / identify，供 kitty-graphics.el 探测图片尺寸与格式转换
    librsvg     # 提供 rsvg-convert，将 dvisvgm 生成的 SVG 公式高速转为 PNG 供 Kitty 协议显示
    graphviz    # 提供 dot，供 org-roam 知识图谱生成
    symbola     # Emacs Unicode 回退字体，消除 doom doctor 缺字告警
    (texlive.combine {
      inherit (texlive)
        scheme-basic                # TeX Live 最小基础运行环境与核心宏包
        amsmath                     # AMS 数学公式环境（支持 \begin{bmatrix}、\text{}、\underbrace 等）
        amsfonts                    # AMS 数学字体与符号宏包（内含 amssymb，支持 \mathbf、\mathcal、\odot、\neq 等）
        mathtools                   # amsmath 增强扩展包，补全复杂公式排版能力
        dvisvgm                     # 将 XeLaTeX 编译出的 .xdv 转为高精度矢量 .svg 图像
        dvipng                      # 将传统 .dvi 转为 .png，作为 Org 预览与 kitty-graphics.el 的备用工具
        xetex                       # 提供 xelatex 引擎，原生支持 UTF-8 与系统 TrueType/OpenType 字体
        xecjk                       # XeLaTeX 中文排版宏包，用于正确渲染公式中的 \text{中文}
        ctex                        # 中文 LaTeX 宏集与字体预设，兼顾后续 Org 导出中文 PDF
        fontspec                    # 系统字体加载宏包（xeCJK 依赖它调用系统 Noto Serif CJK SC 等字体）
        standalone                  # 独立公式片段编译与紧凑边界裁剪支持
        preview                     # 提取 LaTeX 数学片段精确边界框（bounding box）
        ulem                        # 下划线与删除线宏包（Org-mode 默认 LaTeX 导言区必载）
        hyperref                    # 超链接支持宏包（Org-mode 默认 LaTeX 导言区必载）
        wrapfig                     # 图文环绕宏包（Org-mode 默认 LaTeX 导言区必载）
        capt-of                     # 非浮动体标题宏包（Org-mode 默认 LaTeX 导言区必载）
        xcolor                      # 颜色宏包，用于将公式前景色设为 Gruvbox #ebdbb2
        l3packages                  # LaTeX3 常用宏包集合（fontspec / xeCJK 依赖）
        l3kernel                    # LaTeX3 核心内核（现代宏包底层运行依赖）
        collection-fontsrecommended # 常用 LaTeX 数学与拉丁字体集合，防止缺字报错
        ;
    })
  ];
  home.activation.cloneEmacsConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${pkgs.netcat-openbsd}/bin:$PATH"
    BRANCH="doom"
    EMACS_DIR="$HOME/.config/doom"
    REPO_URL="git@github.com:qubitux/MyEmacs.git"
    SSH_KEY="${config.home.homeDirectory}/.ssh/id_rsa"

    # 核心修复：配置 SSH 强制非交互式运行
    export GIT_SSH_COMMAND="${pkgs.openssh}/bin/ssh -i $SSH_KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null -o BatchMode=yes"

    if [ ! -d "$EMACS_DIR" ]; then
      echo "正在克隆 Emacs 配置仓库到 $EMACS_DIR ..."
      ${pkgs.git}/bin/git clone -b "$BRANCH" "$REPO_URL" "$EMACS_DIR"
    else
      echo "检测到 $EMACS_DIR 已存在，跳过克隆。"
    fi
  '';
}
