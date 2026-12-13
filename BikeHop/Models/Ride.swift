//
//  Ride.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import Foundation
import SwiftData

@Model
final class Ride {
    var startStationName: String
    var endStationName: String?
    var networkID: String
    var startedAt: Date
    var endedAt: Date?
    var startLatitude: Double
    var startLongitude: Double
    var distanceMeters: Double?

    init(
        startStationName: String,
        endStationName: String? = nil,
        networkID: String,
        startedAt: Date = .now,
        endedAt: Date? = nil,
        startLatitude: Double,
        startLongitude: Double,
        distanceMeters: Double? = nil
    ) {
        self.startStationName = startStationName
        self.endStationName = endStationName
        self.networkID = networkID
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.startLatitude = startLatitude
        self.startLongitude = startLongitude
        self.distanceMeters = distanceMeters
    }

    var duration: TimeInterval? {
        guard let endedAt else { return nil }
        return endedAt.timeIntervalSince(startedAt)
    }
}
