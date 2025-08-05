import SwiftUI

struct FocusTimerView: View {
    @StateObject private var timerModel = TimerModel(minutes: 25)
    @State private var selectedMinutes = 25
    
    private let timerOptions = [15, 25, 30, 45, 60]
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 40) {
                    headerSection
                    
                    timerSection
                    
                    if timerModel.isActive {
                        progressIndicator
                        hideDistractionsButton
                    } else {
                        durationSelector
                    }
                    
                    statsSection
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(minHeight: geometry.size.height)
                
            }
        }
        .background(
            FloatingElementsBackground()
        )
        .onDisappear {
            timerModel.pause()
        }
        .onAppear {
            loadStats()
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.white,
                Color.white.opacity(0.95),
                Color.blue.opacity(0.05)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.blue)
                
                Text("Deep Focus")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Text("Time to enter your flow state")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fontWeight(.medium)
        }
    }
    
    private var timerSection: some View {
        VStack {
            ZStack {
                // Glassmorphism background with 3D effect
                Circle()
                    .fill(.white.opacity(0.9))
                    .shadow(color: .red.opacity(0.15), radius: 25, x: 0, y: 15)
                    .shadow(color: .blue.opacity(0.2), radius: 40, x: 0, y: 20)
                
                VStack(spacing: 24) {
                    // Progress Circle with 3D rotation
                    ZStack {
                        // Background circle
                        Circle()
                            .stroke(Color.primary.opacity(0.08), lineWidth: 12)
                            .frame(width: 240, height: 240)
                        
                        // Progress circle with 3D effect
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
                        
                        // Inner content with floating effect
                        VStack(spacing: 8) {
                            Text(timeString)
                                .font(.system(size: 42, weight: .bold, design: .monospaced))
                                .foregroundColor(.primary)
                                .scaleEffect(timerModel.isActive ? 1.05 : 1.0)
                                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: timerModel.isActive)
                            
                            Text(statusText)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                                .textCase(.uppercase)
                                .tracking(1.2)
                                .opacity(timerModel.isActive ? 0.8 : 1.0)
                                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: timerModel.isActive)
                        }
                        .rotation3DEffect(
                            .degrees(timerModel.isActive ? 5 : 0),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 1.0
                        )
                        .animation(.spring(response: 0.8, dampingFraction: 0.6), value: timerModel.isActive)
                        
                        VStack {
                            Spacer()
                            controlButtons
                                .padding(.bottom, 24)
                        }
                    }
                }
                .padding(32)
            }
            .frame(maxWidth: 320, maxHeight: 320)
        }
    }
    
    private var durationSelector: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 5),
            spacing: 4
        ) {
            ForEach(timerOptions, id: \.self) { minutes in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedMinutes = minutes
                        timerModel.reset(to: minutes)
                    }
                }) {
                    VStack(spacing: 2) {
                        Text("\(minutes)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                        if selectedMinutes == minutes {
                            Text("min")
                                .font(.caption2)
                                .textCase(.uppercase)
                                .tracking(0.5)
                        }
                    }
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(selectedMinutes == minutes ? .white : .clear)
                    )
                    .overlay(
                        Circle()
                            .stroke(selectedMinutes == minutes ? .clear : .primary.opacity(0.2), lineWidth: 1)
                    )
                    .foregroundColor(selectedMinutes == minutes ? .black : .primary)
                    .scaleEffect(selectedMinutes == minutes ? 1.1 : 0.95)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal)
        }
        .frame(maxWidth: 320)
    }
    
    // Progress indicator with 3D depth
    private var progressIndicator: some View {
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
    
    private var hideDistractionsButton: some View {
        Button("Fullscreen Timer") {
            WindowManager.openWindowWithControls {
                FullscreenFlipTimerView(timerModel: timerModel)
            }
        }
        .font(.subheadline)
        .fontWeight(.light)
        .foregroundColor(.white.opacity(0.8))
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(lineWidth: 1)
                .foregroundStyle(Color.white)
        }
        .buttonStyle(PlainButtonStyle())
        
    }
    
    private var controlButtons: some View {
        VStack {
            // Play/Pause button
            Button(action: toggleTimer) {
                Image(systemName: timerModel.isActive ? "pause.fill" : "play.fill")
                    .font(.largeTitle)
                    .background(
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .shadow(
                                color: (timerModel.isActive ? Color.orange : .blue).opacity(0.3),
                                radius: 8, x: 0, y: 4
                            )
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: timerModel.isActive ? [.orange, .red] : [.blue, .cyan],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .padding(8)
                
            }
            .buttonStyle(PlainButtonStyle())
            
            // Show reset button *only if paused*
            Button(action: {
                withAnimation(.spring()) {
                    timerModel.reset(to: selectedMinutes)
                }
            }) {
                Text("Reset")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .disabled(!timerModel.isPaused)
            .opacity(timerModel.isPaused ? 1 : 0)
            .transition(.scale)
            .buttonStyle(PlainButtonStyle())
            
        }
        .transition(.scale)
        .animation(.spring(duration: 0.5), value: timerModel.isPaused)
        .animation(.spring(duration: 0.5), value: timerModel.isActive)
    }
    
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack(spacing: 24) {
                StatCard(title: "Sessions", value: "\(timerModel.completedSessions)", icon: "checkmark.circle.fill", color: .green)
                StatCard(title: "Total Time", value: "\(timerModel.completedSessions * 25)m", icon: "clock.fill", color: .blue)
                StatCard(title: "Streak", value: "1", icon: "flame.fill", color: .orange)
            }
        }
        .padding(.horizontal)
    }
    
    private var statusText: String {
        if timerModel.isActive {
            return "Focus Mode"
        } else if timerModel.timeRemaining < timerModel.originalDuration {
            return "Paused"
        } else {
            return "Ready"
        }
    }
    
    private var progress: Double {
        guard timerModel.originalDuration > 0 else { return 0 }
        return Double(timerModel.originalDuration - timerModel.timeRemaining) / Double(timerModel.originalDuration)
    }
    
    private var timeString: String {
        let minutes = timerModel.timeRemaining / 60
        let seconds = timerModel.timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func toggleTimer() {
        if timerModel.isActive {
            timerModel.pause()
        } else {
            timerModel.start()
        }
    }

    private func loadStats() {
        timerModel.completedSessions = UserDefaults.standard.integer(forKey: "CompletedSessions")
    }
    
    private func saveStats() {
        UserDefaults.standard.set(timerModel.completedSessions, forKey: "CompletedSessions")
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview(traits: .fixedLayout(width: 900, height: 600)) {
    FocusTimerView()
}
