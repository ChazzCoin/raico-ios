//
//  LocationManager.swift
//  VSI
//
//  Created by Michael Cather on 9/23/25.
//

import CoreLocation
import SwiftUI

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    override init() {
        super.init()
        manager.delegate = self
        
        // 👇 Add the delayed request here
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.manager.requestWhenInUseAuthorization()
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ Location authorized")
            manager.startUpdatingLocation()
        case .denied, .restricted:
            print("❌ Location denied")
        case .notDetermined:
            print("🤔 Location not determined yet")
        @unknown default: break
        }
    }
}
