{ config,pkgsUnstable,... }:
{
  home.package = with pkgsUnstable [
    direnv
  ];
}
