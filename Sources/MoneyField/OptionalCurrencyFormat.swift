import Foundation

struct OptionalCurrencyFormatStyle: ParseableFormatStyle {
    let currency: Locale.Currency?

    func format(_ value: Decimal) -> String {
        if let currency {
            let formatter = Decimal.FormatStyle.Currency(code: currency.identifier)
            return formatter.format(value)
        } else {
            let formatter = Decimal.FormatStyle.number
            return formatter.format(value)
        }
    }

    var parseStrategy: OptionalCurrencyParseStrategy {
        OptionalCurrencyParseStrategy(currency: currency)
    }
}

struct OptionalCurrencyParseStrategy: ParseStrategy {
    let currency: Locale.Currency?

    func parse(_ value: String) throws -> Decimal {
        if let currency {
            let formatter = Decimal.FormatStyle.Currency(code: currency.identifier)
            return try formatter.parseStrategy.parse(value)
        } else {
            let formatter = Decimal.FormatStyle.number
            return try formatter.parseStrategy.parse(value)
        }
    }
}

// MARK: - OptionalCurrency Format Style Extension

extension ParseableFormatStyle where Self == OptionalCurrencyFormatStyle {

    static func optionalCurrency(
        currency: Locale.Currency?,
    ) -> OptionalCurrencyFormatStyle {
        OptionalCurrencyFormatStyle(currency: currency)
    }

}
