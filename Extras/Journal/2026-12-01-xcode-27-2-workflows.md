# Xcode 27.2 Workflows

- Commands uses an iOS 27.2 SDK API, so the [compiler table](../../Sources/SwiftWorkflowBuilder/Compiler.swift) now prefers Xcode 27.2 for Swift 6.4 simulator jobs on `xcode-27`. The Apple nightly uses that same Xcode for its SDKs and still fetches the Swift main snapshot. Linux continues to select the main snapshot independently.
- Swift 6.4 remains the latest stable Swift minor release. Swift 5.10 Apple jobs still reference GitHub's retired `macos-14` image. That compatibility issue needs a separate decision about which platforms to support at the oldest Swift version.
- [Issue 17](https://github.com/elegantchaos/SwiftWorkflowBuilder/issues/17) still has a scheme-selection problem when a package-named development workspace lacks platform-specific schemes. The current generator already fails on simulator setup errors and enumerates Xcode with a glob. Regenerating Commands with the updated builder will carry those existing fixes into its workflows.
