import SwiftUI

private let ideasStoreKey = "Ideax.ideas.v1"

private func loadAllIdeas() -> [IdeaRecord] {
    guard let data = UserDefaults.standard.data(forKey: ideasStoreKey) else {
        return []
    }
    return (try? JSONDecoder().decode([IdeaRecord].self, from: data)) ?? []
}

private func deleteIdea(id: UUID) {
    var all = loadAllIdeas()
    if let idx = all.firstIndex(where: { $0.id == id }) {
        all.remove(at: idx)
        if let data = try? JSONEncoder().encode(all) {
            UserDefaults.standard.set(data, forKey: ideasStoreKey)
        }
    }
}

struct IdeaDetailView: View {
    let ideaID: UUID
    var onBack: () -> Void = {}

    @State private var idea: IdeaRecord?
    @State private var showEdit: Bool = false

    private func fetch() {
        idea = loadAllIdeas().first(where: { $0.id == ideaID })
    }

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

                    Text("Idea")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.clear)

                    Spacer()

                    HStack(spacing: 10) {
                        Button(action: {

                            deleteIdea(id: ideaID)
                            NotificationCenter.default.post(
                                name: Notification.Name("Ideax.refreshIdeas"),
                                object: nil
                            )
                            onBack()
                        }) {
                            Image("app_btn_delete")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 32, height: 32)
                        }
                        Button(action: {
                            guard idea != nil else { return }
                            showEdit = true
                        }) {
                            Image("app_btn_edit")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 32, height: 32)
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom)
                .frame(height: 50, alignment: .bottom)
                .background(Color(hex: "003365").ignoresSafeArea())
                .overlay(alignment: .center) {
                    Text("Idea")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .allowsHitTesting(false)
                }

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))

                if let idea {
                    Text(idea.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .padding(.top, 30)

                    Text(idea.details)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .padding(.top)
                } else {

                    Text("Idea not found")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 40)
                        .padding(.horizontal, 30)
                }

                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showEdit) {
            if let rec = idea {
                AddView(
                    editRecord: rec,
                    onCancel: { showEdit = false },
                    onSaved: { _ in

                        fetch()
                        NotificationCenter.default.post(
                            name: Notification.Name("Ideax.refreshIdeas"),
                            object: nil
                        )
                        showEdit = false
                    }
                )
            } else {

                AddView(onCancel: { showEdit = false })
            }
        }
        .background(
            ZStack {
                Color(hex: "002F5E").ignoresSafeArea()
                LinearGradient(
                    colors: [Color(hex: "002F5E"), Color(hex: "0062C4")],
                    startPoint: .top,
                    endPoint: .bottom
                ).ignoresSafeArea()
            }
        )
        .onAppear { fetch() }
        .onReceive(
            NotificationCenter.default.publisher(
                for: Notification.Name("Ideax.refreshIdeas")
            )
        ) { _ in
            fetch()
        }
    }
}
