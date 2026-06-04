import SwiftUI

extension View {

    /// Applies `focused(_:equals:)` only when both a binding and a value are
    /// present, so a leaf can opt into a parent `FocusState` chain without needing
    /// a second view variant. A no-op (returns `self`) when either is `nil`, which
    /// is the standalone (`FocusValue == Never`) case.
    @ViewBuilder
    func focused<Value: Hashable>(
        _ binding: FocusState<Value>.Binding?,
        equals value: Value?,
    ) -> some View {
        if let binding, let value {
            focused(binding, equals: value)
        } else {
            self
        }
    }

    /// Applies the `Bool` `focused(_:)` only when a binding is present. Used to wire
    /// an internal leaf (e.g. the currency picker) to a control-private focus state
    /// without leaking it through the public, focus-less entry point.
    @ViewBuilder
    func focused(_ binding: FocusState<Bool>.Binding?) -> some View {
        if let binding {
            focused(binding)
        } else {
            self
        }
    }
}
