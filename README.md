# Account for iOS

A SwiftUI account client with validated registration, sign-in, an injectable HTTP gateway and a portable Swift package for contract tests.

## Run locally

Requires Swift 6 or later for the portable core.

```sh
swift build
swift test
```

## Run on iOS

On macOS with Xcode 16 or later and XcodeGen installed, run `xcodegen generate` and `open Account.xcodeproj`. Select the Account scheme and an iOS 17 or later simulator. Device builds need a development team and a unique bundle identifier.

The default preview accepts fictional details and never stores credentials. Use **Fill sample details** to explore the form. For real accounts, set the scheme environment variable `ACCOUNT_API` to a trusted HTTPS base URL including `/api`. It should expose POST `/signup` and `/login` with the [survey API contract](https://github.com/demetriusvasconcelosdev/clean-node-api). Sign-out discards the in-memory session on this device.

## Architecture and tests

`Sources/AccountCore` contains value validation, the account service and injected HTTP transport. `App` holds the iOS-only SwiftUI shell. Swift Package Manager runs the portable tests independently of Xcode. To exercise the optional registration round trip, run `SURVEY_API=http://127.0.0.1:5050/api swift test` against a disposable local server. The test creates a temporary account.
