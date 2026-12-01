# Xcode Workspace Scheme Selection

- [Issue #17](https://github.com/elegantchaos/SwiftWorkflowBuilder/issues/17) reported that a package-named workspace can contain package schemes without the platform-specific scheme the workflow assumed.
- The generated Xcode helper now lists schemes in the selected workspace and matches whole scheme names. A named workspace still prefers the platform-specific scheme when it exists, then tries the package schemes. Discovery exits with the expected names and Xcode's listing if no candidate exists.
- Reproduced the Commands layout by renaming `Development.xcworkspace` to `Commands.xcworkspace` in a scratch checkout. Xcode 27.2 listed `Commands` and the generated step selected it for both iOS and watchOS.
