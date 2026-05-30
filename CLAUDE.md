# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`MoneyField` is a dependency-free SwiftUI control library (single `MoneyField` library product) for entering a monetary amount plus a currency. It works standalone and embedded in `List`/`Form`. Platforms: iOS 17 / macOS 14 / tvOS 17 / watchOS 10 / visionOS 1.

## Build & test

- `swift build` / `swift test` for quick logic checks (no simulator needed).
- A live **Xcode MCP server** is connected — use it (`BuildProject`, `RunAllTests`, `RenderPreview`) when a change needs a real Xcode build or a rendered SwiftUI preview. The `/check` and `/preview` skills wrap these.
- Run a single test: `swift test --filter MoneyTests`

## Hard rules (the compiler enforces these — break them and the build fails)

- **Swift 6 language mode, strict concurrency** (`swiftLanguageModes: [.v6]`). New types that cross concurrency boundaries must be `Sendable` (`Money` is `Sendable, Hashable, Codable`).
- **Tests use Swift Testing, not XCTest** — `@Suite`, `@Test`, `#expect(...)`. Do not add `import XCTest` or `XCTAssert`.
- **Multi-platform parity** — platform-specific APIs are gated with `#if os(...)` (e.g. `.keyboardType(.decimalPad)` is iOS/visionOS only). Any edit to a gated path must still compile on all five platforms; guard APIs unavailable on watchOS/tvOS/macOS.

## Domain gotchas

- `Money?` is intentionally optional: the binding stays `nil` until **both** an amount and a currency are present (see `MoneyField.syncValue`). Don't "fix" this by defaulting the currency.
- Amounts are `Decimal`, never `Double` — preserve this for currency math.
- Parsing/formatting flows through `OptionalCurrencyFormatStyle` (`.optionalCurrency(currency:)`), which switches between currency-formatted and plain-number parsing depending on whether a currency is selected.

## Conventions

- Commit messages: **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`).
- Keep explicit `public` on API; implementation types stay implicitly internal. Match the existing access-control and `// MARK: -` style.
- Format with `swift format -i <file>` (Swift 6 toolchain subcommand) before committing.
