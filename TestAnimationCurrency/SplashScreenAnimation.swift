import SwiftUI

struct SplashScreenView: View {
    @State private var scale: CGFloat = 0.0
    @State private var offset = CGSize.zero
    @State private var opacity: Double = 0.0
    @State private var usdPosition: CGPoint = .zero
    @State private var screenCenter: CGPoint = .zero
    @State private var starSize: CGSize = .zero
    @State private var showUSD: Bool = false
    
    var body: some View { 
        GeometryReader { screenGeometry in
            ZStack {
                 
                // Background
                Color.black
                    .ignoresSafeArea()
                
                // Animated Icon at center - appears first
                Image(systemName: "star.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.yellow)
                    .scaleEffect(scale)
                    .offset(offset)
                    .opacity(opacity)
                    .background(
                        GeometryReader { g in
                            Color.clear.onAppear {
                                starSize = g.size
                            }
                        }   
                    )
                    .onAppear {
                        // Get screen center
                        screenCenter = CGPoint(
                            x: screenGeometry.size.width / 2,
                            y: screenGeometry.size.height / 2
                        )
                        startAnimation()
                    }
                
                // Bottom-right content with USD
                VStack {
                    Spacer()
                    HStack {
                        Spacer() 
                        ChildView()
                            .foregroundColor(Color.white)
                            .font(.system(size: 16, weight: .semibold))
                            .opacity(showUSD ? 1 : 0)
                            .background(
                                GeometryReader { usdGeometry in
                                    Color.clear.onAppear {
                                        DispatchQueue.main.async {
                                            let frame = usdGeometry.frame(in: .named("rootSpace"))
                                            usdPosition = CGPoint(
                                                x: frame.midX - screenCenter.x,
                                                y: frame.midY - screenCenter.y
                                            )
                                        }
                                    }
                                }
                            )
                        Spacer()
                            .frame(width: 100)
                    } 
                    Spacer()
                        .frame(height: 50)
                }
            }
            .coordinateSpace(name: "rootSpace")
        }
    }
        
    private func startAnimation() {
        // Step 1: Icon appears at center of screen (0-0.3s)
        withAnimation(.easeInOut(duration: 0.3)) {
            scale = 1.0
            opacity = 1.0
            offset = .zero
        } 
        
        // Step 2: Wait for USD position to be calculated, then zoom to it
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if usdPosition == .zero {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeInOut(duration: 1.0)) {
                        scale = 0.25
                        offset = CGSize(width: usdPosition.x, height: usdPosition.y)
                    }
                }
            } else {
                withAnimation(.easeInOut(duration: 1.0)) {
                    // Move to exact USD position
                    scale = 0.25
                    offset = CGSize(width: usdPosition.x, height: usdPosition.y)
                }
            }
            
            // Step 3: Icon fades out at USD position (1.5-1.8s)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    opacity = 0.0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.easeIn(duration: 0.2)) {
                        showUSD = true
                    }
                }
            }
        }
    }
}

// Preview
struct SplashScreenView_Previews: PreviewProvider {
    static var previews: some View {
        SplashScreenView()
    }
}
