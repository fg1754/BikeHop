//
//  Network.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//
//

import Foundation

// GET https://api.citybik.es/v2/networks?fields=id,name,location
struct NetworksResponse: Codable {
    var networks: [Network]
}

struct Network: Codable, Identifiable {
    var id: String
    var name: String
    var location: NetworkLocation
}

struct NetworkLocation: Codable {
    var city: String
    var country: String
    var latitude: Double
    var longtitude: Double
}

// GET https://api.citybik.es/v2/networks/nextbike-zagreb
struct NetworkDetailResponse: Codable {
    var network: NetworkDetail
}

struct NetworkDetail: Codable {
    var id: String
    var name: String
    var stations: [Station]
}
