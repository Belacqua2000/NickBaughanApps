import Foundation
import Testing
import NickBaughanApps

struct APIDesignTests {
    @Test
    func `Equal versions hash equally despite different metadata`() {
        let first = Version(majorNumber: 1, minorNumber: 2, thirdNumber: 3)
        let second = Version(majorNumber: 1, minorNumber: 2, thirdNumber: 3, releaseDate: .now) {
            NewFeature(title: "Feature", description: nil, iconName: "star")
        }
        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
        #expect(Set([first, second]).count == 1)
    }

    @Test
    func `Explicit feature IDs preserve identity across initializers`() {
        let id = UUID()
        let first = NewFeature(title: "Original", description: nil, iconName: "star", id: id)
        let second = NewFeature(localizedTitle: "Updated", iconName: "heart", id: id)
        let other = NewFeature(title: "Original", description: nil, iconName: "star")
        #expect(first.id == id)
        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
        #expect(first != other)
    }

    @Test
    func `Chunking handles boundaries and large chunk sizes`() {
        #expect([Int]().chunked(into: 1).isEmpty)
        #expect([1, 2, 3, 4, 5].chunked(into: 2) == [[1, 2], [3, 4], [5]])
        #expect([1, 2, 3].chunked(into: .max) == [[1, 2, 3]])
    }
}
