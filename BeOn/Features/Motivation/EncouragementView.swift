import SwiftUI

struct EncouragementView: View {
    @State private var currentQuoteIndex = 0
    @State private var showingQuote = true
    @State private var isFavorite = false
    @State private var favoriteQuotes: Set<Int> = []
    
    private let quotes = Quote.motivationalQuotes
    
    var currentQuote: Quote {
        quotes[currentQuoteIndex]
    }
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 40) {
                    headerSection
                    
                    quoteCardSection
                    
                    navigationSection
                    
                    statsSection
                    
                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(backgroundGradient)
        .onAppear {
            loadDailyQuote()
            loadFavorites()
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.white,
                Color.orange.opacity(0.02),
                Color.yellow.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                Text("Daily Inspiration")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Text("Words to fuel your journey")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var quoteCardSection: some View {
        VStack(spacing: 24) {
            // Main quote card with 3D effects
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .orange.opacity(0.15), radius: 25, x: 0, y: 15)
                    .shadow(color: .black.opacity(0.1), radius: 40, x: 0, y: 20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(.white.opacity(0.3), lineWidth: 1)
                    )
                    .rotation3DEffect(
                        .degrees(showingQuote ? 0 : 15),
                        axis: (x: 1, y: 0, z: 0),
                        perspective: 0.7
                    )
                    .scaleEffect(showingQuote ? 1.0 : 0.9)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: showingQuote)
                
                VStack(spacing: 32) {
                    // Quote icon with 3D rotation animation
                    Image(systemName: "quote.opening")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                        .opacity(showingQuote ? 1 : 0)
                        .scaleEffect(showingQuote ? 1.0 : 0.8)
                        .rotation3DEffect(
                            .degrees(showingQuote ? 0 : 180),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 0.9
                        )
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showingQuote)
                    
                    // Quote text with entrance animation
                    VStack(spacing: 20) {
                        Text(currentQuote.text)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .foregroundColor(.primary)
                            .opacity(showingQuote ? 1 : 0)
                            .offset(y: showingQuote ? 0 : 30)
                            .rotation3DEffect(
                                .degrees(showingQuote ? 0 : -10),
                                axis: (x: 1, y: 0, z: 0),
                                perspective: 1.0
                            )
                            .animation(.easeInOut(duration: 0.8).delay(0.2), value: showingQuote)
                        
                        if let author = currentQuote.author {
                            HStack {
                                Rectangle()
                                    .fill(.orange.opacity(0.3))
                                    .frame(width: 30, height: 2)
                                    .scaleEffect(x: showingQuote ? 1.0 : 0.0, y: 1.0)
                                    .animation(.easeInOut(duration: 0.6).delay(0.5), value: showingQuote)
                                
                                Text(author)
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .italic()
                                    .foregroundColor(.secondary)
                                    .opacity(showingQuote ? 1 : 0)
                                    .scaleEffect(showingQuote ? 1.0 : 0.8)
                                    .animation(.easeInOut(duration: 0.6).delay(0.6), value: showingQuote)
                                
                                Rectangle()
                                    .fill(.orange.opacity(0.3))
                                    .frame(width: 30, height: 2)
                                    .scaleEffect(x: showingQuote ? 1.0 : 0.0, y: 1.0)
                                    .animation(.easeInOut(duration: 0.6).delay(0.5), value: showingQuote)
                            }
                        }
                    }
                    
                    // Action buttons row with staggered entrance
                    HStack(spacing: 20) {
                        // Favorite button with 3D press effect
                        Button(action: toggleFavorite) {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.title3)
                                .foregroundColor(isFavorite ? .red : .secondary)
                                .scaleEffect(isFavorite ? 1.3 : 1.0)
                                .rotation3DEffect(
                                    .degrees(isFavorite ? 360 : 0),
                                    axis: (x: 0, y: 1, z: 0),
                                    perspective: 0.8
                                )
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isFavorite)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .opacity(showingQuote ? 1 : 0)
                        .offset(y: showingQuote ? 0 : 10)
                        .animation(.easeInOut(duration: 0.4).delay(0.7), value: showingQuote)
                        
                        Spacer()
                        
                        // Share button with hover effect
                        Button(action: shareQuote) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .opacity(showingQuote ? 1 : 0)
                        .offset(y: showingQuote ? 0 : 10)
                        .animation(.easeInOut(duration: 0.4).delay(0.8), value: showingQuote)
                        
                        // Random quote button with spin animation
                        Button(action: randomQuote) {
                            Image(systemName: "shuffle")
                                .font(.title3)
                                .foregroundColor(.green)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .opacity(showingQuote ? 1 : 0)
                        .offset(y: showingQuote ? 0 : 10)
                        .animation(.easeInOut(duration: 0.4).delay(0.9), value: showingQuote)
                    }
                    .padding(.horizontal)
                }
                .padding(32)
            }
            .frame(maxWidth: 400)
        }
    }
    
    private var navigationSection: some View {
        VStack(spacing: 20) {
            // Progress indicator
            HStack {
                ForEach(0..<min(quotes.count, 10), id: \.self) { index in
                    Circle()
                        .fill(index == currentQuoteIndex ? .orange : .orange.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .scaleEffect(index == currentQuoteIndex ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentQuoteIndex)
                }
                
                if quotes.count > 10 {
                    Text("...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Navigation buttons
            HStack(spacing: 16) {
                Button(action: previousQuote) {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title2)
                        Text("Previous")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                    }
                    .frame(minWidth: 120, minHeight: 48)
                    .background(.ultraThinMaterial)
                    .foregroundColor(currentQuoteIndex > 0 ? .primary : .secondary)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
                    .opacity(currentQuoteIndex > 0 ? 1.0 : 0.6)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(currentQuoteIndex == 0)
                
                Button(action: nextQuote) {
                    HStack(spacing: 8) {
                        Text("Next")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title2)
                    }
                    .frame(minWidth: 120, minHeight: 48)
                    .background(
                        LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                    .opacity(currentQuoteIndex < quotes.count - 1 ? 1.0 : 0.6)
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(currentQuoteIndex == quotes.count - 1)
            }
        }
    }
    
    private var statsSection: some View {
        HStack(spacing: 24) {
            StatCard(
                title: "Current",
                value: "\(currentQuoteIndex + 1)/\(quotes.count)",
                icon: "book.pages",
                color: .blue
            )
            
            StatCard(
                title: "Favorites",
                value: "\(favoriteQuotes.count)",
                icon: "heart.fill",
                color: .red
            )
            
            StatCard(
                title: "Collection",
                value: "\(quotes.count)",
                icon: "sparkles",
                color: .orange
            )
        }
    }
    
    private func nextQuote() {
        guard currentQuoteIndex < quotes.count - 1 else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            showingQuote = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentQuoteIndex += 1
            updateFavoriteStatus()
            withAnimation(.easeIn(duration: 0.3)) {
                showingQuote = true
            }
        }
    }
    
    private func previousQuote() {
        guard currentQuoteIndex > 0 else { return }
        
        withAnimation(.easeOut(duration: 0.3)) {
            showingQuote = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentQuoteIndex -= 1
            updateFavoriteStatus()
            withAnimation(.easeIn(duration: 0.3)) {
                showingQuote = true
            }
        }
    }
    
    private func randomQuote() {
        let newIndex = Int.random(in: 0..<quotes.count)
        guard newIndex != currentQuoteIndex else { return randomQuote() }
        
        withAnimation(.easeOut(duration: 0.3)) {
            showingQuote = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentQuoteIndex = newIndex
            updateFavoriteStatus()
            withAnimation(.easeIn(duration: 0.3)) {
                showingQuote = true
            }
        }
    }
    
    private func toggleFavorite() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if isFavorite {
                favoriteQuotes.remove(currentQuoteIndex)
            } else {
                favoriteQuotes.insert(currentQuoteIndex)
            }
            isFavorite.toggle()
        }
        saveFavorites()
    }
    
    private func shareQuote() {
        let shareText = "\"\(currentQuote.text)\""
        let author = currentQuote.author != nil ? " — \(currentQuote.author!)" : ""
        let fullText = shareText + author
        
        // Simple pasteboard implementation for macOS
        let pasteboard = NSPasteboard.general
        pasteboard.declareTypes([.string], owner: nil)
        pasteboard.setString(fullText, forType: .string)
    }
    
    private func loadDailyQuote() {
        // Use date-based seeding for consistent daily quote
        let calendar = Calendar.current
        let today = Date()
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: today) ?? 1
        
        // Check if we've already shown today's quote
        let lastQuoteDateKey = "LastQuoteDate"
        let currentQuoteIndexKey = "CurrentQuoteIndex"
        
        if let lastDate = UserDefaults.standard.object(forKey: lastQuoteDateKey) as? Date,
           calendar.isDate(lastDate, inSameDayAs: today) {
            // Load saved quote index for today
            currentQuoteIndex = UserDefaults.standard.integer(forKey: currentQuoteIndexKey)
        } else {
            // New day, pick a new quote based on day of year
            currentQuoteIndex = (dayOfYear - 1) % quotes.count
            UserDefaults.standard.set(today, forKey: lastQuoteDateKey)
            UserDefaults.standard.set(currentQuoteIndex, forKey: currentQuoteIndexKey)
        }
        
        updateFavoriteStatus()
    }
    
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: "FavoriteQuotes"),
           let favorites = try? JSONDecoder().decode(Set<Int>.self, from: data) {
            favoriteQuotes = favorites
        }
        updateFavoriteStatus()
    }
    
    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favoriteQuotes) {
            UserDefaults.standard.set(data, forKey: "FavoriteQuotes")
        }
    }
    
    private func updateFavoriteStatus() {
        isFavorite = favoriteQuotes.contains(currentQuoteIndex)
    }
}
