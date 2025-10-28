

import Foundation
import SwiftUI
import Combine

final class NoteViewModel: ObservableObject, Identifiable {
    var id: UUID
    
    @Published var title: String
    @Published var description: String
    @Published var createdAt: Date?          // Oluşturulma tarihi
    
    @Published var alertMessage: String = ""
    @Published var titleError: String = ""
    @Published var descriptionError: String = ""

    init(id: UUID = UUID(),
         title: String,
         description: String,
         createdAt: Date? = nil) {           // createdAt eklendi
        self.id = id
        self.title = title
        self.description = description
        self.createdAt = createdAt
    }
    
    // Doğrulama — gerekirse NoteAddView tarafında override edilebilir
    func validate(minLen: Int = 1) -> Bool {
        titleError = ""
        descriptionError = ""
        
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let d = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if t.count < minLen {
            titleError = "Title must be at least \(minLen) character(s)." // İngilizce hata mesajı
            return false
        }
        if d.count < minLen {
            descriptionError = "Description must be at least \(minLen) character(s)." // İngilizce hata mesajı
            return false
        }
        return true
    }
}
