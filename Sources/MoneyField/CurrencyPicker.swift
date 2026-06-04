import SwiftUI

struct CurrencyPickerViewModifier: ViewModifier {

    @Environment(\.locale) private var locale
    @Environment(\.currencyLabel) private var currencyLabel

    @Binding var selection: Locale.Currency?

    let titleKey: LocalizedStringKey

    let currencies: [Locale.Currency]

    let prompt: Text?

    let currencyFocus: FocusState<Bool>.Binding?

    init(
        _ titleKey: LocalizedStringKey,
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency],
        prompt: Text? = nil,
        currencyFocus: FocusState<Bool>.Binding? = nil,
    ) {
        self.titleKey = titleKey
        self._selection = selection
        self.currencies = currencies
        self.prompt = prompt
        self.currencyFocus = currencyFocus
    }

    func body(content: Content) -> some View {
        content
            .disabled(selection == nil)
            .safeAreaInset(edge: .trailing) {
                Picker(
                    titleKey,
                    selection: $selection,
                ) {
                    if currencies.isEmpty {
                        ProgressView()
                    } else {
                        if let prompt {
                            prompt
                                .tag(nil as Locale.Currency?)
                        }
                        ForEach(currencies, id: \.self) { currency in
                            Text(currencyLabel.string(for: currency, locale: locale))
                                .tag(currency)
                        }
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .focused(currencyFocus)
            }
    }

}

// MARK: - View extension

extension View {

    public func currencyPicker(
        _ titleKey: LocalizedStringKey,
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency],
        prompt: Text? = nil
    ) -> some View {
        self.modifier(
            CurrencyPickerViewModifier(
                titleKey,
                selection: selection,
                currencies: currencies,
                prompt: prompt
            )
        )
    }

    func currencyPicker(
        _ titleKey: LocalizedStringKey,
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency],
        prompt: Text? = nil,
        currencyFocus: FocusState<Bool>.Binding
    ) -> some View {
        self.modifier(
            CurrencyPickerViewModifier(
                titleKey,
                selection: selection,
                currencies: currencies,
                prompt: prompt,
                currencyFocus: currencyFocus
            )
        )
    }
}
