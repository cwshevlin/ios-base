import SwiftUI

/// The app's root UI. Add tabs or swap the home screen here.
struct RootView: View {
    var body: some View {
        NavigationStack {
            PostListView()
        }
    }
}
