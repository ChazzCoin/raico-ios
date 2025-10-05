//
//  VsiTextFieldSearchList.swift
//  VSI
//
//  Created by Charles Romeo on 8/7/25.
//
import Foundation
import SwiftUI

struct VsiTextFieldWithSearchSheet<RowData: Identifiable, Loader: VsiListLoader>: View where Loader.RowData == RowData {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isSecure: Bool = false
    var leadingIcon: Image? = nil
    var forceBtnOnly: Bool = false
    var isDisabled: Bool = false
    var onCommit: (() -> Void)? = nil
    

    @ObservedObject var loader: Loader
    var rowContent: (RowData) -> AnyView
    var extractText: (RowData) -> String // How to get the value for the field from the selection

    @State private var isPresentingSheet = false
    @FocusState private var isFocused: Bool

    // Device adaptation for button style
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    var searchButtonSize: CGFloat { isIpad ? 36 : 28 }
    var searchIconSize: CGFloat { isIpad ? 20 : 16 }
    var trailingPadding: CGFloat { isIpad ? 12 : 6 }

    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            Text(label)
                .font(isIpad ? .title3.weight(.bold) : .headline)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
                .accessibilityLabel(label)
                .disabled(forceBtnOnly || !isDisabled)

            HStack(spacing: 0) {
                if let icon = leadingIcon {
                    icon
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isIpad ? 24 : 18, height: isIpad ? 24 : 18)
                        .foregroundColor(.gray)
                        .padding(.leading, isIpad ? 16 : 10)
                        .padding(.trailing, 4)
                }
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text, onCommit: { onCommit?() })
                            .foregroundColor(.primary)
                            .textContentType(.password)
                            .disabled(forceBtnOnly || !isDisabled)
                    } else {
                        TextField(placeholder, text: $text, onCommit: { onCommit?() })
                            .foregroundColor(.primary)
                            .keyboardType(keyboardType)
                            .textInputAutocapitalization(autocapitalization)
                            .focused($isFocused)
                            .disableAutocorrection(true)
                            .font(isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium))
                            .disabled(forceBtnOnly || !isDisabled)
                    }
                }
                .padding(.vertical, isIpad ? 16 : 10)
                .padding(.horizontal, isIpad ? 16 : 10)

                Spacer(minLength: 0)

                Button {
                    hapticFeedback()
                    isFocused = false
                    isPresentingSheet = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor.opacity(0.12))
                            .frame(width: searchButtonSize, height: searchButtonSize)
                        Image(systemName: "magnifyingglass")
                            .resizable()
                            .scaledToFit()
                            .frame(width: searchIconSize, height: searchIconSize)
                            .foregroundColor(isDisabled ? .accentColor : .gray.opacity(0.25))
                    }
                }
                .disabled(!isDisabled)
                .buttonStyle(.plain)
                .padding(.trailing, trailingPadding)
            }
            .background(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.13), lineWidth: isIpad ? 2.0 : 1.3)
            )
            .shadow(color: .black.opacity(0.045), radius: isIpad ? 7 : 4, x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
        .sheet(isPresented: $isPresentingSheet) {
            VsiListView(loader: loader, rowContent: { row in
                AnyView(Button {
                    onMain {
                        text = extractText(row)
                        isPresentingSheet = false
                    }
                } label: {
                    rowContent(row)
                }
                .buttonStyle(.plain))
            })
            .padding()
            .presentationDetents([.fraction(1)])
        }
        .onChange(of: self.loader.searchText, perform: { searchText in
            if self.loader.isLoading { return }
            if searchText.isEmpty {
                self.loader.loadPage(page: self.loader.currentPage, all: true)
                return
            }
            self.loader.searchText = searchText
            self.loader.loadPage(page: self.loader.currentPage, all: true)
            
        })
        .onChange(of: self.loader.isActiveOption, perform: { isArchived in
            if self.loader.isLoading { return }
            self.loader.isActiveOption = isArchived
            self.loader.loadPage(page: self.loader.currentPage, all: true)
            
        })
        .onRotate(perform: { _ in
            if self.loader.isLoading { return }
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        })
        .onAppear() {
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
    }
}
