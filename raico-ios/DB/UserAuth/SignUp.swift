//
//  SignUp.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/22/24.
//

import Foundation
import SwiftUI
import FirebaseAuth

struct SignUpView: View {
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showingAlert = false
    @State private var errorMessage: String? = nil
    @State private var isLoading: Bool = false
    @State private var arePasswordsMatching: Bool?
    
    @StateObject var CS: CurrentSession = CurrentSession()
    
    var body: some View {
        VStack {
            // Title
            Text("Sign Up")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            // First Name TextField
            TextField("First Name", text: $firstName)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)

            // Last Name TextField
            TextField("Last Name", text: $lastName)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)

            // Email TextField
            TextField("Email", text: $email)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            // Password SecureField
            SecureField("Password", text: $password)
                .padding()
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            
            HStack {
                
                // Confirm Password SecureField
                SecureField("Confirm Password", text: $confirmPassword)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                    .onChange(of: confirmPassword) { newValue in
                        arePasswordsMatching = (password == newValue)
                    }

                if let areMatching = arePasswordsMatching {
                    Image(systemName: areMatching ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(areMatching ? .green : .red)
                        .padding(.trailing, 10)
                }
            }
            .padding(.leading)
            .padding(.trailing)
            
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            } else {
                
                // Sign Up Button
                Text("Sign Up")
                    .onTapGesture {
                        signUpUser()
                    }
                    .foregroundColor(.black)
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.yellow)
                    .cornerRadius(10)
//                    .disabled(arePasswordsMatching ?? false)
            }
        }
        .padding()
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Error"), message: Text(errorMessage ?? "Unknown Error"), dismissButton: .default(Text("OK")))
        }
    }
    
    func saveUserToRealm(uid:String) {
        let newUser = User()
        newUser.id = uid
        newUser.name = "\(firstName) \(lastName)"
        newUser.email = email
        newRealm().safeWrite { r in
            r.create(User.self, value: newUser, update: .all)
        }
        saveUserToFirebase(user: newUser)
    }
    
    func saveUserToFirebase(user:User) {
        firebaseDatabase { db in
            db.saveUser(obj: user)
        }
    }
    
    func signUpUser() {
        
        self.isLoading = true
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            self.isLoading = false
            if let error = error {
                errorMessage = error.localizedDescription
                showingAlert = true
            } else {
                // Successfully signed up
                if let user = result?.user {
                    CS.userId = user.uid
                    CS.userName = "\(firstName) \(lastName)"
                    saveUserToRealm(uid: user.uid)
                    let changeRequest = user.createProfileChangeRequest()
                    changeRequest.displayName = "\(firstName) \(lastName)"
                    changeRequest.commitChanges { error in
                        if let error = error {
                            print("Failed to update profile: \(error.localizedDescription)")
                        } else {
                            print("Successfully updated profile")
                        }
                    }
                }
                
                print("Successfully signed up")
                NotificationCenter.default.post(name: NSNotification.Name("AuthChange"), object: nil)
            }
        }
    }
}
