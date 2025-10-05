//
//  Login.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/22/24.
//

import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseDatabase

struct LoginView: View {
    @EnvironmentObject var CS: CurrentSession
    @Binding var wasSuccessful: Bool
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String?
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var showingAlert = false
    @State var showSignUpView = false
    @State private var isLoading: Bool = false

    var body: some View {
    
        
        VStack(spacing: 10) {
            
            // Welcome Text
            Text("Welcome to VSI")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Color.primary)
                .shadow(color: .gray, radius: 2, x: 2, y: 2)
                .multilineTextAlignment(.center)
                .padding(.bottom, 20)
            
            TextField("Email", text: $email)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            SecureField("Password", text: $password)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            Button(action: forgotPassword) {
                Text("Forgot Password?")
                    .foregroundColor(Color.primary)
                    .underline()
            }
            // HStack for Buttons
            VStack(spacing: 5) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else {
                    Button(action: loginUser) {
                        Text("Login")
                            .foregroundColor(.black)
                            .frame(minWidth: 0, maxWidth: .infinity) // This ensures the button takes as much space as available
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    
                    Button(action: {
                        showSignUpView.toggle()
                    }) {
                        Text("Sign Up")
                            .foregroundColor(.black)
                            .frame(minWidth: 0, maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .cornerRadius(10)
                            }
                        }
                   
                    }
        .padding()
        .sheet(isPresented: $showSignUpView) {
            SignUpView()
        }
        .padding()
        .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Error"),
                    message: Text(errorMessage ?? "An unknown error occurred."),
                    dismissButton: .default(Text("OK"))
                )
            }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Password Reset"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            
        }
    }
    .padding()
    .navigationBarBackButtonHidden(true)
    }
    
    func forgotPassword() {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error {
                alertMessage = error.localizedDescription
            } else {
                alertMessage = "Password reset email sent successfully!"
            }
            showAlert = true
        }
    }

    func loginUser() {
        self.isLoading = true
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            self.isLoading = false
            if let error = error {
                errorMessage = error.localizedDescription
                showingAlert = true  // Set the showingAlert to true if there is an error
                self.wasSuccessful = false
            } else {
                if let result = result {
                    onMain {
                        CS.userId = result.user.uid
                        CS.userName = result.user.displayName ?? ""
                        print("Successfully logged in: \(result)")
                        DataPuller.ifUserDoesNotExistThenCreateOne(fireUser: result.user)
                        NotificationCenter.default.post(name: NSNotification.Name("AuthChange"), object: nil)
                        DataPuller.getUser(userId: result.user.uid, onSafeResult: { user in
                            onMain {
                                self.CS.currentCountyId = user.countyId
                                self.CS.currentState = user.state
                                self.CS.currentCountyName = user.countyName
                            }
                        })
                        delayThenMain(0.5, mainBlock: {
                            self.wasSuccessful = true
                        })
                    }
                }
                
            }
        }
    }

}
