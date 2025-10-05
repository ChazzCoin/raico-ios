//
//  OptimizedList.swift
//  VSI
//
//  Created by Charles Romeo on 6/11/25.
//

import Foundation
import SwiftUI



//struct VsiListView<DataType: Identifiable, RowContent: View, Destination: View>: View {
//    // MARK: - Inputs
//    var title: String
//    var dataArray: [DataType]
//    var isLoading: Bool
//    var destinationBuilder: (DataType) -> Destination
//    var rowBuilder: (DataType) -> RowContent
//    
//    // MARK: - Body
//    var body: some View {
//        ZStack {
//            ScrollViewReader { proxy in
//                ScrollView {
//                    LazyVStack(spacing: 14, pinnedViews: []) {
//                        ForEach(dataArray) { item in
//                            NavigationLink(destination: destinationBuilder(item)) {
//                                rowBuilder(item)
//                                    .background(
//                                        RoundedRectangle(cornerRadius: 18)
//                                            .fill(Color(.secondarySystemBackground))
//                                            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
//                                    )
//                                    .padding(.horizontal, 8)
//                                    .padding(.vertical, 2)
//                                    .accessibilityElement(children: .combine)
//                            }
//                            .buttonStyle(PlainButtonStyle())
//                        }
//                    }
//                    .padding(.top, 10)
//                    .padding(.bottom, 34)
//                    .padding(.horizontal, 2)
//                }
//                
//                .scrollIndicators(.hidden)
//                .navigationTitle(title)
//            }
//            
//            if isLoading {
//                Color.black.opacity(0.28)
//                    .ignoresSafeArea()
//                    .transition(.opacity)
//                LoadingListView(message: "Loading…")
//                    .zIndex(1)
//            }
//        }
//        .animation(.easeInOut(duration: 0.22), value: isLoading)
//    }
//}


struct OptimizedListView<DataType: Identifiable, RowContent: View, Destination: View>: View {
    // MARK: - Inputs
    var title: String
    var dataArray: [DataType]
    var isLoading: Bool
    var loadMoreIfNeeded: (_ currentId: DataType.ID) -> Void
    var updateData: () -> Void
    var destinationBuilder: (DataType) -> Destination
    var rowBuilder: (DataType) -> RowContent
    var deviceType: DeviceType = DeviceType.current
    // MARK: - Body
    var body: some View {
        ZStack {
            ScrollView {
                LazyVStack(spacing: 14, pinnedViews: []) {
                    ForEach(dataArray) { item in
                        NavigationLink(destination: destinationBuilder(item)) {
                            rowBuilder(item)
                                .background(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(Color(.secondarySystemBackground))
                                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                                )
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .accessibilityElement(children: .combine)
                                .onAppear {
                                    loadMoreIfNeeded(item.id)
                                }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 34)
                .padding(.horizontal, 2)
//                Text("Load More").font(.largeTitle)
            }
            .scrollIndicators(.hidden)
            .if(self.deviceType == .iPad, transform: { content in
                content.navigationTitle(title)
            })
            .onAppear { updateData() }
            // Dynamically call all onChange handlers (for filters, etc)
            .onChange(of: dataArray.count) { _ in updateData() }
            
            if isLoading {
                Color.black.opacity(0.28)
                    .ignoresSafeArea()
                    .transition(.opacity)
                LoadingListView(message: "Loading…")
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: isLoading)
    }
}
