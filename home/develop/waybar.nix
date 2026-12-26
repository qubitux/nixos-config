# Waybar 依赖环境模块化配置（编译期 C11 库 + 运行时模块/脚本工具）
#
# 职责边界：
# - Waybar 本体二进制：由 home/services/waybar/default.nix 提供（pkgs.waybar）
# - C11 编译器与构建工具（gcc / gnumake）：由 home/develop/cpp.nix 提供
# - Rofi 分类启动器（rofi + lua5.4 + luafilesystem）：由 home/services/rofi 与 home/develop/lua.nix 提供
# - 其余 Niri/Wayland 桌面守护组件（fuzzel / mako / swaybg / swayidle / swaylock / gammastep / udiskie）：
#   由 home/services/* 与 modules/desktop/niri.nix 提供
# - 本文件集中管理：
#   1) ~/dotfiles/waybar/src 中 3 个 C11 辅助工具的编译库与 PKG_CONFIG_PATH：
#      - waybar-calendar-panel（农历日历与 MPRIS 媒体控制面板）
#      - waybar-autohide（顶边 2px 悬停自动隐藏守护进程）
#      - waybar-tray-panel（系统托盘 SNI 溢出下拉面板）
#   2) Waybar 配置与脚本调用的运行时 CLI/GUI 工具
{ lib, pkgs, ... }:

let
  # ---- 1. Waybar C11 辅助工具直接依赖库 ----
  # 对应 ~/dotfiles/waybar/src/Makefile 中的：
  #   PKGS := gtk+-3.0 gtk-layer-shell-0 gio-unix-2.0
  # 以及源码直接 #include 的头文件（gtk/gtk.h、gdk/gdk.h、gtk-layer-shell.h、
  # gio/gio.h、glib-unix.h、cairo.h、gdk-pixbuf/gdk-pixbuf.h）。
  waybarDirectLibs = with pkgs; [
    gtk3            # GTK+ 3 GUI 框架（提供 gtk+-3.0 / gdk-3.0）
    gtk-layer-shell # Wayland wlr-layer-shell 协议封装（提供 gtk-layer-shell-0，用于顶边触发条与浮层面板）
    glib            # GLib / GIO / D-Bus 基础库（提供 gio-unix-2.0，供 MPRIS 媒体与 SNI 托盘通信）
    cairo           # 2D 矢量绘图库（用于日历与托盘面板自定义绘制）
    gdk-pixbuf      # 图像解码与缩放库（用于托盘图标与专辑封面渲染）
  ];

  # 展开全部传递依赖闭包（包含 pango、harfbuzz、at-spi2-core、wayland、x11、zlib 等），
  # 确保 pkg-config 解析 gtk+-3.0 的 Requires / Requires.private 时无缺失 .pc 文件。
  waybarLibClosure = lib.unique (lib.closePropagation waybarDirectLibs);

  # 聚合全部传递依赖 .dev 输出中的 pkg-config 元数据到单一轻量目录：
  # - 避免把 50+ 个 /nix/store 路径直接拼进冗长的 PKG_CONFIG_PATH；
  # - 不将其放入 home.packages，避免把大量 .so 符号链接进 ~/.nix-profile/lib 造成冲突或干扰 GTK_PATH；
  # - postBuild 显式引用全部运行时 lib 输出路径，将其固定为 Home Manager GC-root，
  #   防止 nix-collect-garbage 回收 ~/.local/bin/waybar-* 所链接的动态库（RUNPATH）。
  waybarPkgConfigEnv = pkgs.buildEnv {
    name = "waybar-c11-pkgconfig-env";
    paths = map lib.getDev waybarLibClosure;
    pathsToLink = [
      "/lib/pkgconfig"
      "/share/pkgconfig"
    ];
    ignoreCollisions = true;
    postBuild = ''
      mkdir -p "$out/nix-support"
      cat > "$out/nix-support/runtime-libs" <<'EOF'
      ${lib.concatMapStringsSep "\n" (p: p.lib or p.out or p) waybarLibClosure}
      EOF
    '';
  };
in
{
  # 暴露 Waybar C11 编译所需的 pkg-config 搜索路径给用户会话（写入 hm-session-vars.sh），
  # 使 `chezmoi apply` 中的 10-desktop-check.sh 及手动 `make -C ~/dotfiles/waybar/src install`
  # 无需额外进入 `nix develop` 即可直接通过 pkg-config 找到 gtk+-3.0 / gtk-layer-shell-0 / gio-unix-2.0。
  home.sessionSearchVariables = {
    PKG_CONFIG_PATH = [
      "${waybarPkgConfigEnv}/lib/pkgconfig"
      "${waybarPkgConfigEnv}/share/pkgconfig"
    ];
  };

  home.packages = with pkgs; [
    # ---- C11 编译工具依赖 ----
    # （cc / gcc / make 已由 home/develop/cpp.nix 提供）
    pkg-config           # Makefile 与 chezmoi 钩子查询 GTK3 / gtk-layer-shell / gio-unix 编译链接参数

    # ---- Waybar 内置模块与脚本运行时依赖 ----
    brightnessctl        # backlight 模块：滚轮/点击调节屏幕背光亮度
    playerctl            # mpris 模块：播放/暂停、切歌与媒体音量控制
    wireplumber          # pulseaudio 模块：通过 wpctl 控制音频输出静音与音量
    networkmanagerapplet # network 模块：点击打开 nm-connection-editor 图形化网络配置
    blueman              # 蓝牙脚本与 chezmoi 依赖检测：提供 blueman-manager 蓝牙管理界面
    libnotify            # 桌面脚本通知：提供 notify-send（theme.sh / usb.sh / launcher.sh）
    xdg-utils            # 默认应用打开：提供 xdg-open（时钟右键 Google Calendar、usb.sh 打开 U 盘目录）
  ];
}
