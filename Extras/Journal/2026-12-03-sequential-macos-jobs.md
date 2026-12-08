# Sequential macOS Jobs

The generator runs jobs that require a macOS runner one at a time by default, across platforms and Swift versions. This limits the number of hosted Mac runners a single workflow requests at once. Jobs still report their own results, and a failed platform leaves the remaining platforms eligible to run. Repositories can choose parallel execution in their configuration or override their setting on the command line.

The end-to-end workflow retains Swift 6.2 on Linux and exercises the sequential Apple jobs after the fixture freshness check.
