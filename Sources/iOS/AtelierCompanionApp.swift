import SwiftUI

@main
struct AtelierCompanionApp: App {
    var body: some Scene {
        WindowGroup {
            CompanionStudioView()
                .preferredColorScheme(.dark)
        }
    }
}
