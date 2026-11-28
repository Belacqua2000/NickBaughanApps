//
//  Labelable.swift
//  NickBaughanApps
//
//  Created by Nick Baughan on 21/12/2025.
//

import SwiftUI

/// A value that provides a title and an icon for display in a SwiftUI label.
///
/// Conform to this protocol to share a consistent title and icon across views:
///
/// ```swift
/// struct Destination: Labelable {
///     let title: String
///     let image: LabelableImage
/// }
///
/// let favourites = Destination(title: "Favourites", image: .systemName("star"))
/// // In a SwiftUI view: favourites.label
/// ```
///
/// Titles are displayed as supplied. Localize them before returning them from
/// ``title`` when they are intended for display to the user.
public protocol Labelable {
    /// The supported icon representation for a label.
    typealias Image = LabelableImage
    
    /// The text displayed as the label's title.
    var title: String { get }
    /// The icon displayed alongside the title.
    var image: Image { get }
}

public extension Labelable {
    
    /// A SwiftUI label containing the title and icon.
    ///
    /// The label respects the label style supplied by its surrounding view.
//    @ViewBuilder
    var label: some View {
//        switch image {
//        case .systemName(let title): Label(self.title, systemImage: title)
//        case .name(let title): Label(self.title, image: title)
//        case .character(let character):
            Label {
                Text(self.title)
            } icon: {
                self.image.image
            }
//        }
    }
    
    /// The SF Symbol or image resource name, or `nil` for a character icon.
    ///
    /// Use ``image`` when you also need to distinguish a system symbol from
    /// a named image resource.
    var imageName: String? {
        image.imageName
    }
    
    /// A view displaying the icon without the title.
    ///
    /// Character icons are rendered as text; named icons are rendered as images.
    var imageView: some View {
        image.image
    }
}

/// An icon represented by an SF Symbol, a named image resource, or a character.
public enum LabelableImage {
    /// An SF Symbol identified by its system name.
    case systemName(String)
    /// An image resource identified by name and loaded from the default bundle.
    case name(String)
    /// A single character rendered as text, such as an emoji.
    case character(Character)
    
    var imageName: String? {
        switch self {
        case .systemName(let title): title
        case .name(let title): title
        case .character: nil
        }
    }
    
    @ViewBuilder
    var image: some View {
        switch self {
        case .systemName(let title): Image(systemName: title)
        case .name(let title): Image(title)
        case .character(let character): Text(String(character))
        }
    }
}
