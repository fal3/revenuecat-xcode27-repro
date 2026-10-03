// swift-tools-version: 6.0
// Control: RevenueCat 5.51.0, the revision the app currently ships.
// Expected to fail on Xcode 27 with "Invalid redeclaration of synthesized
// memberwise 'init(stringRepresentation:)'" (fixed upstream in
// RevenueCat/purchases-ios#6949, first shipped before 5.91.0).
import PackageDescription

let package = Package(
    name: "Probe",
    platforms: [.iOS("26.0"), .macOS("26.0")],
    products: [.library(name: "Probe", targets: ["Probe"])],
    dependencies: [
        .package(url: "https://github.com/RevenueCat/purchases-ios-spm.git",
                 revision: "a2f3468be441db3a49f9353d6f4ee86d94cecf19"), // 5.51.0
    ],
    targets: [
        .target(name: "Probe", dependencies: [
            .product(name: "RevenueCat", package: "purchases-ios-spm"),
            .product(name: "RevenueCatUI", package: "purchases-ios-spm"),
        ]),
    ]
)
