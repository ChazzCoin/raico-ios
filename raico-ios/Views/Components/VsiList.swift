//
//  VsiList.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import Combine


struct VsiListView<Loader: VsiListLoader>: View {
    @ObservedObject var loader: Loader
    var rowContent: (Loader.RowData) -> AnyView
    var onAppear: (() -> Void)? = nil
    var onRotate: (() -> Void)? = nil
    var onSearchText: ((String) -> Void)? = nil

    var isIpad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    let orientation = UIDevice.current.orientation
    init(
        loader: Loader,
        rowContent: @escaping (Loader.RowData) -> AnyView,
        onAppear: (() -> Void)? = nil,
        onRotate: (() -> Void)? = nil,
        onSearchText: ((String) -> Void)? = nil
    ) {
        self.loader = loader
        self.rowContent = rowContent
        self.onAppear = onAppear
        self.onRotate = onRotate
        self.onSearchText = onSearchText
    }
    
    var body: some View {
        VStack {
            
            SearchBar(text: self.$loader.searchText, placeholder: "Search")
                .isEnabled(isEnabled: .constant(true))
                .padding(.trailing)
                .padding(.leading)
            
            if loader.isLoading {
                VStack {
                    Spacer()
                    ProgressView("Loading…")
                        .progressViewStyle(CircularProgressViewStyle())
                        .font(.title2)
                        .foregroundColor(.accentColor)
                        .background(Color(.secondarySystemBackground))
                    Spacer()
                }
                
                .background(Color(.clear).ignoresSafeArea())
            } else if loader.displayedItems.isEmpty {
                VStack(spacing: 14) {
                    Spacer()
                    Image(systemName: "tray")
                        .resizable()
                        .scaledToFit()
                        .frame(width: isIpad ? 84 : 54, height: isIpad ? 84 : 54)
                        .foregroundColor(.gray.opacity(0.25))
                    Text("No Results Found")
                        .font(isIpad ? .title2.weight(.medium) : .headline.weight(.medium))
                        .foregroundColor(.secondary)
                        .background(Color.clear)
                    Spacer()
                }
                .background(Color(.clear).ignoresSafeArea())
            } else {
                List {
                    ForEach(loader.displayedItems) { row in
                        rowContent(row)
                            .listRowSeparator(.hidden)
//                            .padding(.vertical, isIpad ? 10 : 6)
                            .clearSectionBackground()
                    }
                }
                .ignoresSafeArea()
                .listStyle(.automatic)
                .background(Color(.secondarySystemBackground))
                .refreshable { loader.reload() }
            }
        }
        .frame(minHeight: 150)
        .animation(.easeInOut(duration: 0.18), value: loader.isLoading)
        .onChange(of: self.loader.searchText) { searchText in
            if self.onSearchText != nil {
                self.onSearchText?(searchText)
                return
            }
            if self.loader.isLoading { return }
            if loader.searchText.isEmpty {
                self.loader.loadPage(page: self.loader.currentPage, all: true)
                return
            }
            self.loader.searchText = searchText
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
        .onRotate { i in
            if orientation == i { return }
            if self.onRotate != nil {
                self.onRotate?()
                return
            }
            if self.loader.isLoading { return }
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
        .onAppear {
            if self.onAppear != nil {
                self.onAppear?()
                return
            }
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
    }
}
