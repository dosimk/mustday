# 1. Build with swiftc

## Context

The app has a few files and no dependencies. It should build on a Mac that has only the Command Line Tools. With version 26.6 of these tools `swift build` and `swift test` failed on the development Mac before reading any project code: the package manager could not link its own manifest library.

## Decision

`build.sh` and `check.sh` call `swiftc` directly. There is no `Package.swift` and no Xcode project. Tests use Swift Testing, which comes with the Command Line Tools.

## Consequences

- Installing does not depend on the package manager.
- There is no incremental build.
- `Tests/main.swift` calls `__swiftPMEntryPoint`, the function behind `swift test`. It is not a public API and may change.
