//
//  iCloudSyncModel.swift
//
//  Created by Nick Baughan on 21/12/2023.
//

import SwiftUI
import CoreData
import OSLog
#if canImport(WidgetKit)
import WidgetKit
#endif

/// The title and icon representing an iCloud sync status.
public struct iCloudSyncLabel: Labelable {
    public let title: String
    public let image: LabelableImage
}

@available(iOS 17.0, macOS 14, watchOS 10, tvOS 17, *)
@Observable
@MainActor
public class iCloudSyncModel {
    private init() {
        iCloudUpdateTask = listenForiCloudUpdate()
        Task {
            await loadSyncStatus()
        }
    }
    
    public static let shared: iCloudSyncModel = iCloudSyncModel()
    
    @ObservationIgnored private let logger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: "iCloud Sync")
    
    @ObservationIgnored private let store = iCloudStore()
    
    @ObservationIgnored private var iCloudUpdateTask: Task<Void, Never>? = nil
    
    func listenForiCloudUpdate() -> Task<Void, Never> {
        // Convert to the Sendable SyncEvent off the main actor, then hop to it only to update state.
        return Task.detached { [weak self] in
            let notifications = NotificationCenter.default.notifications(named: NSPersistentCloudKitContainer.eventChangedNotification)
            for await notification in notifications {
                guard let event = notification.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey] as? NSPersistentCloudKitContainer.Event else { continue }
                let syncEvent = SyncEvent(event: event)
                guard let self else { return }
                await self.updateSyncStatus(with: syncEvent)
            }
        }
    }
    
    var lastEvent: SyncEvent?

    /// The current status title and icon, suitable for reuse in package clients.
    public var labelInfo: iCloudSyncLabel {
        if syncInProgress, let lastEvent {
            return iCloudSyncLabel(title: lastEvent.eventType.userDescription, image: .systemName("arrow.clockwise.icloud"))
        }

        if let lastEvent {
            if !lastEvent.succeeded || lastEvent.errorDescription != nil {
                return iCloudSyncLabel(
                    title: String(localized: "iCloud Sync Failed", bundle: #bundle, comment: "Sync status view text option."),
                    image: .systemName("xmark.icloud")
                )
            }

            let dateFormat: Date.FormatStyle
            if Calendar.current.isDateInToday(lastEvent.startDate) {
                dateFormat = .init(date: .omitted, time: .shortened, capitalizationContext: .middleOfSentence)
            } else {
                dateFormat = .init(date: .numeric, time: .shortened, capitalizationContext: .middleOfSentence)
            }
            return iCloudSyncLabel(
                title: String(localized: "Last Synced: \(lastEvent.startDate.formatted(dateFormat))", bundle: #bundle, comment: "Sync status view text option."),
                image: .systemName("checkmark.icloud")
            )
        }

        return iCloudSyncLabel(
            title: String(localized: "Never Synced", bundle: #bundle, comment: "Sync status before the first operation."),
            image: .systemName("icloud")
        )
    }
    
    func updateSyncStatus(with event: SyncEvent) async {
        lastEvent = event
        do {
            try await store.save(event)
        } catch {
            logger.error("\(error.localizedDescription)")
        }
    }
    
    func loadSyncStatus() async {
        do {
            let stored = try await store.load()
            // Don't overwrite a newer live event that arrived while loading.
            if lastEvent == nil {
                lastEvent = stored
            }
        } catch {
            logger.error("\(error.localizedDescription)")
        }
    }
    
    var syncInProgress: Bool {
        if let lastEvent {
            return lastEvent.endDate == nil && lastEvent.errorDescription == nil
        }
        return false
    }
    
    var syncStatus: String {
        if let lastEvent {
            if lastEvent.endDate == nil && lastEvent.errorDescription == nil {
                return String(localized: "Syncing…", bundle: #bundle, comment: "Sync status while an operation is in progress.")
            } else if lastEvent.succeeded {
                return String(localized: "Synced", bundle: #bundle, comment: "Sync status after a successful operation.")
            } else {
                return String(localized: "Error: \(lastEvent.errorDescription ?? "")", bundle: #bundle, comment: "Sync status followed by the error description.")
            }
        } else {
            return String(localized: "Never Synced", bundle: #bundle, comment: "Sync status before the first operation.")
        }
    }
    
    var syncError: Error?
    var detailsPresented: Bool = false
    
}

struct SyncEvent: Codable, Sendable {
    init(event: NSPersistentCloudKitContainer.Event) {
        self.startDate = event.startDate
        self.endDate = event.endDate
        self.eventType = event.type
        self.errorDescription = event.error?.localizedDescription
        self.id = event.identifier
        self.succeeded = event.succeeded
    }
    
    var id: UUID
    var startDate: Date
    var endDate: Date?
    var eventType: NSPersistentCloudKitContainer.EventType
    var errorDescription: String?
    var succeeded: Bool
}

actor iCloudStore {
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()
    func save(_ event: SyncEvent) throws {
        let data = try encoder.encode(event)
        UserDefaults.standard.set(data, forKey: "iCloudSyncEvent")
    }
    
    func load() throws -> SyncEvent? {
        if let data = UserDefaults.standard.data(forKey: "iCloudSyncEvent") {
            return try decoder.decode(SyncEvent.self, from: data)
        }
        return nil
    }
}

extension NSPersistentCloudKitContainer.EventType: @retroactive Codable {
    var userDescription: String {
        switch self {
        case .setup:
            String(localized: "Setting Up Sync", bundle: #bundle, comment: "iCloud Sync Status user description")
        case .import:
            String(localized: "Downloading Data", bundle: #bundle, comment: "iCloud Sync Status user description")
        case .export:
            String(localized: "Uploading Data", bundle: #bundle, comment: "iCloud Sync Status user description")
        @unknown default:
            String(localized: "Unknown", bundle: #bundle, comment: "iCloud Sync Status user description")
        }
    }
}


/*withAnimation {
    logger.info("iCloud Model")
    logger.debug("\(event)")
    syncInProgress = event.endDate == nil && event.error == nil
    logger.debug("Sync in progress: \(event.endDate == nil && event.error == nil ? "Yes" : "No")")
    if let endDate = event.endDate {
        lastSync = endDate.timeIntervalSince1970
    }
    currentSyncStart = event.startDate.timeIntervalSince1970
    logger.debug("Last sync updated to: \(event.startDate.timeIntervalSince1970)")
    syncError = event.error
    
    if syncInProgress {
        currentSyncDescription = event.type.userDescription
    } else {
        currentSyncDescription = nil
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
    logger.debug("Current Description: \(self.currentSyncDescription ?? "NIL")")
    
    if let syncError {
        logger.error("Sync Error: \(syncError.localizedDescription)")
    }
}*/
