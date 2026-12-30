# Year in dots

A desktop widget for [Serpantinum](https://serpantinum.dev) that shows your year as a grid of days, like on GitHub: the
longer you used the PC, the brighter the day.

![The widget as a card, in green, and as dots only](preview.png)

(The preview shows made-up days.)

## Use

Open the desktop widget editor and add **Year in dots**. Point at a day to see its time, and use the arrows to see
earlier years.

In the widget's own settings:

- A card, or only the dots.
- Squares or round dots, in your theme's accent or in green.
- The calendar year, or the last 12 months.

In Settings, Plugins, Year in dots you pick what makes a day brighter:

- **Time the PC was on**, from its login log. This often goes back months, so the grid is not empty on the first day.
- **Active time in apps**, from Serpantinum's screen time. Known since you installed Serpantinum.

Without a login log it uses active time.

## Permissions

- **Run programs**: runs `last` (from util-linux) to read when the PC was on, and Serpantinum's own
  `serpantinum-core screentime stats` for active time. Both only read.

The days are kept in the plugin's data folder, so they stay when the logs are cleaned up. Nothing leaves your PC.

## How it works

It uses two parts outside the plugin SDK (`qs`, `qs.reusables`): to find `serpantinum-core` and its data, and to draw the
same see-through card as the shell's own widgets. It changes no shell files.

MIT license.
