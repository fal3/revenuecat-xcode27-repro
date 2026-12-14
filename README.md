# RevenueCat on Xcode 27

[See all four results on Xcode 27.0](https://github.com/fal3/revenuecat-xcode27-repro/actions/runs/37100982780). A passing control job means the compiler reproduced the expected error. A passing fixed job means the package built successfully.

| Probe | Expected result | iOS | macOS |
| --- | --- | --- | --- |
| [Control](control/Package.swift) · RevenueCat 5.51.0 | `PaywallColor.swift` fails to compile | [Build log](https://github.com/fal3/revenuecat-xcode27-repro/actions/runs/37100982780/job/111140300914) | [Build log](https://github.com/fal3/revenuecat-xcode27-repro/actions/runs/37100982780/job/111140301260) |
| [Fixed](fixed/Package.swift) · RevenueCat 5.91.0 | Builds with FluidAudio and TelemetryDeck | [Build log](https://github.com/fal3/revenuecat-xcode27-repro/actions/runs/37100982780/job/111140301209) | [Build log](https://github.com/fal3/revenuecat-xcode27-repro/actions/runs/37100982780/job/111140301037) |

## Reproduce it on a Mac

Select Xcode 27 and run the same commands as [CI](https://github.com/fal3/revenuecat-xcode27-repro/actions/workflows/xcode27.yml) from the repository root. Swift Package Manager downloads the dependencies. The build disables signing and uses a fresh Derived Data directory for each probe.

```bash
bash scripts/check-build.sh control iOS
bash scripts/check-build.sh fixed iOS
bash scripts/check-build.sh control macOS
bash scripts/check-build.sh fixed macOS
```

The control must fail with this diagnostic in `PaywallColor.swift`.

```text
error: invalid redeclaration of synthesized memberwise 'init(stringRepresentation:)'
```

A missing SDK, an offline dependency or the same message in a different file cannot satisfy the control. Run `bash tests/check-build.sh` to exercise those cases without Xcode.

## Reuse the pattern

1. Pin the failing dependency by revision. Import only the modules needed to reproduce the error.
2. Check both the compiler exit code and the specific diagnostic in the affected file.
3. Pin a known working revision in a separate package. Build for the same destinations with separate build products.

The control pins `a2f3468`. The fixed probe pins RevenueCat `d654b8b`, FluidAudio `8ef20fd` and TelemetryDeck SwiftClient 2.11.0. It tests that combination and makes no claim about the earliest fixed release. See [the upstream fix](https://github.com/RevenueCat/purchases-ios/pull/6949) and [GitHub's Xcode 27 runner image](https://github.com/actions/runner-images).
