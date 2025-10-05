//
//  SearchBar.swift
//  Ludi Boards
//
//  Created by Charles Romeo on 1/29/24.
//

import Foundation
import SwiftUI
import RealmSwift

struct SearchBar : View {
    @Binding var text: String
    @State var placeholder: String
    
    var body: some View {
        ZStack {
            SearchBarView(text: $text, textColor: Color(.label), placeholder: placeholder)
        }
        .frame(height: 45)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
        .shadow(radius: 3)
    }
}

struct SearchBarView: UIViewRepresentable {
    @Binding var text: String
    var textColor: Color
    var placeholder: String

    class Coordinator: NSObject, UISearchBarDelegate {
        @Binding var text: String

        init(text: Binding<String>) {
            _text = text
        }

        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            text = searchText
        }
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(text: $text)
    }

    func makeUIView(context: UIViewRepresentableContext<SearchBarView>) -> UISearchBar {
        
        let searchBar = UISearchBar(frame: .infinite)
        searchBar.delegate = context.coordinator
        searchBar.placeholder = placeholder
        searchBar.autocapitalizationType = .none
        searchBar.autocorrectionType = .no
//        searchBar.backgroundImage = UIImage()
        searchBar.setSearchFieldBackgroundImage(.none, for: .focused)
        searchBar.searchTextField.backgroundColor = .clear
        
        searchBar.searchTextField.textColor = textColor.uiColor
        searchBar.searchTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor: textColor.opacity(0.5).uiColor])
            
        return searchBar
    }

    func updateUIView(_ uiView: UISearchBar, context: UIViewRepresentableContext<SearchBarView>) {
        withAnimation {
            uiView.text = text
        }
    }
}


struct FilterView: View {
    @Binding var filterDateIsOn: Bool
    @Binding var startFilterDate: Date
    @Binding var endFilterDate: Date
    @Binding var filterStatusIsOn: Bool
    @Binding var selectedFilterStatus: InspectionStatusProvider
    var onChange: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                Toggle(isOn: $filterDateIsOn, label: {
                    EmptyView()
                }).frame(width: 50)
                Spacer()
                DatePicker("Start Date", selection: $startFilterDate, displayedComponents: .date)
                    .msbEnabled(isEnabled: filterDateIsOn)
                    .onChange(of: startFilterDate) { _ in onChange() }
                DatePicker("End Date", selection: $endFilterDate, displayedComponents: .date)
                    .msbEnabled(isEnabled: filterDateIsOn)
                    .onChange(of: endFilterDate) { _ in onChange() }
            }
            HStack {
                Toggle(isOn: $filterStatusIsOn, label: {
                    EmptyView()
                }).frame(width: 50)
                Spacer()
                InspectionStatusPicker(selectedStatus: $selectedFilterStatus)
                    .msbEnabled(isEnabled: filterStatusIsOn)
                    .onChange(of: selectedFilterStatus) { _ in onChange() }
            }
        }
    }
    
    
}

