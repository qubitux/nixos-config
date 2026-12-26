{ pkgsUnstable, ...}:
{
  home.packages = with pkgsUnstable; [
	hugo
  ];
}
