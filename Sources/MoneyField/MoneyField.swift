import SwiftUI

public struct MoneyField<FocusValue: Hashable>: View {

    @Environment(\.locale) private var locale

    @FocusState private var amountFocused: Bool
    @FocusState private var currencyFocused: Bool

    @Binding private var value: Money?

    @State private var amount: Decimal?
    @State private var currency: Locale.Currency?

    let titleKey: LocalizedStringKey
    let currencies: [Locale.Currency]
    let amountPrompt: Text?
    let amountHint: Text?
    let currencyTitleKey: LocalizedStringKey
    let currencyPrompt: Text?

    private let focus: FocusState<FocusValue>.Binding?
    private let focusValue: FocusValue?

    private init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        currencyTitleKey: LocalizedStringKey,
        prompt: Text?,
        amountHint: Text?,
        currencyPrompt: Text?,
        focus: FocusState<FocusValue>.Binding?,
        focusValue: FocusValue?,
    ) {
        self._value = value
        self.titleKey = titleKey
        self.currencies = currencies
        self.amountPrompt = prompt
        self.amountHint = amountHint
        self.currencyTitleKey = currencyTitleKey
        self.currencyPrompt = currencyPrompt
        self.focus = focus
        self.focusValue = focusValue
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
            .focused(focus, equals: focusValue)
            .onSubmit {
                if focus == nil { amountFocused = false }
            }
            #if os(iOS) || os(visionOS)
                .keyboardType(.decimalPad)
                .submitLabel(focus == nil ? .return : .next)
            #endif
            .accessibilityValue(amountAccessibilityValue)
            .accessibilityHint(amountAccessibilityHint)
            .currencyPicker(
                currencyTitleKey,
                selection: $currency,
                currencies: currencies,
                prompt: currencyPrompt,
                currencyFocus: $currencyFocused,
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

// MARK: - Standalone initializer

extension MoneyField where FocusValue == Never {

    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        currencyTitleKey: LocalizedStringKey = "",
        prompt: Text? = nil,
        amountHint: Text? = nil,
        currencyPrompt: Text? = nil,
    ) {
        self.init(
            titleKey,
            value: value,
            currencies: currencies,
            currencyTitleKey: currencyTitleKey,
            prompt: prompt,
            amountHint: amountHint,
            currencyPrompt: currencyPrompt,
            focus: nil,
            focusValue: nil,
        )
    }
}

// MARK: - Focus-aware initializer

extension MoneyField {

    public init(
        _ titleKey: LocalizedStringKey,
        value: Binding<Money?>,
        currencies: [Locale.Currency],
        focus: FocusState<FocusValue>.Binding,
        equals focusValue: FocusValue,
        currencyTitleKey: LocalizedStringKey = "",
        prompt: Text? = nil,
        amountHint: Text? = nil,
        currencyPrompt: Text? = nil,
    ) {
        self.init(
            titleKey,
            value: value,
            currencies: currencies,
            currencyTitleKey: currencyTitleKey,
            prompt: prompt,
            amountHint: amountHint,
            currencyPrompt: currencyPrompt,
            focus: focus,
            focusValue: focusValue,
        )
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
            focus: $focus,
            equals: .price,
            currencyTitleKey: "Currency",
        )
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
