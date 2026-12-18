import SwiftUI

struct FactRow: View {
    let fact: Fact
    let onTap: () -> Void
    @EnvironmentObject var theme: ThemeManager

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text((fact.tags ?? []).joined(separator: " • "))
                .font(.caption)
                .foregroundColor(theme.current.accent)
                .padding(.bottom, 2)

            Text(fact.title)
                .font(.headline)
                .foregroundColor(theme.current.textPrimary) // white in dark theme

            Text(fact.body)
                .font(.subheadline)
                .foregroundColor(theme.current.textSecondary)
                .lineLimit(2)

            HStack {
                Spacer()
                Button(action: onTap) {
                    Text("Read more")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(theme.current.accent)
                }
            }
        }
        .padding()
        .background(theme.current.card)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(theme.current.shadowOpacity),
                radius: 8, x: 0, y: 4)
        .onTapGesture(perform: onTap)
    }
}
