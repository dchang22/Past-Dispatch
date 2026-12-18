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
            // Same background as the rest of the app (stars included in Arabian Nights)
            ThemedBackground()

            VStack(spacing: 0) {
                Spacer()

                Text("PROMOTION")
                    .font(.caption.weight(.semibold))
                    .tracking(3)
                    .foregroundColor(theme.current.accent)

                // HERO: a seal-like medallion with a one-shot spark burst
                ZStack {
                    // soft glow behind the medallion
                    Circle()
                        .fill(theme.current.accent.opacity(show ? 0.22 : 0.0))
                        .frame(width: 190, height: 190)
                        .blur(radius: 30)
                        .animation(.easeOut(duration: 0.45), value: show)

                    ParticleBurstView(startDate: startDate, accent: theme.current.accent)
                        .frame(width: 280, height: 280)

                    // Medallion: filled disc with a double gold ring
                    Circle()
                        .fill(theme.current.card)
                        .frame(width: 132, height: 132)
                        .overlay(Circle().stroke(theme.current.accent, lineWidth: 2))
                        .overlay(Circle().inset(by: 7).stroke(theme.current.accent.opacity(0.45), lineWidth: 1))
                        .shadow(color: .black.opacity(theme.current.shadowOpacity), radius: 12, y: 6)

                    Group {
                        if UIImage(named: logoAssetName) != nil {
                            Image(logoAssetName)
                                .resizable()
                                .scaledToFit()
                                .clipShape(Circle())
                        } else {
                            // Fallback until a logo image is added to Assets
                            Image(systemName: "shield.fill")
                                .resizable()
                                .scaledToFit()
                                .padding(8)
                                .foregroundStyle(theme.current.accent)
                        }
                    }
                    .frame(width: 70, height: 70)

                    // Star "stamp"
                    Image(systemName: "star.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(theme.current.accent)
                        .background(
                            Circle().fill(theme.current.background).frame(width: 40, height: 40)
                        )
                        .offset(x: 48, y: 46)
                        .scaleEffect(stamp ? 1.0 : 0.2)
                        .opacity(stamp ? 1.0 : 0.0)
                        .rotationEffect(.degrees(stamp ? 0 : -18))
                        .animation(.spring(response: 0.32, dampingFraction: 0.68).delay(0.18), value: stamp)
                }
                .frame(height: 260)

                Text(fullTitle)
                    .font(.system(.largeTitle, design: .serif).weight(.bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(theme.current.textPrimary)
                    .padding(.horizontal, 24)

                Text("You’ve been promoted to \(newRankTitleOnly).")
                    .font(.body)
                    .foregroundColor(theme.current.textSecondary)
                    .padding(.top, 10)

                Spacer()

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
                        .foregroundColor(theme.current.onAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .scaleEffect(show ? 1.0 : 0.94)
            .opacity(show ? 1.0 : 0.0)
            .animation(.spring(response: 0.40, dampingFraction: 0.86), value: show)
        }
        .preferredColorScheme(theme.current.colorScheme)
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
