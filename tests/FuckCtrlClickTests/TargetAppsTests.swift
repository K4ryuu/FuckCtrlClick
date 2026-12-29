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

    @Test func onlyRobloxIsOnByDefault() {
        #expect(targets.isActive(in: "com.roblox.RobloxPlayer"))
        #expect(!targets.isActive(in: "com.apple.Safari"))
        #expect(!targets.isActive(in: nil))
    }

    @Test func everywhereCoversAllAppsAndKeepsTheList() {
        targets.everywhere = true
        #expect(targets.isActive(in: "com.apple.Safari"))
        #expect(targets.isActive(in: nil))
        targets.everywhere = false
        #expect(!targets.isActive(in: "com.apple.Safari"))
        #expect(targets.ids == ["com.roblox.RobloxPlayer"])
    }

    @Test func toggleAddsThenRemovesAndPersists() {
        targets.toggle("com.example.game")
        #expect(TargetApps(defaults: defaults).ids == ["com.roblox.RobloxPlayer", "com.example.game"])
        targets.toggle("com.example.game")
        #expect(TargetApps(defaults: defaults).ids == ["com.roblox.RobloxPlayer"])
    }

    @Test func removingTheLastAppDoesNotBringTheDefaultBack() {
        targets.toggle("com.roblox.RobloxPlayer")
        #expect(targets.ids.isEmpty)
    }
}
