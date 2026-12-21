import AccountCore
import SwiftUI

@main
struct AccountApp: App {
  var body: some Scene {
    WindowGroup {
      if let setting = ProcessInfo.processInfo.environment["ACCOUNT_API"] {
        if let url = URL(string: setting), url.scheme == "https", let host = url.host {
          AccountView(service: AccountService(gateway: HTTPGateway(base: url)), host: host)
        } else {
          ContentUnavailableView(
            "Invalid account endpoint", systemImage: "network.slash",
            description: Text("Set ACCOUNT_API to a trusted HTTPS base URL."))
        }
      } else {
        AccountView(service: AccountService(gateway: PreviewGateway()), host: nil)
      }
    }
  }
}
