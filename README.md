# ietf-rfc-1321

RFC 1321: the MD5 digest, for old formats only and unfit for security.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-1321", branch: "main")`
- `.product(name: "IETF RFC 1321", package: "ietf-rfc-1321")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 1321` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_1321

- `IETF.RFC.1321` (enum)
- `IETF.RFC.1321.Digest` (struct)
- `IETF.RFC.1321.MD5` (enum)
- `IETF.RFC.1321.MD5.Hasher` (struct)
