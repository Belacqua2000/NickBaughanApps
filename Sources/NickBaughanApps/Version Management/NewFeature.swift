//
//  NewFeature.swift
//  NickBaughanApps
//
//  Created by Nick Baughan on 12/02/2026.
//

import Foundation

/// A new feature of the app.
public struct NewFeature: Identifiable, Hashable, Sendable {
    /// Supply a stable, unique ID when recreating the same feature across view updates.
    public init(title: String, description: AttributedString?, iconName: String, supportedPlatforms: Platforms = .all, id: UUID = UUID()) {
        self.id = id
        self.title = title
        self.description = description
        self.localizedTitle = nil
        self.localizedDescription = nil
        self.iconName = iconName
        self.supportedPlatforms = supportedPlatforms
    }

    /// Creates a feature whose title and description are resolved in the view's locale.
    /// Supply a stable, unique ID when recreating the same feature across view updates.
    public init(localizedTitle: LocalizedStringResource, localizedDescription: LocalizedStringResource? = nil, iconName: String, supportedPlatforms: Platforms = .all, id: UUID = UUID()) {
        self.id = id
        self.title = String(localized: localizedTitle)
        self.description = localizedDescription.map { AttributedString(localized: $0) }
        self.localizedTitle = localizedTitle
        self.localizedDescription = localizedDescription
        self.iconName = iconName
        self.supportedPlatforms = supportedPlatforms
    }
    
    /// The title of the new feature.
    public let title: String
    
    /// The description of the new feature.
    public let description: AttributedString?

    let localizedTitle: LocalizedStringResource?
    let localizedDescription: LocalizedStringResource?
    
    /// The SF symbol corresponding to the new feature.
    public let iconName: String
    
    /// The platforms the feature is available on.
    public let supportedPlatforms: Platforms
    
    /// The feature's identity, used for equality and hashing. If no ID is supplied,
    /// a new UUID is generated; keep the feature or its ID stable across view updates.
    public let id: UUID

    public static func == (lhs: NewFeature, rhs: NewFeature) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
