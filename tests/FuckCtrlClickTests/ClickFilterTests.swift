import CoreGraphics
import Testing
@testable import FuckCtrlClick

@Suite struct ClickFilterTests {
    private func click(_ type: CGEventType, _ button: CGMouseButton = .left, flags: CGEventFlags) throws -> CGEvent {
        let event = try #require(CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: .zero, mouseButton: button))
        event.flags = flags
        return event
    }

    @Test(arguments: [0x1, 0x2000] as [UInt64])
    func controlIsRemovedForEitherControlKey(deviceBit: UInt64) throws {
        let event = try click(.leftMouseDown, flags: [.maskControl, CGEventFlags(rawValue: deviceBit)])
        ClickFilter.removeControl(from: event)
        #expect(event.flags.isDisjoint(with: ClickFilter.controlFlags))
    }

    @Test func otherModifiersSurvive() throws {
        let event = try click(.leftMouseUp, flags: [.maskControl, .maskShift, .maskCommand])
        ClickFilter.removeControl(from: event)
        #expect(event.flags.isSuperset(of: [.maskShift, .maskCommand]))
    }

    @Test func clickWithoutControlIsUnchanged() throws {
        let event = try click(.leftMouseDown, flags: .maskShift)
        let before = event.flags
        ClickFilter.removeControl(from: event)
        #expect(event.flags == before)
        #expect(event.type == .leftMouseDown)
    }

    // the privacy promise in the README: no keys, no movement, no other buttons
    @Test func onlyLeftButtonPressAndReleaseAreObserved() {
        let expected: CGEventMask = 1 << CGEventType.leftMouseDown.rawValue | 1 << CGEventType.leftMouseUp.rawValue
        #expect(ClickFilter.eventMask == expected)
    }
}
