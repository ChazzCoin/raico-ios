//
//  PieChart.swift
//  CM Transportation
//
//  Created by Charles Romeo on 5/4/24.
//

import Foundation
import SwiftUI

struct PieChart: View {
    let totalItems: Double
    let currentItems: Double
    
    var body: some View {
        ZStack {
            PieSlice(startAngle: .degrees(0), endAngle: .degrees(360))
                .fill(Color.red.opacity(0.2))
            PieSlice(startAngle: .degrees(0), endAngle: .degrees(self.angle))
                .fill(Color.green)
                .animation(.easeInOut(duration: 1.0))
                .rotationEffect(.degrees(-90))
            
            Text(String(format: "\(Int(currentItems)) / \(Int(totalItems))"))
                .font(.title)
                .fontWeight(.bold)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: 125, height: 125)
    }
    
    private var angle: Double {
        return 360 * (currentItems / totalItems)
    }
    
    private var percentComplete: Double {
        return (currentItems / totalItems) * 100
    }
}

struct PieChart_Previews: PreviewProvider {
    static var previews: some View {
        PieChart(totalItems: 100, currentItems: 75)
    }
}

struct PieSlice: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        
        return path
    }
}
