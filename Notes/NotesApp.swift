import SwiftUI
import CoreData

@main
struct NotesApp: App {
    @StateObject private var dataManager = DataManager.shared

    var body: some Scene {
        WindowGroup {
            SplashView() // ⬅️ açılışta Splash
                .environment(\.managedObjectContext,
                              dataManager.persistentContainer.viewContext)
                .font(.custom("SF Pro Rounded", size: 17)) // global font
        }
    }
}
