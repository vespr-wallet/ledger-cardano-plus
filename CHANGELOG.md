## 0.7.1

- Added `CardanoLedgerConnection.lastKnownVersion`: the Cardano app version last read from the device on this connection, or null when it was not read yet. It sends nothing to the device, so an app can add the version to an error report after a call failed. `getVersion()` still asks the device every time, and no method sends more commands than before
- Example app: `ledger_flutter_plus` 2.0.2 / `ledger_usb_plus` 1.1.2 (were 2.0.0 / 1.1.1), `material_ui` 1.12.0 (was 1.11.1), `permission_handler_platform_interface` 4.5.0 (was 4.4.1) and `petitparser` 7.2.0 (was 7.1.0) in the example lockfile. ledger_flutter_plus 2.0.1/2.0.2 run USB exchanges and BLE requests on one device one at a time, so two connections to the same Ledger no longer read each other's replies, and ledger_usb_plus 1.1.2 drops leftover replies from an abandoned exchange instead of failing the next one. The library's `ledger_flutter_plus: ^2.0.0` constraint is unchanged, so consumers see no change
- Example app: `universal_ble` 3.4.2 (was 3.4.0) in the example lockfile, transitive through `ledger_flutter_plus`. 3.4.1 makes a request on a disconnected device fail at once with `deviceDisconnected` on every platform instead of `characteristicNotFound` or a hang until timeout (Android `setNotifiable` CCCD failures, `autoConnect` clients after a link loss), and 3.4.2 fixes peripheral-mode notifications, which this package doesn't use. Library dependencies are unchanged
- Example app: `permission_handler` 13.1.1 (was 13.0.2; platform packages `permission_handler_android` 14.2.1, `_apple` 9.7.0, `_html` 0.1.5, `_windows` 0.2.8), `material_ui` 1.13.0, `cupertino_ui` 1.1.8, `xml` 7.2.0, `petitparser` 7.3.0 and `sync_http` 0.3.2 in the example lockfile. permission_handler_android 14.2.1 fixes a `SecurityException` crash when another plugin's activity result arrives with the install-packages request code. Library dependencies are unchanged, so consumers see no change
- Toolchain: Flutter 3.50.4 (Dart 3.14.4) for development and the example app (`.tool-versions`); the minimum SDK constraints are unchanged
- Example app: `material_ui` 1.14.0 (was 1.13.0) and `universal_ble` 3.5.0 (was 3.4.2, transitive through `ledger_flutter_plus`) in the example lockfile. universal_ble 3.5.0 makes Android `connect` report `bluetoothNotEnabled` instead of a plugin `NullPointerException` and Apple report every failed connection attempt as `connectionFailed`; the rest is Windows. Library dependencies are unchanged, so consumers see no change
- Example app: `universal_ble` 3.5.1 (was 3.5.0, transitive through `ledger_flutter_plus`) in the example lockfile. The library code changes on Windows only; Android, iOS and web are the same as in 3.5.0

## 0.7.0

- Added `DeviceBusyException`, a new `LedgerCardanoResponseCodeException` subtype for status 0x6901 (it was an `UnknownResponseCodeException`). The Ledger answers every command with 0x6901 while it still shows the screen of an earlier request, e.g. a review the app stopped waiting for, until the user answers that screen on the device. Apps can now tell the user to finish or reject the request on the Ledger instead of showing a generic error. `LedgerCardanoResponseCodeException` is sealed, so an exhaustive `switch` over it needs a `DeviceBusyException()` case; a `switch` with a `default` keeps working unchanged
- Example app: Kotlin 2.4.21 (was 2.4.20), the version the VESPR app uses. Library dependencies are unchanged, so consumers see no change
- Example app: fixed `flutter build apk --release`, which failed in R8 with "Supplied proguard configuration does not exist". The build directory is now redirected in the root `build.gradle`, as in Flutter's app template, instead of at the end of `app/build.gradle`, where AGP had already resolved its default ProGuard files against the old directory
- Toolchain: Flutter 3.50.1 (Dart 3.14.0) for development and the example app (`.tool-versions`); the minimum SDK constraints are unchanged
- CI: the PR workflow fails on unformatted Dart code (`dart format --set-exit-if-changed`); formatted the 16 files that failed. No behaviour changes
- Example app: `material_ui` 1.11.1 / `cupertino_ui` 1.1.7 (were 1.11.0 / 1.1.6) in the example lockfile. Library dependencies are unchanged
- Example app: `universal_ble` 3.4.0 (was 3.3.0) and `dbus` 0.8.1 (was 0.8.0) in the example lockfile, both transitive through `ledger_flutter_plus`. universal_ble 3.4.0 fixes Android writes that lagged and timed out after the stack refused one, Apple writes completing a replaced peripheral's request, and stale callbacks from a replaced Android GATT client. Library dependencies are unchanged

## 0.6.4

- Exported `gatherWitnessPaths` from `package:ledger_cardano_plus/ledger_cardano_plus.dart`. It returns the signing paths the device witnesses for a `ParsedSigningRequest`, so apps no longer need to import `src/utils/serialization_utils.dart` for it. The function moved to `src/utils/witness_paths.dart`; its behaviour is unchanged

## 0.6.3

