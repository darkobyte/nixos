{ pkgs, ... }:
{
  # Obsidian with the Wayland ozone platform for crisp rendering on HiDPI displays
  home.packages = [
    # Pinned to Electron 43: with Electron 45, Obsidian 1.15.1 crashes in its app:// request
    # handler ("Cannot read properties of undefined (reading 'origin')") and PDFs fail to load.
    # Remove the electron pin once a newer Obsidian release supports Electron 45.
    (pkgs.obsidian.override {
      commandLineArgs = "--ozone-platform-hint=auto";
      electron = pkgs.electron_43;
    })
  ];
}
