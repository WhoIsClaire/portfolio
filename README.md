# Portfolio Demo Finance

A Flutter portfolio demo that adapts an existing finance application into a
local, synthetic-data experience. The demo showcases a loan-plan application
flow, simulated review, local order views, and guarded demo interactions.

## Requirements

- Flutter 3.29.2 (stable)
- Dart 3.7.2 or a compatible Dart 3.7 SDK
- JDK 17 for Android builds

## Run locally

```sh
flutter pub get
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
- iOS Simulator builds currently fail with Xcode 27.2 because the project and
  plugin deployment targets are below its iOS 15 minimum; the minimum supported
  iOS version still needs to be selected.

## Tests

```sh
flutter test
```

GitHub Actions runs the complete test suite and builds the Android debug APK
using Flutter 3.29.2 and JDK 17. The project still has analyzer warnings and
informational diagnostics; analyzer cleanup is tracked separately from this
workflow.
