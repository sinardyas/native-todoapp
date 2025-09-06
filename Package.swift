// swift-tools-version:5.5

import PackageDescription

let package = Package(
    name: "Native To Do App",
    platforms: [
        .macOS(.v10_15)
    ],
    targets: [
        .executableTarget(
            name: "Native To Do App",
            path: ".",
            sources: ["main.swift"]
        )
    ]
)