import SwiftUI
import CoreData

struct NoteAddView: View {

    @StateObject var note: NoteViewModel
    @State private var notes: [NoteViewModel] = []
    @State var showAlert = false

    @Environment(\.dismiss) var dismiss
    var onAdd: ((NoteViewModel) -> Void)?
    private var dideditNote: Bool
    @Environment(\.managedObjectContext) var viewContext

    init(noteToEdit: NoteViewModel? = nil, onAdd: ((NoteViewModel) -> Void)? = nil) {
        if let noteToEdit = noteToEdit {
            _note = StateObject(wrappedValue: noteToEdit)
            self.dideditNote = true
        } else {
            _note = StateObject(wrappedValue: NoteViewModel(title: "", description: ""))
            self.dideditNote = false
        }
        self.onAdd = onAdd
    }

    var body: some View {
        ZStack {
            RadialGradient(
                gradient: Gradient(colors: [Color.appbg1, Color.appbg2]),
                center: .center,
                startRadius: 20,
                endRadius: 500
            )
            .ignoresSafeArea()

            VStack {
                HStack {
                    Image(systemName: "square.and.pencil")
                        .foregroundStyle(Color.primary)
                    Text(dideditNote ? "Edit Note" : "Add Note")
                        .font(.title2).bold()
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Divider()

                TextField("Title", text: $note.title)
                    .padding(12)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                HStack {
                    Text("Description")
                        .foregroundStyle(.white)
                        .padding(.horizontal)
                    Spacer()
                }

                TextEditor(text: $note.description)
                    .padding(8)
                    .frame(minHeight: 150)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)

                Button {
                    let titleTrimmed = note.title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let descTrimmed  = note.description.trimmingCharacters(in: .whitespacesAndNewlines)

                    guard !titleTrimmed.isEmpty && !descTrimmed.isEmpty else {
                        showAlert = true
                        return
                    }

                    note.title = titleTrimmed
                    note.description = descTrimmed

                    let fetchRequest: NSFetchRequest<NoteItem> = NoteItem.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "id == %@", note.id as CVarArg)

                    do {
                        let results = try viewContext.fetch(fetchRequest)
                        let noteToEdit = results.first ?? NoteItem(context: viewContext)
                        let isNew = results.first == nil

                        noteToEdit.id = note.id
                        noteToEdit.title = note.title
                        noteToEdit.noteDescription = note.description

                        // Yeni kayıtsa tarihi ver (eskiyi bozma)
                        if isNew || noteToEdit.createdAt == nil {
                            noteToEdit.createdAt = Date()
                        }

                        try viewContext.save()
                        // ViewModel'e de yansıt (UI'de tarih göstermek için)
                        if note.createdAt == nil { note.createdAt = noteToEdit.createdAt }

                        onAdd?(note)
                        dismiss()
                    } catch {
                        print("Failed to save note: \(error)")
                    }
                } label: {
                    Text(dideditNote ? "Update" : "Create")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.textbg)
                        .frame(height: 44)
                        .frame(maxWidth: .infinity)
                        .background(Color.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.top)
                .padding(.horizontal, 16)

                Spacer()
            }
            .alert("Missing Information", isPresented: $showAlert) {
            } message: {
                Text("Please fill in both the title and description fields.")
            }
        }
    }
}
