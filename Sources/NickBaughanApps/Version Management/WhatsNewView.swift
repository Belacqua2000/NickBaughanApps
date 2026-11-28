//
//  WhatsNew.swift
//  NickBaughanApps
//
//  Created by Nick Baughan on 12/02/2026.
//

//
//  WhatsNew.swift
//  Ailsa
//
//  Created by Nick Baughan on 24/10/2024.
//

import SwiftUI

/// A view that presents What's New information grouped by app version.
///
/// The view reads version information from the environment and lists features for each version.
/// If there are unseen versions, those are shown; otherwise, the most recent versions are listed.
///
/// You can customize the appearance of each section header by providing a `sectionHeader` closure
/// when initializing the view.
public struct WhatsNewView<SectionHeader: View>: View {
    
    /// Creates a What's New view with a customizable section header view.
    /// - Parameters:
    ///   - appName: The display name of your app, used in the introductory text.
    ///   - dateStyle: A date format style. This value is currently not used by the view.
    ///   - sectionHeader: A view builder that receives a ``Version`` and returns
    ///     a customized section header.
    /// - Example:
    ///   ```swift
    ///   WhatsNewView(appName: "MyApp") { version in
    ///       Text(version.minimalDescription)
    ///           .font(.headline)
    ///           .foregroundStyle(.tint)
    ///   }
    ///   ```
    public init(appName: String, dateStyle: Date.FormatStyle? = nil, @ViewBuilder sectionHeader: @escaping (_ version: Version) -> SectionHeader) {
        self.appName = Text(appName)
        self.dateStyle = dateStyle
        self.sectionHeader = sectionHeader
    }

    /// Creates a What's New view with an app name resolved in the view's locale.
    public init(localizedAppName: LocalizedStringResource, dateStyle: Date.FormatStyle? = nil, @ViewBuilder sectionHeader: @escaping (_ version: Version) -> SectionHeader) {
        self.appName = Text(localizedAppName)
        self.dateStyle = dateStyle
        self.sectionHeader = sectionHeader
    }

    /// Creates a What's New view with default `Text` headers.
    /// Use this convenience initializer when you only need the plain header text.
    public init(appName: String) where SectionHeader == Text {
        self.init(appName: appName) { version in
            Text(version.minimalDescription)
        }
    }
    
    /// Creates a What's New view with a localizable app name and default headers.
    public init(localizedAppName: LocalizedStringResource) where SectionHeader == Text {
        self.init(localizedAppName: localizedAppName) { version in
            Text(version.minimalDescription)
        }
    }

    @Environment(\.versionManager) private var versionManager
    var versions: [Version] {
        guard let versionManager else { return [] }
        if !versionManager.unseenVersions.isEmpty {
            return versionManager.unseenVersions
        } else {
            return versionManager.allVersions.sorted().reversed()
        }
    }
    
    var appName: Text
    var dateStyle: Date.FormatStyle?
    /// A builder that produces a section header view for a version.
    var sectionHeader: (Version) -> SectionHeader
    
    @State private var selectedItem: NewFeature.ID?
    
    public var body: some View {
        if let versionManager {
            Form {
                VStack {
                    Image(systemName: "party.popper")
                        .font(.largeTitle)
                        .symbolRenderingMode(.hierarchical)
                        .imageScale(.large)
                        .foregroundStyle(Color.accentColor)
                    //                    .padding()
                    Group {
                        if !versionManager.unseenVersions.isEmpty {
                            Text("Here's what has changed since you last used \(appName).", bundle: #bundle)
                        } else {
                            Text("Here's what has recently changed with \(appName).", bundle: #bundle)
                        }
                    }
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                
                ForEach(versions) { version in
                    Section {
                        ForEach(version.newFeaturesCompatibleWithCurrentDevice) { feature in
                            FeatureLabel(feature: feature)
                                .selectable()
                        }
                    } header: {
                        sectionHeader(version)
                    }
                }
            }
#if !os(tvOS)
            .navigationTitle(Text("What's New", bundle: #bundle))
#endif
            .formStyle(.grouped)
#if os(macOS)
            .frame(width: 600, height: 400)
#endif
        }
    }
}

struct FeatureLabel: View {
    var feature: NewFeature
    
    var body: some View {
        Label {
            if let title = feature.localizedTitle {
                Text(title)
            } else {
                Text(feature.title)
            }
            if let description = feature.localizedDescription {
                Text(description)
                    #if os(tvOS)
                    .foregroundStyle(.secondary)
                    #endif
            } else if let description = feature.description {
                Text(description)
                    #if os(tvOS)
                    .foregroundStyle(.secondary)
                    #endif
            }
        } icon: {
            Image(systemName: feature.iconName)
        }
    }
}

#Preview {
    CPNavigationView {
        WhatsNewView(appName: "Test") { version in
            HStack(alignment: .firstTextBaseline) {
                Text("\(version.minimalDescription)")
                Spacer()
            }
        }
    }
}
