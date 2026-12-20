# Shell / Bash 静态检查与语言服务器（后端项目 · Doom Emacs eglot）
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bash-language-server # Bash / Sh LSP 服务器
    shellcheck           # Doom :lang sh 静态检查与 bash-language-server 诊断依赖
  ];
}
