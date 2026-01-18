// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KitchenAid",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "KitchenAid",
            targets: ["KitchenAid"]),
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "KitchenAid",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
            ]),
    ]
)
