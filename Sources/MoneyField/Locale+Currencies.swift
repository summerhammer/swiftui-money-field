import Foundation

extension Array where Element == Locale.Currency {

    public static var iso: [Locale.Currency] {
        Locale.commonISOCurrencyCodes.map { Locale.Currency($0) }
    }

    public static var common: [Locale.Currency] {
        ["USD", "EUR", "GBP", "JPY", "CNY", "CHF", "CAD", "AUD"]
            .map { Locale.Currency($0) }
    }
}
