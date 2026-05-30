import Foundation

public struct Money: Hashable, Sendable, Codable {

    public var amount: Decimal
    public var currency: Locale.Currency

    public init(amount: Decimal, currency: Locale.Currency) {
        self.amount = amount
        self.currency = currency
    }
}

extension Money {

    public func formatted(
        _ locale: Locale = .autoupdatingCurrent
    ) -> String {
        amount.formatted(
            .currency(code: currency.identifier).locale(locale)
        )
    }
}
