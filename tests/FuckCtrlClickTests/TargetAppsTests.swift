import Foundation
import Testing
@testable import FuckCtrlClick

@Suite struct TargetAppsTests {
    private let defaults: UserDefaults
    private let targets: TargetApps

    init() throws {
        let suite = "FuckCtrlClickTests.\(UUID().uuidString)"
        defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        targets = TargetApps(defaults: defaults)
    }

    @Test func worksEverywhereByDefault() {
        #expect(targets.isActive(in: "com.example.game"))
        #expect(targets.isActive(in: nil))
        #expect(targets.ids.isEmpty)
    }

    @Test func onlyChosenAppsCountWithEverywhereOff() {
        targets.toggle("com.example.game")
        targets.everywhere = false
        #expect(targets.isActive(in: "com.example.game"))
        #expect(!targets.isActive(in: "com.apple.Safari"))
        #expect(!targets.isActive(in: nil))
    }

    @Test func everywhereKeepsTheList() {
        targets.toggle("com.example.game")
        targets.everywhere = false
        targets.everywhere = true
        #expect(TargetApps(defaults: defaults).ids == ["com.example.game"])
    }

    @Test func toggleAddsThenRemovesAndPersists() {
        targets.toggle("com.example.game")
        targets.toggle("com.example.editor")
        #expect(TargetApps(defaults: defaults).ids == ["com.example.game", "com.example.editor"])
        targets.toggle("com.example.game")
        #expect(TargetApps(defaults: defaults).ids == ["com.example.editor"])
    }
}
