import Foundation

public struct Session: Decodable, Sendable, Equatable {
  public let name: String
  public let accessToken: String
  public init(name: String, accessToken: String) {
    self.name = name
    self.accessToken = accessToken
  }
}
public enum AccountError: Error, LocalizedError, Equatable {
  case email, password, name, mismatch, rejected, unavailable
  public var errorDescription: String? {
    switch self {
    case .email: return "Enter a valid email address."
    case .password: return "Enter your password."
    case .name: return "Enter your name."
    case .mismatch: return "Passwords must match."
    case .rejected: return "Check your details and try again."
    case .unavailable: return "Account service unavailable. Please try again."
    }
  }
}
public struct Credentials: Sendable, Encodable {
  public let email: String
  public let password: String
  public let name: String?
  public let passwordConfirmation: String?
  public init(email: String, password: String, name: String? = nil, confirmation: String? = nil)
    throws
  {
    let address = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard address.wholeMatch(of: /[^\s@]+@[^\s@]+\.[^\s@]+/) != nil else {
      throw AccountError.email
    }
    guard !password.isEmpty else { throw AccountError.password }
    let cleaned = name?.trimmingCharacters(in: .whitespacesAndNewlines)
    if let cleaned {
      guard !cleaned.isEmpty else { throw AccountError.name }
      guard confirmation == password else { throw AccountError.mismatch }
    }
    self.name = cleaned
    self.email = address
    self.password = password
    self.passwordConfirmation = cleaned == nil ? nil : confirmation
  }
}
