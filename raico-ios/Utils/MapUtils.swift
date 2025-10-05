//
//  MapUtils.swift
//  VSI
//
//  Created by Michael Cather on 9/23/25.
//

import Foundation
import MapKit
import CoreLocation

import MapKit

/// Clean up addresses for CLGeocoder (removes trailing country names like "United States")
private func cleanAddress(_ address: String) -> String {
    return address.replacingOccurrences(of: ", United States", with: "")
}

func openInAppleMaps(stops: [String]) {
    print("🚀 Starting openInAppleMaps with stops: \(stops)")
    
    let geocoder = CLGeocoder()
    var mapItems: [MKMapItem] = []
    let group = DispatchGroup()
    
    for address in stops {
        let cleaned = cleanAddress(address)
        print("📍 Geocoding address: \(cleaned)")
        
        group.enter()
        geocoder.geocodeAddressString(cleaned) { placemarks, error in
            if let error = error {
                print("❌ Geocode failed for \(cleaned): \(error.localizedDescription)")
            }
            if let coord = placemarks?.first?.location?.coordinate {
                print("✅ Found coordinate for \(cleaned): \(coord.latitude), \(coord.longitude)")
                let placemark = MKPlacemark(coordinate: coord)
                let item = MKMapItem(placemark: placemark)
                item.name = cleaned
                mapItems.append(item)
            } else {
                print("⚠️ No coordinates found for \(cleaned)")
            }
            group.leave()
        }
    }
    
    group.notify(queue: .main) {
        print("🔔 Geocoding complete. Found \(mapItems.count) valid stops.")
        print("🗺️ Locations to open: \(mapItems.map { $0.name ?? "?" })")
        
        guard !mapItems.isEmpty else {
            print("❌ No valid stops found, cannot open Maps.")
            return
        }
        
        if mapItems.count == 1 {
            // Fallback: open just one destination pin
            print("⚠️ Only one stop found, opening destination pin only.")
            mapItems.first?.openInMaps(launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
            ])
        } else {
            // Open multi-stop directions
            let success = MKMapItem.openMaps(with: mapItems, launchOptions: [
                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
            ])
            print("📢 Apple Maps openMaps returned: \(success)")
        }
    }
}
