
import SwiftUI
import CoreData

struct FavouriteView: View {

    @Binding var favouriteNotes: [NoteViewModel]
    @Environment(\.managedObjectContext) var viewContext

    @State private var searchedNote: String = ""

    // Filtrelenmiş liste
    private var filteredNotes: [NoteViewModel] {
        let q = searchedNote.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return favouriteNotes }
        return favouriteNotes.filter {
            $0.title.lowercased().contains(q) || $0.description.lowercased().contains(q)
        }
    }

    // Tarih göstermek istersen (NoteViewModel.createdAt varsa)
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        NavigationStack {
            ZStack {
                // Arka plan
                RadialGradient(
                    gradient: Gradient(colors: [Color.appbg1, Color.appbg2]),
                    center: .center,
                    startRadius: 20,
                    endRadius: 500
                )
                .ignoresSafeArea()

                VStack(spacing: 12) {
                    // Başlık
                    Text("Favourites")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.textbg)
                        .padding(.top, 8)

                    // 🔎 Arama – ZStack yerine overlay ile ikon
                    TextField("Search", text: $searchedNote)
                        .padding(.vertical, 10)
                        .padding(.leading, 36) // ikona yer aç
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(alignment: .leading) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                                .padding(.leading, 12)
                        }
                        .padding(.horizontal)

                    // Liste
                    List {
                        if filteredNotes.isEmpty {
                            VStack(spacing: 6) {
                                Text("Nothing to show")
                                    .font(.system(size: 17))
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .listRowBackground(Color.clear)
                        } else {
                            ForEach(filteredNotes) { note in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .firstTextBaseline) {
                                        Text(note.title)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundStyle(Color.textbg)
                                            .lineLimit(1)
                                        Spacer()
                                        // createdAt varsa göster
                                        if let d = note.createdAt {
                                            Text(dateFormatter.string(from: d))
                                                .font(.caption)
                                                .foregroundStyle(.white.opacity(0.85))
                                        }
                                    }

                                    if !note.description.isEmpty {
                                        Text(note.description)
                                            .font(.system(size: 15))
                                            .foregroundStyle(Color.textbg)
                                            .lineLimit(3)
                                    }
                                }
                                .padding(.vertical, 8)
                                .listRowBackground(Color.clear)
                            }
                            .onDelete { indexSet in
                                // Sadece favoriler listesinden kaldırıyoruz
                                favouriteNotes.remove(atOffsets: indexSet)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .padding(.horizontal)
                }
            }
            .navigationTitle("") // başlık üstte boş kalsın
        }
    }
}
