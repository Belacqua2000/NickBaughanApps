import Foundation
import Observation
import Testing
import NickBaughanApps

struct StoreTests {
    @Test
    func `Equal sets do not notify or write`() async throws {
        guard #available(iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *) else {
            try Test.cancel("Requires Observation support")
        }
        let suiteName = "StoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = Store(wrappedValue: Set<String>(), key: "values", store: defaults)

        await confirmation(expectedCount: 0) { changed in
            withObservationTracking {
                _ = store.wrappedValue
            } onChange: {
                changed()
            }
            store.wrappedValue = []
        }
        #expect(defaults.object(forKey: "values") == nil)

        store.wrappedValue = ["one", "two"]
        let originalData = try #require(defaults.data(forKey: "values"))
        await confirmation(expectedCount: 0) { changed in
            withObservationTracking {
                _ = store.wrappedValue
            } onChange: {
                changed()
            }
            store.wrappedValue = ["two", "one"]
        }
        #expect(defaults.data(forKey: "values") == originalData)
    }

    @Test
    func `Changed sets notify and persist`() async throws {
        guard #available(iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *) else {
            try Test.cancel("Requires Observation support")
        }
        let suiteName = "StoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = Store(wrappedValue: Set<String>(), key: "values", store: defaults)

        await confirmation(expectedCount: 1) { changed in
            withObservationTracking {
                _ = store.wrappedValue
            } onChange: {
                changed()
            }
            store.wrappedValue = ["one"]
        }
        #expect(store.wrappedValue == ["one"])
        let data = try #require(defaults.data(forKey: "values"))
        #expect(try JSONDecoder().decode(Set<String>.self, from: data) == ["one"])
    }

    @Test
    func `Assigning the default repairs corrupt stored data`() async throws {
        guard #available(iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *) else {
            try Test.cancel("Requires Observation support")
        }
        let suiteName = "StoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(Data("invalid".utf8), forKey: "values")
        let store = Store(wrappedValue: Set<String>(), key: "values", store: defaults)

        await confirmation(expectedCount: 1) { changed in
            withObservationTracking {
                _ = store.wrappedValue
            } onChange: {
                changed()
            }
            store.wrappedValue = []
        }
        let data = try #require(defaults.data(forKey: "values"))
        #expect(try JSONDecoder().decode(Set<String>.self, from: data).isEmpty)
    }
}
