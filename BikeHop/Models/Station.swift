//
//  Station.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//
//

import Foundation
import CoreLocation

// Example: https://api.citybik.es/v2/networks/nextbike-zagreb
struct Station: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var latitude: Double
    var longtitude: Double
    var freeBikes: Int
    var emptySlots: Int?
    var timestamp: String


    enum CodingKeys: String, CodingKey {
        case id, name, latitude, longtitude, timestamp
        case freeBikes = "free_bikes"
        case emptySlots = "empty_slots"
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longtitude)
    }
}
