import Foundation

/// The apps in which clicks are filtered, saved as bundle identifiers.
struct TargetApps {
    private static let idsKey = "targetApps"
    private static let everywhereKey = "everywhere"
    var defaults = UserDefaults.standard

    var ids: [String] { defaults.stringArray(forKey: Self.idsKey) ?? [] }

    /// On by default. Overrides the list while on, the list itself is kept.
    var everywhere: Bool {
        get { defaults.object(forKey: Self.everywhereKey) as? Bool ?? true }
        nonmutating set { defaults.set(newValue, forKey: Self.everywhereKey) }
    }

    func isActive(in id: String?) -> Bool { everywhere || id.map(ids.contains) ?? false }

    func toggle(_ id: String) {
        defaults.set(ids.contains(id) ? ids.filter { $0 != id } : ids + [id], forKey: Self.idsKey)
    }
}
