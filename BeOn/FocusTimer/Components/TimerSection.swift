import SwiftUI

struct TimerSection: View {
    let isActive: Bool
    let progress: Double
    let timeString: String
    let statusText: String
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 50)
                .fill(.white.opacity(0.9))
                .shadow(color: .red.opacity(0.15), radius: 25, x: 0, y: 15)
                .shadow(color: .blue.opacity(0.2), radius: 40, x: 0, y: 20)
                .rotation3DEffect(
                    .degrees(isActive ? 2 : 0),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.8
                )
                .scaleEffect(isActive ? 1.02 : 1.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: isActive)
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.08), lineWidth: 12)
                        .frame(width: 240, height: 240)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .cyan, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 240, height: 240)
                        .rotationEffect(.degrees(-90))
                        .rotation3DEffect(
                            .degrees(progress * 360 * 0.1),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.9
                        )
                        .animation(.easeInOut(duration: 1), value: progress)
                    VStack(spacing: 8) {
                        Text(timeString)
                            .font(.system(size: 42, weight: .bold, design: .monospaced))
                            .foregroundColor(.primary)
                            .scaleEffect(isActive ? 1.05 : 1.0)
                            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isActive)
                        Text(statusText)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                            .tracking(1.2)
                            .opacity(isActive ? 0.8 : 1.0)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isActive)
                    }
                    .rotation3DEffect(
                        .degrees(isActive ? 5 : 0),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 1.0
                    )
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: isActive)
                }
                if isActive {
                    VStack(spacing: 8) {
                        ProgressView(value: progress)
                            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                            .scaleEffect(x: 1, y: 2)
                            .frame(width: 200)
                            .shadow(color: .blue.opacity(0.3), radius: 5, x: 0, y: 2)
                        Text("\(Int(progress * 100))% Complete")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fontWeight(.medium)
                            .offset(y: progress > 0.5 ? -2 : 0)
                            .animation(.easeInOut(duration: 0.5), value: progress > 0.5)
                    }
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity).animation(.spring(response: 0.6, dampingFraction: 0.8)),
                        removal: .scale.combined(with: .opacity).animation(.easeOut(duration: 0.3))
                    ))
                }
            }
            .padding(32)
        }
        .frame(maxWidth: 320)
    }
}
