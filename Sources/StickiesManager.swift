import AppKit

class StickiesManager {
    private(set) var isRunning: Bool
    private let bundleID = "com.apple.Stickies"

    init() {
        isRunning = Self.checkIfRunning(bundleID: "com.apple.Stickies")

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(appDidLaunch(_:)),
            name: NSWorkspace.didLaunchApplicationNotification,
            object: nil
        )
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(appDidTerminate(_:)),
            name: NSWorkspace.didTerminateApplicationNotification,
            object: nil
        )
    }

    var onStateChanged: (() -> Void)?

    func toggle() {
        if isRunning {
            quit()
        } else {
            launch()
        }
    }

    private func launch() {
        let url = URL(fileURLWithPath: "/System/Applications/Stickies.app")
        NSWorkspace.shared.openApplication(
            at: url,
            configuration: NSWorkspace.OpenConfiguration()
        ) { _, _ in }
    }

    private func quit() {
        let apps = NSWorkspace.shared.runningApplications.filter {
            $0.bundleIdentifier == bundleID
        }
        for app in apps {
            app.terminate()
        }
    }

    @objc private func appDidLaunch(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              app.bundleIdentifier == bundleID else { return }
        isRunning = true
        onStateChanged?()
    }

    @objc private func appDidTerminate(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              app.bundleIdentifier == bundleID else { return }
        isRunning = false
        onStateChanged?()
    }

    private static func checkIfRunning(bundleID: String) -> Bool {
        return NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == bundleID
        }
    }
}
