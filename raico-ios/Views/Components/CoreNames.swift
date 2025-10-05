//
//  CoreNames.swift
//  VSI
//
//  Created by Charles Romeo on 9/24/25.
//


// Parent Class -> Top Level
typealias vsi = VsiCoreName
class VsiCoreName {
    
    static let app_name = "VSI"
    static let language = "en_us"
    
}

// Adding a sublevel class -> AppStorage
typealias vsi_storage = VsiCoreName.AppStorage.System
extension VsiCoreName {
    
    public class AppStorage {
        
        public enum System: String, CaseIterable {
            case routing_in_progress = "routingInProgress"
            case selected_tab = "selectedTab"
            case has_loaded_data = "hasLoadedData"
            case is_first_time = "isFirstTime"
            case is_master = "isMaster"
            case is_admin = "isAdmin"
            case user_id = "userId"
            case user_name = "userName"
            case user_email = "userEmail"
            case user_role = "userRole"
            case user_county_id = "userCountyId"
            case user_county_name = "userCountyName"
            case user_state = "userState"
            case current_state = "currentState"
            case current_county_id = "currentCountyId"
            case current_county_name = "currentCountyName"
            case current_auth = "currentAuth"
            case needs_auth_check = "needsAuthCheck"
            case sync_is_on = "syncIsOn"
            case is_debug_mode_on = "isDebugModeOn"
            public var key: String { rawValue }
            public var name: String { rawValue }
        }
    }
    
}


// Adding a sublevel class -> DateTime
typealias DATE = VsiCoreName.DateTime
extension VsiCoreName {
    
    public class DateTime {
        
        public static let locale_en_US = "en_US"
        
        public enum amPM: String, CaseIterable {
            case am = "am"
            case pm = "pm"
            public var name: String { rawValue }
        }
        
        public enum HumanFormat: String, CaseIterable {
            case timestamp = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
            case for_display_light = "MMM dd yyyy hh:mma"
            case for_display_full = "EEEE, MMM d, yyyy HH:mm:ss"
            public var name: String { rawValue }
        }
        
        public enum RawFormat: String, CaseIterable {
            case full_timezone = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
            case full = "yyyy-MM-dd'T'HH:mm:ss"
            case month_day_year_hour_min_ap = "MMM dd yyyy hh:mma"
            case year_month_day_hour_min_sec = "yyyy-MM-dd HH:mm:ss"
            case day_month_day_year_hour_min_sec = "EEEE, MMM d, yyyy HH:mm:ss"
            case month_year = "MMMM yyyy"
            public var name: String { rawValue }
        }
        
    }
}



typealias Env = VsiCoreName.Environments
extension VsiCoreName {

    enum Environments: String, CaseIterable {
        case colorScheme = "colorScheme"
        case locale = "locale"
        case calendar = "calendar"
        case timeZone = "timeZone"
        case layoutDirection = "layoutDirection"
        case sizeCategory = "sizeCategory"
        case presentationMode = "presentationMode"
        case managedObjectContext = "managedObjectContext"
        case isEnabled = "isEnabled"
        case isVisible = "isVisible"
        case displayScale = "displayScale"
        case pixelLength = "pixelLength"
        case imageScale = "imageScale"
        case font = "font"
        case multilineTextAlignment = "multilineTextAlignment"
        case truncationMode = "truncationMode"
        case lineSpacing = "lineSpacing"
        case allowsTightening = "allowsTightening"
        case lineLimit = "lineLimit"
        case minimumScaleFactor = "minimumScaleFactor"
        case undoManager = "undoManager"
        case accessibilityDifferentiateWithoutColor = "accessibilityDifferentiateWithoutColor"
        case accessibilityReduceTransparency = "accessibilityReduceTransparency"
        case accessibilityReduceMotion = "accessibilityReduceMotion"
        case accessibilityInvertColors = "accessibilityInvertColors"
        case accessibilityOnOffLabels = "accessibilityOnOffLabels"
        case accessibilityEnabled = "accessibilityEnabled"
        case accessibilityShowButtonShapes = "accessibilityShowButtonShapes"
        case dynamicTypeSize = "dynamicTypeSize"
        case accessibleNavigation = "accessibleNavigation"
        public var name: String { rawValue }
    }

}
