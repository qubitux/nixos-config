# 组件：waybar（Wayland 顶部状态栏）
# 作用：显示应用启动入口、蓝牙、时钟/农历日历多媒体中心、媒体播放（mpris）、屏幕背光（仅 laptop）、U 盘、网络、内存、音量、昼夜渐变主题切换与电源菜单；
#       支持右键顶栏空白处弹出菜单切换自动隐藏（鼠标抵住屏幕最上方后浮出显示）。
# 配置：由 home/default.nix 引用，生成 ~/.config/waybar/config 与 config-autohide.json、style.css，编译安装原生 C11 面板与自动隐藏守护进程。
# 昼夜切换：复用 ~/.config/gammastep/config.ini 的经纬度自动切换 Catppuccin Latte（白天）/ Mocha（夜晚）半透明渐变毛玻璃主题，
#           同时支持点击右侧太阳/月亮图标手动一键切换（右键恢复自动）。
{ config, pkgs, lib, host, ... }:

let
  isLaptop = host == "laptop";
  # backlight（屏幕背光）只属于 laptop；VMware 虚拟机无物理背光。
  modulesRight = (lib.optionals isLaptop [ "backlight" ])
    ++ [ "custom/usb" "network" "memory" "pulseaudio" "custom/theme" "custom/power" ];

  themeStateDir = "${config.xdg.stateHome}/waybar";
  themeCssPath = "${themeStateDir}/theme.css";
  fuzzelThemePath = "${themeStateDir}/fuzzel-theme.ini";
  rofiThemePath = "${themeStateDir}/rofi-theme.rasi";
  powerMenuXmlPath = "${config.xdg.configHome}/waybar/power_menu.xml";
  barMenuXmlPath = "${config.xdg.configHome}/waybar/bar_menu.xml";
  barMenuAutohideXmlPath = "${config.xdg.configHome}/waybar/bar_menu_autohide.xml";
  clockMenuXmlPath = "${config.xdg.configHome}/waybar/clock_menu.xml";
  themeScriptPath = "${config.xdg.configHome}/waybar/scripts/theme.sh";
  autohideScriptPath = "${config.xdg.configHome}/waybar/scripts/autohide.sh";

  themeServicePath = lib.makeBinPath [
    pkgs.bash
    pkgs.coreutils
    pkgs.gawk
    pkgs.diffutils
    pkgs.procps
    pkgs.gammastep
  ];

  # 原生 C11 编译（GTK3 + gtk-layer-shell）：彻底替代 Python，冷启动 ~15-25ms，可通过 calendar-panel.conf 切换 cold/resident 模式
  waybarNativeTools = pkgs.stdenv.mkDerivation {
    pname = "waybar-native-tools";
    version = "1.0.0";
    src = ./src;
    nativeBuildInputs = [ pkgs.pkg-config ];
    buildInputs = [
      pkgs.gtk3
      pkgs.gtk-layer-shell
      pkgs.glib
      pkgs.cairo
      pkgs.gdk-pixbuf
    ];
    buildPhase = ''
      CFLAGS="-std=c11 -O2 -Wall -Wextra $(pkg-config --cflags gtk+-3.0 gtk-layer-shell-0 gio-unix-2.0)"
      LIBS="$(pkg-config --libs gtk+-3.0 gtk-layer-shell-0 gio-unix-2.0) -lm"
      $CC $CFLAGS -o waybar-calendar-panel calendar-panel.c $LIBS
      $CC $CFLAGS -o waybar-autohide waybar-autohide.c $LIBS
    '';
    installPhase = ''
      mkdir -p "$out/bin"
      install -m 755 waybar-calendar-panel "$out/bin/waybar-calendar-panel"
      install -m 755 waybar-autohide "$out/bin/waybar-autohide"
    '';
  };

  # 空白区右键菜单透明占位（配合 bar 级 expand-left / expand-right 填满整个左右空白区；
  # 常驻态与自动隐藏态各自绑定对应状态菜单 XML，清晰标示当前已激活模式）
  mkBarSpacerModule = menuFile: {
    format = " ";
    expand = true;
    tooltip = false;
    menu = "on-click-right";
    "menu-file" = menuFile;
    "menu-actions" = {
      "autohide-on" = "~/.config/waybar/scripts/autohide.sh --enable";
      "autohide-off" = "~/.config/waybar/scripts/autohide.sh --disable";
      "toggle-theme" = "~/.config/waybar/scripts/theme.sh --toggle";
      reload = "~/.config/waybar/scripts/autohide.sh --reload";
    };
  };
  barSpacerModule = mkBarSpacerModule barMenuXmlPath;
  autohideBarSpacerModule = mkBarSpacerModule barMenuAutohideXmlPath;

  baseBarConfig = {
    layer = "top";
    position = "top";
    height = 36;
    spacing = 6;
    "margin-top" = 6;
    "margin-left" = 8;
    "margin-right" = 8;
    # Waybar 0.16+ 栏级拉伸：让 modules-left/right 填满至居中模块之间的全部空白区，确保空白处右键菜单生效
    "expand-left" = true;
    "expand-right" = true;
    "fixed-center" = true;
    # 监听 style.css 及其 @import 的 theme.css，昼夜切换时无重启实时热重载样式
    reload_style_on_change = true;

    "modules-left" = [ "custom/apps" "custom/bluetooth" "custom/spacer-left" ];
    "modules-center" = [ "clock" "mpris" ];
    "modules-right" = [ "custom/spacer-right" ] ++ modulesRight;

    # 空白处右键菜单占位
    "custom/spacer-left" = barSpacerModule;
    "custom/spacer-right" = barSpacerModule;

    # 程序选择栏 (启动器)
    "custom/apps" = {
      format = "󰀻";
      tooltip = true;
      "tooltip-format" = "Application Launcher";
      "on-click" = "~/.config/waybar/scripts/launcher.sh";
    };

    # 蓝牙
    "custom/bluetooth" = {
      exec = "~/.config/waybar/scripts/bluetooth.sh";
      "return-type" = "json";
      interval = 15;
      format = "{}";
      "on-click" = "~/.config/waybar/scripts/bluetooth.sh --toggle";
      "on-click-right" = "blueman-manager";
    };

    # U 盘 / 可移动设备
    "custom/usb" = {
      exec = "~/.config/waybar/scripts/usb.sh";
      "return-type" = "json";
      interval = 10;
      format = "{}";
      "on-click" = "~/.config/waybar/scripts/usb.sh --menu";
    };

    # 网络
    network = {
      "format-wifi" = "󰤨  {essid} ({signalStrength}%)";
      "format-ethernet" = "󰈀  Wired";
      "format-disconnected" = "󰤭  Disconnected";
      "tooltip-format" = "{ifname}: {ipaddr}/{cidr}";
      "tooltip-format-wifi" = "Wi-Fi: {essid} ({signalStrength}%)\nInterface: {ifname}\nIP: {ipaddr}/{cidr}";
      "tooltip-format-ethernet" = "Ethernet: {ifname}\nIP: {ipaddr}/{cidr}";
      "tooltip-format-disconnected" = "Network: Disconnected";
      "on-click" = "nm-connection-editor";
    };

    # 内存
    memory = {
      interval = 5;
      "format" = "󰍛  {used:0.1f}/{total:0.1f} GiB";
      "tooltip-format" = "Memory Usage: {percentage}% ({used:0.1f}/{total:0.1f} GiB)";
    };

    # 音频 / 视频多媒体播放（MPRIS，自动跟随浏览器视频与音乐播放器）
    "mpris" = {
      "format" = "{player_icon}  {dynamic}";
      "format-paused" = "{status_icon}  <i>{dynamic}</i>";
      "player-icons" = {
        "default" = "󰎈";
        "chromium" = "";
        "chrome" = "";
        "google-chrome" = "";
        "firefox" = "";
        "spotify" = "";
        "elisa" = "󰝚";
        "mpv" = "";
        "vlc" = "󰕼";
      };
      "status-icons" = {
        "paused" = "󰏤";
        "playing" = "󰐊";
      };
      "dynamic-order" = [ "title" "artist" ];
      "dynamic-separator" = " - ";
      "title-len" = 28;
      "artist-len" = 18;
      "tooltip-format" = "{player} ({status})\n{title}\n{artist}\n{album}";
      "on-click" = "playerctl play-pause";
      "on-click-right" = "playerctl next";
      "on-click-middle" = "playerctl previous";
      "on-scroll-up" = "playerctl volume 0.05+";
      "on-scroll-down" = "playerctl volume 0.05-";
    };

    # 日期时间：左键秒开原生 C11 农历日历与多媒体控制面板；右键弹出菜单用 xdg-open 打开 Google Calendar
    clock = {
      interval = 1;
      format = "󰥔  {:%m-%d %a %H:%M}";
      "tooltip-format" = "{:%Y-%m-%d %A %H:%M:%S}\nLeft-click: Lunar Calendar & Media\nRight-click: Menu (Google Calendar)";
      "on-click" = "waybar-calendar-panel";
      menu = "on-click-right";
      "menu-file" = clockMenuXmlPath;
      "menu-actions" = {
        "google-calendar" = "xdg-open https://calendar.google.com";
        "toggle-panel" = "waybar-calendar-panel";
      };
    };

    # 音频
    pulseaudio = {
      format = "{icon}  {volume}%";
      "format-muted" = "󰝟  Muted";
      "format-icons" = {
        headphone = "󰋋";
        default = [ "󰕿" "󰖀" "󰕾" ];
      };
      "scroll-step" = 5;
      "on-click" = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      "on-scroll-up" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%+";
      "on-scroll-down" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%-";
      "tooltip" = true;
      "tooltip-format" = "{desc} ({volume}%)";
    };

    # 昼夜主题切换（左键一键切换昼夜，右键恢复跟随日出日落）
    "custom/theme" = {
      exec = "~/.config/waybar/scripts/theme.sh --status";
      "return-type" = "json";
      interval = 60;
      signal = 8;
      format = "{}";
      "on-click" = "~/.config/waybar/scripts/theme.sh --toggle";
      "on-click-right" = "~/.config/waybar/scripts/theme.sh --auto";
    };

    # 开关机 (Waybar 原生 GtkMenu，Wayland xdg_popup 抓取，点击外部任意处自动关闭且不堆叠)
    "custom/power" = {
      format = "⏻";
      tooltip = true;
      "tooltip-format" = "Power Menu";
      menu = "on-click";
      "menu-file" = powerMenuXmlPath;
      "menu-actions" = {
        suspend = "systemctl suspend";
        lock = "swaylock -f";
        logout = "niri msg action quit --skip-confirmation || loginctl terminate-user $USER";
        reboot = "systemctl reboot";
        shutdown = "systemctl poweroff";
      };
    };
  } // (lib.optionalAttrs isLaptop {
    # 亮度调节(backlight)：只属于 laptop。
    backlight = {
      format = "{percent}% {icon}";
      "format-icons" = [ "󰃝" "󰃞" "󰃟" ];
      "tooltip-format" = "Brightness: {percent}%";
      "on-scroll-up" = "brightnessctl s 1%+";
      "on-scroll-down" = "brightnessctl s 1%-";
      "on-click" = "brightnessctl s 100%";
      "on-click-right" = "brightnessctl s 0";
    };
  });
