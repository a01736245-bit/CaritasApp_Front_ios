import SwiftUI

struct WelcomeView: View {
    let onEmpezar: () -> Void

    private var speakableText: String {
        joinSpeakable(
            "Bienvenido a CARI Vita",
            "Una aplicación de Cáritas Puebla",
            "¡Únete a nuestra causa y sé un héroe para un desprotegido!",
            "Puedes consultar la información sin crear una cuenta."
        )
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header

                    Spacer(minLength: 16)

                    VStack(alignment: .leading, spacing: 0) {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.cariIllustrationBg)
                            .aspectRatio(1.8, contentMode: .fit)
                            .overlay(
                                Image("bienvenida_carivita")
                                    .resizable()
                                    .scaledToFit()
                                    .accessibilityHidden(true)
                            )

                        Text("Bienvenido\na CARI Vita")
                            .font(CariTypography.headlineLarge)
                            .foregroundStyle(Color.cariNavy)
                            .padding(.top, 28)

                        Text("Una aplicación de Cáritas Puebla")
                            .font(CariTypography.titleMedium)
                            .foregroundStyle(Color.cariRed)
                            .padding(.top, 12)

                        Text("¡Únete a nuestra causa y sé un héroe para un desprotegido!")
                            .font(CariTypography.bodyLarge)
                            .foregroundStyle(Color.cariNavy)
                            .padding(.top, 16)
                    }
                    .padding(.horizontal, 24)

                    Spacer(minLength: 16)
                }
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 16) {
                PrimaryButton(title: "Empezar", action: onEmpezar)

                Text("Puedes consultar la información sin crear una cuenta.")
                    .font(CariTypography.bodyMedium)
                    .foregroundStyle(Color.cariNavyMuted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .background(Color.cariBackground)
        }
        .background(Color.cariBackground)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 0) {
            ZStack {
                Circle()
                    .fill(Color.cariRed)
                    .frame(width: 28, height: 28)
                Image(systemName: "heart.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundStyle(.white)
            }

            Spacer().frame(width: 6)

            Text("CARI")
                .font(CariTypography.titleMedium)
                .foregroundStyle(Color.cariNavy)
            Text(" Vita")
                .font(CariTypography.titleMedium)
                .foregroundStyle(Color.cariRed)

            Spacer()

            ListenButton(speakableText: speakableText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
