import SwiftUI

struct ParallaxBackground: View {
    let colors: [Color]
    let startPoint: UnitPoint
    let endPoint: UnitPoint
    @State private var offset: CGFloat = 0
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: colors,
                    startPoint: startPoint,
                    endPoint: endPoint
                )
                
                // Animated overlay gradients for parallax effect
                ForEach(0..<3) { index in
                    LinearGradient(
                        colors: [
                            colors[min(index, colors.count - 1)].opacity(0.1),
                            Color.clear,
                            colors[min(index + 1, colors.count - 1)].opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .offset(
                        x: cos(animationPhase + Double(index) * 0.5) * 20,
                        y: sin(animationPhase + Double(index) * 0.3) * 15
                    )
                    .opacity(0.6)
                }
                
                // Floating particles effect
                ForEach(0..<8) { index in
                    Circle()
                        .fill(
                            colors[index % colors.count]
                                .opacity(0.02)
                        )
                        .frame(
                            width: CGFloat.random(in: 20...60),
                            height: CGFloat.random(in: 20...60)
                        )
                        .position(
                            x: geometry.size.width * CGFloat.random(in: 0.1...0.9),
                            y: geometry.size.height * CGFloat.random(in: 0.1...0.9)
                        )
                        .offset(
                            x: cos(animationPhase + Double(index) * 0.7) * 30,
                            y: sin(animationPhase + Double(index) * 0.4) * 25
                        )
                        .blur(radius: 20)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .linear(duration: 20)
                .repeatForever(autoreverses: false)
            ) {
                animationPhase = .pi * 2
            }
        }
    }
}

struct FloatingElementsBackground: View {
    let colors: [Color] = [.purple, .blue, .pink]
    @State private var animationOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.white
                
                ForEach(0..<12, id: \.self) { index in
                    FloatingShapeView(
                        index: index,
                        geometry: geometry,
                        primaryColor: .purple,
                        secondaryColor: .pink,
                        animationOffset: animationOffset
                    )
                }
                
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .opacity(0.3)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .linear(duration: 25)
                .repeatForever(autoreverses: false)
            ) {
                animationOffset = .pi * 2
            }
        }
    }
}

struct FloatingShapeView: View {
    let index: Int
    let geometry: GeometryProxy
    let primaryColor: Color
    let secondaryColor: Color
    let animationOffset: CGFloat

    private let shapeType: Int
    private let size: CGFloat
    private let x: CGFloat
    private let y: CGFloat
    private let blurRadius: CGFloat

    init(index: Int, geometry: GeometryProxy, primaryColor: Color, secondaryColor: Color, animationOffset: CGFloat) {
        self.index = index
        self.geometry = geometry
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.animationOffset = animationOffset

        self.shapeType = index % 3
        self.size = CGFloat.random(in: 40...120)
        self.x = CGFloat.random(in: 0...geometry.size.width)
        self.y = CGFloat.random(in: 0...geometry.size.height)
        self.blurRadius = CGFloat.random(in: 15...35)
    }

    var body: some View {
        let color = (index % 2 == 0 ? primaryColor : secondaryColor).opacity(0.03)
        let offsetX = cos(animationOffset + Double(index) * 0.5) * 40
        let offsetY = sin(animationOffset + Double(index) * 0.3) * 30
        let rotation = animationOffset * 20 + Double(index) * 30

        return Group {
            if shapeType == 0 {
                Circle().fill(color)
            } else if shapeType == 1 {
                RoundedRectangle(cornerRadius: size * 0.2).fill(color)
            } else {
                Capsule().fill(color)
            }
        }
        .frame(width: size, height: size)
        .position(x: x, y: y)
        .offset(x: offsetX, y: offsetY)
        .rotation3DEffect(
            Angle(degrees: rotation),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.8
        )
        .blur(radius: blurRadius)
    }
}


struct PulsatingBackground: View {
    let colors: [Color]
    @State private var pulseScale: CGFloat = 1.0
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                
                // Pulsating gradient circles
                ForEach(0..<4) { index in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    colors[index % colors.count].opacity(0.05),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(
                            width: geometry.size.width * 1.5,
                            height: geometry.size.width * 1.5
                        )
                        .scaleEffect(pulseScale + CGFloat(index) * 0.1)
                        .rotationEffect(.degrees(rotationAngle + Double(index) * 45))
                        .position(
                            x: geometry.size.width * 0.5,
                            y: geometry.size.height * 0.5
                        )
                        .blur(radius: 30 + CGFloat(index) * 10)
                }
                
                // Base gradient
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .opacity(0.8)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(
                .easeInOut(duration: 4)
                .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.3
            }
            
            withAnimation(
                .linear(duration: 30)
                .repeatForever(autoreverses: false)
            ) {
                rotationAngle = 360
            }
        }
    }
}
