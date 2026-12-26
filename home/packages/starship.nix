{ pkgsUnstable, ...}:
{
  home.packages = with pkgsUnstable; [
	  starship
  ];
}
