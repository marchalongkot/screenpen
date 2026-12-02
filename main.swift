// ScreenPen — laser pointer + pen that draws on top of any app (Keynote slideshow included).
// Hotkeys (work from any app):  ⌃⌥L laser   ⌃⌥P pen   ⌃⌥C clear
// While the pen is on:  1-6 colours, [ ] thinner/thicker, Z undo, C clear,
//                       Esc / arrows / space / clicker = put the pen away (ink clears).
import Cocoa
import Carbon.HIToolbox

enum Mode { case off, laser, pen }

struct Stroke {
    var points: [NSPoint]
    var color: NSColor
    var width: CGFloat
}

// A non-activating panel: it takes mouse clicks but never steals focus from Keynote,
// so the slideshow keeps running while you draw.
final class OverlayWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class OverlayView: NSView {
    var strokes: [Stroke] = []
    var current: Stroke?
    var laserPoint: NSPoint?
    weak var app: AppController?

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.set()
        dirtyRect.fill(using: .copy)
        for s in strokes { drawStroke(s) }
        if let c = current { drawStroke(c) }
        if let p = laserPoint { drawLaser(at: p) }
    }

    private func drawStroke(_ s: Stroke) {
        guard let first = s.points.first else { return }
        let path = NSBezierPath()
        path.lineWidth = s.width
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        path.move(to: first)
        if s.points.count == 1 { path.line(to: NSPoint(x: first.x + 0.1, y: first.y)) }
        for p in s.points.dropFirst() { path.line(to: p) }
        s.color.setStroke()
        path.stroke()
    }

    private func drawLaser(at p: NSPoint) {
        let rings: [(CGFloat, CGFloat)] = [(22, 0.10), (15, 0.20), (10, 0.45)]
        for (r, a) in rings {
            NSColor.systemRed.withAlphaComponent(a).setFill()
            NSBezierPath(ovalIn: NSRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)).fill()
        }
        NSColor.systemRed.setFill()
        NSBezierPath(ovalIn: NSRect(x: p.x - 6, y: p.y - 6, width: 12, height: 12)).fill()
        NSColor.white.withAlphaComponent(0.9).setFill()
        NSBezierPath(ovalIn: NSRect(x: p.x - 2, y: p.y - 2, width: 4, height: 4)).fill()
    }

    override func mouseDown(with e: NSEvent) {
        guard let app = app, app.mode == .pen else { return }
        let p = convert(e.locationInWindow, from: nil)
        current = Stroke(points: [p], color: app.color, width: app.width)
        needsDisplay = true
    }

    override func mouseDragged(with e: NSEvent) {
        guard current != nil else { return }
        current!.points.append(convert(e.locationInWindow, from: nil))
        needsDisplay = true
    }

    override func mouseUp(with e: NSEvent) {
        if let c = current {
            strokes.append(c)
            app?.history.append(self)
        }
        current = nil
        needsDisplay = true
    }

}

final class AppController: NSObject, NSApplicationDelegate {
    var windows: [OverlayWindow] = []
    var views: [OverlayView] = []
    var mode: Mode = .off
    var color: NSColor = .systemRed
    var width: CGFloat = 5
    var history: [OverlayView] = []
    var statusItem: NSStatusItem!
    var previousApp: NSRunningApplication?
    var hotKeyRefs: [EventHotKeyRef?] = []
    var laserItem: NSMenuItem!
    var penItem: NSMenuItem!

    let colors: [NSColor] = [.systemRed, .systemBlue, .systemGreen, .systemYellow, .black, .white]

    func applicationDidFinishLaunching(_ n: Notification) {
        buildWindows()
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        setupStatusItem()
        registerHotKeys()
        watchSlideKeys()
        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
    }

    // MARK: windows

