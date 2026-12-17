# Uploading Comment Section to Steam

`steam/upload.sh` exports the Windows and Linux release builds into `build/`
and uploads both with SteamPipe. It never sets a build live.

## One-time setup

1. In Steamworks, open the app's **SteamPipe > Depots** page and note the app ID and
   the two depot IDs (one for Windows, one for Linux). Put them in
   `steam/scripts/app_build.vdf` in place of 1000000, 1000001 and 1000002.
2. Set each depot's operating system to match (Windows depot: Windows; Linux depot:
   Linux + SteamOS), and add both depots to the store and developer packages.
3. Under **Installation > General**, add two launch options:
   `CommentSection.exe` (Windows) and `CommentSection.x86_64` (Linux + SteamOS).
4. Install Godot 4.7.2 export templates (Editor > Manage Export Templates), and unzip
   the Steamworks SDK. Point `STEAMCMD` at `sdk/tools/ContentBuilder/builder_linux/steamcmd.sh`
   and run it once on its own so it can update itself.
5. Publish the depot and package changes in Steamworks.

## Each upload

```
export GODOT=~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64
export STEAMCMD=~/steamworks/sdk/tools/ContentBuilder/builder_linux/steamcmd.sh
steam/upload.sh your_build_account --preview   # checks file lists, uploads nothing
steam/upload.sh your_build_account             # uploads; steamcmd asks for password and Steam Guard
```

Then in Steamworks, **SteamPipe > Builds**: pick the new build and set it live on the
`default` branch. Before submitting for review, install it through the Steam client on
a clean machine and play at least five minutes on each platform.

Notes: the export excludes `tests/`, `tools/`, `docs/` and `steam/`, and keeps
`data/*.json`. Each build is one file with the game data embedded (about 110 MB on
Windows, 75 MB on Linux). Use a separate Steam account with only build rights for
uploads, so your main account's password never sits in a terminal history.
