//
//  ExpandableRow.swift
//  VSI
//
//  Created by Charles Romeo on 7/30/25.
//
import SwiftUI

struct ExpandableRow<Object: Identifiable>: View {
    let columns: [TableColumn<Object>]
    let object: Object
    let detailContent: AnyView
    @State private var expanded = false
    var screenWidth: CGFloat { UIScreen.main.bounds.width }
    var screenHeight: CGFloat { UIScreen.main.bounds.height }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(columns, id: \.id) { col in
                    col.cellContent(object)
                        .frame(minWidth: col.minWidth, alignment: col.alignment)
                        .padding(.vertical, 12)
                        .padding(.leading)
                        .padding(.trailing)
                }

            }
            .contentShape(Rectangle())

            if expanded {
                detailContent
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        )
        .padding(.vertical, 4)
    }
}
