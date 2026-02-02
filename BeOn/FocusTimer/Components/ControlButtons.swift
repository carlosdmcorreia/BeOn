import SwiftUI

struct ControlButtons: View {
    let isActive: Bool
    let selectedMinutes: Int
    let onToggle: () -> Void
    let onReset: () -> Void
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onToggle) {
                HStack(spacing: 8) {
                    Image(systemName: isActive ? "pause.fill" : "play.fill")
                        .font(.title3)
                    Text(isActive ? "Pause" : "Start Focus")
                        .fontWeight(.semibold)
                }
                .frame(minWidth: 140, minHeight: 50)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(
                            LinearGradient(
                                colors: isActive ? [.orange, .red] : [.blue, .cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: (isActive ? Color.orange : .blue).opacity(0.3), radius: 8, x: 0, y: 4)
                )
                .foregroundColor(.white)
                .scaleEffect(isActive ? 0.95 : 1.0)
            }
            .buttonStyle(PlainButtonStyle())
            Button(action: onReset) {
                Image(systemName: "arrow.clockwise")
                    .font(.title3)
                    .frame(width: 50, height: 50)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}
