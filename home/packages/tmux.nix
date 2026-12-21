{ pkgs, lib, ... }:

{
  programs.tmux = {
    enable = true;
    keyMode = "vi";        # 复制模式使用 vi 键位
    terminal = "tmux-256color";
    extraConfig = ''
      # 允许 Kitty Graphics Protocol 等终端图形协议转义序列透传
      set -g allow-passthrough on
      set -ga update-environment TERM
      set -ga update-environment TERM_PROGRAM
      set -ga update-environment KITTY_WINDOW_ID
      set -g mouse on
      set -g history-limit 10000
    '';
    #plugins = [ with pkgs; [
    #  vim-tmux-navigator
    #  tmux-yank
    #] ];
  };
}
