//
//  NetworkObservable.swift
//  CM Transportation
//
//  Created by Charles Romeo on 5/10/24.
//

import Foundation
import SwiftUI
import Network

@propertyWrapper
public struct AppNetwork: DynamicProperty {
    @ObservedObject public var networkMonitor: NetworkMonitor = NetworkMonitor()

    public var wrappedValue: Bool {
        get { networkMonitor.isConnected }
        set { networkMonitor.isConnected = newValue }
    }

    public var projectedValue: NetworkMonitor {
        return networkMonitor
    }
    
    // This initializer is crucial to ensure the wrapped value is correctly initialized and monitoring starts
    public init() {
        networkMonitor.startMonitoring()
    }
}

public class NetworkMonitor: ObservableObject {
    
    public static func checkInternetConnection(_ completion: @escaping (Bool) -> Void) {
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "InternetConnectionMonitor")
        monitor.start(queue: queue)
        
        monitor.pathUpdateHandler = { path in
            let isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                completion(isConnected)
            }
            monitor.cancel()
        }
    }
    
    public static func isInternetConnected(_ completion: @escaping () -> Void) {
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "InternetConnectionMonitor")
        monitor.start(queue: queue)
        
        monitor.pathUpdateHandler = { path in
            let isConnected = path.status == .satisfied
            if isConnected {
                DispatchQueue.main.async {
                    completion()
                }
            }
            monitor.cancel()
        }
    }
    
    @AppStorage("isConnected") public var isConnected: Bool = false
    public var monitor: NWPathMonitor?
    
    public init() {
        monitor = NWPathMonitor()
        startMonitoring()
    }
    
    public func startMonitoring() {
        guard let monitor = monitor else { return }
        
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    deinit {
        stopMonitoring()
    }
    
    public func stopMonitoring() {
        monitor?.cancel()
        monitor = nil
    }
}
