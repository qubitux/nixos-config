{
  description = "NixOS system configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # home-manager：跟随 nixpkgs，用 tarball URL 直接锁定 release-26.11，
    # 避免解析分支 HEAD 触发 GitHub API 限流。
    home-manager = {
      url = "https://github.com/nix-community/home-manager/archive/release-26.11.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

    in
    {
      nixosConfigurations = {
        # 物理机：NVIDIA GTX 1050 Ti。
        laptop = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { host = "laptop"; };
          modules = [
            ./hosts/laptop
            home-manager.nixosModules.home-manager{
              home-manager ={
                extraSpecialArgs = {
                  inherit pkgsUnstable;
                };
              };
            }
          ];
        };

        # VMware 虚拟机。
        vmware = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { host = "vmware"; };
          modules = [
            ./hosts/vmware
            home-manager.nixosModules.home-manager{
              home-manager = {
                extraSpecialArgs = {
                inherit pkgsUnstable;
                };
              };
            }
          ];
        };
      };

      # 供 ~/dotfiles/waybar/src 在 NixOS 上编译 C11 辅助工具（waybar-calendar-panel 农历日历面板 / waybar-autohide 自动隐藏守护），
      # 编译产物安装到 ~/.local/bin/；与系统复用同一份 pkgs，确保 ELF RPATH 与 modules/packages/systemPackages.nix 中
      # programs.nix-ld.libraries 固定的 GC-root 库版本完全一致。
      devShells.${system}.waybar = pkgs.mkShell {
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [
          pkgs.gtk3
          pkgs.gtk-layer-shell
          pkgs.glib
          pkgs.cairo
          pkgs.gdk-pixbuf
        ];
      };

      # 独立 home-manager 配置（用于非 NixOS 系统，如 Arch Linux）。
      homeConfigurations =
        let
          mkArchHome = { enableNiri ? false }:
            home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              extraSpecialArgs = {
                inherit pkgsUnstable enableNiri;
                host = "arch";
              };
              modules = [
                ./hosts/arch
              ];
            };
        in
        {
          # 基础 Arch 配置（不含 niri 桌面组件）。
          arch = mkArchHome { enableNiri = false; };
          # 显式启用 niri 桌面组件（systemd 用户服务同时仅在 niri 会话下启动）。
          arch-niri = mkArchHome { enableNiri = true; };
        };
    };
}
