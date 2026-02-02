import SwiftUI

struct DurationSelector: View {
    let timerOptions: [Int]
    let selectedMinutes: Int
    let onSelect: (Int) -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text("Focus Duration")
                .font(.headline)
                .fontWeight(.semibold)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                ForEach(timerOptions, id: \ .self) { minutes in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            onSelect(minutes)
                        }
                    }) {
                        VStack(spacing: 4) {
                            Text("\(minutes)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                            Text("min")
                                .font(.caption2)
                                .textCase(.uppercase)
                                .tracking(0.5)
                        }
                        .frame(width: 50, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedMinutes == minutes ? .blue : .clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedMinutes == minutes ? .clear : .primary.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .foregroundColor(selectedMinutes == minutes ? .white : .primary)
                        .scaleEffect(selectedMinutes == minutes ? 1.05 : 1.0)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.horizontal)
    }
}
