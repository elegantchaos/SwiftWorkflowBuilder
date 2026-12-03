# Self-Hosted macOS Runner Pilot

Updated PR 14 against main after the Xcode 27 migration. The repository variable selects the self-hosted runner for protected main pushes, including the fixture freshness job. Pull requests use GitHub-hosted images. The Linux fixture still checks Swift 6.2.

The variable is set on SwiftWorkflowBuilder for the pilot. Runner-group access and the Mac's Xcode installation still need verification on a self-hosted run.
