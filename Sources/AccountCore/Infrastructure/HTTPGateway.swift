import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif
public struct HTTPGateway: AccountGateway {
  public typealias Transport = @Sendable (URLRequest) async throws -> (Data, Int)
  private let base: URL
  private let send: Transport
  public init(
    base: URL,
    send: @escaping Transport = { request in
      let (data, response) = try await URLSession.shared.data(for: request)
      guard let http = response as? HTTPURLResponse else { throw AccountError.unavailable }
      return (data, http.statusCode)
    }
  ) {
    self.base = base
    self.send = send
  }
  public func submit(_ credentials: Credentials) async throws -> Session {
    guard base.host != nil, base.user == nil, base.password == nil,
      base.scheme == "https"
        || (base.scheme == "http" && ["localhost", "127.0.0.1"].contains(base.host ?? ""))
    else { throw AccountError.unavailable }
    let route = credentials.name == nil ? "login" : "signup"
    var request = URLRequest(
      url: base.appendingPathComponent(route), cachePolicy: .reloadIgnoringLocalCacheData,
      timeoutInterval: 10)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(credentials)
    let (data, status) = try await send(request)
    guard (200..<300).contains(status) else {
      throw (400..<500).contains(status) ? AccountError.rejected : AccountError.unavailable
    }
    guard let session = try? JSONDecoder().decode(Session.self, from: data) else {
      throw AccountError.unavailable
    }
    return session
  }
}
