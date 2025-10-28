import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var logoScale: CGFloat = 0.6
    @State private var opacity: Double = 0.3

    var body: some View {
        Group {
            if isActive {
                // ⬇️ UYGULAMANIN ANA SAYFASI (Binding gerektiği için .constant([]) veriyoruz)
                HomePageView(favouriteNotes: .constant([]))
            } else {
                ZStack {
                    // Eğer appbg1/appbg2 yoksa geçici olarak .blue/.indigo kullan:
                    RadialGradient(
                        gradient: Gradient(colors: [Color.appbg1, Color.appbg2]),
                        center: .center,
                        startRadius: 20,
                        endRadius: 600
                    )
                    .ignoresSafeArea()

                    VStack(spacing: 20) {
                        Image(systemName: "note.text")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundColor(.white)
                            .scaleEffect(logoScale)
                            .opacity(opacity)
                            .onAppear {
                                withAnimation(.easeIn(duration: 1.2)) {
                                    logoScale = 1.0
                                    opacity = 1.0
                                }
                            }

                        Text("Notes App")
                            .font(.custom("SF Pro Rounded", size: 28))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .opacity(opacity)
                            .onAppear {
                                withAnimation(.easeIn(duration: 1.5)) {
                                    opacity = 1.0
                                }
                            }
                    }
                }
                .onAppear {
                    // 2 sn sonra ana sayfaya geç
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation { isActive = true }
                    }
                }
            }
        }
    }
}

#Preview {
    SplashView()
}
