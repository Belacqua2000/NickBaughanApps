//
//  RatingsModel.swift
//  Chronoderm
//
//  Created by Nick Baughan on 09/06/2023.
//

import Foundation
import StoreKit
import OSLog

/// Tracks significant actions and determines when the app can request a review.
///
/// Create the model at launch. Initialization calls ``markFirstLaunch()`` to
/// record the first eligible review date if it has not already been recorded.
@MainActor
public final class RatingsModel {
    
    /// Creates a model and records the first launch if needed.
    ///
    /// - Parameters:
    ///   - minimumSignificantActionCount: The minimum accumulated action count before a request.
    ///   - minimumTimeSinceFirstLaunch: The delay in seconds after the first initialization.
    ///   - minimumTimeBetweenRequests: The delay in seconds after a recorded request.
    public init(minimumSignificantActionCount: Int, minimumTimeSinceFirstLaunch: TimeInterval, minimumTimeBetweenRequests: TimeInterval) {
        self.minimumSignificantActionCount = minimumSignificantActionCount
        self.minimumTimeSinceFirstLaunch = minimumTimeSinceFirstLaunch
        self.minimumTimeBetweenRequests = minimumTimeBetweenRequests
        self.markFirstLaunch()
    }
    
    static let logger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: "Ratings")
    static let earliestReviewDate = "minimumReviewDate"
    static let appLaunchedPreviously = "appLaunchedPreviously"
    static let dayOneDate = "dayOneDate"
    static let significantActionCountKey = "significantActionCount"
    
    static let allKeys = [earliestReviewDate, appLaunchedPreviously, dayOneDate, significantActionCountKey]
    
    let minimumSignificantActionCount: Int
    let minimumTimeSinceFirstLaunch: TimeInterval
    let minimumTimeBetweenRequests: TimeInterval
    let defaults = UserDefaults.standard
    
    /// Records the first eligible review date if the app has not launched before.
    ///
    /// Initialization calls this automatically. Subsequent calls leave the
    /// existing date unchanged.
    public func markFirstLaunch() {
        if !defaults.bool(forKey: Self.appLaunchedPreviously) {
            defaults.set(true, forKey: Self.appLaunchedPreviously)
            Self.logger.info("App launched for the first time.")
            let earliestReviewDate = Date.now.addingTimeInterval(minimumTimeSinceFirstLaunch).timeIntervalSinceReferenceDate
            defaults.setValue(earliestReviewDate, forKey: Self.earliestReviewDate)
        }
        Self.logger.info("earliest review date: \(Date(timeIntervalSinceReferenceDate: self.defaults.double(forKey: Self.earliestReviewDate)))")
    }
    
    /// Determines whether the app can request a review.
    ///
    /// The accumulated action count must meet the configured minimum, and the
    /// first-launch delay or the delay following the last recorded request must
    /// have passed. This method does not request a review itself.
    ///
    /// - Returns: Whether the app is eligible to make a review request.
    /// - Note: If you make a request, call ``reviewDidPresent()`` immediately
    ///   afterward to update the next eligible date.
    public func shouldPresentReview() -> Bool {
        let earliestReviewDate = Date(timeIntervalSinceReferenceDate: defaults.double(forKey: Self.earliestReviewDate))
        let significantActionCount = defaults.integer(forKey: Self.significantActionCountKey)
        Self.logger.info("Earliest review date = \(earliestReviewDate.formatted())")
        Self.logger.info("Significant Action Count: \(significantActionCount)")
        if significantActionCount >= minimumSignificantActionCount && earliestReviewDate < .now {
            Self.logger.info("Review should present")
            return true
        } else {
            Self.logger.info("Review should not present")
            return false
        }
    }
    
    /// Records a review request and advances the next eligible date.
    ///
    /// This does not reset the accumulated significant action count.
    public func reviewDidPresent() {
        Self.logger.info("Updating review condition.")
        defaults.setValue(Date.now.addingTimeInterval(minimumTimeBetweenRequests).timeIntervalSinceReferenceDate, forKey: Self.earliestReviewDate)
    }
    
    /// Mark a significant action as occurring without asking for a review.
    public func appendSignificantActionCount(_ count: Int = 1) {
        var significantActionCount = defaults.integer(forKey: Self.significantActionCountKey)
        significantActionCount += count
        Self.logger.info("Updating action count to \(significantActionCount)")
        defaults.setValue(significantActionCount, forKey: Self.significantActionCountKey)
    }
}

