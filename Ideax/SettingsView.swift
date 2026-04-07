import SwiftUI

struct SettingsView: View {
    var onBack: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var showShare = false

    var body: some View {
        ZStack(alignment: .top) {

            VStack(spacing: 0) {
                HStack {
                    Button(action: { onBack() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("Setting")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.left")
                        .opacity(0)
                }
                .padding(.horizontal, 30)
                .padding(.bottom)
                .frame(height: 50, alignment: .bottom)
                .background(
                    ZStack {
                        Color(hex: "003365")
                            .ignoresSafeArea()
                    }
                )

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))

                SettingsRow(
                    icon: "app_ic_set03",
                    title: "Terms and Conditions",
                    action: { openURL(Data.terms) }
                )

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))

                SettingsRow(
                    icon: "app_ic_set02",
                    title: "Privacy",
                    action: { openURL(Data.policy) }
                )

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))

                SettingsRow(
                    icon: "app_ic_set01",
                    title: "Share app",
                    action: { showShare = true }
                )
                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))

                Spacer()

            }

        }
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

        .sheet(isPresented: $showShare) {
            ShareSheet(items: Data.shareItems)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }

    }

}

private struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)

                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(height: 57)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
    }
    func updateUIViewController(
        _ vc: UIActivityViewController,
        context: Context
    ) {}
}

#Preview {
    SettingsView {}
}
