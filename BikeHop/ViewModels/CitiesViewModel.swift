//
//  CitiesViewModel.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import Foundation
import CoreLocation
import Observation

@Observable
@MainActor
final class CitiesViewModel {
    var networks: [Network] = []
    var isLoading = false
    var errorMessage: String? = nil
    var searchText = ""

    func load() async {
        if !networks.isEmpty { return }

        isLoading = true
        errorMessage = nil

        guard let url = URL(string: "https://api.citybik.es/v2/networks?fields=id,name,location") else {
            errorMessage = "Could not load cities. Check your internet connection."
            isLoading = false
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                errorMessage = "Could not load cities. Check your internet connection."
                isLoading = false
                return
            }
            let decoded = try JSONDecoder().decode(NetworksResponse.self, from: data)
            networks = decoded.networks
        } catch {
            errorMessage = "Could not load cities. Check your internet connection."
        }

        isLoading = false
    }

    var filtered: [Network] {
        if searchText.isEmpty {
            return networks.sorted { $0.location.city < $1.location.city }
        }
        return networks
            .filter { network in
                network.location.city.localizedCaseInsensitiveContains(searchText) ||
                network.location.country.localizedCaseInsensitiveContains(searchText) ||
                network.name.localizedCaseInsensitiveContains(searchText)
            }
            .sorted { $0.location.city < $1.location.city }
    }

    func nearest(to userLocation: CLLocation?) -> Network? {
        guard let userLocation else { return nil }
        return networks.min { a, b in
            let aLoc = CLLocation(latitude: a.location.latitude, longitude: a.location.longitude)
            let bLoc = CLLocation(latitude: b.location.latitude, longitude: b.location.longitude)
            return userLocation.distance(from: aLoc) < userLocation.distance(from: bLoc)
        }
    }
}
