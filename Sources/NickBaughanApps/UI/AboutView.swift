//
//  AboutView.swift
//  Unthreaded
//
//  Created by Nick Baughan on 27/05/2025.
//

/// A view presenting detailed information about the app, including app metadata,
/// developer information, acknowledgements, and open-source frameworks used.
/// Supports iOS 17.0+, tvOS 17.0+, macOS 14.0+, and watchOS 10.0+.
import SwiftUI
import DeveloperToolsSupport

@available(iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *)
public struct AboutView<SectionHeader: View>: View {
    
    /// The title of the app, resolved in the view's locale when localizable.
    var appTitle: Text
    
    /// A collection of open-source frameworks used within the app.
    var frameworks: [OpenSourceFramework]
    
    /// The app icon image resource displayed in the about view.
    var appIcon: ImageResource
    
    /// A builder that produces the section header view from the default header `Text`.
    var sectionHeader: (Text) -> SectionHeader
    
    /// The build number of the app, retrieved from the app bundle.
    let buildNumber: String = Bundle.main.infoDictionary?["CFBundleVersion"] as? String
        ?? String(localized: "Unknown", bundle: #bundle, comment: "An unavailable app version or build number.")
    
    /// The version number of the app, retrieved from the app bundle.
    let versionNumber: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        ?? String(localized: "Unknown", bundle: #bundle, comment: "An unavailable app version or build number.")
    
    /// Creates an AboutView displaying information about the app with a customizable section header view.
    ///
    /// - Parameters:
    ///   - appTitle: The localized name of the app to display.
    ///   - frameworks: An array of open-source frameworks to acknowledge.
    ///   - appIcon: The name of the app icon asset to display.
    ///   - sectionHeader: A view builder that receives the default section header text (for example, "Version")
    ///     and returns a customized view to display as the section header.
    public init(appTitle: String, frameworks: [OpenSourceFramework] = [], appIcon: String, @ViewBuilder sectionHeader: @escaping (_ header: Text) -> SectionHeader) {
        self.appTitle = Text(appTitle)
        self.frameworks = frameworks
        self.appIcon = .init(name: appIcon, bundle: .main)
        self.sectionHeader = sectionHeader
    }

    /// Creates an AboutView with an app title resolved in the view's locale.
    public init(localizedAppTitle: LocalizedStringResource, frameworks: [OpenSourceFramework] = [], appIcon: String, @ViewBuilder sectionHeader: @escaping (_ header: Text) -> SectionHeader) {
        self.appTitle = Text(localizedAppTitle)
        self.frameworks = frameworks
        self.appIcon = .init(name: appIcon, bundle: .main)
        self.sectionHeader = sectionHeader
    }

    /// Creates an AboutView with default `Text` section headers.
    public init(appTitle: String, frameworks: [OpenSourceFramework] = [], appIcon: String) where SectionHeader == Text {
        self.init(appTitle: appTitle, frameworks: frameworks, appIcon: appIcon) { $0 }
    }

    /// Creates an AboutView with a localizable app title and default section headers.
    public init(localizedAppTitle: LocalizedStringResource, frameworks: [OpenSourceFramework] = [], appIcon: String) where SectionHeader == Text {
        self.init(localizedAppTitle: localizedAppTitle, frameworks: frameworks, appIcon: appIcon) { $0 }
    }
    
    /// An enumeration describing the developer's memoji images shown in the about view.
    @available(iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *)
    enum DeveloperImage: Identifiable {
        /// The waving memoji image.
        case wave
        /// The macbook memoji image.
        case mac
        /// The heart memoji image.
        case heart
        
        var id: Self { self }
        
        /// The image resource associated with each developer image case.
        var image: ImageResource {
            switch self {
            case .wave: .developerMemojiWave
            case .mac: .developerMemojiMacBook
            case .heart: .developerMemojiHeart
            }
        }
        
        /// Returns the next developer image in sequence.
        func nextImage() -> Self {
            switch self {
            case .wave:
                return .mac
            case .mac:
                return .heart
            case .heart:
                return .wave
            }
        }
    }
    
    /// The currently selected developer memoji image shown in the view.
    @State private var selectedImage: DeveloperImage = .heart
    
    /// The main view body presenting app info, developer details, acknowledgements,
    /// frameworks, and version data in a grouped form.
    public var body: some View {
        Form {
            /// Section displaying app icon, title, and a short tagline.
            Section {
                VStack {
                    Image(appIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        #if os(iOS) || os(macOS) || os(tvOS)
                        .clipShape(.rect(cornerRadius: 20))
                        #elseif os(watchOS) || os(visionOS)
                        .clipShape(.circle)
                        #endif
                        .frame(width: 80)
                        .accessibilityHidden(true)
                    //                    .listRowBackground(EmptyView())
                    appTitle
                        .font(.system(.title, weight: .bold))
                    Text("Designed and built with love from Scotland 🏴󠁧󠁢󠁳󠁣󠁴󠁿", bundle: #bundle)
                }
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .padding()
                .frame(maxWidth: .infinity)
                .focusable()
            }
            
            /// Section presenting developer information including an interactive image, biography text, and a contact link.
            Section {
                Button {
                    withAnimation { self.selectedImage = self.selectedImage.nextImage() }
                } label: {
                    ZStack {
                        Circle().fill(.gray.opacity(0.5).gradient)
                        Image(selectedImage.image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding()
                    }
                    .frame(height: 156)
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderless)
                .listRowSeparator(.hidden)
                .accessibilityHidden(true)
                
                Text(
                    """
                    I am an independent app developer and have been passionate about software from a young age. Since 2019, I have been teaching myself app development, and strive to make simple and intuitive apps in my free time.
                    
                    *Nick Baughan*
                    """,
                    bundle: #bundle
                )
                .selectable()
                #if !os(tvOS)
                Link(destination: .developerWebsite) {
                    Label {
                        Text("Get in Touch", bundle: #bundle)
                    } icon: {
                        Image(systemName: "hand.wave")
                    }
                }
                #endif
            } header: {
                sectionHeader(Text("Developer", bundle: #bundle))
            }
            
            /// Section listing open-source frameworks utilized by the app, if any.
            if !frameworks.isEmpty {
                Section {
                    ForEach(frameworks) { framework in
                        VStack(alignment: .leading) {
                            Text(framework.title).bold()
                            Text(framework.license.string).font(.footnote)
                            if let description = framework.localizedDescription {
                                Text(description).foregroundStyle(.secondary)
                            } else {
                                Text(framework.description).foregroundStyle(.secondary)
                            }
                            Link(framework.url.host()!, destination: framework.url).font(.footnote)
                                .buttonStyle(.borderless)
                                .accessibilityLabel(Text("\(framework.title) Website", bundle: #bundle))
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    sectionHeader(Text("Open-Source Frameworks", bundle: #bundle))
                } footer: {
                    Text("I'm very grateful for these tools that help to make \(appTitle) possible.", bundle: #bundle)
                }
            }
            
            /// Section displaying version and build number information.
            Section {
                LabeledContent {
                    Text(versionNumber)
                } label: {
                    Text("Version", bundle: #bundle)
                }
                .selectable()
                LabeledContent {
                    Text(buildNumber)
                } label: {
                    Text("Build", bundle: #bundle)
                }
                .selectable()
            } header: {
                sectionHeader(Text("Version", bundle: #bundle))
            }
        }
        //        .focusable()
        #if !os(macOS)
        .navigationTitle(Text("About", bundle: #bundle))
        #endif
        .formStyle(.grouped)
    }
}

/// SwiftUI preview provider for AboutView, used for design and testing in Xcode previews.
#Preview {
    if #available (iOS 17.0, tvOS 17.0, macOS 14.0, watchOS 10.0, *) {
        AboutView(appTitle: "Cairns", frameworks: [], appIcon: "")
    }
}
