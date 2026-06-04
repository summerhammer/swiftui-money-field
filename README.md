# MoneyField

A SwiftUI input field for entering a monetary amount with a currency selector.

```swift
import MoneyField

struct PlanForm: View {

    @State private var price: Money?

    var body: some View {
        Form {
            MoneyField("Price", value: $price, currencies: .common)
        }
    }
}
```

## Public API

### `Money`

```swift
public struct Money: Hashable, Sendable, Codable {
    public var amount: Decimal
    public var currency: Locale.Currency
    public init(amount: Decimal, currency: Locale.Currency)
    public func formatted(_ locale: Locale = .autoupdatingCurrent) -> String
}
```

### `MoneyField`

```swift
public struct MoneyField<FocusValue: Hashable>: View {

    // Standalone
    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency]
    ) where FocusValue == Never

    // Joins a parent @FocusState chain as a single stop
    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        focus: FocusState<FocusValue>.Binding,
        equals focusValue: FocusValue
    )
}
```

`value` is optional — it is `nil` until a currency is selected. This lets the
field model "no amount yet" without forcing a default currency on the caller.

#### Focus

Pass a parent `FocusState` binding to make the field a **single** stop in a
multi-field form chain — one case in your enum, just like a `TextField`:

```swift
enum Field: Hashable { case name, price, note }
@FocusState private var focus: Field?

Form {
    TextField("Name", text: $name).focused($focus, equals: .name)
    MoneyField("Price", value: $price, currencies: .common, focus: $focus, equals: .price)
    TextField("Note", text: $note).focused($focus, equals: .note)
}
.onSubmit { focus = (focus == .price) ? .note : nil }
```

The field owns its **amount ⇄ currency** traversal internally, so your enum stays
decoupled from how the field is built. That internal traversal is driven by Tab /
the focus engine — macOS (Full Keyboard Access), iPad with a hardware keyboard,
tvOS. On iPhone the on-screen keyboard's Next button only walks text inputs, so
the currency picker stays a tap — the amount is disabled until a currency is
chosen, then auto-focuses.

### `.currencyPicker`

A standalone view modifier that attaches a currency selector to any view. Used
internally by `MoneyField` and exposed for callers who want to compose their
own layout.

```swift
extension View {
    public func currencyPicker(
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency]
    ) -> some View
}
```

### Currency lists

```swift
extension Array where Element == Locale.Currency {
    public static var iso: [Locale.Currency]     // all ISO 4217 codes
    public static var common: [Locale.Currency]  // USD, EUR, GBP, JPY, CNY, CHF, CAD, AUD
}
```

## Installation

```swift
.package(url: "https://github.com/rozd/swiftui-money-field", from: "0.1.0")
```

## License

MIT
