import SwiftUI

struct CurrencyMenuViewModifier: ViewModifier {

    @Binding var selection: Locale.Currency?

    let currencies: [Locale.Currency]

    func body(content: Content) -> some View {
        content
            .disabled(selection == nil)
            .safeAreaInset(edge: .trailing) {
                if currencies.isEmpty {
                    ProgressView()
                } else {
                    Menu {
                        ForEach(currencies, id: \.self) { currency in
                            Button {
                                selection = currency
                            } label: {
                                HStack {
                                    Text(currency.identifier)
                                    if selection == currency {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Text(selection?.identifier ?? "Select")
                    }
                }
            }
    }
}

extension View {

    public func currencyMenu(
        selected: Binding<Locale.Currency?>,
        currencies: [Locale.Currency]
    ) -> some View {
        self.modifier(
            CurrencyMenuViewModifier(
                selection: selected,
                currencies: currencies
            )
        )
    }
}
