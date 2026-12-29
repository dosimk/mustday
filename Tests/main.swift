import Testing

// `swift test` calls the same function. ADR 1 explains why it is not used here.
await Testing.__swiftPMEntryPoint() as Never
