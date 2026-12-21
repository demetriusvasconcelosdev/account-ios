import Foundation
import Testing

@testable import AccountCore

private let email = "test@example.org"
@Test func registrationRules() throws {
  #expect(throws: AccountError.mismatch) {
    try Credentials(email: email, password: "x", name: "Ada", confirmation: "y")
  }
  #expect(throws: AccountError.email) { try Credentials(email: "missing", password: "x") }
  #expect(throws: AccountError.name) {
    try Credentials(email: email, password: "x", name: " ", confirmation: "x")
  }
  #expect(try Credentials(email: " TEST@example.org ", password: "x").email == email)
}
@Test func registrationRequest() async throws {
  let gateway = HTTPGateway(base: URL(string: "https://example.org/api")!) { request in
    #expect(request.httpMethod == "POST")
    #expect(request.url?.path == "/api/signup")
    let body = try JSONDecoder().decode([String: String].self, from: request.httpBody!)
    #expect(body["passwordConfirmation"] == body["password"])
    return (Data(#"{"accessToken":"sample","name":"Ada"}"#.utf8), 200)
  }
  let result = try await AccountService(gateway: gateway).enter(
    email: email, password: "example", name: "Ada", confirmation: "example")
  #expect(result.name == "Ada")
}
@Test func rejectsInvalidSessions() async {
  for (status, expected) in [
    (401, AccountError.rejected), (500, .unavailable), (200, .unavailable),
  ] {
    let gateway = HTTPGateway(base: URL(string: "https://example.org/api")!) { request in
      #expect(request.url?.path == "/api/login")
      return (Data(#"{"accessToken":"","name":"Ada"}"#.utf8), status)
    }
    await #expect(throws: expected) {
      try await AccountService(gateway: gateway).enter(email: email, password: "test")
    }
  }
}
@Test func previewIsLocal() async throws {
  let service = AccountService(gateway: PreviewGateway())
  let session = try await service.enter(email: email, password: "example")
  #expect(session.name == "Demo visitor")
}
