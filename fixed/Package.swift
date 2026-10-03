// swift-tools-version: 6.0
// Third-party dependencies at the exact revisions pinned by the app
// candidate release (Package.resolved).
import PackageDescription

let package = Package(
    name: "Probe",
    platforms: [.iOS("26.0"), .macOS("26.0")],
    products: [.library(name: "Probe", targets: ["Probe"])],
    dependencies: [
        .package(url: "https://github.com/RevenueCat/purchases-ios-spm.git",
                 revision: "d654b8b85143c29e5bb73d0ff92f5f5766fbbedc"), // 5.91.0
        .package(url: "https://github.com/FluidInference/FluidAudio",
                 revision: "8ef20fdca6a9ea61e1e9d756ef6abfafdc4ebda1"),
        .package(url: "https://github.com/TelemetryDeck/SwiftClient",
                 revision: "8f332c1c256ba26cc46f74c9e5af94f7b1c37a9c"), // 2.11.0
    ],
    targets: [
        .target(name: "Probe", dependencies: [
            .product(name: "RevenueCat", package: "purchases-ios-spm"),
            .product(name: "RevenueCatUI", package: "purchases-ios-spm"),
            .product(name: "FluidAudio", package: "FluidAudio"),
            .product(name: "TelemetryClient", package: "SwiftClient"),
        ]),
    ]
)
