# Hex Dictation for Serpantinum

A bar module for [Hex](https://github.com/anomalyco/hex) voice dictation. While Hex records, the mic turns into bars that move with your voice, in your theme's color. While it transcribes, they ripple.

## Needs

- Serpantinum 2.8.0 or newer
- [Hex](https://github.com/anomalyco/hex), running (tested with 3.9.1 on Linux)
- `cava` and `bash`
- PipeWire or PulseAudio

## Install

```sh
serpantinum plugin install ddewar/serpantinum-hex-dictation
```

Then add **Hex Dictation** to your bar in **Settings → Bar → General**.

## Set up your keybind (required)

The module does nothing while idle, so your dictation keybind has to wake it. Add `serpantinum plugin ipc ddewar.hex-dictation poke` after the Hex command. This example holds F9 to talk.

Hyprland, Lua config:

```lua
hl.bind("F9", hl.dsp.exec_cmd("hex dictation start; serpantinum plugin ipc ddewar.hex-dictation poke"))
hl.bind("F9", hl.dsp.exec_cmd("hex dictation stop; serpantinum plugin ipc ddewar.hex-dictation poke"), { release = true })
```

Hyprland, `hyprland.conf` (not tested):

```
bind  = , F9, exec, hex dictation start; serpantinum plugin ipc ddewar.hex-dictation poke
bindr = , F9, exec, hex dictation stop; serpantinum plugin ipc ddewar.hex-dictation poke
```

Recordings started by Hex's own shortcut will not show, since nothing wakes the module.

Hex's on-screen popup shows the same thing. To hide it:

```sh
hex settings set indicator_position hidden
```

## Settings

- **Show only while listening**: the mic takes no room on the bar until you dictate.
- **Width**: how many bars to draw, from 5 to 40. A vertical bar always draws 5.

Click the mic to start or stop dictation. Right-click to paste the last one.

## What it runs

- `hex status --json`, four times a second, only while recording or transcribing
- `hex dictation toggle` and `hex paste-last`, when you click
- `cava`, only while recording, to read the level of your **default** microphone. If Hex uses a different microphone, the bars follow the default one.

Nothing is sent over the network or saved.
