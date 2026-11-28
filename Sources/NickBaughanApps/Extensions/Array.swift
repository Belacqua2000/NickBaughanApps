//
//  Array.swift
//  NickBaughanApps
//
//  Created by Nick Baughan on 03/02/2026.
//

public extension Array {
    subscript(safe index: Int) -> Element? {
        guard index >= 0, index < count else { return nil }
        return self[index]
    }
    
    /// Splits the array into consecutive chunks of at most `size` elements.
    /// - Precondition: `size` must be greater than zero.
    func chunked(into size: Int) -> [[Element]] {
        precondition(size > 0, "Chunk size must be greater than zero")
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< $0 + Swift.min(size, count - $0)])
        }
    }
}
