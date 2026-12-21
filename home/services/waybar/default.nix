# 组件：waybar（Wayland 顶部状态栏）
# 作用：显示应用启动入口、蓝牙、时钟/月历、媒体播放（mpris）、屏幕背光（仅 laptop）、U 盘、网络、内存、音量、昼夜主题切换与电源菜单等系统状态并支持交互。
# 配置：由 home/default.nix 引用，生成 ~/.config/waybar/config 与 style.css，链接 themes/ 与 scripts/（由 niri 的 spawn-at-startup 启动）。
# 昼夜切换：复用 ~/.config/gammastep/config.ini 的经纬度自动切换 Catppuccin Latte（白天）/ Mocha（夜晚），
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
  themeScriptPath = "${config.xdg.configHome}/waybar/scripts/theme.sh";
  themeServicePath = lib.makeBinPath [
    pkgs.bash
    pkgs.coreutils
    pkgs.gawk
    pkgs.diffutils
    pkgs.procps
    pkgs.gammastep
  ];
in
{
  programs.waybar = {
    enable = true;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 36;
        spacing = 6;
        "margin-top" = 6;
        "margin-left" = 8;
        "margin-right" = 8;
        # 监听 style.css 及其 @import 的 theme.css，昼夜切换时无重启实时热重载样式
        reload_style_on_change = true;

        "modules-left" = [ "custom/apps" "custom/bluetooth" ];
        "modules-center" = [ "clock" "mpris" ];
        "modules-right" = modulesRight;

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

        # 音频播放
        "mpris" = {
          "format" = "{player_icon} {dynamic}";
          "format-paused" = "{status_icon} <i>{dynamic}</i>";
          "player-icons" = {
            "default" = "▶";
            "spotify" = "";
            "firefox" = "";
          };
          "status-icons" = {
            "paused" = "⏸";
            "playing" = "▶";
          };
          "dynamic-order" = [ "title" "artist" ];
          "dynamic-separator" = " - ";
          "title-len" = 30;
          "artist-len" = 20;
          "tooltip-format" = "{player} ({status})\n{title}\n{artist}\n{album}";
          "on-click" = "playerctl play-pause";
          "on-scroll-up" = "playerctl volume 0.05+";
          "on-scroll-down" = "playerctl volume 0.05-";
        };

        # 日期时间（自定义说明：
        #   - format / format-alt 支持 strftime 占位符：%Y年 %m月 %d日 %H时 %M分 %S秒 %a/%A星期 %V周数
        #   - 如需中文星期/月份，可取消注释 locale = "zh_CN.UTF-8";
        #   - 交互：左键切换 format / format-alt；悬停看月历，滚轮翻月，中键回本月，右键切月/年视图）
        clock = {
          interval = 1;
          # locale = "zh_CN.UTF-8";
          format = "󰥔  {:%m-%d %a %H:%M}";
          "format-alt" = "󰃭  {:%Y-%m-%d %A %H:%M:%S}";
          # 直接使用 {calendar}，由 CSS tooltip label 的 JetBrainsMono Nerd Font Mono 统一渲染（避免 <tt> 回退到系统默认 Hack）
          "tooltip-format" = "{calendar}";
          calendar = {
            mode = "month";
            "mode-mon-col" = 3;
            "weeks-pos" = ""; # 可选 "left" 或 "right" 以显示周数
            "on-scroll" = 1;
            "first-day-of-week" = 1; # 1=周一起始，0=周日起始
            format = {
              months = "<span color='#7287fd'><b>{}</b></span>";
              days = "{}"; # 继承 CSS @text，白天/夜晚主题自动保持高对比度
              weeks = "<span color='#179299'><b>W{}</b></span>";
              weekdays = "<span color='#df8e1d'><b>{}</b></span>";
              today = "<span color='#e64553'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            "on-click-right" = "mode";
            "on-scroll-up" = "shift_up";
            "on-scroll-down" = "shift_down";
            "on-click-middle" = "shift_reset";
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
}
