//
//  ContentView.swift
//  BeOn
//
//  Created by Carlos Correia on 01/08/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var previousTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            AnimatedTabContent(content: FocusTimerView(), isActive: selectedTab == 0)
                .tabItem {
                    Image(systemName: "timer")
                    Text("Focus")
                }
                .tag(0)
            
            AnimatedTabContent(content: MoodCheckInView(), isActive: selectedTab == 1)
                .tabItem {
                    Image(systemName: "heart")
                    Text("Mood")
                }
                .tag(1)
            
            AnimatedTabContent(content: RoutineChecklistView(), isActive: selectedTab == 2)
                .tabItem {
                    Image(systemName: "checklist")
                    Text("Routine")
                }
                .tag(2)
            
            AnimatedTabContent(content: EncouragementView(), isActive: selectedTab == 3)
                .tabItem {
                    Image(systemName: "quote.bubble")
                    Text("Quotes")
                }
                .tag(3)
        }
        .frame(minWidth: 600, minHeight: 500)
        .onChange(of: selectedTab) { oldValue, newValue in
            previousTab = oldValue
        }
    }
}

struct AnimatedTabContent<Content: View>: View {
    let content: Content
    let isActive: Bool
    @State private var hasAppeared = false
    
    var body: some View {
        content
            .opacity(hasAppeared ? 1.0 : 0.0)
            .scaleEffect(hasAppeared ? 1.0 : 0.95)
            .offset(y: hasAppeared ? 0 : 20)
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: hasAppeared)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                    hasAppeared = true
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    hasAppeared = false
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                        hasAppeared = true
                    }
                }
            }
    }
}

#Preview {
    ContentView()
}
