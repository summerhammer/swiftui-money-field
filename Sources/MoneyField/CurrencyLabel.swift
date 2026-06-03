import SwiftUI

// MARK: - Currency label strategy

/// Determines how a `Locale.Currency` is rendered as text in the currency picker.
public struct CurrencyLabel: Sendable {

    private enum Kind: Sendable {
        case identifier
        case localized
        case function(@Sendable (Locale.Currency) -> String)
    }

    private let kind: Kind

    private init(kind: Kind) {
        self.kind = kind
    }

    /// The raw ISO 4217 code, e.g. `"USD"` (`Locale.Currency.identifier`).
    public static let identifier = CurrencyLabel(kind: .identifier)

    /// The localized display name for the environment locale, e.g. "US Dollar",
    /// falling back to the identifier when no name is available.
    public static let localized = CurrencyLabel(kind: .localized)

    /// A custom label for each currency.
    public static func function(
        _ body: @escaping @Sendable (Locale.Currency) -> String
    ) -> CurrencyLabel {
        CurrencyLabel(kind: .function(body))
    }

    func string(for currency: Locale.Currency, locale: Locale) -> String {
        switch kind {
        case .identifier:
            currency.identifier
        case .localized:
            locale.localizedString(forCurrencyCode: currency.identifier) ?? currency.identifier
        case .function(let body):
            body(currency)
        }
    }
}

// MARK: - Environment

private struct CurrencyLabelKey: EnvironmentKey {
    static let defaultValue: CurrencyLabel = .localized
}

extension EnvironmentValues {
    var currencyLabel: CurrencyLabel {
        get { self[CurrencyLabelKey.self] }
        set { self[CurrencyLabelKey.self] = newValue }
    }
}

// MARK: - View extension

extension View {

    /// Sets how the currency picker labels each currency. Defaults to `.localized`.
    public func currencyPickerLabel(_ label: CurrencyLabel) -> some View {
        environment(\.currencyLabel, label)
    }
}
