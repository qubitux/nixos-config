# Zig 开发工具链与语言服务器（后端项目 · Doom Emacs eglot）
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    zig
    zls # Zig LSP 服务器
  ];
}
