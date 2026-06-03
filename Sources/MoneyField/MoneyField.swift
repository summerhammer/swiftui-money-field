import SwiftUI

public struct MoneyField: View {

    @Binding private var value: Money?

    let titleKey: LocalizedStringKey
    let currencies: [Locale.Currency]
    let amountPrompt: Text?
    let amountHint: Text?
    let currencyTitleKey: LocalizedStringKey
    let currencyPrompt: Text?

    @State private var amount: Decimal?
    @State private var currency: Locale.Currency?

    @FocusState private var amountFocused: Bool

    @Environment(\.locale) private var locale

    /// Creates a money field pairing an amount entry with a currency picker.
    ///
    /// - Parameters:
    ///   - titleKey: The field's label, also used as its accessibility label.
    ///   - value: The edited amount-and-currency; stays `nil` until both are set.
    ///   - currencies: The currencies offered by the picker.
    ///   - currencyTitleKey: The picker's label. It is hidden visually but read by
    ///     VoiceOver, so pass a localized value to have the picker announced as the
    ///     currency selector. Defaults to empty, which leaves it unlabeled for
    ///     assistive technologies.
    ///   - prompt: Placeholder shown while the amount is empty.
    ///   - amountHint: Accessibility hint read while the amount is disabled, before
    ///     a currency is chosen (e.g. "Pick a currency first").
    ///   - currencyPrompt: Placeholder option shown while no currency is selected.
    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        currencyTitleKey: LocalizedStringKey = "",
        prompt: Text? = nil,
        amountHint: Text? = nil,
        currencyPrompt: Text? = nil,
    ) {
        self._value = value
        self.titleKey = titleKey
        self.currencies = currencies
        self.amountPrompt = prompt
        self.amountHint = amountHint
        self.currencyTitleKey = currencyTitleKey
        self.currencyPrompt = currencyPrompt
        self._amount = State(initialValue: value.wrappedValue?.amount)
        self._currency = State(initialValue: value.wrappedValue?.currency)
    }

    public var body: some View {
        LabeledContent(titleKey) {
            TextField(
                titleKey,
                value: $amount,
                format: .number
                    .precision(.fractionLength(currency: currency, editing: amountFocused))
                    .grouping(.automatic)
                    .locale(.autoupdatingCurrent),
                prompt: amountPrompt,
            )
            .multilineTextAlignment(.trailing)
            .focused($amountFocused)
            .onSubmit { amountFocused = false }
            #if os(iOS) || os(visionOS)
                .keyboardType(.decimalPad)
            #endif
            .accessibilityValue(amountAccessibilityValue)
            .accessibilityHint(amountAccessibilityHint)
            .currencyPicker(
                currencyTitleKey,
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
            guard newCurrency != nil else { return }
            Task { amountFocused = true }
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

// MARK: Accessibility

extension MoneyField {

    fileprivate var amountAccessibilityValue: Text {
        if amountFocused {
            return amount.map { Text($0.formatted(.number.locale(.autoupdatingCurrent))) }
                ?? Text(AttributedString())
        }
        return value.map { Text($0.formatted(locale)) } ?? Text(AttributedString())
    }

    fileprivate var amountAccessibilityHint: Text {
        guard currency == nil, let amountHint else { return Text(AttributedString()) }
        return amountHint
    }
}

// MARK: - Previews

#Preview("Empty") {
    @Previewable @State var value: Money? = nil
    Form {
        MoneyField(
            "Price",
            value: $value,
            currencies: [.init("USD"), .init("EUR"), .init("UAH")],
            currencyTitleKey: "Currency",
            amountHint: Text("Pick a currency first"),
        )
    }
}

#Preview("Prefilled") {
    @Previewable @State var value: Money? = Money(amount: 199, currency: .init("EUR"))
    Form {
        MoneyField(
            "Price",
            value: $value,
            currencies: [.init("USD"), .init("EUR"), .init("UAH")],
            currencyTitleKey: "Currency",
        )
    }
}

#Preview("Locale override (de_DE)") {
    @Previewable @State var value: Money? = Money(amount: 1234, currency: .init("EUR"))
    Form {
        MoneyField(
            "Price",
            value: $value,
            currencies: [.init("USD"), .init("EUR"), .init("UAH")],
            currencyTitleKey: "Currency",
        )
    }
    .environment(\.locale, Locale(identifier: "de_DE"))
}
