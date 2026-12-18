import SwiftUI
/// Full-screen animated splash shown on launch.
/// - Shows the helmet + “History Bits”
/// - Animates a “bite” out of the helmet
/// - Fades out, then calls `onFinished()`
struct SplashView: View {
    @EnvironmentObject var theme: ThemeManager
    var onFinished: () -> Void
    // Animation state
    @State private var appear = false
    @State private var biteProgress: CGFloat = 0       // 0 → no bite, 1 → full bite
    @State private var fadeOut = false
    var body: some View {
        ZStack {
            theme.current.background.ignoresSafeArea()
            GeometryReader { geo in
                VStack(spacing: 16) {
                    // Helmet with an animated "bite"
                    HelmetWithBite(progress: biteProgress)
                        .frame(width: min(220, geo.size.width * 0.45),
                               height: min(220, geo.size.width * 0.45))
                        .foregroundStyle(theme.current.textPrimary)
                    Text("History Bits")
                        .font(.system(size: 34, weight: .bold, design: .serif))
                        .kerning(0.5)
                        .foregroundStyle(theme.current.textPrimary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(y: appear ? 0 : 20)
                .opacity(appear ? 1 : 0)
                .animation(.easeOut(duration: 0.6), value: appear)
            }
        }
        .opacity(fadeOut ? 0 : 1)
        .onAppear {
            runSequence()
        }
    }
    private func runSequence() {
        // 1) Bring logo/text in
        appear = true
        // 2) After a beat, chomp!
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0.25)) {
                biteProgress = 1
            }
        }
        // 3) Fade away to app
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeInOut(duration: 0.8)) { fadeOut = true }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
            onFinished()
        }
    }
}
/// A helmet icon that gets a circular "bite" removed based on `progress`.
/// Uses blend mode to punch a hole (destinationOut).
private struct HelmetWithBite: View {
    var progress: CGFloat   // 0 → no bite, 1 → full bite
    private let biteSize: CGFloat = 56
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Helmet artwork
            Group {
                if UIImage(named: "helmet") != nil {
                    Image("helmet")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: "shield.fill")
                        .resizable()
                        .scaledToFit()
                }
            }
            .overlay(
                GeometryReader { g in
                    let w = g.size.width
                    let h = g.size.height

                    // --- Bite geometry (tweak these) ---
                    let baseR = min(w, h) * 0.18        // mouth radius (bigger = deeper bite)
                    let toothR = baseR * 0.18           // tooth size
                    let teeth = 10                        // number of teeth scallops
                    let startDeg: CGFloat = -70          // arc start angle (degrees)
                    let endDeg: CGFloat = 70             // arc end angle (degrees)

                    // Center of the bite circle sits just OUTSIDE the left edge,
                    // so it intersects the helmet boundary like a real mouth.
                    let baseCenter = CGPoint(x: -baseR * 0.30, y: h * 0.30)

                    ZStack {
                        // 1) Big circular "mouth" that removes a chunk
                        Circle()
                            .frame(width: baseR * 2, height: baseR * 2)
                            .position(baseCenter)

                        // 2) Tooth scallops along the mouth edge (rounded notches)
                        ForEach(0..<teeth, id: \.self) { i in
                            let t = CGFloat(i) / CGFloat(max(teeth - 1, 1))
                            let angle = (startDeg + (endDeg - startDeg) * t) * .pi / 180
                            // Place small circles slightly INSIDE the big circle edge to create a scalloped bite
                            let rForTeeth = baseR * 0.98
                            let cx = baseCenter.x + cos(angle) * rForTeeth
                            let cy = baseCenter.y + sin(angle) * rForTeeth

                            Circle()
                                .frame(width: toothR * 2, height: toothR * 2)
                                .position(x: cx, y: cy)
                        }
                    }
                    // Grow the whole bite from nothing -> full (anchored at left edge)
                    .scaleEffect(0.001 + 2.0 * progress, anchor: .leading)
                    .blendMode(.destinationOut)   // punch out pixels
                    .animation(.spring(response: 0.55, dampingFraction: 0.7), value: progress)
                }
            )
            .compositingGroup() // <- required so destinationOut actually cuts out
        }
    }
}

