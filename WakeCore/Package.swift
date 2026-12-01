// swift-tools-version:5.9
import PackageDescription

// Logica pura dell'app (niente UIKit/AlarmKit): si prova con `swift test` anche fuori da Xcode.
let package = Package(
    name: "WakeCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [.library(name: "WakeCore", targets: ["WakeCore"])],
    targets: [
        .target(name: "WakeCore"),
        .testTarget(name: "WakeCoreTests", dependencies: ["WakeCore"]),
    ]
)
