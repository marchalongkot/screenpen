# ScreenPen by March

A tiny free Mac menu-bar app that gives you a **laser pointer** and a **pen to write on screen** while you present — on top of Keynote, PowerPoint, a PDF, a browser, anything.

Made for presenting `.pptx` files in **Keynote** (free on every Mac) with two screens, so you don't need a PowerPoint subscription just to present.

## Why I made this

I was paying for a Microsoft 365 subscription for one reason: to **present** my PowerPoint files. I didn't use it to make slides. I only used it to stand in front of people with two screens, slides on the projector and my notes on my laptop.

Then I realised Keynote, which comes free with every Mac, already does that. It opens `.pptx` files and has the same two-screen presenter view. So I could cancel the subscription.

But two things were missing, and I use them every time I present:

1. **No laser pointer.** In PowerPoint I could point at a number or a chart so the room knew exactly where to look. In Keynote on the Mac there is no laser pointer, only the plain mouse arrow.
2. **No pen to write on the slide.** I like to circle a number, underline a line or draw an arrow while I talk. Keynote on the Mac can't do that during a slideshow.

The tools I found for this were paid, or they took over the screen and **stopped my Keynote slideshow** the moment I started drawing.

So I made ScreenPen by March. It's a small free app that adds exactly those two things, a laser dot and a pen, on top of any presentation app, without interrupting the slideshow. With Keynote plus ScreenPen I have everything I used PowerPoint for, and I don't pay a monthly subscription just to present.

If you're paying for PowerPoint only to present, this might save you the subscription too.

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
