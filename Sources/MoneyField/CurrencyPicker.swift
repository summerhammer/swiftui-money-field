import SwiftUI

struct CurrencyPickerViewModifier: ViewModifier {

    @Binding var selection: Locale.Currency?

    let currencies: [Locale.Currency]

    let prompt: Text?

    init(
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency],
        prompt: Text? = nil,
    ) {
        self._selection = selection
        self.currencies = currencies
        self.prompt = prompt
    }

    func body(content: Content) -> some View {
        content
            .disabled(selection == nil)
            .safeAreaInset(edge: .trailing) {
                Picker(
                    "Currency",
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
                            Text(currency.identifier)
                                .tag(currency)
                        }
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                //                .pickerStyle(.wheel)
            }
    }
}

extension View {

    public func currencyPicker(
        selection: Binding<Locale.Currency?>,
        currencies: [Locale.Currency],
        prompt: Text? = nil
    ) -> some View {
        self.modifier(
            CurrencyPickerViewModifier(
                selection: selection,
                currencies: currencies,
                prompt: prompt
            )
        )
    }
}
