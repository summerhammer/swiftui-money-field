import SwiftUI

public struct MoneyField: View {

    @Environment(\.locale) private var locale

    @FocusState private var isAmountFocused: Bool
    @FocusState private var isCurrencyFocused: Bool

    @Binding private var value: Money?

    @State private var amount: Decimal?
    @State private var currency: Locale.Currency?

    let titleKey: LocalizedStringKey
    let currencies: [Locale.Currency]
    let amountPrompt: Text?
    let amountHint: Text?
    let currencyTitleKey: LocalizedStringKey
    let currencyPrompt: Text?

    /// - Parameters:
    ///   - defaultCurrency: Preselects the currency when `value` has none, so the
    ///     amount field is enabled on appear and the user can type straight away.
    ///     A currency carried by `value` always wins. Should be one of `currencies`
    ///     so the picker can display it.
    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        defaultCurrency: Locale.Currency? = nil,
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
        self._currency = State(initialValue: value.wrappedValue?.currency ?? defaultCurrency)
    }

    public var body: some View {
        LabeledContent(titleKey) {
            TextField(
                titleKey,
                value: $amount,
                format: .number
                    .precision(.fractionLength(currency: currency, editing: isAmountFocused))
                    .grouping(.automatic)
                    .locale(.autoupdatingCurrent),
                prompt: amountPrompt,
            )
            .multilineTextAlignment(.trailing)
            .focused($isAmountFocused)
            .onSubmit { isAmountFocused = false }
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
                currencyFocus: $isCurrencyFocused,
            )
        }
        .onChange(of: amount) { oldAmount, newAmount in
            syncValue(amount: newAmount, currency: currency)
        }
        .onChange(of: currency) { _, newCurrency in
            syncValue(amount: amount, currency: newCurrency)
            guard newCurrency != nil else { return }
            Task { isAmountFocused = true }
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
        if isAmountFocused {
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

#Preview("Default currency") {
    @Previewable @State var value: Money? = nil
    Form {
        MoneyField(
            "Price",
            value: $value,
            currencies: [.init("USD"), .init("EUR"), .init("UAH")],
            defaultCurrency: .init("USD"),
            currencyTitleKey: "Currency",
        )
    }
}

private enum PreviewField: Hashable { case price, note }

#Preview("Focus chain") {
    @Previewable @State var value: Money? = nil
    @Previewable @State var note: String = ""
    @Previewable @FocusState var focus: PreviewField?
    Form {
        MoneyField(
            "Price",
            value: $value,
            currencies: [.init("USD"), .init("EUR"), .init("UAH")],
            currencyTitleKey: "Currency",
        )
        .focused($focus, equals: .price)
        TextField("Note", text: $note)
            .focused($focus, equals: .note)
    }
    .onSubmit { focus = (focus == .price) ? .note : nil }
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
