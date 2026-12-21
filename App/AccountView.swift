import AccountCore
import SwiftUI

struct AccountView: View {
  let service: AccountService
  let host: String?
  @State private var session: Session?
  @State private var creating = false
  @State private var name = ""
  @State private var email = ""
  @State private var password = ""
  @State private var confirmation = ""
  @State private var busy = false
  @State private var message: String?

  var body: some View {
    NavigationStack {
      Form {
        if let session {
          Section {
            Label(session.name, systemImage: "person.crop.circle.fill")
            Text("Signed in on this device.")
            Button("Sign out", role: .destructive) {
              self.session = nil
              reset()
            }
          }
        } else {
          Section {
            if let host {
              Label(host, systemImage: "lock.shield")
            } else {
              Label("Local preview", systemImage: "eye")
              Text(
                "Use fictional details. This preview accepts valid forms without storing accounts."
              )
              .font(.footnote)
              Button("Fill sample details") {
                name = "Taylor"
                email = "taylor@example.org"
                password = "sample passphrase"
                confirmation = password
              }
            }
          }
          Section {
            if creating { TextField("Name", text: $name).textContentType(.name) }
            TextField("Email", text: $email).textInputAutocapitalization(.never).keyboardType(
              .emailAddress
            ).autocorrectionDisabled().textContentType(.emailAddress)
            SecureField("Password", text: $password).textContentType(
              creating ? .newPassword : .password)
            if creating {
              SecureField("Confirm password", text: $confirmation).textContentType(.newPassword)
            }
          }
          if let message {
            Label(message, systemImage: "exclamationmark.circle").foregroundStyle(.red)
          }
          Section {
            if busy {
              ProgressView("Working…")
            } else {
              Button(creating ? "Register" : "Sign in") { Task { await submit() } }
            }
            Button(creating ? "Use an existing account" : "Create an account") {
              reset()
              creating.toggle()
            }
          }
        }
      }.disabled(busy)
        .navigationTitle(session != nil ? "My account" : creating ? "Get started" : "Welcome")
    }.tint(.indigo)
  }
  private func reset() {
    name = ""
    email = ""
    password = ""
    confirmation = ""
    message = nil
  }
  @MainActor private func submit() async {
    guard !busy else { return }
    busy = true
    message = nil
    defer { busy = false }
    do {
      session = try await service.enter(
        email: email, password: password, name: creating ? name : nil,
        confirmation: creating ? confirmation : nil)
      reset()
      creating = false
    } catch let error as AccountError { message = error.localizedDescription } catch {
      message = "Unable to connect. Check your network and try again."
    }
  }
}
