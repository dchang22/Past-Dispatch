import SwiftUI

/// Night-mode star field. Star positions are generated once, so they stay put
/// instead of jumping around every time the screen updates.
struct StarryBackground: View {
    @Environment(\.colorScheme) var colorScheme

    private struct Star {
        let x: CGFloat        // 0...1 of width
        let y: CGFloat        // 0...1 of height
        let size: CGFloat
        let opacity: Double
    }

    @State private var stars: [Star] = (0..<100).map { _ in
        Star(x: .random(in: 0...1),
             y: .random(in: 0...1),
             size: .random(in: 1.5...3.0),
             opacity: .random(in: 0.3...0.8))
    }

    var body: some View {
        if colorScheme == .dark {
            Canvas { ctx, size in
                for star in stars {
                    let rect = CGRect(x: star.x * size.width,
                                      y: star.y * size.height,
                                      width: star.size,
                                      height: star.size)
                    ctx.fill(Path(ellipseIn: rect), with: .color(Color.yellow.opacity(star.opacity)))
                }
            }
            .ignoresSafeArea()
        }
    }
}
