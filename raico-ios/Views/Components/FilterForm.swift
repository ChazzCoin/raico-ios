//
//  FilterForm.swift
//  CM Transportation
//
//  Created by Michael Cather on 3/25/24.
//

import Foundation
import SwiftUI
import RealmSwift


struct FilterBusesForm: View {
    
    @Binding var searchText: String
    @Binding var showAll: Bool
    @Binding var isActive: Bool
    @Binding var monthName: String
    @Binding var yearName: String
    @Binding var enableMonthYear: Bool
    
    let textAll: String = "Showing All Buses"
    let textNoInspection: String = "Showing Buses with NO Inspection"

    var body: some View {

        VStack {
//            SwitchOnOff(title: "Is Active Vehicle", status: $isActive, isEnabled: true)
//                .padding(.leading)
//                .padding(.trailing)
//            SearchBar(text: $searchText, placeholder: "Search Vehicles")
//                .padding(.leading)
//                .padding(.trailing)
            HStack {
                Spacer()
//                Text(showAll ? textAll : textNoInspection)
//                    .font(.headline)
//                    .foregroundColor(.black)
//                    .padding(.leading)
//                    .padding(.trailing)
                SwitchOnOff(title: "", status: $showAll, isEnabled: true)
                    .padding(.leading)
                    .padding(.trailing)
                YearPicker(selectedYear: $yearName)
            }
            MonthPicker(selectedMonthName: $monthName)
        }
        .onAppear() {
            monthName = DateTimeTools.currentMonth()
            yearName = DateTimeTools.currentYear()
        }
    }
}

struct FilterForm: View {
    
    @AppStorage("userRole") var userRole: String = ""

    @Binding var filterDateIsOn: Bool
    @Binding var filterStatusIsOn: Bool
    @Binding var startFilterDate: String
    @Binding var endFilterDate: String
    @Binding var searchText: String
    @Binding var status: InspectionStatusProvider
    @Binding var selectedFilterStatus: InspectionStatusProvider
    @ObservedResults(BusInspectionForm.self) var inspections

    var statusOptions = InspectionStatusProvider.allCases
    @State var selectedCounty: District? = nil
    @State var isStateLevel: Bool = false
    @State private var isAllInspectionsView: Bool = true

    var body: some View {

        Section(header: Text("Date Filter")) {
            MonthYearPicker(selectedMonth: $startFilterDate, selectedYear: $endFilterDate)
            InspectionStatusPicker(selectedStatus: $status)
            SearchBar(text: $searchText, placeholder: "Search")
                
        }
        
    }
}
struct FilterFormInspection: View {
    
    @AppStorage("userRole") var userRole: String = ""

    @Binding var filterDateIsOn: Bool
    @Binding var filterStatusIsOn: Bool
    @Binding var startFilterDate: String
    @Binding var endFilterDate: String
    @Binding var searchText: String
    @Binding var status: InspectionStatusProvider?
    @Binding var selectedFilterStatus: InspectionStatusProvider
    @ObservedResults(BusInspectionForm.self) var inspections

    var statusOptions = InspectionStatusProvider.allCases
    @State var selectedCounty: District? = nil
    @State var isStateLevel: Bool = false
    @State private var isAllInspectionsView: Bool = true

    var body: some View {

        Section(header: Text("Date Filter")) {
            MonthYearPicker(selectedMonth: $startFilterDate, selectedYear: $endFilterDate)
            if let status = status {
                InspectionStatusPicker(selectedStatus: .constant(status))
            }
            SearchBar(text: $searchText, placeholder: "Search")
                
        }
        
    }
}
