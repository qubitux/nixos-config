{ pkgsUnstable, ...}:
{
  home.packages = with pkgsUnstable; [
    chezmoi
  ];
}
