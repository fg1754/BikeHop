//
//  MapView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import MapKit

struct MapView: View {
    @Environment(StationsViewModel.self) private var viewModel
    @AppStorage("networkID") private var networkID = "nextbike-zagreb"
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        Map(position: $position) {
            UserAnnotation()
            ForEach(viewModel.stations) { station in
                Annotation(station.name, coordinate: station.coordinate) {
                    Text("\(station.freeBikes)")
                        .bold()
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(Color.bikes(station.freeBikes), in: Circle())
                }
            }
        }
        .mapControls { MapUserLocationButton() }
        .task(id: networkID) {
            await viewModel.load(networkID: networkID)
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                await viewModel.load(networkID: networkID)
            }
        }
        .onChange(of: networkID) {
            position = .automatic
        }
    }
}

#Preview {
    MapView()
        .environment(StationsViewModel())
}
