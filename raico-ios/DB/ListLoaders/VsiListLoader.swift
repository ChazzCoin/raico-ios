//
//  VsiListLoader.swift
//  VSI
//
//  Created by Charles Romeo on 9/18/25.
//
import SwiftUI

protocol VsiListLoader: ObservableObject {
    associatedtype RowData: Identifiable
    var columns: [TableColumn<RowData>] { get }
    var columns_iPhone: [TableColumn<RowData>] { get }
    var displayedItems: [RowData] { get }
    var searchText: String {get set}
    var isActiveOption: String {get set}
    var currentPage: Int {get set}
    var isLoading: Bool { get }
    func reload()
    func loadPage(page: Int, all: Bool)
}

// TableColumn describes a column for any model type (generic!)
struct TableColumn<Object: Identifiable> : Identifiable {
    let id = UUID()
    var objId: String = ""
    let title: String
    let filter: String
    let minWidth: CGFloat
    let alignment: Alignment
    let cellContent: (Object) -> AnyView
}

struct VsiLoaderTableView<Loader: VsiListLoader>: View {
    @ObservedObject var loader: Loader
    var onTap: (Loader.RowData.ID) -> Void
    var onColumnTap: ((String) -> Void)? = nil
    var detailContentBuilder: ((Loader.RowData) -> AnyView)? = nil
    
    var deviceType: DeviceType { DeviceType.current }
    @State private var lastOffset: CGFloat = 0
    @State private var scrollDirection: String = "Idle"
    var activeColumns: [TableColumn<Loader.RowData>] {
        deviceType == .iPhone ? (loader.columns_iPhone.isEmpty ? loader.columns : loader.columns_iPhone) : loader.columns
    }
    let orientation = UIDevice.current.orientation
    var body: some View {
        VStack {

            SearchBar(text: $loader.searchText, placeholder: "Search")
                .padding(.horizontal)
            
            HStack(spacing: 0) {
                ForEach(activeColumns, id: \.id) { col in
                    Text(col.title)
                        .font(.headline)
                        .frame(minWidth: col.minWidth)
                        .foregroundColor(.accentColor)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .onTapAnimation { self.onColumnTap?(col.filter) }
                }
            }
            .background(
                Color(.systemGroupedBackground)
                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.leading)
            .padding(.trailing)
            
            // ROWS
            ScrollView {
                if loader.isLoading {
                    Color.black.opacity(0.22).ignoresSafeArea().transition(.opacity)
                    LoadingListView(message: "Loading…").zIndex(1)
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(loader.displayedItems) { row in
                            if deviceType == .iPhone, let detailBuilder = detailContentBuilder {
                                ExpandableRow(
                                    columns: activeColumns,
                                    object: row,
                                    detailContent: detailBuilder(row)
                                )
                                .onTapAnimation { self.onTap(row.id) }
                            } else {
                                HStack(spacing: 0) {
                                    ForEach(activeColumns, id: \.id) { col in
                                        col.cellContent(row)
                                            .frame(minWidth: col.minWidth, alignment: col.alignment)
                                            .padding(.vertical, 12)
                                    }
                                }
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.secondarySystemBackground))
                                        .shadow(color: Color(hex: "#081F36").opacity(0.12), radius: 2, x: 0, y: 1)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(.separator), lineWidth: 0.6)
                                )
                                .shadow(color: .black.opacity(0.045), radius: 9, x: 0, y: 2)
                                .padding(.vertical, 3)
  
                                .onTapAnimation { self.onTap(row.id) }
                            }
                        }
                    }
                    .padding(.top, 3)
                    .padding(.bottom, 75)
                }
            }
            .padding(.trailing, 18)
            .padding(.leading, 18)
            .refreshable {
                loader.reload()
            }
        }

        .onChange(of: self.loader.searchText) { searchText in
            if self.loader.isLoading { return }
            if loader.searchText.isEmpty {
                self.loader.loadPage(page: self.loader.currentPage, all: true)
                return
            }
            self.loader.searchText = searchText
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
        .onRotate { i in
            if orientation == i || self.loader.isLoading { return }
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
        .onAppear {
            self.loader.loadPage(page: self.loader.currentPage, all: true)
        }
//        .padding(.bottom, deviceType == .iPhone ? 40 : 75)
    }
}

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
