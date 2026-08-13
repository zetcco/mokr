import Cocoa
import Carbon.HIToolbox 

// H/J/K/L → Left/Down/Up/Right
let arrowMap: [CGKeyCode: CGKeyCode] = [
  CGKeyCode(kVK_ANSI_H): CGKeyCode(kVK_LeftArrow),
  CGKeyCode(kVK_ANSI_J): CGKeyCode(kVK_DownArrow),
  CGKeyCode(kVK_ANSI_K): CGKeyCode(kVK_UpArrow),
  CGKeyCode(kVK_ANSI_L): CGKeyCode(kVK_RightArrow),
]

// Helper to post a keyDown+keyUp with specific flags
func post(_ key: CGKeyCode, flags: CGEventFlags = []) {
  let src  = CGEventSource(stateID: .hidSystemState)
  let down = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: true)!
  down.flags = flags
  down.post(tap: .cghidEventTap)
  let up   = CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: false)!
  up.flags = flags
  up.post(tap: .cghidEventTap)
}

func installEventTap() {
  let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
  guard let tap = CGEvent.tapCreate(
    tap: .cgSessionEventTap,
    place: .headInsertEventTap,
    options: .defaultTap,
    eventsOfInterest: mask,
    callback: { _, _, event, _ in
      let code  = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
      let flags = event.flags

      // Cmd+1 → Cmd+Shift+` (cycle windows backward), independent of CapsLock/Control
      if code == CGKeyCode(kVK_ANSI_1),
         flags.contains(.maskCommand),
         !flags.contains(.maskShift),
         !flags.contains(.maskAlternate),
         !flags.contains(.maskControl) {
        post(CGKeyCode(kVK_ANSI_Grave), flags: [.maskCommand, .maskShift])
        return nil
      }

      // Only consider events with the remapped CapsLock→Control held
      if flags.contains(.maskControl) {
        // 1) Vim arrows (char or word)
        if let arrow = arrowMap[code] {
          var sendFlags: CGEventFlags = []
          if flags.contains(.maskAlternate) { sendFlags.insert(.maskAlternate) }
          if flags.contains(.maskShift)    { sendFlags.insert(.maskShift) }
          post(arrow, flags: sendFlags)
          return nil
        }

        // 2) Cmd+Left / Cmd+Right via [ and ]
        if code == CGKeyCode(kVK_ANSI_LeftBracket) {
          // CapsLock+[ → Command+Left Arrow (±Shift)
          var sendFlags: CGEventFlags = [.maskCommand]
          if flags.contains(.maskShift) { sendFlags.insert(.maskShift) }
          post(CGKeyCode(kVK_LeftArrow), flags: sendFlags)
          return nil
        }
        if code == CGKeyCode(kVK_ANSI_RightBracket) {
          // CapsLock+] → Command+Right Arrow (±Shift)
          var sendFlags: CGEventFlags = [.maskCommand]
          if flags.contains(.maskShift) { sendFlags.insert(.maskShift) }
          post(CGKeyCode(kVK_RightArrow), flags: sendFlags)
          return nil
        }

        // 3) Screenshot UI (Cmd+Shift+5) via P
        if code == CGKeyCode(kVK_ANSI_P) {
          post(CGKeyCode(kVK_ANSI_5), flags: [.maskCommand, .maskShift])
          return nil
        }

        // 4) TRIGGER FLAMOJI (Cmd + Option + E) via Dot (.)
        if code == CGKeyCode(kVK_ANSI_Period) {
          post(CGKeyCode(kVK_ANSI_E), flags: [.maskCommand, .maskAlternate])
          return nil
        }
      }

      return Unmanaged.passRetained(event)
    },
    userInfo: nil
  ) else {
    fatalError("Unable to create event tap—check Accessibility permissions")
  }

  let runLoopSrc = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
  CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSrc, .commonModes)
  CGEvent.tapEnable(tap: tap, enable: true)
  CFRunLoopRun()
}

installEventTap()
