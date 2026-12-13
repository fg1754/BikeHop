//
//  StationsViewModel.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import Foundation

@Observable
class StationsViewModel {
    var stations: [Station] = []
    var networkName = ""
    var isLoading = false
    var errorMessage: String? = nil
    private var loadedNetworkID = ""

    func load(networkID: String) async {
        if networkID != loadedNetworkID {
            stations = []
            networkName = ""
            loadedNetworkID = networkID
        }
        isLoading = true
        errorMessage = nil
        guard let url = URL(string: "https://api.citybik.es/v2/networks/\(networkID)") else {
            errorMessage = "The network address is not valid."
            isLoading = false
            return
        }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                errorMessage = "the server answered with code \(httpResponse.statusCode)."
                isLoading = false
                return
            }
            let decoded = try JSONDecoder().decode(NetworkDetailResponse.self, from: data)
            stations = decoded.network.stations
            networkName = decoded.network.name
        } catch is CancellationError {
        } catch let error as URLError where error.code == .cancelled {
        } catch {
            print("error loading stations: \(error)")
            if stations.isEmpty {
                errorMessage = "Could not load stations. Check your internet connection."
            } else {
                errorMessage = "You are offline. Showing the last stations we loaded."
            }
        }
        isLoading = false
    }
}


