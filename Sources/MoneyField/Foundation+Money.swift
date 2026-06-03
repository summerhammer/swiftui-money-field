import Foundation

// MARK: - Currency Precision Extension

extension NumberFormatStyleConfiguration.Precision {

    static func fractionLength(currency: Locale.Currency?) -> Self {
        if let currency {
            let f = NumberFormatter()
            f.numberStyle = .currency
            f.currencyCode = currency.identifier
            return .fractionLength(f.maximumFractionDigits)
        } else {
            return .fractionLength(2)
        }
    }

}