in
{
  home.packages = [ waybarNativeTools ];

  programs.waybar = {
    enable = true;

    settings = {
      mainBar = baseBarConfig;
    };

    # 顶部动态导入可变昼夜配色文件，兼顾 Home Manager 只读 symlink 与无重启热切换
    style = ''
      @import "${themeCssPath}";

      ${builtins.readFile ./style.css}
    '';

    # 注意：niri 已通过 config.kdl 的 spawn-at-startup "waybar" 启动，
    # 因此这里不启用 systemd，避免重复启动。
  };

  xdg.configFile = {
    "waybar/power_menu.xml".source = ./power_menu.xml;
    "waybar/bar_menu.xml".source = ./bar_menu.xml;
    "waybar/bar_menu_autohide.xml".source = ./bar_menu_autohide.xml;
    "waybar/clock_menu.xml".source = ./clock_menu.xml;
    "waybar/calendar-panel.css".source = ./calendar-panel.css;
    "waybar/calendar-panel.conf".source = ./calendar-panel.conf;

    # 自动隐藏模式配置：overlay 非独占层，避免顶边浮出时挤动底层应用窗口；
    # 使用幂等信号 SIGUSR1=show / SIGUSR2=hide，彻底避免启动或切换时反向弹出覆盖应用顶栏
    "waybar/config-autohide.json".text = builtins.toJSON [
      (baseBarConfig // {
        layer = "overlay";
        exclusive = false;
        start_hidden = true;
        "on-sigusr1" = "show";
        "on-sigusr2" = "hide";
        "custom/spacer-left" = autohideBarSpacerModule;
        "custom/spacer-right" = autohideBarSpacerModule;
      })
    ];

    "waybar/themes/day.css".source = ./themes/day.css;
    "waybar/themes/night.css".source = ./themes/night.css;
    "waybar/themes/fuzzel-day.ini".source = ./themes/fuzzel-day.ini;
    "waybar/themes/fuzzel-night.ini".source = ./themes/fuzzel-night.ini;
    "waybar/themes/rofi-day.rasi".source = ./themes/rofi-day.rasi;
    "waybar/themes/rofi-night.rasi".source = ./themes/rofi-night.rasi;

    "waybar/scripts/launcher.sh" = {
      source = ./scripts/launcher.sh;
      executable = true;
    };
    "waybar/scripts/bluetooth.sh" = {
      source = ./scripts/bluetooth.sh;
      executable = true;
    };
    "waybar/scripts/usb.sh" = {
      source = ./scripts/usb.sh;
      executable = true;
    };
    "waybar/scripts/theme.sh" = {
      source = ./scripts/theme.sh;
      executable = true;
    };
    "waybar/scripts/autohide.sh" = {
      source = ./scripts/autohide.sh;
      executable = true;
    };
  };

  # 激活 Home Manager 时初始化昼夜主题文件，避免首次启动找不到 @import / include 目标
  home.activation.initWaybarTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mkdir -p "${themeStateDir}"
    if [ ! -f "${themeCssPath}" ]; then
      install -m 644 "${./themes/night.css}" "${themeCssPath}"
    fi
    if [ ! -f "${fuzzelThemePath}" ]; then
      install -m 644 "${./themes/fuzzel-night.ini}" "${fuzzelThemePath}"
    fi
    if [ ! -f "${rofiThemePath}" ]; then
      install -m 644 "${./themes/rofi-night.rasi}" "${rofiThemePath}"
    fi
    if [ -x "${themeScriptPath}" ]; then
      PATH="${themeServicePath}:$PATH" "${pkgs.bash}/bin/bash" "${themeScriptPath}" --sync || true
    fi
  '';

  # 随图形会话启动并定时与 gammastep 日出日落同步 Waybar 昼夜主题
  systemd.user.services.waybar-theme = {
    Unit = {
      Description = "Sync Waybar day/night theme with gammastep solar period";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      Type = "oneshot";
      Environment = [
        "PATH=${themeServicePath}:/run/current-system/sw/bin"
      ];
      ExecStart = "${pkgs.bash}/bin/bash ${themeScriptPath} --sync";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.timers.waybar-theme = {
    Unit = {
      Description = "Periodically sync Waybar day/night theme";
      PartOf = [ "graphical-session.target" ];
    };

    Timer = {
      OnActiveSec = "5min";
      OnUnitActiveSec = "5min";
      Unit = "waybar-theme.service";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };

  # 登录时若上次开启了 Waybar 自动隐藏，自动恢复自动隐藏模式与顶边触发守护
  systemd.user.services.waybar-autohide-restore = {
    Unit = {
      Description = "Restore Waybar auto-hide mode if previously enabled";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      Type = "oneshot";
      Environment = [
        "PATH=${config.home.homeDirectory}/.nix-profile/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
      ];
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 1";
      ExecStart = "${pkgs.bash}/bin/bash ${autohideScriptPath} --restore";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };

  # 登录预热服务：仅当 calendar-panel.conf 为 mode = resident 时驻留后台（mode = cold 时立即退出，0 开销）
  systemd.user.services.waybar-calendar-daemon = {
    Unit = {
      Description = "Pre-warm Waybar C11 calendar panel when mode = resident";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      Type = "simple";
      Environment = [
        "PATH=${config.home.homeDirectory}/.nix-profile/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
      ];
      ExecStart = "${waybarNativeTools}/bin/waybar-calendar-panel --daemon";
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
