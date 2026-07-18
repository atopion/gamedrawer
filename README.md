# Game Drawer Plasmoid

A sleek, customizable game drawer widget for the KDE Plasma desktop, heavily inspired by the Game Drawer found in the Rainmeter NXT-OS skin.

This project was born out of a love for the NXT-OS aesthetic and a desire to bring that functionality to Linux. Since this was my first time working with QML and the KDE Plasma API, I used the help of **AI chatbots** quite extensively.

![Screenshot](./screenshot.png)

## Features

*   **Steam Integration:** Automatically detects and displays your installed Steam games.
*   **Custom Entries:** Add non-Steam games or applications manually via a local configuration file.
*   **Hide Patterns:** Filter out unwanted games by setting specific patterns in the widget settings (e.g., hide Steam tools or Proton installations).

## Installation

### Prerequisites

*   KDE Plasma 6
*   Git

### Install via Command Line

To install the plasmoid system-wide, clone the repository and use the KDE package tool:

```bash
git clone https://github.com/atopion/gamedrawer.git
cd gamedrawer
kpackagetool6 --type Plasma/Applet --install com.atopion.gamedrawer
```

### Testing without Installing

If you want to try out the widget without installing it to your system, you can use the Plasmoid Viewer:

```bash
plasmoidviewer -a com.atopion.gamedrawer
```

## Configuration

### Adding Custom Games

Currently, the widget supports Steam as an automatic launcher. However, you can add custom entries (e.g., from Heroic, Lutris, or local executables) by editing the following file:

`~/.local/share/gamedrawer/local.json`

If this file does not exist, create it. The file must contain one large JSON array. Each element in the array represents a game and must contain the following keys:

*   `name`: The name of the game.
*   `image`: The URI to the cover image (i.e. either a local path with `file:///` or a weblink).
*   `runcmd`: The command to execute the game.

**Example `local.json`:**

```json
[
  {
    "name": "Super Tux Kart",
    "image": "file:///home/user/Pictures/STK_Cover.png",
    "runcmd": "supertuxkart"
  },
  {
    "name": "Lutris: Halo CE",
    "image": "https://lutris.net/media/igdb/cover_big/co2r2r.jpg",
    "runcmd": "lutris lutris:rungameid/001"
  }
]
```

**Image Recommendation:**
For the best visual results, cover images should ideally have an aspect ratio of **460:215**.

### Hiding Games

If you want to hide specific games from appearing in the drawer (for example, to hide configuration tools or "Proton" files):

1.  Right-click the widget and select **Configure Game Drawer**.
2.  Look for **Hide Patterns** in the **General** section.
3.  Add a pattern (string). If a game's name contains this pattern (case-insensitive), it will be hidden from the list.

*Example: Adding "Proton" will hide any game with "Proton" in its name.*

## Future Plans

*   [ ] Support for other launchers (Lutris, Heroic, Bottles).
*   [ ] Better, automatic exclusion of Steam tools and redistributables.
*   [ ] Theme customization options.

## Credits

*   **Design Inspiration:** [NXT-OS](https://nxtos.com/) by Rainmeter.
*   **Development Assistance:** Built with significant help from AI chatbots.

## License

MIT
