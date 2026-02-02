import SwiftUI

struct FocusTimerView: View {
    @StateObject private var viewModel = FocusTimerViewModel()
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 40) {
                    HeaderSection()
                    
                    TimerSection(
                        isActive: viewModel.isActive,
                        progress: viewModel.progress,
                        timeString: viewModel.timeString,
                        statusText: viewModel.statusText
                    )
                    
                    if !viewModel.isActive {
                        DurationSelector(
                            timerOptions: viewModel.timerOptionsList,
                            selectedMinutes: viewModel.selectedMinutes,
                            onSelect: { minutes in
                                viewModel.selectedMinutes = minutes
                                viewModel.resetTimer(to: minutes)
                            }
                        )
                    }
                    
                    ControlButtons(
                        isActive: viewModel.isActive,
                        selectedMinutes: viewModel.selectedMinutes,
                        onToggle: viewModel.toggleTimer,
                        onReset: { viewModel.resetTimer(to: viewModel.selectedMinutes) }
                    )
                    
                    statsSection
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(FloatingElementsBackground())
        .onDisappear { viewModel.pauseTimer() }
        .onAppear { viewModel.loadStats() }
    }
    
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Button(action: { viewModel.showingStats.toggle() }) {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.blue)
                }
            }
            
            HStack(spacing: 24) {
                StatCard(title: "Sessions", value: "\(viewModel.completedSessions)", icon: "checkmark.circle.fill", color: .green)
                StatCard(title: "Total Time", value: "\(viewModel.completedSessions * viewModel.selectedMinutes)m", icon: "clock.fill", color: .blue)
                StatCard(title: "Streak", value: "1", icon: "flame.fill", color: .orange)
            }
        }
        .padding(.horizontal)
    }
}

#Preview(traits: .fixedLayout(width: 900, height: 600)) {
    FocusTimerView()
}
