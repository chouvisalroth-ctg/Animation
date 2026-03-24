import SwiftUI

struct SplashScreenView: View {
    @State private var isAnimating = false
    @State private var scale: CGFloat = 1.0
    @State private var offset = CGSize.zero
    @State private var opacity: Double = 1.0
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            // Animated Icon
            Image(systemName: "star.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)
                .scaleEffect(scale)
                .offset(offset)
                .opacity(opacity)
                .onAppear {
                    startAnimation()
                }
        }
    }
    
    private func startAnimation() {
        // Initial state - icon is at center with normal size
        scale = 1.0
        offset = .zero
        opacity = 1.0
        
        // Animation timeline:
        // 1. Zoom out and move to corner (0-1 seconds)
        // 2. Stay briefly (1-1.2 seconds)
        // 3. Fade out (1.2-1.5 seconds)
        
        withAnimation(.easeInOut(duration: 1.0)) {
            // Scale down and move to top-right corner
            scale = 0.2
            offset = CGSize(width: 120, height: -150)
        }
        
        // Schedule fade out
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeInOut(duration: 0.3)) {
                opacity = 0.0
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
