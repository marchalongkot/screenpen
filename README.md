# ScreenPen by March

A tiny free Mac menu-bar app that gives you a **laser pointer** and a **pen to write on screen** while you present — on top of Keynote, PowerPoint, a PDF, a browser, anything.

Made for presenting `.pptx` files in **Keynote** (free on every Mac) with two screens, so you don't need a PowerPoint subscription just to present.

- Red laser dot that follows your mouse
- Draw on the slide in 6 colours, change pen size, undo
- Works on two screens: point or draw wherever your mouse is
- Never steals focus, so the Keynote slideshow keeps running while you draw
- Changing the slide (arrow keys or clicker) wipes the ink automatically

## Keys

| Do this | Press |
|---|---|
| Laser pointer on / off | **⌃ Control + ⌥ Option + L** |
| Pen on / off (drag the mouse to write) | **⌃ Control + ⌥ Option + P** |
| Clear the drawing | **⌃ Control + ⌥ Option + C** |

While the pen is on:

| Key | Does |
|---|---|
| 1 2 3 4 5 6 | red, blue, green, yellow, black, white |
| [ ] | thinner / thicker pen |
| Z | undo last line |
| Esc | put the pen away (ink clears) |
| → ← Space / clicker | next or previous slide, and the ink clears |

You can also use the **✎** icon in the menu bar.

## Install (ready-made app)

1. Download **ScreenPen-by-March.zip** from [Releases](../../releases) and unzip it.
2. Drag **ScreenPen by March.app** into your **Applications** folder.
3. The first time, **right-click the app → Open → Open**. (The app isn't signed with a paid Apple developer account, so macOS shows an "unidentified developer" warning. Right-click → Open gets past it once.)
   If macOS still blocks it: **System Settings → Privacy & Security → Open Anyway**.
4. When asked, allow **Accessibility** (System Settings → Privacy & Security → Accessibility → turn on ScreenPen by March). This only lets the app notice when you change slides so it can wipe the ink. Everything else works without it.

Optional: start it automatically — **System Settings → General → Login Items → +** → ScreenPen by March.

## Using it with Keynote

- Open your `.pptx` in Keynote (right-click → Open With → Keynote).
- Two screens: **Keynote → Settings → Slideshow** → turn on *Use alternate display to view presenter display*.
- If the dot or pen doesn't appear over the slideshow: in the same Slideshow settings, turn on **Allow Mission Control, Dashboard and others to use screen**.

## Build it yourself

Needs macOS 13+ and Xcode Command Line Tools (`xcode-select --install`).

```
git clone https://github.com/marchalongkot/screenpen-by-march.git
bash screenpen-by-march/build.sh
```

The app appears in `build/`. Drag it into Applications.

## License

MIT — free to use, change and share.
