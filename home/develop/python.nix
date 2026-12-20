{ config, pkgs, ... }:

{
  home.packages = [
    pkgs.basedpyright # Python 类型检查与智能补全 LSP（配合 Doom Emacs eglot，优先使用）
    pkgs.ruff         # Python 高速 Linter / 格式化 LSP
    (pkgs.python3.withPackages (ps: with ps; [
      torch
      torchvision
      numpy
      python-lsp-server # 备用 Python LSP（eglot 回退项）
      pytest            # Doom :lang python 测试运行器依赖
      # jupyterlab
      # ipykernel
      # 如果你之前在配 Jupyter LSP 自动补全，也可以顺手加上：
      # python-lsp-server
      # jupyterlab-lsp
    ]))
  ];
}
