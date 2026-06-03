import Foundation

// MARK: - Currency Precision Extension

extension NumberFormatStyleConfiguration.Precision {

    static func fractionLength(
        currency: Locale.Currency?,
        editing: Bool,
    ) -> Self {
        let maxDigits = maxFractionDigits(currency: currency)
        return editing ? .fractionLength(0...maxDigits) : .fractionLength(maxDigits)
    }

    private static func maxFractionDigits(
        currency: Locale.Currency?
    ) -> Int {
        guard let currency else {
            return 2
        }
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = currency.identifier
        return f.maximumFractionDigits
    }

}
