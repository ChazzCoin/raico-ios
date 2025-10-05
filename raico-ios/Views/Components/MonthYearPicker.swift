
import Foundation
import SwiftUI


struct MonthYearPicker: View {
    private let months = Calendar.current.monthSymbols
    private let years: [String]
    private let currentYear: String = DateTimeTools.currentYear()
    @Binding var selectedMonthName: String
    @Binding var selectedYear: String
    
    init(selectedMonth: Binding<String>, selectedYear: Binding<String>) {
        self._selectedMonthName = selectedMonth
        self._selectedYear = selectedYear
        self.years = (2000...DateTimeTools.currentYear()).map { "\($0)" }
    }
    
    var body: some View {
        
        HStack {
            
            Text("Select Month/Year")
                .foregroundColor(.blue)
            
            Spacer().padding()
            
            Picker("", selection: $selectedMonthName) {
                ForEach(months, id: \.self) { month in
                    Text(month).tag(month)
                }
            }
            .frame(maxWidth: 150)
            .foregroundColor(.blue)
            .pickerStyle(DefaultPickerStyle())
            
            Picker("", selection: $selectedYear) {
                ForEach(years, id: \.self) { year in
                    Text(year).tag(year)
                }
            }
            .frame(maxWidth: 100)
            .foregroundColor(.blue)
            .pickerStyle(DefaultPickerStyle())
        }
        
        .onAppear() {
            if self._selectedMonthName.wrappedValue.isEmpty {
                self._selectedMonthName.wrappedValue = DateTimeTools.currentMonth()
            }
            
            if self._selectedYear.wrappedValue.isEmpty {
                self._selectedYear.wrappedValue = "\(currentYear)"
            }
        }
    }
}


struct MonthPicker: View {
    @Binding var selectedMonthName: String

    // Make these NON-OPTIONAL
    private let monthsFull: [String]
    private let monthsShort: [String]

    init(selectedMonthName: Binding<String>) {
        _selectedMonthName = selectedMonthName

        // Prefer DateFormatter (respects locale); fall back to Calendar or 3-letter prefix
        let full = DateFormatter().monthSymbols ?? Calendar.current.monthSymbols
        let short = DateFormatter().shortMonthSymbols ?? full.map { String($0.prefix(3)) }

        self.monthsFull = full
        self.monthsShort = short
    }

    var body: some View {
        Group {
            if DeviceType.current == .iPad || DeviceType.current == .mac {
                Picker("Select Month", selection: $selectedMonthName) {
                    ForEach(monthsFull, id: \.self) { month in
                        Text(month).tag(month)
                    }
                }
                .pickerStyle(.segmented)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(monthsFull.enumerated()), id: \.offset) { idx, full in
                                let short = monthsShort[idx]
                                Button {
                                    withAnimation(.snappy) {
                                        selectedMonthName = full
                                        proxy.scrollTo(idx, anchor: .center)
                                    }
                                } label: {
                                    Text(short)
                                        .font(.callout.weight(full == selectedMonthName ? .semibold : .regular))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(full == selectedMonthName
                                                      ? Color.accentColor.opacity(0.18)
                                                      : Color.secondary.opacity(0.12))
                                        )
                                        .overlay(
                                            Capsule()
                                                .stroke(full == selectedMonthName ? Color.accentColor
                                                                                  : Color.secondary.opacity(0.3),
                                                        lineWidth: full == selectedMonthName ? 2 : 1)
                                        )
                                }
                                .id(idx)
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .onAppear {
                        if selectedMonthName.isEmpty { selectedMonthName = DateTimeTools.currentMonth() }
                        if let idx = monthsFull.firstIndex(of: selectedMonthName) {
                            DispatchQueue.main.async {
                                withAnimation(.snappy) { proxy.scrollTo(idx, anchor: .center) }
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            if selectedMonthName.isEmpty { selectedMonthName = DateTimeTools.currentMonth() }
        }
    }
}



struct YearPicker: View {
    // Define the range of years
    private let years: [String]
    private let currentYear: String = DateTimeTools.currentYear()
    @Binding var selectedYear: String
    
    init(selectedYear: Binding<String>) {
        self._selectedYear = selectedYear
        self.years = (2000...DateTimeTools.currentYear()).map { "\($0)" }
    }
    
    var body: some View {
        Picker("Select Year", selection: $selectedYear) {
            ForEach(years, id: \.self) { year in
                Text(year).tag(year)
            }
        }
        .foregroundColor(.blue)
        .pickerStyle(.automatic)
        .onAppear() {
            // Generate a list of years from 2000 to the current year
            let currentYear = Calendar.current.component(.year, from: Date())
            
            if self._selectedYear.wrappedValue.isEmpty {
                self._selectedYear.wrappedValue = "\(currentYear)"
            }
        }
    }
}
