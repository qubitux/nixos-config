{ pkgs, ... }:
let
  hPkgs = pkgs.haskellPackages;
in
{
  home.packages = with hPkgs; [
    ghc
    cabal-install
    haskell-language-server # LSP（配合 Doom Emacs eglot）
    hoogle                  # Doom :lang haskell 文档检索依赖
    ormolu                  # 或 fourmolu，格式化
    hlint                   # linter
  ];
}
