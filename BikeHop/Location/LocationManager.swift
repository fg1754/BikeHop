//
//  LocationManager.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import CoreLocation

@Observable
class LocationManager {
    var location: CLLocation?

    func startCurrentLocationUpdates() async {
        do {
            for try await update in CLLocationUpdate.liveUpdates() {
                if let newLocation = update.location {
                    location = newLocation
                }
            }
        } catch {
            print("location error: \(error)")
        }
    }
}
