{
  # 确保 TUN 内核模块被加载，这是创建虚拟网卡的前提
  boot.kernelModules = [ "tun" ];

  services.easytier = {
    enable = true;
    
    # 可以定义多个实例，这里使用默认实例
    instances.default = {
      settings = {
        # 你的 EasyTier 网络名称和密钥，必须与其他节点一致
        #network_name = "qubitux";
        #network_secret = "Qurui15964";
        #
        ## 通过 DHCP 自动从网络中的其他节点获取虚拟 IP
        #dhcp = true;
        #
        ## 或者，你也可以手动指定一个静态的虚拟 IPv4 地址（CIDR 格式）
        ## ipv4 = "10.144.144.10/24";
        #
        ## 指定一个初始节点来加入网络，格式为 <协议>://<地址>:<端口>
        #peers = [ "tcp://132.232.110.56:11010" ];
      };
      configFile = "/home/xiaoqu/.config/easytier/default.toml";
    };
  };

  # 根据 EasyTier 的默认监听端口，在防火墙中放行
  networking.firewall.allowedTCPPorts = [ 11010 11011 11012 11013 ];
  networking.firewall.allowedUDPPorts = [ 11010 11011 11012 11013 ];
  networking.firewall.trustedInterfaces = [ "tun0" ];
}