    func buildWindows() {
        for w in windows { w.orderOut(nil) }
        windows = []; views = []; history = []
        for screen in NSScreen.screens {
            let w = OverlayWindow(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                                  backing: .buffered, defer: false)
            w.becomesKeyOnlyIfNeeded = true
            w.hidesOnDeactivate = false
            w.setFrame(screen.frame, display: false)
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false
            w.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()) + 1)
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            w.ignoresMouseEvents = (mode != .pen)
            w.isReleasedWhenClosed = false
            let v = OverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))
            v.app = self
            w.contentView = v
            w.orderFrontRegardless()
            windows.append(w); views.append(v)
        }
    }

    @objc func screensChanged() { buildWindows() }

    // MARK: modes

    func setMode(_ m: Mode) {
        let old = mode
        if old == m { return }
        mode = m

        if old == .pen {
            clearInk()
            for w in windows { w.ignoresMouseEvents = true }
            unregisterPenKeys()
        }
        if old == .laser {
            for v in views { v.laserPoint = nil; v.needsDisplay = true }
        }
        if m == .pen {
            // Never activate ScreenPen: Keynote must stay the active app or it ends the slideshow.
            for w in windows { w.ignoresMouseEvents = false; w.orderFrontRegardless() }
            registerPenKeys()
        }
        updateStatus()
    }

    func toggle(_ m: Mode) { setMode(mode == m ? .off : m) }

    func clearInk() {
        for v in views { v.strokes = []; v.current = nil; v.needsDisplay = true }
        history = []
    }

    func undo() {
        guard let v = history.popLast() else { return }
        if !v.strokes.isEmpty { v.strokes.removeLast() }
        v.needsDisplay = true
    }

    func tick() {
        guard mode == .laser else { return }
        let mouse = NSEvent.mouseLocation
        for (i, w) in windows.enumerated() {
            let v = views[i]
            var p: NSPoint? = nil
            if NSMouseInRect(mouse, w.frame, false) {
                p = NSPoint(x: mouse.x - w.frame.minX, y: mouse.y - w.frame.minY)
            }
            if p != v.laserPoint { v.laserPoint = p; v.needsDisplay = true }
        }
    }

    // Pen keys are grabbed only while the pen is on (so Keynote never sees them),
    // and released the moment the pen is put away.
    var penKeyRefs: [EventHotKeyRef?] = []
    let penKeys: [(Int, UInt32)] = [
        (kVK_Escape, 100), (kVK_ANSI_Z, 101), (kVK_ANSI_C, 102),
        (kVK_ANSI_1, 111), (kVK_ANSI_2, 112), (kVK_ANSI_3, 113),
        (kVK_ANSI_4, 114), (kVK_ANSI_5, 115), (kVK_ANSI_6, 116),
        (kVK_ANSI_LeftBracket, 120), (kVK_ANSI_RightBracket, 121),
    ]

    func registerPenKeys() {
        unregisterPenKeys()
        for (key, id) in penKeys {
            var ref: EventHotKeyRef?
            let hkid = EventHotKeyID(signature: OSType(0x5350454E), id: id)
            RegisterEventHotKey(UInt32(key), 0, hkid, GetApplicationEventTarget(), 0, &ref)
            penKeyRefs.append(ref)
        }
    }

    func unregisterPenKeys() {
        for r in penKeyRefs { if let r = r { UnregisterEventHotKey(r) } }
        penKeyRefs = []
    }

    // Slide-change keys still go to Keynote; we only watch them (needs Accessibility
    // permission) so the ink clears and the pen is put away when the slide moves.
    func watchSlideKeys() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self = self, self.mode == .pen else { return }
            switch Int(e.keyCode) {
            case kVK_RightArrow, kVK_LeftArrow, kVK_UpArrow, kVK_DownArrow,
                 kVK_Space, kVK_PageDown, kVK_PageUp, kVK_Return:
                DispatchQueue.main.async { self.setMode(.off) }
            default: break
            }
        }
    }

    // MARK: menu bar

    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        laserItem = NSMenuItem(title: "Laser pointer   ⌃⌥L", action: #selector(menuLaser), keyEquivalent: "")
        penItem = NSMenuItem(title: "Draw on screen   ⌃⌥P", action: #selector(menuPen), keyEquivalent: "")
        let clear = NSMenuItem(title: "Clear drawing   ⌃⌥C", action: #selector(menuClear), keyEquivalent: "")
        for i in [laserItem!, penItem!, clear] { i.target = self; menu.addItem(i) }
        menu.addItem(.separator())
        let help = NSMenuItem(title: "Pen keys: 1-6 colour · [ ] size · Z undo · Esc done", action: nil, keyEquivalent: "")
        help.isEnabled = false
        menu.addItem(help)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit ScreenPen by March", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
        statusItem.menu = menu
        updateStatus()
    }

    func updateStatus() {
        switch mode {
        case .off: statusItem.button?.title = "✎"
        case .laser: statusItem.button?.title = "🔴"
        case .pen: statusItem.button?.title = "✎ PEN"
        }
        laserItem.state = mode == .laser ? .on : .off
        penItem.state = mode == .pen ? .on : .off
    }

    @objc func menuLaser() { toggle(.laser) }
    @objc func menuPen() { toggle(.pen) }
    @objc func menuClear() { clearInk() }

    // MARK: global hotkeys (Carbon — no special permission needed)

    func registerHotKeys() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { (_, event, userData) -> OSStatus in
            var hk = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
            let me = Unmanaged<AppController>.fromOpaque(userData!).takeUnretainedValue()
            DispatchQueue.main.async { me.hotKey(Int(hk.id)) }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), nil)

        func reg(_ key: Int, _ id: UInt32) {
            var ref: EventHotKeyRef?
            let hkid = EventHotKeyID(signature: OSType(0x5350454E), id: id)
            RegisterEventHotKey(UInt32(key), UInt32(controlKey | optionKey), hkid,
                                GetApplicationEventTarget(), 0, &ref)
            hotKeyRefs.append(ref)
        }
        reg(kVK_ANSI_L, 1)
        reg(kVK_ANSI_P, 2)
        reg(kVK_ANSI_C, 3)
    }

    func hotKey(_ id: Int) {
        switch id {
        case 1: toggle(.laser)
        case 2: toggle(.pen)
        case 3: clearInk()
        case 100: setMode(.off)
        case 101: undo()
        case 102: clearInk()
        case 111...116: color = colors[id - 111]
        case 120: width = max(2, width - 2)
        case 121: width = min(30, width + 2)
        default: break
        }
    }
}

let app = NSApplication.shared
let controller = AppController()
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()
