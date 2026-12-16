{ pkgs, ... }:
{
  home.packages = [ pkgs.godot ];

  programs.claude-code.mcpServers.godot = {
    type = "stdio";
    command = "${pkgs.nodejs}/bin/npx";
    args = [ "-y" "@coding-solo/godot-mcp@0.1.1" ];
    env.GODOT_PATH = "${pkgs.godot}/bin/godot";
  };
}
