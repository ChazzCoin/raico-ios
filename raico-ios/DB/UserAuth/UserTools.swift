//
//  SignOut.swift
//  CM Transportation
//
//  Created by Michael Cather on 3/15/24.
//

import Foundation
import FirebaseAuth

class UserTools {
    
    static func sendAuthChangeNotification() {
        NotificationCenter.default.post(name: NSNotification.Name("AuthChange"), object: nil)
    }
    
    static func loginUser(email: String, password: String, onResult: @escaping (AuthDataResult) -> Void, onError: @escaping (any Error) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                onError(error)
            } else {
                if let result = result {
                    print("Successfully logged in: \(result)")
                    DataPuller.ifUserDoesNotExistThenCreateOne(fireUser: result.user)
                    onResult(result)
                }
                sendAuthChangeNotification()
            }
        }
    }
    
    static func performSignOut(completion: ((Bool, Error?) -> Void)? = nil) {
        do {
            try Auth.auth().signOut()
            sendAuthChangeNotification()
            completion?(true, nil)
        } catch let signOutError as NSError {
            completion?(false, signOutError)
        }
    }
    
    static func forgotPassword(email: String, onSuccess: @escaping () -> Void, onError: @escaping (any Error) -> Void) {
            Auth.auth().sendPasswordReset(withEmail: email) { error in
                if let error = error {
                    onError(error)
                } else {
                    onSuccess()
                }
            }
        }
}

