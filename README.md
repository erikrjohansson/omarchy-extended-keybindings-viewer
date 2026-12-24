# Extended Keybindings Viewer

Omarchy's SUPER + K, extended: your keyboard and mouse on screen, with a
search box and every keybinding. Press a shortcut to see what it does, hold
modifiers to filter, point at a binding to see its keys. Nothing runs while
it is open.

Needs one manual step after installing to take over SUPER + K (see
[Set up](#set-up-super--k)).

![Extended Keybindings Viewer with a keyboard, a mouse and the list of keybindings](preview.png)

![SUPER + K opens the viewer, holding SUPER and SHIFT filters the list, SUPER + RETURN shows Terminal, and a search finds the screenshot bindings](preview.gif)

## Use

- **Hold any key or combination** to see its keybindings: a full shortcut
  shows what it does, a single key or modifier (A, SUPER, SHIFT + A…) lists
  every binding that uses it. Its keys light up while you hold them.
- **Click or scroll** with modifiers to look up mouse bindings.
- **Ctrl+Tab** moves between keyboard, search and list; **Ctrl+F** searches
  (again to leave the search); **Esc** closes.
- It opens as a card over your desktop; **Ctrl+Shift+F** or the button in its
  top right corner switches to fullscreen and back, and the choice is
  remembered.
- The **cog** next to it (**Ctrl+Comma**) picks the keyboard drawn: Desktop, Laptop (low
  function row, small arrows) or 60% (no function row or arrows), and ISO
  (tall Enter) or ANSI (wide Enter), and a mouse or a touchpad. On Auto, a
  laptop with its lid open gets the laptop keyboard, a touchpad shows when no
  mouse is connected, and the key shape follows the layout.

The keys follow your keyboard layout (Å Ä Ö, й, α…) and the colours follow
your theme.

## Install

```bash
omarchy plugin add https://github.com/erikrjohansson/omarchy-extended-keybindings-viewer.git --enable
```

## Set up SUPER + K

Until you do this once, SUPER + K still opens Omarchy's own list. Open the
viewer:

```bash
omarchy-shell shell toggle io.github.erikrjohansson.extended-keybindings-viewer
```

Then click **Set up** in the overlay. It adds three marked lines to the end of
`~/.config/hypr/bindings.lua` so SUPER + K opens Extended Keybindings Viewer,
reloads Hyprland and reports any error. Nothing else in the file changes.
While the plugin is disabled, SUPER + K opens Omarchy's own list.

Prefer to do it yourself? Add this line to `~/.config/hypr/bindings.lua`:

```lua
do local p = os.getenv("HOME") .. "/.config/omarchy/plugins/io.github.erikrjohansson.extended-keybindings-viewer/bindings.lua" local f = io.open(p) if f then f:close() dofile(p) end end
```

It loads the file only while it exists, so removing the plugin can't break the
rest of your config. If you added the older plain `dofile(…)` line by hand,
replace it with this one.

## Update

```bash
omarchy plugin update io.github.erikrjohansson.extended-keybindings-viewer && omarchy restart hyprctl && omarchy restart shell
```

Omarchy shows the code changes first and asks before updating. The viewer
stays loaded between openings, so the shell only runs the new version after a
restart; reloading Hyprland picks up any change to the SUPER + K setup.

Set up before 0.5.1? Those lines make Hyprland report an error if the plugin is
removed without `unsetup`. To get the newer ones, run `unsetup` (the first half
of the command below), open the viewer and click **Set up** again.

## Remove

```bash
~/.config/omarchy/plugins/io.github.erikrjohansson.extended-keybindings-viewer/extended-keybindings-viewer unsetup && omarchy plugin remove io.github.erikrjohansson.extended-keybindings-viewer
```

`unsetup` removes exactly the lines Set up added and reloads Hyprland, so the
plugin is only removed once Hyprland no longer loads it. If you added the line
yourself, delete it by hand first. SUPER + K then opens Omarchy's own list
again.

## How it stays safe

- While the viewer is open, Hyprland is in an empty submap, so pressing a
  shortcut only looks it up. Lookups stay off until that is confirmed.
- SUPER + K inside the overlay always restores your bindings, even if the
  shell stops responding. Last resort: `hyprctl dispatch 'hl.dsp.submap("reset")'`.
- Bindings marked universal (`submap_universal`) still run in every submap;
  the overlay warns when you have any.
- The list comes from Omarchy's own keybindings menu, so it matches
  `omarchy menu keybindings`. Like that menu, reading it loads your
  `hyprland.lua` with a stand-in `hl` and caches in `~/.cache/omarchy`.

## Requirements

Omarchy 4 (Quattro) with the Lua Hyprland config; last tested on Omarchy 4.6.2
with Hyprland 0.57.2. Uses `bash`, GNU `awk`, `jq`, `hyprctl`, `xkbcli` and `lua`,
all part of Omarchy. `python3` is optional (labels for non-Latin layouts).

## Notes

- Which keyboard you type on cannot be detected, only whether the computer
  is a laptop. The settings are kept in
  `~/.config/omarchy/extensions/extended-keybindings-viewer.json`
  (`"keyboard": "desktop" | "laptop" | "compact"`, `"shape": "iso" | "ansi"`,
  `"pointer": "mouse" | "touchpad"`, `"fullscreen"`). A touchpad has no
  middle or side buttons: bindings on them are listed but light nothing.
- Shortcuts are matched against Hyprland's first layout, from the main
  keyboard, read each time the overlay opens.
- Media keys and F13–F24 have no drawn key: they are listed and can be looked
  up, but light nothing.
- Two physical-key bindings (`code:NN`) with the same modifiers and
  description cannot be told apart.

## License

MIT
