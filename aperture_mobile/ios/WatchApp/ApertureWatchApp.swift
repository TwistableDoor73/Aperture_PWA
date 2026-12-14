import SwiftUI

@main
struct ApertureWatchApp: App {
  @StateObject private var connectivity = WatchConnectivityStore()

  var body: some Scene {
    WindowGroup {
      WatchHomeView()
        .environmentObject(connectivity)
    }
  }
}
