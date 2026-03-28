import SwiftUI
struct ScaledButton: View {
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
                isPressed.toggle()
            }
        }) {
            Image(systemName: "hand.tap.fill")
                .font(.largeTitle )
                .padding(30)
                .background(Color.blue)
                .clipShape(Circle())
                .foregroundColor(.white)
        }
        .scaleEffect(isPressed ? 1.8 : 0.8) // Animates between scales on tap
        .onLongPressGesture(minimumDuration: 0.2, perform: {}, onPressingChanged: { pressing in
            withAnimation(.spring(response: 0.8, dampingFraction: 1.0)) {
                isPressed = pressing
            }
        })
    }
}
 
struct ParentView: View {
    var body: some View {
        ScaledButton()
    }
}

 
#Preview { ScaledButton() }
 
