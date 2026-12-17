{ config, pkgs, ... }:
{
  home.username = "mikel";
  home.homeDirectory = "/home/mikel";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    neovim
    ripgrep
    fd
    bat
  ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  programs.home-manager.enable = true;
}
