//
//  TextAnalyzer.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//

import Foundation

struct TextExtractor {
    
    // Extract phone numbers (US + international variations)
    static func extractPhoneNumbers(from text: String) -> [String] {
        let pattern = #"(?:\+?\d{1,3})?[ -.]?\(?\d{2,4}\)?[ -.]?\d{3,4}[ -.]?\d{3,4}"#
        return matches(for: pattern, in: text)
    }
    
    // Extract email addresses
    static func extractEmails(from text: String) -> [String] {
        let pattern = #"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#
        return matches(for: pattern, in: text, options: [.caseInsensitive])
    }
    
    // Extract names (basic heuristic: capitalized words, often 2–3 in sequence)
    static func extractNames(from text: String) -> [String] {
        let pattern = #"\b([A-Z][a-z]+(?:\s+[A-Z][a-z]+){0,2})\b"#
        return matches(for: pattern, in: text)
            .filter { $0.count > 1 } // filter out single letters
    }
    
    // Extract addresses (very heuristic – looks for numbers + street terms)
    static func extractAddresses(from text: String) -> [String] {
        let pattern = #"\d{1,5}\s+[A-Za-z0-9.,'\- ]+(Street|St|Road|Rd|Avenue|Ave|Boulevard|Blvd|Lane|Ln|Drive|Dr|Court|Ct|Square|Sq|Highway|Hwy|Parkway|Pkwy)\b[^\n]*"#
        return matches(for: pattern, in: text, options: [.caseInsensitive])
    }
    
    // Extract zip/postal codes (US + international generic)
    static func extractPostalCodes(from text: String) -> [String] {
        let pattern = #"\b\d{5}(?:-\d{4})?\b|\b[A-Z]\d[A-Z]\s?\d[A-Z]\d\b"#
        return matches(for: pattern, in: text, options: [.caseInsensitive])
    }
    
    // Extract URLs
    static func extractURLs(from text: String) -> [String] {
        let pattern = #"(https?:\/\/[^\s]+)"#
        return matches(for: pattern, in: text)
    }
    
    // MARK: - Core Matching Function
    private static func matches(for pattern: String, in text: String, options: NSRegularExpression.Options = []) -> [String] {
        do {
            let regex = try NSRegularExpression(pattern: pattern, options: options)
            let range = NSRange(text.startIndex..., in: text)
            let results = regex.matches(in: text, options: [], range: range)
            return results.compactMap {
                Range($0.range, in: text).map { String(text[$0]) }
            }
        } catch {
            print("Invalid regex: \(error.localizedDescription)")
            return []
        }
    }
}
