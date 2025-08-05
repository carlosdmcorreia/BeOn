//
//  FullscreenFlipTimerView.swift
//  BeOn
//
//  Created by Carlos Correia on 05/08/2025.
//

import SwiftUI

import SwiftUI

struct FullscreenFlipTimerView: View {
    @ObservedObject var timerModel: TimerModel

    private var timeString: String {
        let minutes = Int(timerModel.timeRemaining) / 60
        let seconds = Int(timerModel.timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.purple, .blue, .pink],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .opacity(0.3)
            
            HStack(spacing: 12) {
                ForEach(Array(timeString), id: \.self) { char in
                    if char != ":" {
                        FlipDigitView(character: char)
                    } else {
                        Text(":")
                            .font(.system(size: 80, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

struct FlipDigitView: View {
    let character: Character

    var body: some View {
        Text(String(character))
            .font(.system(size: 240, weight: .bold, design: .monospaced))
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.15), radius: 20)
            .frame(width: 220, height: 300)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.white.opacity(0.2)),
                alignment: .center
            )
    }
}

#Preview {
    FullscreenFlipTimerView(timerModel: TimerModel(minutes: 28))
        .frame(minWidth: 900, minHeight: 700)
}
