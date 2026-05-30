import Foundation
import Testing

@testable import MoneyField

@Suite("Money")
struct MoneyTests {

    @Test("init stores amount and currency")
    func initStores() {
        let money = Money(amount: 9.99, currency: .init("EUR"))
        #expect(money.amount == 9.99)
        #expect(money.currency.identifier == "EUR")
    }

    @Test("equatable by amount and currency")
    func equality() {
        let a = Money(amount: 10, currency: .init("USD"))
        let b = Money(amount: 10, currency: .init("USD"))
        let c = Money(amount: 10, currency: .init("EUR"))
        #expect(a == b)
        #expect(a != c)
    }

    @Test("formatted uses provided locale")
    func formattedLocale() {
        let money = Money(amount: 1234.5, currency: .init("EUR"))
        let formatted = money.formatted(Locale(identifier: "en_US"))
        #expect(formatted.contains("1,234.5"))
    }
}
