# Portfolio Demo Finance

A Flutter portfolio demo that adapts an existing finance application into a
local, synthetic-data experience. The demo showcases a loan-plan application
flow, simulated review, local order views, and guarded demo interactions.

## Requirements

- Flutter 3.44.9 (stable)
- Dart 3.12.2 (included with Flutter 3.44.9)
- JDK 17 for Android builds
- iOS 15 or later for iOS builds

## Run locally

```sh
flutter pub get --enforce-lockfile
```

Run the Android demo using an existing product flavor:

```sh
flutter run --flavor m00001
```

For Android builds, make sure Flutter uses JDK 17. If it selects another JDK,
configure the JDK used by Flutter:

```sh
flutter config --jdk-dir=/path/to/jdk-17
```

This Flutter setting is user-wide. Clear it with `flutter config --jdk-dir=`
to return to automatic JDK detection.

Build a debug APK with:

```sh
flutter build apk --debug --flavor m00001
```

## Demo account

- Account: `demo`
- Password: `demo1234`

These are local demo credentials, not a real account.

## Demo boundaries

- Demo data and state are synthetic and kept in memory; they are not persisted.
- Loan review outcomes are simulated and do not represent real approval or
  disbursement.
- The signature interaction stores or uploads no signature and creates no
  contract.
- Repayment receipt submission only records a local pending-confirmation state;
  it does not make a payment or upload a receipt.
- Extension pricing and submission remain read-only.
- Legacy backend services remain in the codebase, but the documented demo
  flows use local data.
- iOS deployment targets are set to iOS 15, and the `m00001` Debug target now
  uses its matching bundle identifier, Info.plist, and app icon. A successful
  Simulator build is still unverified: the last build mixed Flutter 3.44.9
  Xcode artifacts with a Dart package config resolving Flutter 3.29.2. Keep the
  IDE and build CLI on the same Flutter SDK and restart Dart tooling after
  switching versions.

## Tests

```sh
flutter test
```

GitHub Actions runs the complete test suite and builds the Android debug APK
using Flutter 3.44.9 and JDK 17. The project still has analyzer warnings and
informational diagnostics; analyzer cleanup is tracked separately from this
workflow.
