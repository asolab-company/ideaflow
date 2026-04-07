import SwiftUI

let onboardingShownKey = "onboardingShown"

enum AppRoute: Equatable {
    case loading
    case onboarding
    case menu
    case history
    case settings
    case addIdea
    case ideaDetails(id: UUID)
}

struct RootView: View {
    @State private var route: AppRoute = .loading

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "002F5E"), Color(hex: "0062C4")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            currentScreen
        }
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch route {
        case .loading:
            LoadingView {
                let needsOnboarding = !UserDefaults.standard.bool(
                    forKey: onboardingShownKey
                )
                route = needsOnboarding ? .onboarding : .menu
            }

        case .onboarding:
            OnboardingView {
                UserDefaults.standard.set(true, forKey: onboardingShownKey)
                route = .menu
            }

        case .menu:
            MainView(
                onHistory: { route = .history },
                onSettings: { route = .settings },
                onAddIdea: { route = .addIdea },
                onIdeaDetails: { ideaID in
                    route = .ideaDetails(id: ideaID)
                }
            )

        case .history:
            HistoryView(onBack: { route = .menu })

        case .settings:
            SettingsView(onBack: { route = .menu })

        case .addIdea:
            AddView(
                onCancel: { route = .menu }

            )

        case .ideaDetails(let id):
            IdeaDetailView(
                ideaID: id,
                onBack: { route = .menu }
            )
        }
    }
}

#Preview {
    RootView()
}
