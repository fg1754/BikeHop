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
    @State private var position: MapCameraPosition = .automatic
    @State private var centeredNetworkID = ""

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
        .onAppear { centerOnCity() }
        .onChange(of: viewModel.stations) { centerOnCity() }
    }

    private func centerOnCity() {
        guard centeredNetworkID != networkID, !viewModel.stations.isEmpty else { return }
        centeredNetworkID = networkID
        let count = Double(viewModel.stations.count)
        let latitude = viewModel.stations.map { $0.latitude }.reduce(0, +) / count
        let longitude = viewModel.stations.map { $0.longitude }.reduce(0, +) / count
        position = .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
        ))
    }
}

#Preview {
    MapView()
        .environment(StationsViewModel())
}
