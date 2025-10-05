//
//  StatusProvider.swift
//  CM Transportation
//
//  Created by Charles Romeo on 3/12/24.
//

import Foundation
import SwiftUI

enum InspectionStatusProvider {
    case CERTIFICATION_DUE
    case COMPLETED
    case GROUNDED
    case IN_PROGRESS
    case INSPECTION_NOT_REQUIRED_DUE_TO_START_INSPECTION
    case OUT_OF_FLEET
    case OUT_OF_SERVICE_FOR_THIS_INSPECTION
    case PENDING_REPAIR
    case PENDING_STATE_INSPECTION
    case REPAIRS_COMPLETED_BY_DISTRICT
    
    var name: String {
        switch self {
            case .CERTIFICATION_DUE: return "CERTIFICATION DUE"
            case .COMPLETED: return "COMPLETED"
            case .GROUNDED: return "GROUNDED"
            case .IN_PROGRESS: return "IN PROGRESS"
            case .INSPECTION_NOT_REQUIRED_DUE_TO_START_INSPECTION: return "INSPECTION NOT REQUIRED DUE TO STATE INSPECTION"
            case .OUT_OF_FLEET: return "OUT OF FLEET"
            case .OUT_OF_SERVICE_FOR_THIS_INSPECTION: return "OUT OF SERVICE FOR THIS INSPECTION"
            case .PENDING_REPAIR: return "PENDING REPAIR"
            case .PENDING_STATE_INSPECTION: return "PENDING STATE INSPECTION"
            case .REPAIRS_COMPLETED_BY_DISTRICT: return "REPAIR(S) COMPLETED BY DISTRICT"
        }
    }
    
}

struct InspectionStatusStringPicker: View {
    @Binding var selectedStatus: String
    
    var body: some View {
        Picker("Select Status", selection: $selectedStatus) {
            ForEach(InspectionStatusProvider.allCases, id: \.self) { status in
                Text(status.name).tag(status.name)
            }
        }
    }
}

struct InspectionStatusPicker: View {
    @Binding var selectedStatus: InspectionStatusProvider
    
    var body: some View {
        Picker("Select Status", selection: $selectedStatus) {
            ForEach(InspectionStatusProvider.allCases, id: \.self) { status in
                Text(status.name).tag(status)
            }
        }
    }
}

extension InspectionStatusProvider: CaseIterable {
    static var allCases: [InspectionStatusProvider] {
        return [
            .CERTIFICATION_DUE, .COMPLETED, .GROUNDED, .IN_PROGRESS,
            .INSPECTION_NOT_REQUIRED_DUE_TO_START_INSPECTION, .OUT_OF_FLEET,
            .OUT_OF_SERVICE_FOR_THIS_INSPECTION, .PENDING_REPAIR,
            .PENDING_STATE_INSPECTION, .REPAIRS_COMPLETED_BY_DISTRICT
        ]
    }
}
