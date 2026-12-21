public protocol AccountGateway: Sendable {
  func submit(_ credentials: Credentials) async throws -> Session
}
public struct AccountService: Sendable {
  private let gateway: any AccountGateway
  public init(gateway: any AccountGateway) { self.gateway = gateway }
  public func enter(
    email: String, password: String, name: String? = nil, confirmation: String? = nil
  ) async throws -> Session {
    let input = try Credentials(
      email: email, password: password, name: name, confirmation: confirmation)
    let session = try await gateway.submit(input)
    guard !session.accessToken.isEmpty && !session.name.isEmpty else {
      throw AccountError.unavailable
    }
    return session
  }
}
public struct PreviewGateway: AccountGateway {
  public init() {}
  public func submit(_ credentials: Credentials) async throws -> Session {
    Session(name: credentials.name ?? "Demo visitor", accessToken: "local-preview")
  }
}
