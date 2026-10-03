# RevenueCat on Xcode 27: compile check

A minimal, public reproduction: it contains no app code or secrets, only a
one-file Swift package that depends on third-party open-source packages.

- `fixed/` pins RevenueCat 5.91.0 (`d654b8b`), FluidAudio `8ef20fd` and
  TelemetryDeck SwiftClient 2.11.0, and must build for iOS and macOS with Xcode 27.
- `control/` pins RevenueCat 5.51.0 (`a2f3468`) and must fail with
  `Invalid redeclaration of synthesized memberwise 'init(stringRepresentation:)'`
  in `PaywallColor.swift`. Upstream fix:
  [RevenueCat/purchases-ios#6949](https://github.com/RevenueCat/purchases-ios/pull/6949).

CI runs on GitHub's `xcode-27` hosted image ([actions/runner-images#14404](https://github.com/actions/runner-images/issues/14404)).
