# Mobile keyboard input for the Linux console

**Date:** 2026-12-12

## Result

`/linux/` now accepts text on touch devices. Tapping the terminal focuses a
hidden native input, which opens the device keyboard; a compact terminal key
bar supplies the keys phone keyboards lack.

- **Native keyboard:** text, Backspace, Enter, paste, IME/composition, UTF-8.
- **Key bar:** `Esc`, `Tab`, `Ctrl`, `Alt`, arrows, `Ctrl-C`, `Ctrl-D`,
  `Ctrl-Z`, `Paste`.
- **Sticky modifiers:** `Ctrl`/`Alt` toggle visually and apply to the next
  key/text, then clear.
- **Visibility:** shown by default on coarse-pointer devices, toggleable with
  the header **Keys** control, remembered in `localStorage`.
- Kernel/Size/Fit/Reboot controls are unchanged.

## Implementation

- `#terminal-input`: a 1×1 px, opacity-0 `<input>` with
  `autocomplete/autocapitalize/autocorrect=off`, `spellcheck=false`,
  `inputmode=text`, `enterkeyhint=send`, and an aria label. It is focusable,
  never `display:none`.
- Canvas `pointerdown`/`click` call `focus({ preventScroll: true })` inside the
  gesture and scroll the stage into view.
- `beforeinput` maps delete/line-break to `0x7f`/`\r`; `input` sends text and
  clears the value; composition suppresses duplicate sends; `keydown` handles
  physical special/control keys. The window `keydown` handler ignores input
  targets so nothing is sent twice.
- Key-bar buttons act on `pointerdown` with `preventDefault`, so the hidden
  input keeps focus and the soft keyboard stays open. Keyboard activation
  (`detail === 0`) is also supported.
- Paste goes through the existing `term_paste()` path; clipboard permission
  failure falls back to refocusing the input.

## Verification

- `node --check web/linux/linux.js` passes.
- Headless Chrome at 390×844 with touch emulation: **24/24 + 6/6 checks**,
  covering hidden-input attributes/focus, canvas tap focus, key-bar visibility
  and toggle, sticky Ctrl/Alt, exactly-one send for text, physical keys,
  Backspace/Enter, IME, mobile `beforeinput`, key-bar Ctrl-C/Up, paste, and no
  console errors. Size/Fit/Kernel controls still work.

## Caveat

Soft-keyboard behavior is browser-controlled. If a user dismisses the OS
keyboard while the hidden input stays focused, some iOS versions treat a
re-focus as a no-op; tapping the canvas again or using the key bar still
works.
