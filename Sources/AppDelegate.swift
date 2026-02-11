import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let stickiesManager = StickiesManager()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: 30)

        if let button = statusItem.button {
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.action = #selector(statusItemClicked(_:))
            button.target = self
        }

        stickiesManager.onStateChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.updateIcon()
            }
        }

        updateIcon()
    }

    @objc private func statusItemClicked(_ sender: Any?) {
        guard let event = NSApp.currentEvent else { return }

        switch event.type {
        case .rightMouseUp:
            showContextMenu()
        default:
            stickiesManager.toggle()
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()
        menu.addItem(
            NSMenuItem(
                title: "Quit Shy Stickies", action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"))

        statusItem.menu = menu
        statusItem.button?.performClick(nil)

        DispatchQueue.main.async { [weak self] in
            self?.statusItem.menu = nil
        }
    }

    private func updateIcon() {
        guard let button = statusItem.button else { return }

        let w: CGFloat = 28
        let h: CGFloat = 22
        let size = NSSize(width: w, height: h)
        let image = NSImage(size: size, flipped: true) { rect in
            NSColor.black.set()

            let wallY: CGFloat = 17
            let cx: CGFloat = w / 2

            // Wall line across the top
            let wall = NSBezierPath()
            wall.move(to: NSPoint(x: 0.5, y: wallY))
            wall.line(to: NSPoint(x: w - 0.5, y: wallY))
            wall.lineWidth = 1.5
            wall.stroke()

            // Hands gripping the wall
            for handX: CGFloat in [2.5, 21.5] {
                let hand = NSBezierPath()
                hand.move(to: NSPoint(x: handX, y: wallY))
                hand.curve(
                    to: NSPoint(x: handX + 4, y: wallY),
                    controlPoint1: NSPoint(x: handX, y: wallY + 3),
                    controlPoint2: NSPoint(x: handX + 4, y: wallY + 3))
                hand.lineWidth = 1.5
                hand.lineCapStyle = .round
                hand.stroke()
            }

            if self.stickiesManager.isRunning {
                // Peeking: right-side-up sticky note above the wall
                let noteW: CGFloat = 13
                let noteH: CGFloat = 12
                let noteX: CGFloat = cx - noteW / 2
                let noteY: CGFloat = wallY - noteH - 1
                let foldSize: CGFloat = 3.5

                if let ctx = NSGraphicsContext.current?.cgContext {
                    ctx.saveGState()
                    ctx.clip(to: CGRect(x: 0, y: 0, width: w, height: wallY))

                    // Sticky note body (fold at bottom-right)
                    let note = NSBezierPath()
                    note.move(to: NSPoint(x: noteX, y: noteY))
                    note.line(to: NSPoint(x: noteX + noteW, y: noteY))
                    note.line(to: NSPoint(x: noteX + noteW, y: noteY + noteH - foldSize))
                    note.line(to: NSPoint(x: noteX + noteW - foldSize, y: noteY + noteH))
                    note.line(to: NSPoint(x: noteX, y: noteY + noteH))
                    note.close()
                    note.lineWidth = 1.5
                    note.stroke()

                    // Fold line (bottom-right corner)
                    let fold = NSBezierPath()
                    fold.move(to: NSPoint(x: noteX + noteW - foldSize, y: noteY + noteH))
                    fold.line(to: NSPoint(x: noteX + noteW - foldSize, y: noteY + noteH - foldSize))
                    fold.line(to: NSPoint(x: noteX + noteW, y: noteY + noteH - foldSize))
                    fold.lineWidth = 1.0
                    fold.stroke()

                    // Eyes (upper portion of the note)
                    let eyeR: CGFloat = 1.2
                    let eyeY = noteY + noteH * 0.35
                    NSBezierPath(
                        ovalIn: NSRect(
                            x: cx - 3 - eyeR, y: eyeY - eyeR,
                            width: eyeR * 2, height: eyeR * 2
                        )
                    ).fill()
                    NSBezierPath(
                        ovalIn: NSRect(
                            x: cx + 3 - eyeR, y: eyeY - eyeR,
                            width: eyeR * 2, height: eyeR * 2
                        )
                    ).fill()

                    // Smile (below eyes)
                    let smile = NSBezierPath()
                    let smileY = noteY + noteH * 0.58
                    smile.move(to: NSPoint(x: cx - 2.5, y: smileY))
                    smile.curve(
                        to: NSPoint(x: cx + 2.5, y: smileY),
                        controlPoint1: NSPoint(x: cx - 1, y: smileY + 2.5),
                        controlPoint2: NSPoint(x: cx + 1, y: smileY + 2.5))
                    smile.lineWidth = 1.2
                    smile.lineCapStyle = .round
                    smile.stroke()

                    ctx.restoreGState()
                }
            }

            return true
        }

        image.isTemplate = true
        button.image = image
    }
}
