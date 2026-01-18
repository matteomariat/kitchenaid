import SwiftUI

extension Animation {
    static let smoothSpring = Animation.spring(response: 0.5, dampingFraction: 0.7)
    static let quickSpring = Animation.spring(response: 0.3, dampingFraction: 0.6)
}

extension View {
    func fadeIn() -> some View {
        self.modifier(FadeInModifier())
    }
    
    func slideIn(from edge: Edge) -> some View {
        self.modifier(SlideInModifier(edge: edge))
    }
}

struct FadeInModifier: ViewModifier {
    @State private var opacity: Double = 0
    
    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeIn(duration: 0.3)) {
                    opacity = 1
                }
            }
    }
}

struct SlideInModifier: ViewModifier {
    let edge: Edge
    @State private var offset: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .offset(x: edge == .leading ? -offset : (edge == .trailing ? offset : 0),
                   y: edge == .top ? -offset : (edge == .bottom ? offset : 0))
            .onAppear {
                withAnimation(.smoothSpring) {
                    offset = 0
                }
            }
    }
}
