//
//  TimeProvider.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/26/24.
//

import Foundation


extension Date {
    var month: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMMM" // 'MMMM' for full month name
        dateFormatter.timeZone = TimeZone.current // Adjust timezone as necessary
        return dateFormatter.string(from: self)
    }
    
    var year: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy" // 'yyyy' for four-digit year
        dateFormatter.timeZone = TimeZone.current // Adjust timezone as necessary
        return dateFormatter.string(from: self)
    }
}


struct DateTimeTools {
    
    /// Compare two Date objects and return the older one
    static func olderDate(_ first: Date, _ second: Date) -> Date {
       return first < second ? first : second
    }

    /// Compare two ISO8601 date strings and return the older one as String
    static func olderDateString(_ first: String, _ second: String) -> String {
       guard let date1 = date(from: first),
             let date2 = date(from: second) else {
           // if parsing fails, return the first valid one (or fallback to first string)
           return date(from: first) != nil ? first : second
       }
       let older = date1 < date2 ? date1 : date2
       return parse(date: older)
    }
    
    static func currentMonth() -> String {
        Calendar.current.monthSymbols[Calendar.current.component(.month, from: Date()) - 1]
    }
    static func currentYear() -> String {
        String(Calendar.current.component(.year, from: Date()))
    }
    static func currentYear() -> Int {
        Calendar.current.component(.year, from: Date())
    }

    static func currentTimestamp() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone.current
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds] // Adjust format options as needed
        return formatter.string(from: Date())
    }
    static func parse(date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone.current
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds] // Adjust format options as needed
        return formatter.string(from: date)
    }
    
    static func date(from string: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone.current
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds] // Ensure these match the expected format of the input string
        return formatter.date(from: string)
    }
    
    func monthAndYear(from date: Date) -> (month: String, year: String) {
        let dateFormatter = DateFormatter()
        dateFormatter.timeZone = TimeZone.current
        
        dateFormatter.dateFormat = "MMMM" // 'MMMM' for full month name
        let month = dateFormatter.string(from: date)
        
        dateFormatter.dateFormat = "yyyy" // 'yyyy' for four digit year
        let year = dateFormatter.string(from: date)
        
        return (month, year)
    }
    
    static func toDisplayText(fromTimestamp timestamp: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds] // Match the format used to generate the timestamp
        
        if let date = isoFormatter.date(from: timestamp) {
            let readableFormatter = DateFormatter()
            readableFormatter.dateStyle = .medium
//            readableFormatter.timeStyle = .short
            readableFormatter.locale = Locale.current // Adjust for the desired locale
            return readableFormatter.string(from: date)
        } else {
            return timestamp
        }
    }
    static func toMonthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
    static func toMonthString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: date)
    }
    static func toYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: date)
    }
    
}
