{ pkgs, ... }:
{
  # Google Antigravity: agent CLI/TUI (command: agy) and the IDE (command: antigravity-ide)
  home.packages = with pkgs; [
    antigravity-cli
    antigravity-ide-fhs   # FHS env: the IDE downloads a generic-linux backend (~/.gemini/bin/agy)
  ];
}
