{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    (google-fonts.override {
      fonts = [
        "ShipporiMincho"
        "ShipporiMinchoB1"
	      "Nunito"
	      "Inter"
      ];
    })
  ];
}
