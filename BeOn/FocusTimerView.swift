import SwiftUI

struct FocusTimerView: View {
    @State private var timeRemaining = 25 * 60 // 25 minutes in seconds
    @State private var originalDuration = 25 * 60
    @State private var isActive = false
    @State private var timer: Timer?
    @State private var selectedMinutes = 25
    @State private var showingStats = false
    @State private var completedSessions = 0
    
    private let timerOptions = [15, 25, 30, 45, 60]
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 40) {
                    headerSection
                    
                    timerSection
                    
                    if !isActive {
                        durationSelector
                    }
                    
                    controlButtons
                    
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
            timer?.invalidate()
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
        ZStack {
            // Glassmorphism background with 3D effect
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
                
                // Progress indicator with 3D depth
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
    
    private var durationSelector: some View {
        VStack(spacing: 16) {
            Text("Focus Duration")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                ForEach(timerOptions, id: \.self) { minutes in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedMinutes = minutes
                            resetTimer(to: minutes)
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
    
    private var controlButtons: some View {
        HStack(spacing: 16) {
            // Primary action button
            Button(action: toggleTimer) {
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
            
            // Reset button
            Button(action: { 
                withAnimation(.spring()) {
                    resetTimer(to: selectedMinutes) 
                }
            }) {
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
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Button(action: { showingStats.toggle() }) {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.blue)
                }
            }
            
            HStack(spacing: 24) {
                StatCard(title: "Sessions", value: "\(completedSessions)", icon: "checkmark.circle.fill", color: .green)
                StatCard(title: "Total Time", value: "\(completedSessions * 25)m", icon: "clock.fill", color: .blue)
                StatCard(title: "Streak", value: "1", icon: "flame.fill", color: .orange)
            }
        }
        .padding(.horizontal)
    }
    
    private var statusText: String {
        if isActive {
            return "Focus Mode"
        } else if timeRemaining < originalDuration {
            return "Paused"
        } else {
            return "Ready"
        }
    }
    
    private var progress: Double {
        guard originalDuration > 0 else { return 0 }
        return Double(originalDuration - timeRemaining) / Double(originalDuration)
    }
    
    private var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func toggleTimer() {
        if isActive {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                completeTimer()
            }
        }
    }
    
    private func pauseTimer() {
        isActive = false
        timer?.invalidate()
        timer = nil
    }
    
    private func resetTimer(to minutes: Int) {
        timer?.invalidate()
        timer = nil
        isActive = false
        timeRemaining = minutes * 60
        originalDuration = minutes * 60
    }
    
    private func completeTimer() {
        timer?.invalidate()
        timer = nil
        isActive = false
        completedSessions += 1
        saveStats()
        timeRemaining = originalDuration
    }
    
    private func loadStats() {
        completedSessions = UserDefaults.standard.integer(forKey: "CompletedSessions")
    }
    
    private func saveStats() {
        UserDefaults.standard.set(completedSessions, forKey: "CompletedSessions")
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
        .background(.ultraThinMaterial)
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
