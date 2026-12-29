# 4. Install from source

## Context

macOS blocks downloaded apps without a paid Apple certificate. An app built on the same Mac is not blocked.

## Decision

`install.sh` builds the app and copies it into `~/Applications`. A launch agent starts it at login. Releases contain only source code.

## Consequences

- Users need the Command Line Tools.
- The cloned folder is not needed after the installation.
