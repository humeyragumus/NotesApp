import SwiftUI
import CoreData

struct HomePageView: View {

    @State private var notes: [NoteViewModel] = []
    @Binding var favouriteNotes: [NoteViewModel]

    @Environment(\.managedObjectContext) var viewContext
    @State private var searchedNote: String = ""

    // Silme onayı için
    @State private var showDeleteAlert = false
    @State private var pendingDelete: [NoteViewModel] = []

    // Tarih formatlayıcı
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    // Arama uygulanmış not listesi (ViewModel tarafında)
    var notepadList: [NoteViewModel] {
        let base = notes
        if searchedNote.trimmingCharacters(in: .whitespaces).isEmpty { return base }
        let q = searchedNote.lowercased()
        return base.filter {
            $0.title.lowercased().contains(q) ||
            $0.description.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                RadialGradient(
                    gradient: Gradient(colors: [Color.appbg1, Color.appbg2]),
                    center: .center,
                    startRadius: 20,
                    endRadius: 500
                )
                .ignoresSafeArea()

                VStack {
                    Text("Notes App")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.textbg)
                        .padding(.top, 8)

                    List {
                        if notepadList.isEmpty {
                            VStack(spacing: 8) {
                                Text("No notes found.")
                                    .font(.title3)
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .listRowBackground(Color.clear)
                        } else {
                            ForEach(notepadList) { note in
                                HStack(alignment: .top) {
                                    NavigationLink(
                                        destination: NoteAddView(noteToEdit: note) { updated in
                                            if let i = notes.firstIndex(where: { $0.id == updated.id }) {
                                                notes[i] = updated
                                            } else {
                                                notes.append(updated)
                                            }
                                        }
                                    ) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack(alignment: .firstTextBaseline) {
                                                Text(note.title)
                                                    .font(.system(size: 16, weight: .semibold))
                                                    .foregroundStyle(.textbg)
                                                    .lineLimit(1)
                                                Spacer()
                                                if let d = note.createdAt {
                                                    Text(dateFormatter.string(from: d))
                                                        .font(.caption)
                                                        .foregroundStyle(.white.opacity(0.8))
                                                }
                                            }
                                            if !note.description.isEmpty {
                                                Text(note.description)
                                                    .font(.system(size: 14))
                                                    .foregroundStyle(.textbg)
                                                    .lineLimit(2)
                                            }
                                        }
                                    }

                                    Spacer(minLength: 10)

                                    Button {
                                        toggleFavourite(note)
                                    } label: {
                                        Image(systemName: favouriteNotes.contains(where: { $0.id == note.id }) ? "heart.fill" : "heart")
                                            .foregroundColor(.iconbg)
                                    }
                                    .buttonStyle(.borderless)
                                }
                                .padding(.vertical, 6)
                                .listRowBackground(Color.clear)
                            }
                            // ⬇️ Silme isteğini önce beklemeye al (filtreli listede doğru item'lar)
                            .onDelete { indexSet in
                                pendingDelete = indexSet.map { notepadList[$0] }
                                showDeleteAlert = true
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }

                floatbutton()
            }
            .navigationTitle("")
        }
        // Native arama (üst bara)
        .searchable(text: $searchedNote,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search...")
        .onAppear {
            fetchUsersFromCoreData()
        }
        // ⬇️ Silme onayı
        .alert("Delete note\(pendingDelete.count > 1 ? "s" : "")?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { pendingDelete = [] }
            Button("Delete", role: .destructive) {
                performDelete(pendingDelete)
                pendingDelete = []
            }
        } message: {
            Text(pendingDelete.count == 1
                 ? "This note will be permanently deleted."
                 : "\(pendingDelete.count) notes will be permanently deleted.")
        }
    }

    // + butonu
    fileprivate func floatbutton() -> some View {
        VStack {
            Spacer()
            NavigationLink {
                NoteAddView()
            } label: {
                Text("+")
                    .font(.title)
                    .frame(width: 60, height: 60)
                    .foregroundStyle(Color.iconbg)
                    .padding(.bottom, 1)
            }
            .background(Color.primary)
            .clipShape(Circle())
            .padding(.bottom, 18)
        }
    }

    // 🔒 Gerçek silme (Core Data + listeler)
    private func performDelete(_ items: [NoteViewModel]) {
        for vm in items {
            let fetch: NSFetchRequest<NoteItem> = NoteItem.fetchRequest()
            fetch.predicate = NSPredicate(format: "id == %@", vm.id as CVarArg)
            do {
                if let obj = try viewContext.fetch(fetch).first {
                    viewContext.delete(obj)
                }
            } catch {
                print("⚠️ Fetch for delete failed: \(error)")
            }
        }
        do {
            try viewContext.save()
        } catch {
            print("⚠️ Save after delete failed: \(error)")
        }

        // UI dizilerini de temizle
        notes.removeAll { n in items.contains(where: { $0.id == n.id }) }
        favouriteNotes.removeAll { f in items.contains(where: { $0.id == f.id }) }
    }

    private func toggleFavourite(_ note: NoteViewModel) {
        if let idx = favouriteNotes.firstIndex(where: { $0.id == note.id }) {
            favouriteNotes.remove(at: idx)
        } else {
            favouriteNotes.append(note)
        }
    }

    // Çekme: createdAt'e göre yeni > eski
    func fetchUsersFromCoreData() {
        let request: NSFetchRequest<NoteItem> = NoteItem.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \NoteItem.createdAt, ascending: false)]
        do {
            let result = try viewContext.fetch(request)
            notes = result.map {
                NoteViewModel(
                    id: $0.id ?? UUID(),
                    title: $0.wrappednoteTitle,
                    description: $0.wrappednoteDescription,
                    createdAt: $0.createdAt
                )
            }
        } catch {
            print("Fetch failed: \(error.localizedDescription)")
        }
    }
}
