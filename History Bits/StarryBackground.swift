import SwiftUI

struct StarryBackground: View {
    @Environment(\.colorScheme) var colorScheme
    private let starCount = 100

    var body: some View {
        ZStack {
            if colorScheme == .dark {
                GeometryReader { geometry in
                    ForEach(0..<starCount, id: \.self) { _ in
                        Circle()
                            .fill(Color.yellow.opacity(Double.random(in: 0.3...0.8)))
                            .frame(width: CGFloat.random(in: 1.5...3.0),
                                   height: CGFloat.random(in: 1.5...3.0))
                            .position(
                                x: CGFloat.random(in: 0...geometry.size.width),
                                y: CGFloat.random(in: 0...geometry.size.height)
                            )
                    }
                }
                .ignoresSafeArea()
            }
        }
    }
}
//
//  StarryBackground.swift
//  History Bits
//
//  Created by Diego Chang on 10/30/25.
//

