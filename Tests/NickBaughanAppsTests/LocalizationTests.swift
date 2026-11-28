import Foundation
import Testing
@testable import NickBaughanApps

struct LocalizationTests {
    @Test
    func `Package bundle contains the Italian translation`() throws {
        let path = try #require(Bundle.module.path(forResource: "it", ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        #expect(bundle.localizedString(forKey: "Current Sync", value: nil, table: nil) == "Sincronizzazione In Corso")
    }

    @Test
    func `Feature retains localizable resources and supports original initializer`() {
        let title = LocalizedStringResource("Current Sync", locale: Locale(identifier: "it"), bundle: .atURL(Bundle.module.bundleURL))
        let feature = NewFeature(localizedTitle: title, localizedDescription: title, iconName: "star")
        #expect(feature.title == "Sincronizzazione In Corso")
        #expect(feature.localizedTitle != nil)
        #expect(feature.localizedDescription != nil)
        #expect(feature == feature)
        #expect(Set([feature, feature]).count == 1)

        let original = NewFeature(title: "Original", description: "Description", iconName: "star")
        #expect(original.title == "Original")
        #expect(original.description == AttributedString("Description"))
        #expect(original.localizedTitle == nil)
        #expect(original.localizedDescription == nil)
        #expect(original != feature)
    }

    @Test
    func `Framework retains a localizable description`() {
        let description = LocalizedStringResource("Current Sync", locale: Locale(identifier: "it"), bundle: .atURL(Bundle.module.bundleURL))
        let framework = OpenSourceFramework(title: "Example", localizedDescription: description, url: URL(fileURLWithPath: "/"), license: .mit)
        #expect(framework.description == "Sincronizzazione In Corso")
        #expect(framework.localizedDescription != nil)

        let original = OpenSourceFramework(title: "Example", description: "Description", url: URL(fileURLWithPath: "/"), license: .mit)
        #expect(original.description == "Description")
        #expect(original.localizedDescription == nil)
    }
}
