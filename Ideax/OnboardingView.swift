import SwiftUI

struct OnboardingView: View {
    var onContinue: () -> Void = {}

    var body: some View {
        ZStack(alignment: .top) {

            GeometryReader { geo in
                VStack {
                    Spacer()

                    VStack(spacing: 5) {

                        Image("app_bg_welcome")
                            .resizable()
                            .scaledToFit()
                            .padding(.vertical)

                        Text("GROW YOUR")
                            .foregroundColor(Color(hex: "1295F5"))
                            .font(.system(size: 32, weight: .heavy))
                            .textCase(.uppercase)
                            .italic()

                        Text("CREATIVE MINDSET")
                            .foregroundColor(.white)
                            .font(.system(size: 32, weight: .heavy))
                            .textCase(.uppercase)
                            .padding(.bottom)
                            .italic()

                        Text(
                            "“7 Days — 7 Ideas” helps you stay consistent, think differently, and collect your best ideas over time. It’s not about perfection — it’s about progress, reflection, and inspiration."
                        )
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .regular))
                        .multilineTextAlignment(.center)
                        .padding(.bottom)

                        Button(action: { onContinue() }) {
                            ZStack {
                                Text("Continue")
                                    .font(.system(size: 16, weight: .bold))
                                HStack {
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(
                                            .system(size: 18, weight: .bold)
                                        )
                                }
                                .padding(.horizontal, 20)
                            }
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(BtnStyle(height: 50))
                        .padding(.bottom, 8)

                        TermsFooter().padding(
                            .bottom,
                            Device.isSmall ? 20 : 60
                        )
                    }
                    .padding(.horizontal, 30)

                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }.ignoresSafeArea()
            .background(
                ZStack {
                    Color(hex: "002F5E")
                        .ignoresSafeArea()
                    LinearGradient(
                        colors: [
                            Color(hex: "002F5E"),
                            Color(hex: "0062C4"),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }

            )
    }
}

private struct TermsFooter: View {
    var body: some View {
        VStack(spacing: 2) {
            Text("By Proceeding You Accept")
                .foregroundColor(Color.init(hex: "C1C1C1"))
                .font(.footnote)

            HStack(spacing: 0) {
                Text("Our ")
                    .foregroundColor(Color.init(hex: "C1C1C1"))
                    .font(.footnote)

                Link("Terms Of Use", destination: Data.terms)
                    .font(.footnote)
                    .foregroundColor(Color.init(hex: "1295F5"))

                Text(" And ")
                    .foregroundColor(Color.init(hex: "C1C1C1"))
                    .font(.footnote)

                Link("Privacy Policy", destination: Data.policy)
                    .font(.footnote)
                    .foregroundColor(Color.init(hex: "1295F5"))

            }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
    }
}

#Preview {
    OnboardingView {
        print("Finished")
    }
}
