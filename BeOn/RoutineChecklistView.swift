import SwiftUI

struct RoutineChecklistView: View {
    @State private var routineItems: [RoutineItem] = []
    @State private var newItemTitle = ""
    @State private var showingAddItem = false
    @State private var animateProgress = false
    
    private let userDefaults = UserDefaults.standard
    private let routineItemsKey = "RoutineItems"
    
    var completedCount: Int {
        routineItems.filter { $0.isCompleted }.count
    }
    
    var progressPercentage: Double {
        guard !routineItems.isEmpty else { return 0 }
        return Double(completedCount) / Double(routineItems.count)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    
                    progressSection
                    
                    addItemButton
                    
                    routineItemsList
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(
            ParallaxBackground(
                colors: [
                    Color.white,
                    Color.green.opacity(0.02),
                    Color.mint.opacity(0.03)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .sheet(isPresented: $showingAddItem) {
            AddRoutineItemView(onAdd: addRoutineItem)
        }
        .onAppear {
            loadRoutineItems()
            resetDailyProgress()
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.white,
                Color.green.opacity(0.02),
                Color.mint.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "list.bullet.clipboard.fill")
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text("Daily Routine")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Text("Build consistency with daily habits")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var progressSection: some View {
        VStack(spacing: 20) {
            // Progress header with entrance animation
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Progress")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .opacity(animateProgress ? 1.0 : 0.0)
                        .offset(x: animateProgress ? 0 : -20)
                        .animation(.easeInOut(duration: 0.6).delay(0.1), value: animateProgress)
                    
                    Text(progressText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .opacity(animateProgress ? 1.0 : 0.0)
                        .offset(x: animateProgress ? 0 : -20)
                        .animation(.easeInOut(duration: 0.6).delay(0.2), value: animateProgress)
                }
                
                Spacer()
                
                // Circular progress indicator with 3D effect
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.1), lineWidth: 6)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: progressPercentage)
                        .stroke(
                            LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                        .rotation3DEffect(
                            .degrees(progressPercentage * 5),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.9
                        )
                        .animation(.easeInOut(duration: 1), value: progressPercentage)
                    
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .scaleEffect(progressPercentage > 0.8 ? 1.1 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: progressPercentage > 0.8)
                }
                .opacity(animateProgress ? 1.0 : 0.0)
                .scaleEffect(animateProgress ? 1.0 : 0.8)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animateProgress)
            }
            
            // Progress bar with floating effect
            VStack(spacing: 8) {
                ProgressView(value: progressPercentage)
                    .progressViewStyle(LinearProgressViewStyle(tint: .green))
                    .scaleEffect(x: 1, y: 3)
                    .shadow(color: .green.opacity(0.3), radius: 5, x: 0, y: 2)
                    .animation(.easeInOut(duration: 0.8), value: progressPercentage)
                
                HStack {
                    Text("\(completedCount) completed")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                        .opacity(animateProgress ? 1.0 : 0.0)
                        .offset(y: animateProgress ? 0 : 10)
                        .animation(.easeInOut(duration: 0.5).delay(0.4), value: animateProgress)
                    
                    Spacer()
                    
                    Text("\(routineItems.count - completedCount) remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fontWeight(.medium)
                        .opacity(animateProgress ? 1.0 : 0.0)
                        .offset(y: animateProgress ? 0 : 10)
                        .animation(.easeInOut(duration: 0.5).delay(0.5), value: animateProgress)
                }
            }
        }
        .padding(24)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .green.opacity(0.15), radius: 15, x: 0, y: 8)
        .shadow(color: .black.opacity(0.1), radius: 25, x: 0, y: 12)
        .rotation3DEffect(
            .degrees(animateProgress ? 0 : 5),
            axis: (x: 1, y: 0, z: 0),
            perspective: 0.8
        )
        .scaleEffect(animateProgress ? 1.0 : 0.95)
        .animation(.spring(response: 0.8, dampingFraction: 0.6), value: animateProgress)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
                animateProgress = true
            }
        }
    }
    
    private var addItemButton: some View {
        Button(action: { 
            withAnimation(.spring()) {
                showingAddItem = true 
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                
                Text("Add New Routine")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                    .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
            )
            .foregroundColor(.white)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var routineItemsList: some View {
        VStack(spacing: 16) {
            if routineItems.isEmpty {
                emptyStateView
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Your Routines")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Text("\(routineItems.count) items")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    LazyVStack(spacing: 12) {
                        ForEach(routineItems) { item in
                            ModernRoutineItemRow(
                                item: item,
                                onToggle: { toggleItem(item) },
                                onDelete: { deleteItem(item) }
                            )
                        }
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checklist.checked")
                .font(.system(size: 64))
                .foregroundColor(.green.opacity(0.6))
            
            VStack(spacing: 8) {
                Text("No routines yet")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("Create your first daily routine to start building consistent habits")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            Button(action: { showingAddItem = true }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Create First Routine")
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(.green.opacity(0.1))
                .foregroundColor(.green)
                .clipShape(Capsule())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(40)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var progressText: String {
        if routineItems.isEmpty {
            return "No routines added yet"
        } else if completedCount == routineItems.count {
            return "All done for today! 🎉"
        } else {
            return "\(completedCount) of \(routineItems.count) completed"
        }
    }
    
    private func addRoutineItem(_ title: String) {
        let newItem = RoutineItem(title: title)
        withAnimation(.spring()) {
            routineItems.append(newItem)
        }
        saveRoutineItems()
    }
    
    private func toggleItem(_ item: RoutineItem) {
        if let index = routineItems.firstIndex(where: { $0.id == item.id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                routineItems[index].isCompleted.toggle()
            }
            saveRoutineItems()
        }
    }
    
    private func deleteItem(_ item: RoutineItem) {
        withAnimation(.spring()) {
            routineItems.removeAll { $0.id == item.id }
        }
        saveRoutineItems()
    }
    
    private func loadRoutineItems() {
        if let data = userDefaults.data(forKey: routineItemsKey),
           let items = try? JSONDecoder().decode([RoutineItem].self, from: data) {
            routineItems = items
        }
    }
    
    private func saveRoutineItems() {
        if let data = try? JSONEncoder().encode(routineItems) {
            userDefaults.set(data, forKey: routineItemsKey)
        }
    }
    
    private func resetDailyProgress() {
        let calendar = Calendar.current
        let today = Date()
        let lastResetKey = "LastRoutineReset"
        
        if let lastReset = userDefaults.object(forKey: lastResetKey) as? Date {
            if !calendar.isDate(lastReset, inSameDayAs: today) {
                // Reset all items for new day
                for index in routineItems.indices {
                    routineItems[index].isCompleted = false
                }
                saveRoutineItems()
                userDefaults.set(today, forKey: lastResetKey)
            }
        } else {
            userDefaults.set(today, forKey: lastResetKey)
        }
    }
}

struct ModernRoutineItemRow: View {
    let item: RoutineItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Completion toggle
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .fill(item.isCompleted ? .green : .clear)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle()
                                .stroke(item.isCompleted ? .clear : .primary.opacity(0.3), lineWidth: 2)
                        )
                        .scaleEffect(item.isCompleted ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: item.isCompleted)
                    
                    if item.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            // Task content
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(item.isCompleted ? .secondary : .primary)
                    .strikethrough(item.isCompleted)
                    .animation(.easeInOut(duration: 0.2), value: item.isCompleted)
                
                Text("Added \(item.createdDate, style: .date)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Delete button
            Button(action: { showingDeleteConfirmation = true }) {
                Image(systemName: "trash.circle.fill")
                    .font(.title3)
                    .foregroundColor(.red.opacity(0.7))
            }
            .buttonStyle(PlainButtonStyle())
            .opacity(item.isCompleted ? 0.5 : 1.0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(item.isCompleted ? .green.opacity(0.3) : .white.opacity(0.2), lineWidth: 1)
                )
        )
        .scaleEffect(item.isCompleted ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: item.isCompleted)
        .confirmationDialog("Delete Routine", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this routine item?")
        }
    }
}

struct AddRoutineItemView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @FocusState private var isTextFieldFocused: Bool
    let onAdd: (String) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                VStack(spacing: 16) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.green)
                    
                    Text("Add New Routine")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Create a new daily habit to track")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Routine Title")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        TextField("e.g., Morning meditation", text: $title)
                            .font(.system(size: 16))
                            .padding(16)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                            .focused($isTextFieldFocused)
                            .onSubmit {
                                addItem()
                            }
                    }
                    
                    Button(action: addItem) {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            
                            Text("Add Routine")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                        }
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 28)
                                .fill(
                                    isValidTitle ? 
                                    LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing) :
                                    LinearGradient(colors: [.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                                )
                                .shadow(color: isValidTitle ? .green.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                        )
                        .foregroundColor(isValidTitle ? .white : .secondary)
                        .scaleEffect(isValidTitle ? 1.0 : 0.98)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isValidTitle)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(!isValidTitle)
                }
                
                Spacer()
            }
            .padding(32)
            .background(
                LinearGradient(
                    colors: [
                        Color.white,
                        Color.green.opacity(0.02),
                        Color.mint.opacity(0.03)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
    
    private var isValidTitle: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func addItem() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        onAdd(trimmedTitle)
        dismiss()
    }
}
