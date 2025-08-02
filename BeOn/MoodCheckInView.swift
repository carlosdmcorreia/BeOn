import SwiftUI

struct MoodCheckInView: View {
    @State private var selectedMood: Mood?
    @State private var notes = ""
    @State private var moodEntries: [MoodEntry] = []
    @State private var showingSuccess = false
    @State private var showingNotes = false
    @State private var animateSelection = false
    
    private let userDefaults = UserDefaults.standard
    private let moodEntriesKey = "MoodEntries"
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    
                    moodSelectionSection
                    
                    if showingNotes || !notes.isEmpty {
                        notesSection
                    }
                    
                    actionButtons
                    
                    if !moodEntries.isEmpty {
                        recentEntriesSection
                    }
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(
            PulsatingBackground(
                colors: [
                    Color.white,
                    Color.pink.opacity(0.02),
                    Color.purple.opacity(0.03)
                ]
            )
        )
        .onAppear {
            loadMoodEntries()
        }
        .alert("Mood Saved!", isPresented: $showingSuccess) {
            Button("OK") { }
        } message: {
            Text("Your mood has been recorded for today.")
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.white,
                Color.pink.opacity(0.02),
                Color.purple.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "heart.circle.fill")
                    .font(.title2)
                    .foregroundColor(.pink)
                
                Text("Mood Check-In")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Text("How are you feeling today?")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var moodSelectionSection: some View {
        VStack(spacing: 24) {
            Text("Select Your Mood")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 80)), count: 3), spacing: 20) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    MoodButton(
                        mood: mood,
                        isSelected: selectedMood == mood,
                        onTap: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                selectedMood = mood
                                animateSelection.toggle()
                            }
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var notesSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Additional Notes")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if !showingNotes {
                    Button("Add Notes") {
                        withAnimation(.easeInOut) {
                            showingNotes = true
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
            }
            
            if showingNotes || !notes.isEmpty {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                        .frame(height: 100)
                    
                    TextEditor(text: $notes)
                        .scrollContentBackground(.hidden)
                        .background(.clear)
                        .padding(12)
                        .font(.system(size: 16))
                        .placeholder(when: notes.isEmpty) {
                            Text("What's on your mind?")
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 20)
                        }
                }
                .animation(.easeInOut, value: showingNotes)
            }
        }
        .padding(.horizontal)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 16) {
            // Primary save button
            Button(action: saveMoodEntry) {
                HStack(spacing: 12) {
                    Image(systemName: selectedMood != nil ? "heart.fill" : "heart")
                        .font(.title3)
                    
                    Text("Save Mood")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                }
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            selectedMood != nil ? 
                            LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                        )
                        .shadow(color: selectedMood != nil ? .pink.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                )
                .foregroundColor(selectedMood != nil ? .white : .secondary)
                .scaleEffect(selectedMood != nil ? 1.0 : 0.98)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedMood != nil)
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(selectedMood == nil)
            
            // Add notes button (if not already showing)
            if !showingNotes && notes.isEmpty {
                Button(action: {
                    withAnimation(.easeInOut) {
                        showingNotes = true
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Notes")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal)
    }
    
    private var recentEntriesSection: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Recent Entries")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(moodEntries.count) total")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(moodEntries.prefix(5), id: \.date) { entry in
                    MoodEntryCard(entry: entry)
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func saveMoodEntry() {
        guard let mood = selectedMood else { return }
        
        let entry = MoodEntry(mood: mood, notes: notes.isEmpty ? nil : notes)
        moodEntries.insert(entry, at: 0)
        
        saveMoodEntries()
        
        // Reset form
        selectedMood = nil
        notes = ""
        showingNotes = false
        showingSuccess = true
    }
    
    private func loadMoodEntries() {
        if let data = userDefaults.data(forKey: moodEntriesKey),
           let entries = try? JSONDecoder().decode([MoodEntry].self, from: data) {
            moodEntries = entries.sorted { $0.date > $1.date }
        }
    }
    
    private func saveMoodEntries() {
        if let data = try? JSONEncoder().encode(moodEntries) {
            userDefaults.set(data, forKey: moodEntriesKey)
        }
    }
}

struct MoodButton: View {
    let mood: Mood
    let isSelected: Bool
    let onTap: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(mood.rawValue)
                    .font(.system(size: isSelected ? 48 : 44))
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .rotation3DEffect(
                        .degrees(isSelected ? 360 : 0),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.8
                    )
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: isSelected)
                
                Text(mood.description)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? .white : .primary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                    .opacity(isSelected ? 1.0 : 0.8)
            }
            .frame(width: 100, height: 100)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        isSelected ? 
                        LinearGradient(colors: moodColors(for: mood), startPoint: .topLeading, endPoint: .bottomTrailing) :
                        LinearGradient(colors: [.clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isSelected ? .clear : .primary.opacity(0.1),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: isSelected ? moodColors(for: mood).first?.opacity(0.4) ?? .clear : .clear, radius: 15, x: 0, y: 8)
                    .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
            )
            .scaleEffect(isPressed ? 0.95 : (isSelected ? 1.08 : 1.0))
            .rotation3DEffect(
                .degrees(isSelected ? -5 : 0),
                axis: (x: 1, y: 0, z: 0),
                perspective: 0.8
            )
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
    
    private func moodColors(for mood: Mood) -> [Color] {
        switch mood {
        case .excellent:
            return [.green, .mint]
        case .good:
            return [.blue, .cyan]
        case .okay:
            return [.yellow, .orange]
        case .rough:
            return [.orange, .red]
        case .terrible:
            return [.red, .pink]
        }
    }
}

struct MoodEntryCard: View {
    let entry: MoodEntry
    
    var body: some View {
        HStack(spacing: 16) {
            // Mood emoji and indicator
            VStack(spacing: 4) {
                Text(entry.mood)
                    .font(.system(size: 32))
                
                Circle()
                    .fill(moodColor)
                    .frame(width: 8, height: 8)
            }
            
            // Entry details
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(moodDescription)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(entry.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fontWeight(.medium)
                }
                
                if let notes = entry.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var moodColor: Color {
        guard let mood = Mood(rawValue: entry.mood) else { return .gray }
        switch mood {
        case .excellent: return .green
        case .good: return .blue
        case .okay: return .yellow
        case .rough: return .orange
        case .terrible: return .red
        }
    }
    
    private var moodDescription: String {
        Mood(rawValue: entry.mood)?.description ?? "Unknown"
    }
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {

        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
