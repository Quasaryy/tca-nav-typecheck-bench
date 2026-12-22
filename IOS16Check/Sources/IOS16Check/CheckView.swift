import SwiftUI
import SwiftUINavigation

struct HashableItem: Hashable { var id = 0 }
struct Item { var id = 0 }

// iOS 16: SwiftUI's own modifier is unavailable, so every call must resolve to swift-navigation.
struct CheckView: View {
  @State var hashable: HashableItem?
  @State var item: Item?

  var body: some View {
    NavigationStack {
      Text("Root")
        .navigationDestination(item: $hashable) { _ in Text("Ignored") }
        .navigationDestination(item: $hashable) { item in Text(verbatim: "\(item)") }
        .navigationDestination(item: $hashable) { $item in Stepper("Edit", value: $item.id) }
        .navigationDestination(item: $item) { _ in Text("Ignored") }
        .navigationDestination(item: $item) { item in Text(verbatim: "\(item)") }
        .navigationDestination(item: $item) { $item in Stepper("Edit", value: $item.id) }
    }
  }
}
