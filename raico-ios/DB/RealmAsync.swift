//
//  RealmAsync.swift
//  VSI
//
//  Created by Charles Romeo on 7/20/25.
//

import RealmSwift
import Foundation

extension Realm {
    
    
    /// Completion-handler version (required for async version)
    static func grabAllObjectsAsync<T: Object>(_ type: T.Type, completion: @escaping (Results<T>?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let realm = try Realm()
                let results: Results<T>
                results = realm.objects(T.self)
                DispatchQueue.main.async {
                    completion(results)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }
    static func queryObjectsAsync<T: Object>(_ type: T.Type, filter: String, equalTo: String, completion: @escaping (Results<T>?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let realm = try Realm()
                let results: Results<T>
                results = realm.objects(T.self).filter(filter, equalTo)
                DispatchQueue.main.async {
                    completion(results)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }

}
