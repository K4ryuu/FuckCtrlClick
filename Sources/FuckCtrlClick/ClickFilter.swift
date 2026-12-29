import ApplicationServices

/// Turns Control + left click into a plain left click while it is active.
///
/// Only presses and releases of the left button pass through here. While inactive,
/// macOS sends it nothing at all, so it costs no CPU time.
@MainActor
final class ClickFilter {
    /// The Control modifier plus the device bits of the left and right Control keys.
    nonisolated static let controlFlags = CGEventFlags(rawValue: CGEventFlags.maskControl.rawValue | 0x1 | 0x2000)
    nonisolated static let eventMask: CGEventMask = 1 << CGEventType.leftMouseDown.rawValue | 1 << CGEventType.leftMouseUp.rawValue

    private var tap: CFMachPort?
    private var activity: NSObjectProtocol?

    /// Starts or stops filtering. Stays off without the Accessibility permission.
    func setActive(_ wanted: Bool) {
        let active = wanted && AXIsProcessTrusted()
        if active, tap == nil { tap = makeTap() }
        guard let tap else { return }
        CGEvent.tapEnable(tap: tap, enable: active)

        // clicks wait for us, so no App Nap while filtering
        if active, activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical], reason: "Filtering clicks")
        } else if !active, let running = activity {
            ProcessInfo.processInfo.endActivity(running)
            activity = nil
        }
    }

    nonisolated static func removeControl(from event: CGEvent) {
        event.flags.subtract(controlFlags)
    }

    private func makeTap() -> CFMachPort? {
        let tap = CGEvent.tapCreate(
            tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: Self.eventMask,
            callback: { _, type, event, context in
                switch type {
                case .leftMouseDown, .leftMouseUp:
                    ClickFilter.removeControl(from: event)
                    return Unmanaged.passUnretained(event)
                case .tapDisabledByTimeout:
                    // setActive rechecks the permission, turning a revoked tap back on would block clicks
                    let filter = context.map { Unmanaged<ClickFilter>.fromOpaque($0).takeUnretainedValue() }
                    MainActor.assumeIsolated { filter?.setActive(filter?.activity != nil) }
                    return nil
                default:
                    return nil
                }
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque())
        guard let tap else {
            NSLog("FuckCtrlClick: macOS refused the event tap")
            return nil
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        return tap
    }
}
