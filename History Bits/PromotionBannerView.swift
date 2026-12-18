import SwiftUI

struct PromotionBannerView: View {
    let fullTitle: String              // e.g. "Captain Joeson ★★" or "Joeson the Herodotean ★"
    let newRankTitleOnly: String       // e.g. "Captain" or "Herodotean"
    let onDismiss: () -> Void

    @EnvironmentObject var theme: ThemeManager

    @State private var show = false
    @State private var startDate = Date()
    @State private var stamp = false

    // ✅ Put your helmet/logo image into Assets.xcassets and name it this:
    private let logoAssetName = "HistoryBitsCover"   // change if your asset name differs

    var body: some View {
        ZStack {
            // Full-screen dimmer + background color (no weird edges)
            theme.current.background.ignoresSafeArea()

            Rectangle()
                .fill(Color.black.opacity(show ? 0.55 : 0.0))
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.22), value: show)

            VStack(spacing: 18) {
                Spacer()

                Text("PROMOTION")
                    .font(.caption)
                    .tracking(2)
                    .foregroundColor(theme.current.textSecondary)

                Text(fullTitle)
                    .font(.title)
                    .bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(theme.current.textPrimary)
                    .padding(.horizontal, 22)

                Text("You’ve been promoted to \(newRankTitleOnly).")
                    .font(.subheadline)
                    .foregroundColor(theme.current.textSecondary)

                // ✅ HERO: logo + “stamp” + burst
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(theme.current.card)
                        .frame(height: 190)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(theme.current.accent.opacity(0.35), lineWidth: 1)
                        )

                    // soft glow behind logo
                    Circle()
                        .fill(theme.current.accent.opacity(show ? 0.18 : 0.0))
                        .frame(width: 160, height: 160)
                        .blur(radius: 18)
                        .animation(.easeOut(duration: 0.35), value: show)

                    ZStack {
                        // Logo in a circle “medallion”
                        Circle()
                            .fill(theme.current.background.opacity(0.35))
                            .frame(width: 118, height: 118)
                            .overlay(
                                Circle().stroke(theme.current.accent.opacity(0.25), lineWidth: 1)
                            )

                        Group {
                            if UIImage(named: logoAssetName) != nil {
                                Image(logoAssetName)
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                // Fallback until a logo image is added to Assets
                                Image(systemName: "shield.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .padding(10)
                                    .foregroundStyle(theme.current.textPrimary)
                            }
                        }
                        .frame(width: 74, height: 74)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // Star “stamp”
                        Image(systemName: "star.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(theme.current.accent)
                            .offset(x: 42, y: 40)
                            .scaleEffect(stamp ? 1.0 : 0.2)
                            .opacity(stamp ? 1.0 : 0.0)
                            .rotationEffect(.degrees(stamp ? 0 : -18))
                            .animation(.spring(response: 0.32, dampingFraction: 0.68).delay(0.18), value: stamp)
                    }

                    // Burst sparks (one-shot, not an endless spinner)
                    ParticleBurstView(
                        startDate: startDate,
                        accent: theme.current.accent
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 14)
                }
                .padding(.horizontal, 22)

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) { show = false }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
                        onDismiss()
                    }
                } label: {
                    Text("Continue")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(theme.current.accent)
                        .foregroundColor(.black.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 22)

                Spacer()
            }
            .scaleEffect(show ? 1.0 : 0.92)
            .opacity(show ? 1.0 : 0.0)
            .animation(.spring(response: 0.40, dampingFraction: 0.86), value: show)
        }
        .onAppear {
            startDate = Date()
            show = true
            stamp = false
            // trigger stamp after the banner settles
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { stamp = true }
        }
    }
}

// MARK: - One-shot particle burst (looks like “sparks”, then stops)

private struct ParticleBurstView: View {
    let startDate: Date
    let accent: Color

    // tweak these
    private let duration: Double = 1.35
    private let particleCount = 26

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSince(startDate)
            let p = min(max(t / duration, 0), 1) // 0...1
            let ease = 1 - pow(1 - p, 3)         // easeOut

            Canvas { ctx, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.52)
                let baseR: CGFloat = min(size.width, size.height) * 0.10

                for i in 0..<particleCount {
                    // deterministic “random”
                    let seed = UInt64(i * 733 + 19)
                    let a = CGFloat(hash01(seed)) * (.pi * 2)
                    let speed = CGFloat(90 + 120 * hash01(seed ^ 0xABC))
                    let drift = CGFloat(-18 + 36 * hash01(seed ^ 0x55))
                    let sizeDot = CGFloat(2.0 + 3.5 * hash01(seed ^ 0x999))

                    let r = baseR + speed * CGFloat(ease)
                    let x = center.x + cos(a) * r + drift * CGFloat(ease)
                    let y = center.y + sin(a) * r - (40 * CGFloat(ease)) // slightly upward

                    let fade = (1 - p)
                    let alpha = max(0, fade) * 0.95

                    var path = Path()
                    path.addEllipse(in: CGRect(x: x, y: y, width: sizeDot, height: sizeDot))

                    // mix white + accent for a “spark” look
                    let c = (i % 4 == 0) ? Color.white : accent
                    ctx.fill(path, with: .color(c.opacity(alpha)))
                }
            }
            .opacity(t <= duration ? 1 : 0) // stop drawing after done
        }
    }

    // deterministic 0...1
    private func hash01(_ x: UInt64) -> Double {
        var z = x &+ 0x9E3779B97F4A7C15
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        return Double(z % 10_000) / 10_000.0
    }
}
