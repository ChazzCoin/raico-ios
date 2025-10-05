//
//  VsiShareSheet.swift
//  VSI
//
//  Created by Charles Romeo on 9/23/25.
//

import SwiftUI

struct VsiShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
