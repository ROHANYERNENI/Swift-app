
import SwiftUI

struct ContentView: View {

    @State private var showMenu = false
    @Namespace private var animation
    @State private var percentage1: Double = 0
    @State private var searchText = ""
    @FocusState private var isSearchFocused: Bool
    
    @Namespace private var searchNamespace


    private let monsterDrinks = [
        "Monster Original",
        "Monster Ultra White",
        "Monster Mango Loco",
        "Monster Pipeline Punch",
        "Monster Ultra Paradise",
        "Monster Pacific Punch",
        "Monster Ultra Violet"
    ]

    private var filteredDrinks: [String] {
        guard !searchText.isEmpty else {
            return monsterDrinks
        }

        return monsterDrinks.filter {
            $0.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {

        TabView {

            // MARK: - HOME
            Tab("Home", systemImage: "house.fill") {

                NavigationStack {

                    GeometryReader { geometry in

                        ZStack {

                            Ring(
                                lineWidth: 50,
                                backgroundcolor: Color.gray.opacity(0.2),
                                forgroundcolor: Color.blue,
                                percentage: percentage1
                            )
                            .frame(width: 300, height: 300)
                            .position(
                                x: geometry.size.width / 2,
                                y: geometry.size.height / 2 - 100
                            )
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 1.5)) {
                                    percentage1 += 60
                                }
                            }
                        }
                        .frame(
                            width: geometry.size.width,
                            height: geometry.size.height
                        )
                    }

                    .toolbar(.hidden, for: .navigationBar)

                    .safeAreaInset(edge: .top, spacing: 0) {

                        HStack(alignment: .bottom) {

                            Text("Home")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Spacer()

                            accountButton
                        }
                        .padding(.horizontal)
                        .padding(.top, -10)
                        .padding(.bottom, 8)
                    }
                }
            }


            // MARK: - LIBRARY
            
            
            

            // MARK: - LIBRARY
            Tab("Library", systemImage: "rectangle.stack.fill") {

                NavigationStack {

                    VStack(spacing: 12) {

                        // MARK: - LIQUID GLASS SEARCH BAR
                        HStack(spacing: 10) {

                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundStyle(.secondary)

                                TextField("Search your drink", text: $searchText)
                                    .focused($isSearchFocused)
                                    .submitLabel(.search)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)

                                if !searchText.isEmpty {
                                    Button {
                                        searchText = ""
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.secondary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .glassEffect(.regular.interactive(), in: .capsule)

                            if isSearchFocused {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        searchText = ""
                                        isSearchFocused = false
                                    }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 15, weight: .semibold))
                                        .frame(width: 33, height: 33)
                                }
                                .buttonStyle(.glass)
                                .clipShape(Circle())
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .animation(.easeInOut(duration: 0.25), value: isSearchFocused)

                        // MARK: - MONSTER COLLECTION
                        List {
                            ForEach(filteredDrinks, id: \.self) { drink in
                                Text(drink)
                                    .padding(.vertical, 4)
                            }

                            if filteredDrinks.isEmpty {
                                ContentUnavailableView.search(text: searchText)
                                    .listRowSeparator(.hidden)
                            }
                        }
                        .listStyle(.plain)
                        .scrollDismissesKeyboard(.interactively)
                    }
                    .padding(.horizontal)
                    .toolbar(.hidden, for: .navigationBar)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        HStack(alignment: .bottom) {
                            Text("Library")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, -10)
                        .padding(.bottom, 8)
                    }

                }
            }


            // MARK: - FRIENDS
            Tab("Friends", systemImage: "person.2.fill") {

                NavigationStack {

                    List {

                    }

                    .toolbar(.hidden, for: .navigationBar)

                    .safeAreaInset(edge: .top, spacing: 0) {

                        HStack(alignment: .bottom) {

                            Text("Friends")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Spacer()

                            accountButton
                        }
                        .padding(.horizontal)
                        .padding(.top, -10)
                        .padding(.bottom, 8)
                    }
                }
            }

            Tab("Selector", systemImage: "shuffle") {

                NavigationStack {

                    List {

                    }

                    .toolbar(.hidden, for: .navigationBar)

                    .safeAreaInset(edge: .top, spacing: 0) {

                        HStack(alignment: .bottom) {

                            Text("Selector")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Spacer()

                            accountButton
                        }
                        .padding(.horizontal)
                        .padding(.top, -10)
                        .padding(.bottom, 8)
                    }
                }
            }


            // MARK: - ADD
            Tab("Add", systemImage: "plus", role: .prominent) {

                Text("Add")
            }
        }


        // MARK: - ACCOUNT SHEET
        .sheet(isPresented: $showMenu) {

            NavigationStack {
                Text("Account sheet")
                    .navigationTitle("Account")
            }
            .navigationTransition(
                .zoom(sourceID: "Account", in: animation)
            )
        }
    }


    // MARK: - CUSTOM PROFILE BUTTON
    private var accountButton: some View {

        Button {
            showMenu.toggle()
        } label: {

            Image(systemName: "person.fill")
                .font(.system(size: 16, weight: .medium))
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.glass)
        .clipShape(Circle())
        .matchedTransitionSource(id: "Account", in: animation)
    }
}

// MARK: - PREVIEW
#Preview {
    ContentView()
}
