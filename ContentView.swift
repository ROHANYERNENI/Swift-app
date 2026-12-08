import SwiftUI

struct ContentView: View {
    @State private var showMenu = false
    @Namespace private var animation
    
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                NavigationStack {
                    List {
                        
                    }
                    .navigationTitle("Home")
                    .navigationBarTitleDisplayMode(.large)
                    
                    .toolbar {
                        accountToolbarItem
                    }
                }
            }
            
            Tab("Library", systemImage: "rectangle.stack.fill") {
                NavigationStack {
                    List {
                        
                    }
                    .navigationTitle("Library")
                    .toolbar {
                        accountToolbarItem
                    }
                }
            }
            
            Tab("Friends", systemImage: "person.2.fill") {
                NavigationStack {
                    List {
                        
                    }
                    .navigationTitle("Friends")
                    .toolbar {
                        accountToolbarItem
                    }
                }
            }
            
            // Detaches into a separate circular button on the right (iOS 27+)
            Tab("Add", systemImage: "plus", role: .prominent) {
                Text("Add")
            }
        }
        .sheet(isPresented: $showMenu) {
            Text("Account sheet")
                .navigationTransition(.zoom(sourceID: "Account", in: animation))
        }
    }
    
    @ToolbarContentBuilder
    private var accountToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Account", systemImage: "person") {
                showMenu.toggle()
            }
        }
        .matchedTransitionSource(id: "Account", in: animation)
    }
}

#Preview {
    ContentView()
}

