import SwiftUI
import SwiftData

@main
struct OtakuListApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: AnimeBiblioteca.self)
    }
}
