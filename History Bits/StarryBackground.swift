import SwiftUI

/// A field of small, softly glowing stars. Positions are generated once,
/// so they stay put instead of jumping around every time the screen updates.
struct StarryBackground: View {
    var color: Color = Color(hex: "#F6E7B8")

    private struct Star {
        let x: CGFloat        // 0...1 of width
        let y: CGFloat        // 0...1 of height
        let size: CGFloat
        let opacity: Double
    }

    @State private var stars: [Star] = (0..<110).map { _ in
        Star(x: .random(in: 0...1),
             y: .random(in: 0...1),
             size: .random(in: 1.2...2.8),
             opacity: .random(in: 0.25...0.8))
    }

    var body: some View {
        Canvas { ctx, size in
            for star in stars {
                let rect = CGRect(x: star.x * size.width,
                                  y: star.y * size.height,
                                  width: star.size,
                                  height: star.size)
                ctx.fill(Path(ellipseIn: rect), with: .color(color.opacity(star.opacity)))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
