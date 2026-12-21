import AccountCore
import Foundation
import Testing

@Test(.enabled(if: ProcessInfo.processInfo.environment["SURVEY_API"] != nil))
func localAccountRoundTrip() async throws {
  let url = try #require(URL(string: ProcessInfo.processInfo.environment["SURVEY_API"] ?? ""))
  guard url.host == "127.0.0.1" else { throw AccountError.unavailable }
  let service = AccountService(gateway: HTTPGateway(base: url))
  let email = UUID().uuidString + "@example.org"
  let pass = UUID().uuidString
  let created = try await service.enter(
    email: email, password: pass, name: "Taylor", confirmation: pass)
  let signedIn = try await service.enter(email: email, password: pass)
  #expect(signedIn.name == created.name)
}
