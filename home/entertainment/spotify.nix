{ pkgs, ... }:
{
  home.packages = with pkgs; [
    spotify
    spotdl # Downloads Spotify tracks/playlists (matched via YouTube, uses ffmpeg)
  ];
}
