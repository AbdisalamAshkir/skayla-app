# Ashkir Restaurants

A Flutter restaurant ordering application.

## Getting Started

Install dependencies and run the app with Flutter:

```sh
flutter pub get
flutter run
```

## Isolated Firebase emulator smoke test

The emulator-only rules and config in `firebase.test.json` are separate from the
app's production Firebase config. Run the Firestore write/delete smoke test with
a local JDK and Firebase CLI:

```sh
npx --yes firebase-tools@13.35.1 --config firebase.test.json --project demo-ashkir-restaurants emulators:exec --only firestore --non-interactive "node test/firebase_emulator_smoke.mjs"
```

The test uses only the `demo-ashkir-restaurants` Firestore emulator and cleans up
its temporary document.
