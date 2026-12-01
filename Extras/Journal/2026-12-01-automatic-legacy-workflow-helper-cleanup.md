# Automatic Legacy Workflow Helper Cleanup

- The Commands generation check showed that renaming the reusable jobs left both legacy helpers on disk. The old Xcode helper continued to trigger ShellCheck notices even though the regenerated caller used the new filename.
- After writing the new workflows and any enabled README header, [the CLI](../../Sources/SwiftCI/SwiftCI.swift) removes the two legacy helper files when the ActionBuilderTool provenance header is present, Git reports a clean file, and no other local workflow references it. A committed customisation that kept the generator header can be reviewed or recovered with Git.
- In a scratch checkout of Commands at `3bb7ed8`, generation removed both old helpers, retained the Xcode 27.2 preferences, and passed `actionlint`. A second run reported no removals.
