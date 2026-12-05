{ config, pkgs, ... }:

let
  countryMmdb = pkgs.fetchurl {
    url = "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/country.mmdb";
    # 首次构建时可先填假 hash，按 nix 报错提示替换为实际 sha256
    hash = "sha256-TW5IueCPxOfFyqfc2l8S1WZI5RXc/JMDlUsnwolj39k=";
  };
in
{
  services.mihomo = {
    enable = true;
    # 开启 TUN 模式必需（自动赋予 CAP_NET_ADMIN 权限，无需手动 setcap）
    tunMode = true; 
    
    # 指向你的配置文件路径（见下文第 2 步）
    configFile = "/etc/mihomo/config.yaml";

    # 可选：内置一个本地 Web 面板（推荐 metacubexd 或 yacd），替代 Clash Verge 的 GUI
    webui = pkgs.metacubexd; # 或者 pkgs.yacd
  };

  # 如果使用 TUN 模式，确保系统开启了 IP 转发且防火墙不拦截虚拟网卡
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  networking.firewall = {
    # 信任 mihomo 创建的 tun 网卡（默认名通常为 Meta 或 utun，需与 config.yaml 一致）
    trustedInterfaces = [ "Mihomo" ]; 
    # 如果使用 fake-ip 模式，有时需要放行特定端口或关闭严格反向路径过滤
    checkReversePath = "loose"; 
  };
  systemd.tmpfiles.rules = [
    "L+ /var/lib/private/mihomo/Country.mmdb - - - - ${countryMmdb}"
  ];
}
