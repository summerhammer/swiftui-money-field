import SwiftUI

extension View {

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
