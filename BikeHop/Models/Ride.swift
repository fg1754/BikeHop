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

    init(startStationName: String, endStationName: String? = nil, networkID: String, startedAt: Date = .now, endedAt: Date? = nil) {
        self.startStationName = startStationName
        self.endStationName = endStationName
        self.networkID = networkID
        self.startedAt = startedAt
        self.endedAt = endedAt
    }
}
