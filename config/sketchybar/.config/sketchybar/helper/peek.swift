// Top-edge peek: lets the macOS menu bar and sketchybar share the top strip.
// The bar is always topmost, so its items take clicks, but its full-width
// window would also cover the menu bar's own menus. So the bar follows the
// real menu bar: macOS lists it as a window named "Menubar", parked just off
// screen (y = -height) while auto-hidden. When it starts sliding in (the
// pointer reached the top edge), the bar slides up and out of its way; once
// it's fully gone again, the bar slides back. Following its actual position
// keeps the two from overlapping or both disappearing.
//
// Checks 20 times a second while the pointer is near the top or a swap is
// under way, once a second otherwise; each check is about a millisecond.
// Needs no permission. Exits when sketchybar does.
// Usage: peek <sketchybar pid>. Built and started by plugins/peek.sh.

import AppKit

let sketchybarPID = pid_t(CommandLine.arguments.dropFirst().first ?? "") ?? 0
var barOut = false
var tick = 0

func sketchybar(_ args: [String]) {
  let p = Process()
  p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
  p.arguments = ["sketchybar"] + args
  try? p.run()
}

// Is any display's menu bar showing, even partly? (y > -height)
func menuBarShowing() -> Bool {
  guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .optionAll], kCGNullWindowID)
    as? [[String: Any]] else { return false }
  return list.contains { w in
    guard (w[kCGWindowOwnerName as String] as? String) == "Window Server",
      (w[kCGWindowName as String] as? String) == "Menubar",
      let b = w[kCGWindowBounds as String] as? [String: CGFloat],
      let y = b["Y"], let h = b["Height"] else { return false }
    return y > -h + 1
  }
}

// Pointer within the top 60pt of its screen: a peek may be starting
func pointerNearTop() -> Bool {
  let at = NSEvent.mouseLocation
  guard let screen = NSScreen.screens.first(where: { NSMouseInRect(at, $0.frame, false) }) else { return false }
  return screen.frame.maxY - at.y <= 60
}

func update() {
  let showing = menuBarShowing()
  if showing && !barOut {
    barOut = true
    sketchybar(["--animate", "tanh", "12", "--bar", "y_offset=-50"])
  } else if !showing && barOut {
    barOut = false
    sketchybar(["--animate", "tanh", "12", "--bar", "y_offset=0"])
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)  // no Dock icon, no menu bar of its own

Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
  tick += 1
  // fast while something may be happening, about once a second otherwise
  if barOut || pointerNearTop() || tick % 20 == 0 { update() }
  if tick % 20 == 0 && sketchybarPID > 0 && kill(sketchybarPID, 0) != 0 { exit(0) }
}

app.run()
