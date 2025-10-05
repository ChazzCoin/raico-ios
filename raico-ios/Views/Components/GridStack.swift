import SwiftUI

struct GridStack<Content: View>: View {
    let columns: Int
    let spacing: CGFloat
    let content: [AnyView]

    init(columns: Int = 2,
         spacing: CGFloat = 12,
         @ViewBuilder content: () -> Content) {
        self.columns = columns
        self.spacing = spacing
        self.content = GridStack.flatten(content())
    }

    var body: some View {
        let rows = content.chunked(into: columns)

        VStack(alignment: .leading, spacing: spacing) {
            ForEach(0..<rows.count, id: \.self) { rowIndex in
                HStack(spacing: spacing) {
                    ForEach(0..<rows[rowIndex].count, id: \.self) { colIndex in
                        rows[rowIndex][colIndex]
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    // MARK: - Flatten TupleView into [AnyView]
    private static func flatten<Content: View>(_ content: Content) -> [AnyView] {
        if let tuple = content as? TupleView<Any> {
            return Mirror(reflecting: tuple.value).children.compactMap { child in
                (child.value as? any View).map { AnyView($0) }
            }
        }
        return [AnyView(content)]
    }
}

// MARK: - Utilities
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}
