// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-
//  Created by Sam Deane on 06/11/2026.
//  Copyright © 2026 Elegant Chaos Limited. All rights reserved.
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-

import Foundation

/// A parsed `swift ci` command line.
public struct Invocation: Sendable {
  /// Subcommands the tool understands.
  public enum Command: String, Sendable {
    /// Writes the workflows (and README header) for a package.
    case generate
  }

  /// Subcommand to run.
  public let command: Command
  /// Package directory the command acts on.
  public let packageURL: URL
  /// `--` options, wherever they appeared.
  public let options: Set<String>
  /// Command-line override for sequencing macOS-backed jobs, if supplied.
  public let sequentialMacOSJobs: Bool?

  /// Parses the arguments that follow the executable path.
  public init(arguments: [String], currentDirectory: URL) throws(InvocationError) {
    let positional = arguments.filter { !$0.starts(with: "--") }
    guard let name = positional.first else {
      throw .missingCommand
    }
    guard let command = Command(rawValue: name) else {
      throw .unknownCommand(name)
    }

    let options = Set(arguments.filter { $0.starts(with: "--") })
    switch (options.contains("--sequential-macos-jobs"), options.contains("--parallel-macos-jobs")) {
      case (true, true): throw .conflictingMacOSJobOptions
      case (true, false): self.sequentialMacOSJobs = true
      case (false, true): self.sequentialMacOSJobs = false
      case (false, false): self.sequentialMacOSJobs = nil
    }
    self.command = command
    self.options = options
    if positional.count > 1 {
      let path = (positional[1] as NSString).expandingTildeInPath
      self.packageURL = URL(filePath: path, directoryHint: .isDirectory, relativeTo: currentDirectory)
        .absoluteURL
        .resolvingSymlinksInPath()
    } else {
      self.packageURL = currentDirectory
    }
  }
}

/// Errors describing an unusable command line.
public enum InvocationError: Error, Equatable, Sendable {
  /// The command line has no subcommand.
  case missingCommand
  /// The command line starts with an unsupported subcommand.
  case unknownCommand(String)
  /// The command line requests both scheduling modes.
  case conflictingMacOSJobOptions
}

extension InvocationError {
  /// Explanation shown to the user.
  public var message: String {
    switch self {
      case .missingCommand: "No command given."
      case .unknownCommand(let command): "Unknown command '\(command)'."
      case .conflictingMacOSJobOptions: "Choose either --sequential-macos-jobs or --parallel-macos-jobs."
    }
  }
}
