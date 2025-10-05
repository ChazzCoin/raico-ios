//
//  SolListItem.swift
//  Ludi Boards
//
//  Created by Charles Romeo on 1/29/24.
//

import Foundation
import SwiftUI



struct BasicListItem: View {
    var title: String
    var subTitle: String
    var isShared: Bool
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            Image(systemName: "bus.fill")
                .font(.title)
                .foregroundColor(.yellow) // Icon color
                .padding(.trailing, 10)
                .padding(.top, 10)
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Image(systemName: "barcode")
                        .font(.subheadline)
                        .foregroundColor(.SunshineYellow) // Icon color
                    Text(title)
                        .font(.system(size: 25))
                        .foregroundColor(getTextColorOnBackground(colorScheme)) // Default high-contrast text color
                }
                HStack {
                    Image(systemName: "doc.text")
                        .font(.subheadline)
                        .foregroundColor(.SunshineYellow) // Icon color
                    Text(subTitle)
                        .font(.system(size: 16))
                        .foregroundColor(getTextColorOnBackground(colorScheme)) // Default high-contrast text color
                }
            }
            Spacer() // Pushes the content to the left
        }
        .padding() // Padding around the HStack content
        .frame(height: 75, alignment: .leading) // Ensures the view stretches to the width of its container
        .solBackground()
//        .cornerRadius(10) // Optional: if you want rounded corners
//        .shadow(radius: 1) // Optional: if you want a subtle shadow for some depth
    }
}

struct SolListSingleItem: View {
    var title: String
    var isShared: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 5) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline) // Bold and slightly larger font for the title
//                    .foregroundColor(.white) // Default high-contrast text color
            }
            Spacer() // Pushes the content to the left
            if isShared {
                Image(systemName: "person.2.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .clipShape(Circle())
                    .padding(.top, 30)
            }
        }
        .padding() // Padding around the HStack content
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading) // Ensures the view stretches to the width of its container
        .background(Color(.systemBackground)) // Default background color
        .cornerRadius(10) // Optional: if you want rounded corners
        .shadow(radius: 1) // Optional: if you want a subtle shadow for some depth
    }
}

struct SchoolBusListItem: View {
    var title: String
    var subtitle: String
    
    var body: some View {
        HStack {
            Image(systemName: "bus.fill")
                .font(.title)
                .foregroundColor(.yellow) // Icon color
                .padding(.trailing, 10)
            
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(Color("SlateGray")) // Title font color
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(Color("SlateGray").opacity(0.7)) // Subtitle font color
            }
            Spacer()
        }
        .padding()
        .background(LinearGradient(gradient: Gradient(colors: [Color("SoftYellow"), Color("LightCream")]), startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
        .padding([.top, .horizontal])
    }
}


struct SchoolBusListItem_Previews: PreviewProvider {
    static var previews: some View {
        SchoolBusListItem(title: "Bus #42", subtitle: "Next Departure: 10 mins")
            .preferredColorScheme(.light)
    }
}
