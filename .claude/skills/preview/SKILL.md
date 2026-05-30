---
name: preview
description: Render the SwiftUI #Preview definitions via the Xcode MCP server to visually inspect MoneyField across its states and platforms. Use when a UI/layout change should be looked at, not just tested — e.g. "show me the preview", "render MoneyField", "what does it look like".
---

# /preview — render and inspect the SwiftUI previews

`MoneyField` is a UI control, so visual inspection catches layout, RTL, and
Form-embedding issues that the test suite won't. Use the connected **Xcode MCP
server** to render its `#Preview`s.

## Steps

1. Locate the previews. `Sources/MoneyField/MoneyField.swift` defines `#Preview("Empty")` and `#Preview("Prefilled")`, both inside a `Form`. Other files may add their own.

2. Render with the Xcode MCP `RenderPreview` tool for the relevant file/preview. When a change is platform- or direction-sensitive, render the states that matter:
   - **Empty vs Prefilled** value.
   - **Standalone vs embedded in `Form`/`List`** (the two supported layouts).
   - If layout/RTL changed, a right-to-left environment (`.environment(\.layoutDirection, .rightToLeft)`).
   - If the change is platform-specific, render on the affected platform's destination.

3. If a needed state has no `#Preview`, add a temporary `#Previewable`-based preview to render it, then remove it — don't leave throwaway previews in the source.

4. Describe what the rendered image shows (alignment, label/field layout, currency selector placement) and flag anything off.
