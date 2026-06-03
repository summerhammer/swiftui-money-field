import SwiftUI

public struct MoneyField: View {

    @Binding private var value: Money?

    let prompt: Text?
    let currencyPrompt: Text?
    let titleKey: LocalizedStringKey
    let currencies: [Locale.Currency]

    @State private var amount: Decimal?
    @State private var currency: Locale.Currency?

    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        amountPrompt: Text? = nil,
        currencyPrompt: Text? = nil
    ) {
        self._value = value
        self.titleKey = titleKey
        self.currencies = currencies
        self._amount = State(initialValue: value.wrappedValue?.amount)
        self._currency = State(initialValue: value.wrappedValue?.currency)
        self.prompt = amountPrompt
        self.currencyPrompt = currencyPrompt
    }

    public var body: some View {
        LabeledContent(titleKey) {
            TextField(
                "Amount",
                value: $amount,
                format: .number
                    .precision(.fractionLength(currency: currency))
                    .grouping(.automatic),
                prompt: prompt,
            )
            .multilineTextAlignment(.trailing)
            #if os(iOS) || os(visionOS)
                .keyboardType(.decimalPad)
            #endif
            .currencyPicker(
                selection: $currency,
                currencies: currencies,
                prompt: currencyPrompt,
            )
        }
        .onChange(of: amount) { oldAmount, newAmount in
            syncValue(amount: newAmount, currency: currency)
        }
        .onChange(of: currency) { _, newCurrency in
            syncValue(amount: amount, currency: newCurrency)
        }
    }

    private func syncValue(amount: Decimal?, currency: Locale.Currency?) {
        guard let amount, let currency else {
            value = nil
            return
        }
        value = .init(amount: amount, currency: currency)
    }

}

#Preview("Empty") {
    @Previewable @State var value: Money? = nil
    Form {
        MoneyField("Price", value: $value, currencies: [.init("USD"), .init("EUR"), .init("UAH")])
    }
}

#Preview("Prefilled") {
    @Previewable @State var value: Money? = Money(amount: 199, currency: .init("EUR"))
    Form {
        MoneyField("Price", value: $value, currencies: [.init("USD"), .init("EUR"), .init("UAH")])
    }
}
