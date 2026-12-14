import SwiftUI
import WatchConnectivity

struct ApertureProfile {
  let fullName: String
  let username: String
  let avatarUrl: String
  let followers: Int
  let posts: Int
  let profileUrl: String
  let profileQrImage: Data?

  init?(applicationContext: [String: Any]) {
    guard applicationContext["signedIn"] as? Bool == true,
          let username = applicationContext["username"] as? String,
          !username.isEmpty
    else {
      return nil
    }

    self.fullName = applicationContext["fullName"] as? String ?? username
    self.username = username
    self.avatarUrl = applicationContext["avatarUrl"] as? String ?? ""
    self.followers = applicationContext["followers"] as? Int ?? 0
    self.posts = applicationContext["posts"] as? Int ?? 0
    self.profileUrl = applicationContext["profileUrl"] as? String ?? ""
    self.profileQrImage = applicationContext["profileQrImage"] as? Data
  }
}

final class WatchConnectivityStore: NSObject, ObservableObject, WCSessionDelegate {
  @Published private(set) var profile: ApertureProfile?
  @Published private(set) var isPhoneReachable = false

  override init() {
    super.init()

    guard WCSession.isSupported() else {
      return
    }

    let session = WCSession.default
    session.delegate = self
    session.activate()
    apply(session.receivedApplicationContext)
  }

  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    DispatchQueue.main.async {
      self.isPhoneReachable = session.isReachable
    }
  }

  func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
    apply(applicationContext)
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async {
      self.isPhoneReachable = session.isReachable
    }
  }

  private func apply(_ applicationContext: [String: Any]) {
    let nextProfile = ApertureProfile(applicationContext: applicationContext)
    DispatchQueue.main.async {
      self.profile = nextProfile
    }
  }
}
