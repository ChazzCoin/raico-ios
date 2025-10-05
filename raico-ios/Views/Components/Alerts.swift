//
//  Alerts.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/11/24.
//

import Foundation
import SwiftUI

extension View {
    
    func alertConfirmContinue(isPresented: Binding<Bool>, action: @escaping () -> Void) -> some View {
        self.modifier(ConfirmContinueModifier(showAlert: isPresented, acceptAction: action))
    }
    func alertVsi(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        primaryButtonText: String = "OKAY",
        secondaryButtonText: String = "CANCEL",
        primaryButtonAction: @escaping () -> Void
    ) -> some View {
        self.modifier(DynamicAlertModifier(
            isPresented: isPresented,
            title: title,
            message: message,
            primaryButtonText: primaryButtonText,
            primaryButtonAction: primaryButtonAction,
            secondaryButtonText: secondaryButtonText
        ))
    }
    func alertSave(
        isPresented: Binding<Bool>,
        primaryButtonAction: @escaping () -> Void
    ) -> some View {
        self.modifier(DynamicAlertModifier(
            isPresented: isPresented,
            title: "Save",
            message: "Are you sure you want to save this?",
            primaryButtonText: "Yes, Save",
            primaryButtonAction: primaryButtonAction,
            secondaryButtonText: "Cancel"
        ))
    }

    func alertDelete(
        isPresented: Binding<Bool>,
        primaryButtonAction: @escaping () -> Void
    ) -> some View {
        self.modifier(DynamicAlertModifier(
            isPresented: isPresented,
            title: "Delete",
            message: "Are you sure you want to delete this?",
            primaryButtonText: "Yes, Delete",
            primaryButtonAction: primaryButtonAction,
            secondaryButtonText: "Cancel"
        ))
    }
}

struct ConfirmContinueModifier: ViewModifier {
    @Binding var showAlert: Bool
    let acceptAction: () -> Void
    let title: String = "Continue with Empty Fields"
    let message: String = "All fields are not filled in, continue anyway?"
    
    func body(content: Content) -> some View {
        content
            .alert(title, isPresented: $showAlert) {
                Button("Cancel", role: .cancel) {
                    showAlert = false
                }
                Button("OK", role: .none) {
                    showAlert = false
                    acceptAction()
                }
            } message: {
                Text(message)
            }
    }
}

struct DynamicAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    var title: String
    var message: String
    var primaryButtonText: String
    var primaryButtonAction: () -> Void
    var secondaryButtonText: String

    func body(content: Content) -> some View {
        content
            .alert(isPresented: $isPresented) {
                Alert(
                    title: Text(title),
                    message: Text(message),
                    primaryButton: .default(Text(primaryButtonText)) {
                        primaryButtonAction()
                    },
                    secondaryButton: .destructive(Text(secondaryButtonText))
                )
            }
    }
}

