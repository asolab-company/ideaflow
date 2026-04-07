import SwiftUI

private let ideasStoreKey = "Ideax.ideas.v1"

struct IdeaRecord: Identifiable, Codable {
    let id: UUID
    let title: String
    let details: String
    let createdAt: Date
}

private func loadIdeas() -> [IdeaRecord] {
    guard let data = UserDefaults.standard.data(forKey: ideasStoreKey) else {
        return []
    }
    return (try? JSONDecoder().decode([IdeaRecord].self, from: data)) ?? []
}

@discardableResult
private func persistIdea(title: String, details: String) -> IdeaRecord {
    var all = loadIdeas()
    let record = IdeaRecord(
        id: UUID(),
        title: title,
        details: details,
        createdAt: Date()
    )
    all.append(record)
    if let data = try? JSONEncoder().encode(all) {
        UserDefaults.standard.set(data, forKey: ideasStoreKey)
    }
    return record
}

private func updateIdea(id: UUID, title: String, details: String) -> IdeaRecord?
{
    var all = loadIdeas()
    guard let idx = all.firstIndex(where: { $0.id == id }) else { return nil }
    let updated = IdeaRecord(
        id: id,
        title: title,
        details: details,
        createdAt: all[idx].createdAt
    )
    all[idx] = updated
    if let data = try? JSONEncoder().encode(all) {
        UserDefaults.standard.set(data, forKey: ideasStoreKey)
    }
    return updated
}

struct AddView: View {
    var editRecord: IdeaRecord? = nil
    var onCancel: () -> Void
    var onSaved: (_ saved: IdeaRecord) -> Void = { _ in }

    @State private var title: String = ""
    @State private var details: String = ""
    @FocusState private var focusTitle: Bool

    var body: some View {
        ZStack(alignment: .top) {

            VStack(spacing: 0) {
                HStack {

                    Button(action: { onCancel() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }

                    Spacer()

                }
                .padding(.horizontal, 30)
                .padding(.bottom)
                .frame(height: 50, alignment: .bottom)
                .background(
                    Color(hex: "003365").ignoresSafeArea()
                )

                .overlay(alignment: .center) {
                    Text(editRecord == nil ? "Add Idea" : "Edit Idea")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .allowsHitTesting(false)
                }

                Divider()
                    .frame(height: 1)
                    .background(Color(hex: "276AA5"))
                    .padding(.bottom, 30)

                Group {
                    Text("Idea title*")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 5)
                        .padding(.leading)

                    RoundedField(
                        placeholder: "Enter the Idea title",
                        text: $title,
                        multiline: false,
                        focus: $focusTitle
                    )
                }
                .padding(.horizontal)

                Group {
                    Text("Details / Notes*")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 5)
                        .padding(.leading)
                        .padding(.top, 10)

                    RoundedField(
                        placeholder: "Enter the Details / Notes",
                        text: $details,
                        multiline: true
                    )
                }

                .padding(.horizontal)

                Button(action: {
                    let trimmedTitle = title.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                    let trimmedDetails = details.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                    guard !trimmedTitle.isEmpty, !trimmedDetails.isEmpty else {
                        return
                    }

                    if let rec = editRecord {

                        if let updated = updateIdea(
                            id: rec.id,
                            title: trimmedTitle,
                            details: trimmedDetails
                        ) {
                            NotificationCenter.default.post(
                                name: Notification.Name("Ideax.refreshIdeas"),
                                object: nil
                            )
                            onSaved(updated)
                        }
                        onCancel()
                    } else {

                        let saved = persistIdea(
                            title: trimmedTitle,
                            details: trimmedDetails
                        )
                        NotificationCenter.default.post(
                            name: Notification.Name("Ideax.refreshIdeas"),
                            object: nil
                        )
                        onSaved(saved)
                        onCancel()
                    }
                }) {
                    ZStack {
                        Text("Save")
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
                .disabled(
                    title.trimmingCharacters(in: .whitespacesAndNewlines)
                        .isEmpty
                        || details.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                )
                .opacity(
                    title.trimmingCharacters(in: .whitespacesAndNewlines)
                        .isEmpty
                        || details.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty ? 0.5 : 1.0
                )

                .padding(.horizontal)
                .padding(.top, 30)

                Spacer()

            }
            .onAppear {

                DispatchQueue.main.async { focusTitle = true }

                if let rec = editRecord {
                    if title.isEmpty { title = rec.title }
                    if details.isEmpty { details = rec.details }
                }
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

    }

}

private struct RoundedField: View {
    let placeholder: String
    @Binding var text: String
    var multiline: Bool = false
    var minHeight: CGFloat = 36
    var multilineHeight: CGFloat = 120
    var focus: FocusState<Bool>.Binding? = nil

    var body: some View {
        Group {
            if multiline {
                ZStack(alignment: .topLeading) {

                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(Color(hex: "C1C1C1"))
                            .font(.system(size: 16, weight: .regular))
                            .padding(.leading, 10)
                            .padding(.top, 8)
                    }

                    ScrollTextView(text: $text)
                        .frame(height: multiline ? multilineHeight : minHeight)
                }
            } else {

                Group {
                    if let focus {
                        TextField(placeholder, text: $text)
                            .focused(focus)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .foregroundColor(Color(hex: "003365"))
                .font(.system(size: 16, weight: .regular))
                .padding(.horizontal, 10)
                .frame(height: minHeight)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
        )
    }
}

private struct ScrollTextView: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.backgroundColor = .clear
        tv.isScrollEnabled = true
        tv.textContainerInset = UIEdgeInsets(
            top: 8,
            left: 10,
            bottom: 8,
            right: 10
        )
        tv.textContainer.lineFragmentPadding = 0
        tv.font = .systemFont(ofSize: 16, weight: .regular)
        tv.textColor = UIColor(Color(hex: "003365"))
        tv.delegate = context.coordinator
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        uiView.font = .systemFont(ofSize: 16, weight: .regular)
        uiView.textColor = UIColor(Color(hex: "003365"))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: ScrollTextView
        init(_ parent: ScrollTextView) { self.parent = parent }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }
}

#Preview {
    AddView(onCancel: {}, onSaved: { _ in })
}
