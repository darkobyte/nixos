{ pkgs, ... }:
{
  # Google Antigravity: agent CLI/TUI (command: agy) and the IDE (command: antigravity-ide)
  home.packages = with pkgs; [
    antigravity-cli
    antigravity-ide
  ];
}
