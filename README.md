<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Dino and Aliens</h1>

*Dino and Aliens* is a small 3D game by NevoSoft from 2004: a bomb-throwing dinosaur, a
flying saucer in his pineapple garden, and a lot of crates to push. It was made for
Windows 98 to XP. This gets it running on today's systems, mainly on Linux with Wine,
where its launcher otherwise shows nothing but an error page.

There is a script that sets everything up, a Nix package with modules for NixOS and
Home Manager, an app menu entry and an icon. The game's own files are not changed.

- [What you need](#what-you-need)
- [Windows](#windows) · [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) ·
  [Fedora](#fedora) · [Arch](#arch) · [Other Linux](#other-linux) · [macOS](#macos)
- [Playing](#playing)
- [What the script does, and why](#what-the-script-does-and-why)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

One of the game's two original installers. They are not in the git repository; the zip
version of this project has one or both in the folder `Game`.

| File | What it is | SHA-256 |
| --- | --- | --- |
| `dino_demo.exe` | NevoSoft's free demo 1.1: five levels, 60 minutes | `84b6d9a62c236acd8f995992e0bc1529bcb8c90b7410be84aae34aef921a8e6b` |
| `dino_and_aliens-setup.exe` | The full version, sold by Oberon Media: 60 minutes to try, then it wants a key | `97487087f9e15675c0f5614b25e8aad14ed7cc20c3f6fd847a83314a5434225e` |

About the full version's 60 minutes: every start of the game uses up at least five of
them, even if you quit right away. Opening the launcher costs nothing. If you have a key,
enter it under **Enter Registration Key** and the limit is gone. The shop that sold the
keys no longer exists.

## Windows

You don't need anything from here except the installer.

1. Run `dino_demo.exe` or `dino_and_aliens-setup.exe`. Windows warns about an unknown
   publisher, because the file is from 2004.
2. Start the game from the Start menu.

Not tested here. If it doesn't start, right-click the game's shortcut, then *Properties →
Compatibility*, and try *Windows XP (Service Pack 3)*.

## NixOS

To just try it, without installing anything (needs flakes turned on):

```sh
nix run github:KaleniG/dino-and-aliens -- demo ~/Downloads/dino_demo.exe
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.dino-and-aliens = {
  url = "github:KaleniG/dino-and-aliens";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.dino-and-aliens.nixosModules.default ];
programs.dino-and-aliens.enable = true;
```

or, with Home Manager:

```nix
imports = [ inputs.dino-and-aliens.homeManagerModules.default ];
programs.dino-and-aliens.enable = true;
```

Rebuild, then install the game itself once:

```sh
dino-and-aliens install ~/Downloads/dino_and_aliens-setup.exe
```

After that, *Dino and Aliens* is in your app menu. For the demo, the command is
`dino-and-aliens demo ~/Downloads/dino_demo.exe`.

From the zip, without GitHub: `url = "path:/where/you/unpacked/dino-and-aliens";`, or
`nix run path:. -- demo dino_demo.exe` in the unpacked folder.

Options, with their defaults:

```nix
programs.dino-and-aliens = {
  wineFolder = null;  # where the game goes; e.g. "$HOME/Games/DinoAndAliens"
                      # null: ~/.local/share/dino-and-aliens/wine
  package = …;        # another Wine: pkgs.callPackage "${inputs.dino-and-aliens}/package.nix" { wine = …; }
};
```

There is also `overlays.default`, which adds `pkgs.dino-and-aliens`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install wine wine32:i386 cabextract curl
```

Then, in the folder with this README:

```sh
./dino-and-aliens install    # with the installer behind it, if it is not in Game or Downloads
./dino-and-aliens menu    # adds it to your app menu
./dino-and-aliens         # starts it
```

or, for the demo, just `./dino-and-aliens demo dino_demo.exe`.

Debian 12 and Ubuntu 24.04 have a Wine older than version 10, which can't enlarge the
picture; see [below](#if-something-doesnt-work).

## Fedora

```sh
sudo dnf install wine wine-core.i686 cabextract
```

Then the same three commands as for [Debian](#debian-ubuntu-mint). `wine-core.i686` is
needed because Fedora's normal Wine comes without 32-bit Direct3D 8.

## Arch

```sh
sudo pacman -S wine cabextract
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine (version 10 or newer, able to run 32-bit programs), `cabextract` and `curl`,
then use the same three commands as for [Debian](#debian-ubuntu-mint). To use a Wine that
isn't the system's, set `WINE` and `WINESERVER` to its programs. For Lutris, Bottles and
the like, follow the steps [by hand](#what-the-script-does-and-why).

## macOS

Not tested. Homebrew stopped offering Wine in September 2026, so the simplest way is
[CrossOver](https://www.codeweavers.com/crossover) (paid, with a trial): make a bottle and
follow the steps [by hand](#what-the-script-does-and-why). If you do have `wine` and
`cabextract` in your terminal, the script should work as on Linux, except for
`./dino-and-aliens menu`.

## Playing

| Key | |
| --- | --- |
| Arrow keys | Walk |
| Ctrl | Fire |
| Shift | Next weapon |
| Space | Use something, or kick |
| Q, W, E | Throw bomb 1, 2, 3 |
| D | Merry dance |
| Page Up, Page Down | Zoom in and out |

They can be changed under *Options → Keyboard*. The first level is a tutorial.

**For a sharper picture**, open *Options → Video*. The game starts in 640 × 480 with 16-bit
color. Choose *32 bit*, click the left arrow of *Screen resolution* until it shows a real
size such as 1280 × 960, then *Apply*. Don't apply while it says `0 x 0`: that breaks the
picture until you restart the game. Leave the game with *Exit*, or the settings aren't
saved.

All commands:

```
dino-and-aliens                  start the game
dino-and-aliens install [FILE]   set everything up from dino_and_aliens-setup.exe
dino-and-aliens demo [FILE]      start the free demo; FILE is only needed the first time
dino-and-aliens menu             add the game to the app menu (not needed on NixOS)
dino-and-aliens status           show what is installed where
dino-and-aliens remove           delete the game, its progress and everything made here
```

## What the script does, and why

It makes a Wine folder just for this game, in `~/.local/share/dino-and-aliens/wine`, and
keeps it apart from your own files. To do the same by hand, for example in Lutris, Bottles
or CrossOver:

1. **Create a new Wine folder** (prefix, bottle).

2. **Add seven files of Internet Explorer 8.** The launcher's menu is a web page made for
   Internet Explorer. Wine's own page engine shows the menu, but the window for the
   registration key stays black. Download
   [IE8 for Windows XP](https://download.microsoft.com/download/C/C/0/CC0BD555-33DD-411E-936B-73AC6F95AE11/IE8-WindowsXP-x86-ENU.exe)
   from Microsoft and, instead of running it, unpack `mshtml.dll`, `msls31.dll`,
   `iertutil.dll`, `jscript.dll`, `urlmon.dll`, `wininet.dll` and `shlwapi.dll` into
   `drive_c/windows/syswow64` (or `system32` if there is no `syswow64`), replacing Wine's:

   ```sh
   cabextract -d "$WINEPREFIX/drive_c/windows/syswow64" -F mshtml.dll IE8-WindowsXP-x86-ENU.exe
   ```

   If you told Wine not to install Gecko, first run `wine regsvr32 mshtml.dll`, or the
   launcher's window stays white.

3. **Mix them with Wine's own browser window.** This is what fixes the error page. The
   launcher opens `…\omdata\gs1.html?mode=demo&…`; Internet Explorer 8's window (`ieframe`)
   loses the file name under Wine and asks for `…\omdata\=demo&…` instead. Wine's own window
   gets it right. Library overrides:

   ```sh
   WINEDLLOVERRIDES="mshtml,msls31,iertutil,jscript,urlmon,wininet,shlwapi=n,b;ieframe,shdocvw=b"
   ```

4. **Let Wine enlarge the picture.** The game switches the screen to 640 × 480, which
   today's desktops don't do; the picture ends up small in a corner. In Wine's registry
   (`wine regedit`), under `HKEY_CURRENT_USER\Software\Wine\X11 Driver`, add a string
   `EmulateModeset` with the value `Y`. Needs Wine 10.

5. **In a virtual machine only: don't lock the mouse.** In the same place, a string
   `GrabPointer` with the value `N`. A virtual machine's mouse usually sends positions
   instead of movements, and stops working once Wine holds it in the game's window.

6. **Run the installer.** Near the end it may say it can't create a shortcut to Oberon's
   website. That is harmless; click *OK* each time. The script ends the installer at that
   point, because by then the game is completely installed.

7. **Start** `Launch.exe` in `C:\Program Files (x86)\Oberon Media\Dino And Aliens`.

The demo has no launcher, so it only needs steps 1, 4, 5 and its own installer.

Tested in December 2026 with Wine 11.0 on NixOS, 10.0 on Debian 13, 11.0 on Fedora 43
and 11.23 on Arch.

## If something doesn't work

- **The picture is small, in a corner of a black screen:** your Wine is older than
  version 10. Get a newer one from [WineHQ](https://gitlab.winehq.org/wine/wine/-/wikis/Download).
- **"This program cannot display the webpage" or an empty white window:** the Wine folder
  wasn't made by this script, or not completely. `./dino-and-aliens remove`, then `install`
  again. This also deletes your progress.
- **The mouse stops after the first click:** see step 5 above. The script only does it when
  it notices that it runs in a virtual machine.
- **"Can't init Direct3D":** your graphics driver has no 32-bit part, which some systems
  need. On Arch, install the `lib32-` package of your driver; on NixOS, the
  NixOS module takes care of it; with Home Manager or `nix run`, set
  `hardware.graphics.enable32Bit = true;` in your NixOS configuration.
- **To see what Wine says:** `WINEDEBUG=fixme-all ./dino-and-aliens`

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- *Dino and Aliens* and its artwork, including the character in `icon.png`: © 2004
  NevoSoft. This project has nothing to do with NevoSoft or Oberon Media.
- **The demo** may be passed on: its license allows giving away exact copies, free of charge.
- **The full version** may not: Oberon Media's license allows one copy for your own use.
  Please don't upload it or its keys, and don't post keys in the issues.
- Internet Explorer 8 belongs to Microsoft. It is not included; the script downloads it
  from Microsoft's own server.

`./make-zip dino_demo.exe` packs this project together with the demo into a zip in `dist/`
(needs `zip`).
