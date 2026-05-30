import SwiftUI

struct CurrencyPickerViewModifier: ViewModifier {

    @Binding var selection: Locale.Currency?

    let currencies: [Locale.Currency]

    func body(content: Content) -> some View {
        content
            .disabled(selection == nil)
            .safeAreaInset(edge: .trailing) {
                Picker(
                    "Currency",
                    selection: $selection
                ) {
                    if currencies.isEmpty {
                        ProgressView()
                    } else {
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
        currencies: [Locale.Currency]
    ) -> some View {
        self.modifier(
            CurrencyPickerViewModifier(
                selection: selection,
                currencies: currencies,
            )
        )
    }
}
