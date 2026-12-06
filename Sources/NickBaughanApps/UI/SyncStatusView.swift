//
//  SyncStatusView.swift
//
//  Created by Nick Baughan on 20/10/2022.
//

import SwiftUI

/// Displays the latest Core Data CloudKit sync status.
///
/// Supply ``iCloudSyncModel/shared`` in the environment, for example with
/// `.environment(iCloudSyncModel.shared)`.
@available(iOS 17.0, macOS 14, watchOS 10, tvOS 17, *)
public struct SyncStatusView: View {
    public init() { }
    
    @State private var failureAlertPresented = false
    @Environment(iCloudSyncModel.self) private var syncModel
    
    private var hasSyncFailure: Bool {
        guard let event = syncModel.lastEvent, !syncModel.syncInProgress else { return false }
        return !event.succeeded || event.errorDescription != nil
    }
    
    public var body: some View {
        let labelInfo = syncModel.labelInfo

        VStack(spacing: 0) {
            labelInfo.imageView
                .foregroundStyle(Color.accentColor)
                .symbolVariant(.fill)
                .font(.headline)
                .accessibilityHidden(true)
            
            Text("iCloud Status", bundle: #bundle, comment: "iCloud status view header.")
                .font(.headline)
            
            HStack(spacing: 5) {
#if !os(watchOS) && !os(tvOS)
                if syncModel.syncInProgress {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.mini)
                        .accessibilityHidden(true)
                }
#endif
                
                Text(labelInfo.title)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if hasSyncFailure {
                Button {
                    failureAlertPresented = true
                } label: {
                    Label(
                        String(localized: "More Details", bundle: #bundle, comment: "The button title to show why an iCloud sync failed."),
                        systemImage: "info.circle"
                    )
                }
                .labelStyle(.iconOnly)
                .help(String(localized: "View additional details about the sync error", bundle: #bundle, comment: "The help string for the button to show why an iCloud sync failed."))
                .accessibilityLabel(Text("More Details", bundle: #bundle, comment: "The button title to show why an iCloud sync failed."))
                .buttonStyle(.borderless)
            }
        }
        .symbolRenderingMode(.hierarchical)
        .alert(String(localized: "Sync Failed", bundle: #bundle, comment: "The alert title for iCloud sync failure."), isPresented: $failureAlertPresented) {} message: {
            if let errorDescription = syncModel.lastEvent?.errorDescription {
                Text(errorDescription)
            } else {
                Text("iCloud Sync Failed", bundle: #bundle, comment: "Sync status view text option.")
            }
        }
#if os(watchOS)
        .frame(maxWidth: .infinity)
#endif
    }
}

@available(iOS 17.0, macOS 14, watchOS 10, tvOS 17, *)
#Preview {
    SyncStatusView()
        .environment(iCloudSyncModel.shared)
}
