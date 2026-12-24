# .files

> This repository was vibed.
>
> I like a riced system as much as the next person, but the ten tools in here
> speak ten different config dialects, and I do not have the patience to learn
> all of them just to use my own computer. Most of this was written with an LLM
> — including this disclaimer (⌒_⌒;) — and kept once it looked right and
> stopped erroring.
>
> It work on my machine

Personal configuration for a Wayland desktop, themed around *Kill la Kill*. The palette
uses [Oxocarbon](https://github.com/nyoom-engineering/oxocarbon) as its starting point.

![Kill la Kill palette](docs/palette.svg)

The real files live in this repository. `~/.config` and `$HOME` hold symlinks
pointing back into it, created by `install.sh`.

## Screenshots

The bare desktop, and a session with a few of the themed applications open:

![Bare desktop](docs/klk-desktop.png)
![Themed applications](docs/klk-apps.png)

## Applications

| Tool | What is configured |
|------|--------------------|
| [sway](https://swaywm.org) | Three-monitor layout with per-monitor workspace banks, Dvorak input, 3px borders and 5px gaps with smart borders and gaps, media and brightness keys, region screenshots via grim and slurp, and a resize mode with an on-screen hint. Palette is pulled in with `include oxocarbon.txt`. |
| [waybar](https://github.com/Alexays/Waybar) | Two bars: a full one on the centre monitor and a workspaces-only bar on the side monitors, both bottom-anchored. Adds custom modules for AMD GPU load, VRAM and temperature, a cava audio visualiser, and battery levels for connected wireless peripherals. |
| [rofi](https://github.com/davatorium/rofi) | Application launcher and power menu. Both themes import one shared palette from `colors.rasi`, so the colours are defined in a single place. |
| [kitty](https://sw.kovidgoyal.net/kitty/) | Kill la Kill colours, JetBrains Mono Nerd Font at 12pt, beam cursor, 95% background opacity. |
| [Neovim](https://neovim.io) | The editor and IDE, set up by hand: a file tree, editor splits with their own tabs, a console panel, and language support for Kubernetes YAML, Rust, Go and C#. See [Editing](#editing). |
| [helix](https://helix-editor.com) | The previous editor, kept for now. Oxocarbon theme, shipped locally in `themes/` rather than relied on from upstream. C# language configuration. |
| [btop](https://github.com/aristocratos/btop) | Oxocarbon theme with gradient ramps for the CPU, memory and temperature meters. |
| [cava](https://github.com/karlstav/cava) | Eight-stop gradient from blue through gold to violet, plus GLSL shaders for the OpenGL output. |
| [mako](https://github.com/emersion/mako) | Notification daemon. Border colours follow sway's window colours — orange normally, red when urgent, grey for low priority. |
| GTK | No theme is installed. Stock Adwaita is repainted in place from `~/.config/gtk-3.0` and `~/.config/gtk-4.0`, which is the only route that reaches libadwaita applications — those ignore `~/.themes` entirely. Icons are Papirus-Dark. See [GTK](#gtk). |
| zsh | oh-my-zsh with the `bira` prompt and the docker, dotnet, git, kubectl and opentofu plugins. rbenv is initialised from `.zprofile`. See [The shell](#the-shell). |
| OpenCode | Kill la Kill theme using the same palette, with a transparent background so kitty's 95% opacity shows through. |

### Workspace layout

Workspaces are namespaced per monitor — `11`–`19` on the left, `21`–`29` on
the centre, `31`–`39` on the right — so each monitor owns an independent set
of nine. `sway/ws.sh` maps <kbd>Mod</kbd>+<kbd>1..9</kbd> onto whichever bank
belongs to the focused output, and waybar relabels them back to `1`–`9` for
display.

## Colour scheme

The Kill la Kill palette is defined once per tool in a dedicated palette file:

| Tool | Palette lives in |
|------|------------------|
| sway | `config/sway/oxocarbon.txt` |
| kitty | `config/kitty/oxocarbon.conf` |
| rofi | `config/rofi/colors.rasi` |
| btop | `config/btop/themes/oxocarbon.theme` |
| helix | `config/helix/themes/oxocarbon.toml` |
| nvim | `config/nvim/colors/killlakill.lua` |
| cava | `config/cava/config` |
| mako | `config/mako/config` |
| GTK 3 | `config/gtk-3.0/oxocarbon.css` |
| GTK 4 | `config/gtk-4.0/oxocarbon.css` |
| OpenCode | `config/opencode/themes/killlakill.json` |

| Role | Hex | | Accent | Hex |
|------|-----|-|--------|-----|
| base | `#212121` | | blue | `#79baff` |
| mantle | `#171717` | | lightblue | `#b1d9ff` |
| surface | `#2b2b2b` | | cyan | `#60e3df` |
| overlay | `#404040` | | teal | `#40c6bc` |
| muted | `#a3a3a3` | | green | `#9bd978` |
| text | `#e6e6e6` | | yellow | `#edb944` |
| bright | `#fafafa` | | brightyellow | `#f6d552` |
| orange | `#ff9052` | | red | `#ff7066` |
| | | | pink | `#ff8bcc` |
| | | | purple | `#c09cff` |

Ryūko and Senketsu supply the charcoal ground, orange focus, red errors
and gold warnings. Satsuki and Junketsu bring neutral greys, white text and
blue links. Mako’s green marks additions, Nonon’s pink highlights functions
in Helix, and Inumuta’s cyan and Ragyō’s violet round out the syntax colours.
The eight Cava bands cycle through the cast in both the terminal and Waybar.
The existing Oxocarbon filenames keep theme imports working.

GitHub renders colour swatches for backticked hex codes in issues, pull
requests and discussions, but not in README files — hence the SVG above.

### GTK

The two GTK palette files above are the same colours written twice, and the
files that use them look nothing alike: `config/gtk-4.0/gtk.css` is one import
line, `config/gtk-3.0/gtk.css` is two hundred lines of explicit rules. That is
not an oversight at either end.

No theme is installed. Stock Adwaita is repainted in place, because a theme in
`~/.themes` cannot colour a libadwaita application — those read
`~/.config/gtk-4.0/gtk.css` and nothing else. Redefining libadwaita's colour
names is enough on its own, since it resolves them while it runs.

GTK 3 does not work that way. Its Adwaita stylesheet defines the usual thirty-
six colour names, never refers to them again, and paints from some eight
hundred literal hex values. The names are there for other programs to read
out of the theme, not for the theme to draw with, so redefining them changes
nothing you can see. Every surface has to be named and repainted by hand, and
any surface the file misses keeps Adwaita's own grey.

Two traps came out of getting this wrong, both silent:

- The GTK 3 theme is `Adwaita` with `gtk-application-prefer-dark-theme`, never
  `Adwaita-dark`. `/usr/share/themes/Adwaita-dark` holds a `gtk-2.0` directory
  and nothing else, so GTK 3 cannot resolve it, falls back to its built-in
  default and lands on the *light* variant. Naming it produces a white
  desktop with no error anywhere.
- Asking GTK what a colour name resolves to proves nothing on GTK 3, since the
  definition comes from these files whichever theme won. Ask what it paints,
  or take a screenshot and count the colours.

## Fonts

| Font | Used by |
|------|---------|
| JetBrains Mono Nerd Font | kitty, rofi |
| Iosevka Nerd Font | waybar, mako |
| Roboto | sway window titles, GTK applications |

Two monospace families rather than one is not a decision so much as an
accident. See [TODO](#todo).

## Layout

| Path | Links to | Contents |
|------|----------|----------|
| `config/` | `~/.config/<name>` | `broot` `btop` `cava` `gtk-3.0` `gtk-4.0` `helix` `kitty` `mako` `nvim` `rofi` `sway` `waybar` `zellij` |
| `home/` | `~/<name>` | `.zshrc` `.zprofile` |

zsh reads from `$HOME` rather than `~/.config`, which is why it sits in
`home/` instead of alongside the rest.

Directories are linked whole rather than file by file. That keeps the number
of links small, means a new file inside a configuration directory is tracked
without touching `install.sh`, and avoids the usual symlink hazard: an
application that saves settings by writing a temporary file and renaming it
over the original would replace a file-level symlink with a real file and
silently stop updating the repository. btop rewrites its own config file on
exit, so it is exactly the kind of application this guards against. With the
directory linked instead, the file it rewrites is the real one in here.

## Installing

    git clone git@github.com:MalumAtire832/DotFiles.git ~/.files
    ~/.files/install.sh

`install.sh` is idempotent. A target that is already the right symlink is left
alone; anything real found in the way is moved to `<path>.backup-<timestamp>`
rather than overwritten. Re-run it after adding a directory.

### Requirements

Beyond the eleven applications above:

| Need | For |
|------|-----|
| `grim`, `slurp`, `wl-clipboard` | screenshots |
| `playerctl`, `pactl` | media keys, waybar's mpris and audio modules |
| `light` | brightness keys |
| `upower` | wireless peripheral battery levels |
| `jq`, `awk` | waybar scripts |
| `bluetoothctl` | device group in waybar |
| `rbenv` | zsh startup, via `.zprofile` |
| `oh-my-zsh` | the shell; `home/.zshrc` is its config file |
| `nvim`, `zellij` | the editor and its workspaces; see [Editing](#editing) |
| `git`, `gcc`, `tree-sitter` | nvim's plugin and tree-sitter parser installs |
| `rust-analyzer`, `gopls`, `csharp-ls`, `yaml-language-server` | nvim's language servers; see [Editing](#editing) |
| `broot` | browsing files from a plain shell |
| `lazygit` | the second tab of the `ide` zellij layout |
| JetBrains Mono Nerd Font, Iosevka Nerd Font, Roboto | see [Fonts](#fonts) |

The GPU modules read AMD `amdgpu` sysfs paths and pick the discrete card by
VRAM size. They will report nothing on non-AMD hardware.

Hardware specifics that will need editing on another machine: the output
names `DP-1`, `DP-2` and `HDMI-A-1`, and their resolutions and rotations, in
`config/sway/config`.

## The shell

zsh with [oh-my-zsh](https://ohmyz.sh/), which is why `home/.zshrc` is mostly
oh-my-zsh's template. `ZSH_THEME="bira"` draws the prompt and the plugin list
is `docker dotnet git kubectl opentofu`.

oh-my-zsh itself is not tracked here. It installs to `~/.oh-my-zsh` as a git
clone that updates itself, and the only part of it that is configuration is
`.zshrc` — so that single file is the whole of it, and there is no
`config/oh-my-zsh/`.

It also means oh-my-zsh already sets up history, completion and the
Home/End/Delete/word-skip key bindings, so this file does not. An earlier
version hand-rolled all three; they were removed when oh-my-zsh arrived,
along with an `XDG_CURRENT_DESKTOP` export that was quietly overwriting the
session's own `sway:wlroots:swayfx` with a bare `sway`.

Anything you add goes after `source $ZSH/oh-my-zsh.sh`, or oh-my-zsh loads
over the top of it.

## Editing

The editor is Neovim 0.12, set up by hand in `config/nvim` as an IDE: a
handful of plugins, installed by Neovim's built-in `vim.pack`, and
everything else Neovim's own. LazyVim was used before and dropped for
bringing more than was asked for.

`ide` (or `nvim .`) opens a project folder in the IDE layout:

```
┌─────────┬────────────────────────────────────────────────────┐
│         │ NORMAL  main.rs  config.rs ●        E1 W2 rust 14:9│
│  tree   │  editor                                            │
│         ├────────────────────────────────────────────────────┤
│         │  Terminal                                          │
└─────────┴────────────────────────────────────────────────────┘
```

- The tree runs the full height on the left and follows the file being
  edited.
- Each editor split has a bar at its top: the mode (focused split only), the
  split's own tabs, and its status. There is no bar along the bottom.
  Clicking a tab's name switches to it; clicking the × at its right edge
  closes it, as Space q does.
- The console panel sits under the editors at 20% of the height, with a
  terminal. Ctrl+` hides and shows it.
- The `:` and `/` command line and messages appear as popups, through noice.
- Ctrl+T opens one search popup with three tabs, as Visual Studio's Ctrl+T
  does: Files (names matched against the whole path), Text (the contents of
  every file, through ripgrep) and Symbols (types and methods, from the
  language server). Tab and Shift+Tab switch tabs and keep what was typed.
  Hidden files are included, `.git/` and whatever `.gitignore` excludes are
  not.
- Space g opens lazygit in a large popup; quitting it returns to the code.
  Changed lines are marked in the margin by gitsigns.

`nvim <file>` (as `git commit` or `kubectl edit` use it) gets a plain
editor without the tree or panel.

| File | What it does |
|------|--------------|
| `init.lua` | options, and the language servers' folders on `PATH` |
| `lua/plugins.lua` | nvim-lspconfig (server defaults), nvim-treesitter (highlighting parsers), nvim-tree (the tree) with nvim-web-devicons (file-type icons, also in the search popup), noice and nui (command-line popup), tiny-inline-diagnostic (problem messages), Telescope with plenary and fzf-native (search), gitsigns (changed-line marks) |
| `lua/ide/` | the layout: `bar.lua` the split bars and per-split tabs, `panel.lua` the console panel, `init.lua` the start-up layout, `search.lua` the three-tab search popup, `lazygit.lua` the lazygit popup |
| `lua/lsp.lua` | the servers; completion; how problems show; inlay hints; format on save; recognising Kubernetes manifests |
| `lua/keymaps.lua` | the keys below, Tab to accept a completion |
| `lsp/yamlls.lua`, `lsp/gopls.lua` | per-server settings |
| `tools/screenshot.sh` | screenshots of the setup as it really renders, in kitty inside a hidden sway session; `tools/scenarios/` holds the scripts that drive it. Not loaded by nvim |

Four languages are supported, each by its own server, installed outside
this repository:

| Language | Server | Installed with |
|----------|--------|----------------|
| Kubernetes YAML | yaml-language-server | `npm install -g yaml-language-server` |
| Rust | rust-analyzer | `rustup component add rust-analyzer` |
| Go | gopls | `go install golang.org/x/tools/gopls@latest` |
| C# | csharp-ls | `dotnet tool install -g csharp-ls` |

- Kubernetes manifests are recognised by their content (an `apiVersion:` and
  a `kind:` line) in any project, and checked against the Kubernetes schema;
  Helm templates are skipped. Other YAML gets SchemaStore's schemas by file
  name, so docker-compose and CI files are checked as what they are.
- Problems are wavy underlines (red error, amber warning, grey hint) with a
  mark in the margin; the message shows only for the cursor's line.
- Every file is formatted on save; Go's imports are tidied too.
- Inlay hints (types written into the code in grey) are on for Rust and Go,
  off for C#; Space c h toggles them.

### Keys

Space is the command hub: pressing it shows a menu of every key that can
follow, with its name (which-key). Everything is in there; a few things also
have a direct key.

```
Space
 ├ s  Search…              (also Ctrl+T)
 ├ e  Tree                 (in the tree, W collapses every folder)
 ├ p  Panel                (also Ctrl+`)
 ├ g  Git (lazygit)
 ├ q  Close tab            (the last tab closes its split, unless it is the only one)
 ├ w  Window ▸  h Split horizontal · v Split vertical · q Close split · = Equal sizes
 └ c  Code ▸    d Definition · i Implementation · u Usages · r Rename ·
                R Refactor / fix… · k Documentation · s Signature help ·
                f Format · h Inlay hints
```

h/j/k/l are not a row on Dvorak, so moving is on the arrow keys, with the
modifier naming the layer, as on the rest of the desktop:

| Keys | Moves between |
|------|---------------|
| Super+arrows | sway windows |
| Ctrl+arrows | the IDE's tiles: tree, editor splits, panel (also from inside the panel's terminal) |
| Shift+←/→ | the current split's tabs |

Ctrl+Shift+arrows are kitty's, for its own tabs. Tab accepts a completion.
Ctrl+S saves, in normal and insert mode; a file without a name asks for one
first. Ctrl+K in insert mode shows the parameters of the function being
called.
Neovim's own keys (`gd`, `grn`, `K`, `]d` and the rest) keep working
underneath; the menu makes them unnecessary.

Several of these knowingly depart from Neovim's conventions, to keep habits
from sway, zellij and the IDEs in daily use. `vault/` has a note on each,
with the reason.

Back and forward through where you have been are Neovim's own Ctrl+O and
Ctrl+I for now.

Plugins and parsers install themselves on first start; Telescope's
fzf-native matcher is compiled with `make` the first time, which needs `gcc`.
lazygit is installed separately. There is no debugger or test runner yet.

The colours are the desktop's Kill la Kill palette, in nvim's own colour file
`colors/killlakill.lua`, with the code coloured as the previous setup's
"Junketsu" did: keywords violet, functions cyan, types light blue, fields
blue, strings green, numbers gold. The editor, tree and panel have no
background of their own, so kitty's see-through one shows the wallpaper;
popups keep a solid, darker one behind an orange frame.

zellij is no longer used for the IDE; `config/zellij` and its layouts remain
until they are removed.

## Browsing files

`broot` is kept for browsing from a plain shell. It is no longer part of any
layout and has no custom verbs: Enter opens a text file in `$EDITOR` and
anything else with `xdg-open`. Start it with `br`, not bare `broot`: the
`br()` function in `.zshrc` is what leaves the shell in the directory you
quit in.

## Adding a tool

Move its directory into `config/` and re-run `install.sh`. Nothing else needs
changing — `.gitignore` excludes specific known files rather than everything
by default.

## Wallpapers

![Kill la Kill desktop at 70% eye height](docs/klk.png)

`config/sway/wallpapers/` holds the backgrounds, named
`wallpaper_<output>_<n>` so a rotation script has something predictable to
walk. Set 2 places the title on the centre display and Senketsu’s eyes on the
portrait displays. The original artwork ended mid-eye at both edges. The reconstructed
tips fit inside a 1800-pixel-high design on each 2560-pixel screen with matching
charcoal above and below. Open [the preview](docs/klk.html) locally to try
other sizes without changing Sway.

## TODO

- Settle on one monospace family. kitty and rofi use JetBrains Mono, waybar
  and mako use Iosevka; there is no reason for both.
- Remove the `swaylock.sh` binding from `sway/config`, or write the script.
  Locking is disabled, so the binding currently points at nothing.
- `config/sway/theme` is an empty file that nothing reads.
- `config/zellij/config.kdl` is 24 KB, nearly all of it upstream's commented
  defaults. Only the `theme` line and the `themes` block are actually ours.
  Worth pruning to the settings that differ.
- There is no key binding that summons broot; the layout is the only route to
  it. A binding that opens broot in a floating pane would finish the job.
- GTK 2 is not configured here. `~/.gtkrc-2.0` is written by LXAppearance,
  sits outside this repository and names a theme installed in `~/.themes`.
  Almost nothing is GTK 2 any more, so it is left alone — but if that theme is
  ever removed, GTK 2 applications drop back to Raleigh.
- nvim: the remaining design topics are debugging, tests and the panel's
  Output, Tests and Debug tabs (filling the Space d and Space t groups). Keys
  for back and forward through where you have been are parked; Neovim's
  Ctrl+O and Ctrl+I work meanwhile.
- nvim, Rust (noticed, not required): one mistake can fill a six-line problem
  bubble. rust-analyzer reports an error itself and the compiler check that
  runs on save reports it again ("expected u16, found &'static str" plus
  "mismatched types"), the split bar counts it twice (E2), and the related
  notes ("↳ expected due to this") are listed too. On the transparent
  background the bubble also covers the code on the lines below it. Possible
  fix: drop
  rust-analyzer's own copy of errors the compiler also reports, and leave the
  related notes out of the bubble.
- nvim, C#: renaming a class whose file carries its name (`ItemStore` in
  `ItemStore.cs`) should rename the file too, as Rider does. csharp-ls renames
  every use across the project but leaves the file name as it was.

## Uninstalling

Remove the symlink and move the real directory back:

    rm ~/.config/sway
    mv ~/.files/config/sway ~/.config/sway
