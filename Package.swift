// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "CTranslate2",
  platforms: [.iOS(.v16), .macOS(.v14)],
  products: [
    .library(name: "CTranslate2", targets: ["CTranslate2"]),
    .executable(
      name: "CT2Main",
      targets: ["CT2Main"]
    ),
    .executable(
      name: "CT2MemoryTest",
      targets: ["CT2MemoryTest"]
    ),

  ],
  dependencies: [
    .package(
      url: "https://github.com/huggingface/swift-transformers",
      from: "1.2.0"
    )
    // .package(
    //     name: "swift-transformers",
    //     path: "./ext.noindex/swift-transformers",
    // )
  ],
  targets: [
    .binaryTarget(
      name: "libctranslate2",
      path: "ctranslate2.xcframework"
    ),

    .target(
      name: "CTWrapper",
      dependencies: [
        "libctranslate2"
      ],
      path: "Sources/CTWrapper"
    ),
    .target(
      name: "CTranslate2",
      dependencies: [
        "CTWrapper",
        .product(name: "Transformers", package: "swift-transformers"),
      ],
      path: "Sources/CTranslate2",
      swiftSettings: [
        .interoperabilityMode(.Cxx)
      ]
    ),
    .executableTarget(
      name: "CT2Main",
      dependencies: ["CTranslate2"],
      swiftSettings: [
        .interoperabilityMode(.Cxx)
      ]
    ),
    .executableTarget(
      name: "CT2MemoryTest",
      dependencies: ["CTranslate2"],
      path: "Sources/CT2MemoryTest",
      swiftSettings: [
        .interoperabilityMode(.Cxx)
      ]
    ),

  ],
  cxxLanguageStandard: .cxx17
)
