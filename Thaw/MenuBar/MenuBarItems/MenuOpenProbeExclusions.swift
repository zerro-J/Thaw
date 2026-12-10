//
//  MenuOpenProbeExclusions.swift
//  Project: Thaw
//
//  Copyright (Thaw) © 2026 Toni Förster
//  Licensed under the GNU GPLv3

import CoreGraphics
import os.lock

// MARK: - MenuOpenProbeExclusions

/// Status-item window IDs that Thaw itself just moved onto the menu bar.
///
/// The open-menu probe treats a newly on-screen candidate as a fresh menu for
/// `menuWindowPersistenceThreshold`. A temporarily shown hidden item is exactly
/// that kind of candidate—especially on a secondary display, where its status
/// window was off-screen at first probe and is not grandfathered—so rehide
/// waited ~30 s and held the cursor hidden for the whole wait. Tracking those
/// window IDs here lets the classifier ignore them without owning temp-show
/// state.
nonisolated final class MenuOpenProbeExclusions: Sendable {
    private let lock = OSAllocatedUnfairLock(initialState: Set<CGWindowID>())

    /// Marks a status-item window that Thaw moved onto the bar.
    func insert(_ windowID: CGWindowID) {
        lock.withLock { _ = $0.insert(windowID) }
    }

    /// Clears a window once Thaw is no longer responsible for it.
    func remove(_ windowID: CGWindowID) {
        lock.withLock { _ = $0.remove(windowID) }
    }

    /// Drops every exclusion, used when temp-show state is wiped wholesale.
    func removeAll() {
        lock.withLock { $0.removeAll() }
    }

    /// Snapshot for the open-menu classifier.
    var windowIDs: Set<CGWindowID> {
        lock.withLock { $0 }
    }
}
