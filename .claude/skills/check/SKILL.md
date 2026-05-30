---
name: check
description: Build MoneyField, run the Swift Testing suite, and confirm it still compiles across the supported platforms. Use after making changes to verify nothing broke, before committing, or when the user asks to "check", "verify", or "run the tests".
---

# /check — build, test, and multi-platform compile

This is a strict-concurrency (Swift 6) multi-platform package. `swift build`/`swift test`
only cover the host (macOS), so confirm the other platforms compile too.

## Steps

1. **Build + test on host (fast path):**
   ```bash
   swift build
   swift test
   ```
   Tests use **Swift Testing** (`@Test`/`#expect`), so failures print as `#expect` mismatches, not XCTest assertions. To run one suite: `swift test --filter MoneyTests`.

2. **Cross-platform compile check.** `swift build` does NOT prove the watchOS/tvOS/visionOS/iOS paths compile (e.g. the `#if os(iOS) || os(visionOS)` keyboard branch). Use the connected **Xcode MCP server**:
   - `BuildProject` against the `MoneyField` scheme for at least one non-macOS destination (an iOS simulator, plus watchOS if a platform-gated path was touched).
   - If the Xcode MCP is unavailable, fall back to:
     ```bash
     xcodebuild -scheme MoneyField -destination 'generic/platform=iOS' build
     xcodebuild -scheme MoneyField -destination 'generic/platform=watchOS' build
     ```

3. **Report** pass/fail per step. If a platform-gated (`#if os(...)`) path changed, say explicitly which platforms you built — don't imply full coverage from a macOS-only build.
