//
//  AutoMorPhingView.swift
//  TestAnimationCurrency
//
//  Created by Chou Visalroth on 27/3/26.
//


import SwiftUI

struct Particle {
    var x, y: CGFloat
    var targetX, targetY: CGFloat
    var color: Color
    var size: CGFloat
    var opacity: Double
//    var phase: Double
//    var speed: Double
}

// MARK: - Morphing View
struct AutoMorPhingView: View {
    @State private var progress: CGFloat = 0
    @State private var isMorphing = false
    @State private var showText = false
    @State private var particles: [Particle] = []
    @State private var textOpacity: Double = 0
    @State private var imageOpacity: Double = 1

    let columns = 20
    let rows = 20
    let displayText = "Hello World!"
 
   
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 40) {
                ZStack {
                    // MARK: Source Image (fades out)
                    Image(systemName: "photo.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .opacity(imageOpacity)
                        .blur(radius: progress * 8)
                        .scaleEffect(1 - progress * 0.15)

                    // MARK: Particle Canvas (morphing bridge)
                    Canvas { context, size in
                        for particle in particles {
                            let lerped = CGPoint(
                                x: particle.x + (particle.targetX - particle.x) * progress,
                                y: particle.y + (particle.targetY - particle.y) * progress
                            )
                            let rect = CGRect(
                                x: lerped.x - particle.size / 2,
                                y: lerped.y - particle.size / 2,
                                width: particle.size,
                                height: particle.size
                            )
                            let opacity = progress < 0.2 ? progress * 5 :
                                          progress > 0.8 ? (1 - progress) * 5 : 1.0
                            context.opacity = opacity * particle.opacity
                            context.fill(
                                Path(ellipseIn: rect),
                                with: .color(particle.color)
                            )
                        }
                    }
        
                    .frame(width: 240, height: 240)

                    // MARK: Target Text (fades in)
                    Text(displayText)
                        .font(.system(size: 72, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(textOpacity)
                        .scaleEffect(0.85 + progress * 0.15)
                        .blur(radius: (1 - progress) * 8)
                }
                .frame(width: 240, height: 240)

                // MARK: Progress Slider (manual scrub)
                VStack(spacing: 8) {
//                    Text("Scrub manually")
//                        .font(.caption)
//                        .foregroundColor(.gray)
                    Slider(value: $progress, in: 0...1)
                        .foregroundColor(.clear)
                     
                        .padding(.horizontal, 40)
                        .onChange(of: progress) { _, newValue in
                            updateVisuals(progress: newValue)
                        }
                }
            }
        }
        .onAppear(perform: setupParticles)
        .onAppear{
            triggerMorph()
        }
    }
 
    // MARK: - Particle Setup
    func setupParticles() {
        let canvasSize: CGFloat = 240
        let imageCenter = CGPoint(x: canvasSize / 2, y: canvasSize / 2)
        let imageRadius: CGFloat = 80
        let textPositions = generateTextPositions(text: displayText, canvasSize: canvasSize)
 
        var newParticles: [Particle] = []
        let count = 180
 
        for i in 0..<count {
            // Source: scattered around image circle
            let angle = CGFloat(i) / CGFloat(count) * 2 * .pi
            let r = CGFloat.random(in: 20...imageRadius)
            let srcX = imageCenter.x + cos(angle) * r
            let srcY = imageCenter.y + sin(angle) * r

            // Target: one of the text positions
            let target = textPositions[i % textPositions.count]

            let hue = Double(i) / Double(count) * 0.5 + 0.5 // cyan → purple
            let color = Color(hue: hue, saturation: 0.85, brightness: 0.95)

            newParticles.append(Particle(
                x: srcX, y: srcY,
                targetX: target.x, targetY: target.y,
                color: color,
                size: CGFloat.random(in: 3...6),
                opacity: Double.random(in: 0.7...1.0)
            ))
        }
        particles = newParticles
    }

    // MARK: - Generate dot positions for text glyphs
    func generateTextPositions(text: String, canvasSize: CGFloat) -> [CGPoint] {
        // Manually approximate letter dot grids for "HELLO"
        // Each letter is on a ~14x18 grid scaled to canvas
        let scale: CGFloat = 2.0
        let startX: CGFloat = canvasSize / 2 - CGFloat(text.count) * 7 * scale / 2 + 4
        let baseY: CGFloat = canvasSize / 2

        let letterDots: [[CGPoint]] = [
            // H
            [CGPoint(x:0,y:-8),CGPoint(x:0,y:-4),CGPoint(x:0,y:0),CGPoint(x:0,y:4),CGPoint(x:0,y:8),
             CGPoint(x:2,y:0),CGPoint(x:4,y:0),
             CGPoint(x:6,y:-8),CGPoint(x:6,y:-4),CGPoint(x:6,y:0),CGPoint(x:6,y:4),CGPoint(x:6,y:8)],
            // E
            [CGPoint(x:0,y:-8),CGPoint(x:0,y:-4),CGPoint(x:0,y:0),CGPoint(x:0,y:4),CGPoint(x:0,y:8),
             CGPoint(x:2,y:-8),CGPoint(x:4,y:-8),CGPoint(x:2,y:0),CGPoint(x:4,y:0),
             CGPoint(x:2,y:8),CGPoint(x:4,y:8)],
            // L
            [CGPoint(x:0,y:-8),CGPoint(x:0,y:-4),CGPoint(x:0,y:0),CGPoint(x:0,y:4),CGPoint(x:0,y:8),
             CGPoint(x:2,y:8),CGPoint(x:4,y:8)],
            // L
            [CGPoint(x:0,y:-8),CGPoint(x:0,y:-4),CGPoint(x:0,y:0),CGPoint(x:0,y:4),CGPoint(x:0,y:8),
             CGPoint(x:2,y:8),CGPoint(x:4,y:8)],
            // O
            [CGPoint(x:2,y:-8),CGPoint(x:4,y:-8),
             CGPoint(x:0,y:-4),CGPoint(x:6,y:-4),
             CGPoint(x:0,y:0), CGPoint(x:6,y:0),
             CGPoint(x:0,y:4), CGPoint(x:6,y:4),
             CGPoint(x:2,y:8),CGPoint(x:4,y:8)]
        ]

        var result: [CGPoint] = []
        for (li, letter) in letterDots.enumerated() {
            let offsetX = startX + CGFloat(li) * 10 * scale
            for dot in letter {
                result.append(CGPoint(
                    x: offsetX + dot.x * scale,
                    y: baseY + dot.y * scale
                ))
            }
        }
        return result
    }

    // MARK: - Animate Morph
    func triggerMorph() {
        if showText {
            // Reset
            showText = false
            withAnimation(.spring(duration: 1.2)) {
                progress = 0
                imageOpacity = 1
                textOpacity = 0
            }
            return
        }

        isMorphing = true
        withAnimation(.easeInOut(duration: 1.8)) {
            progress = 1
        }
        withAnimation(.easeIn(duration: 0.6)) {
            imageOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeOut(duration: 0.6)) {
                textOpacity = 1
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
            isMorphing = false
            showText = true
        }
    }

    func updateVisuals(progress: CGFloat) {
        imageOpacity = Double(max(0, 1 - progress * 2))
        textOpacity  = Double(max(0, progress * 2 - 1))
    }
}

// MARK: - Preview
#Preview {
    AutoMorPhingView()
}
 