- Updated ledger_flutter_plus to ^2.0.0, which moves to universal_ble 3 (Android and Apple GATT race fixes, Apple ATT error codes, web connection setup fixes). The ledger_cardano_plus API is unchanged: the re-exported exception types, including `UniversalBleException`, are the same. Apps that also use universal_ble directly get universal_ble 3; see its [3.0.0 changelog](https://pub.dev/packages/universal_ble/changelog#300) for its breaking changes
- Toolchain: Flutter 3.50.0 (Dart 3.14.0) for development; the minimum SDK constraints are unchanged
- Example app: Gradle 9.5.0, Android Gradle plugin 9.3.1 and Kotlin 2.4.20 (Flutter 3.50 cannot build it with Gradle 9.1), Flutter's iOS UIScene / implicit engine migration, `material_ui` instead of the deprecated `package:flutter/material.dart`, dependency refresh, and imports of `ledger_flutter_plus` replaced by the `ledger_cardano_plus` re-exports
- CI: the unit test workflow now runs for pull requests and pushes to `master` (it was set to `main`, which does not exist, so it never ran); actions/checkout v7 and dorny/test-reporter v3

## 0.6.2

- Fixed one holder's `dispose()` tearing down the shared `CardanoLedger.ble()` / `CardanoLedger.usb()` instance while other holders were still using it (`LedgerManagerDisposedException`). The shared instance is now reference counted and only disposed when the last holder disposes it. Every `ble()` / `usb()` call must be balanced by exactly one `dispose()`.
- Extra `dispose()` calls on an already released instance are now no-ops and never clear a newer shared instance
- Added re-exports of the `ledger_flutter_plus` exception types (`LedgerException` and its subtypes, `UnexpectedDataPacketReason`) plus `UniversalBleException` and `PairingException`, so consumers can type-check connection errors without depending on `ledger_flutter_plus` directly
- Updated ledger_flutter_plus to ^1.6.1 (fixes uncaught async errors in BLE send, scan and scan cancel)

## 0.6.1

- **Breaking:** `VersionCompatibility` has new required fields `supportsMultipleVoters` and `supportsMultipleVotesPerVoter`
- Changed `displayOnDevice: true` to show the address on the device and wait for the user to confirm it (it was ignored before); `deriveAddressGeneric` accepts it too
- Added `ParsedSigningRequest.withInferredSigningMode`, which picks the signing mode the same way the JS SDK does
- Added a single retry when the device is still in a previous call (0x6E04), matching the JS SDK
- Added upfront rejection of multiple voters, or multiple votes per voter, on v7 apps
- Fixed `signTransaction` always encoding device-owned outputs for mainnet; it now uses the transaction's network
- Fixed app versions 9.0 and later being reported as incompatible
- Fixed Nano S restrictions never applying, because the version flags were not read
- Fixed CIP-15 registrations being rejected on app versions 2.3 to 5.x
- Fixed the missing witness count when signing on app versions older than 5.0
- Fixed duplicate witnesses when the same path is given as different `LedgerSigningPath` variants
- Fixed compressed IPv6 relay addresses (e.g. `2001:db8::1`) failing to parse
- Fixed several version errors naming the wrong minimum version; `recommendedVersion` for unsupported apps is now 8.0
- Updated Flutter to 3.47.6, freezed to 4.0.2, and the example app dependencies

## 0.5.10

- Added Ledger Cardano app v8 support while retaining v7 compatibility, with automatic protocol selection for transaction signing, CIP-36 vote signing, CIP-8 message signing, and native script hash derivation
- Added `TransactionSigningModes.unrestrictedTransaction` for v8 devices (requires Expert mode)
- Added v8 combined Conway delegation certificates: `stakePoolAndDRepDelegation`, `accountRegistrationDelegationToStakePool`, `accountRegistrationDelegationToDRep`, and `accountRegistrationDelegationToStakePoolAndDRep`
- Added `LedgerSigningPath.poolCold` and exported `ParsedPoolRelay` for pool registration signing
- Added v8 response-code handling with detailed, operation-specific exceptions and original device status codes
- Updated dependencies, Flutter and Android tooling, CI, and integration test coverage

## 0.5.9

- Updated deps

## 0.5.8

- Added **[SignedMessageData]** now includes info on what was signed (payload or its hash)

## 0.5.7

- Added **signMessage** support (part of [CardanoLedgerConnection])

## 0.5.6

- Updated Flutter SDK to 3.32.4 and Dart SDK to ">=3.8.0 <4.0.0"
- Updated dependencies: ledger_flutter_plus (^1.5.3), collection (^1.19.1), flutter_lints (^6.0.0), freezed (^2.5.8), and others
- Updated example app dependencies and environment to match new SDK versions
- Minor: Cleaned up VSCode settings and tool version files

## 0.5.5

- Improved error throwing and error types

## 0.5.4

- Updated ledger_flutter_plus dependency

## 0.5.3 (Full Conway support)

- Fixed signing for transactions involving certs with dRep keys/scripts
- Fixed signing for transactions involving conway voting

## 0.5.2

- Increased min ledger_flutter_plus version to support all ledget devices and fix some breaking change

## 0.5.1

- Increased min ledger_flutter_plus version

## 0.5.0

- `ShelleyAddressParamsData` : Narrowed down the arguments being accepted for each individual union type to force the user to pass correct data

## 0.4.1

- Isolated `LedgerConnectionType` extension methods in another file to avoid indirect UI imports for `ledger_cardano_plus_models.dart`

## 0.4.0

- Changed `TransactionSigningModes` from sealed class to enum

## 0.3.0

- Improved error reporting (unexpected response status from ledger gets thrown as LedgerCardanoResponseCodeException)

Note: `LedgerCardanoResponseCodeException` is a sealed class with known subtypes for common failure reasons

## 0.2.1

- Updated min supported deps to fix some bugs
- [Derive multiple xPubs] Changed to only request app version once

## 0.2.0

- Very small change in API for onPermissionRequest
- Exported more classes

## 0.1.7

- Updated one import

## 0.1.6

- Changes in imports/exports

## 0.1.4 and 0.1.5

- Small change to clear flutter imports where possible

## 0.1.3

- Exposed additional classes publicly

## 0.1.2

- Exposed additional classes publicly

## 0.1.1

- Initial release with Cardano prerelease.
