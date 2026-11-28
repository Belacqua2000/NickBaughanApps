//
//  InformationView.swift
//  Chronoderm
//
//  Created by Nick Baughan on 10/05/2023.
//

import SwiftUI

public struct InformationView: View {
    public init(iconName: String, title: String? = nil, subtitle: Text? = nil) {
        self.iconName = iconName
        self.title = title
        self.localizedTitle = nil
        self.subtitle = subtitle
    }

    /// Creates an information view with a title resolved in the view's locale.
    public init(iconName: String, localizedTitle: LocalizedStringResource, subtitle: Text? = nil) {
        self.iconName = iconName
        self.title = nil
        self.localizedTitle = localizedTitle
        self.subtitle = subtitle
    }
    
    var iconName: String
    var title: String?
    var localizedTitle: LocalizedStringResource?
    var subtitle: Text?
    
    static var size: Double {
        #if os(watchOS)
        32
        #else
        64
        #endif
    }
    
    public var body: some View {
        VStack {
            Image(systemName: iconName)
                .font(.system(size: Self.size))
//                .foregroundStyle(.secondary)
                .symbolVariant(.fill)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color("Accent2"))
                .accessibilityHidden(true)
            if let localizedTitle {
                Text(localizedTitle)
                    .font(.title2.bold())
                    .foregroundStyle(Color("Accent2"))
                    #if os(watchOS)
                    .minimumScaleFactor(0.6)
                    #endif
            } else if let title {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Color("Accent2"))
                    #if os(watchOS)
                    .minimumScaleFactor(0.6)
                    #endif
            }
            if let subtitle {
                subtitle
                    .foregroundStyle(.secondary)
                    .font(.body)
            }
        }
        .multilineTextAlignment(.center)
        #if !os(macOS)
        .padding()
        .frame(maxWidth: .infinity)
        #endif
    #if os(iOS)
        .listSectionSeparator(.hidden)
        .listSectionSeparatorTint(.clear)
    #endif
        .font(nil)
        .textCase(nil)
        .lineLimit(nil)
    }
}

#Preview {
    InformationView(iconName: "heart", title: String("Favourites"), subtitle: Text(verbatim: "No favourites"))
}
