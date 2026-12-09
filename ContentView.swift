//
//  ContentView.swift
//
//  Single-file (monolith) version of the app.
//  Everything lives here: the root view, the library data and screens, the
//  Add flow, the camera bridge and the shared header.
//
//  REQUIRED Info.plist KEY
//  -----------------------
//  NSCameraUsageDescription  ->  "Used to take photos of your drinks."
//  Without it the app crashes the first time the camera opens.
//  (PhotosPicker needs no permission key.)
//
//  WHERE DATA IS SAVED
//  -------------------
//  Photos are saved as JPEG files in Documents/LibraryPhotos. Photos, tried
//  drinks and reviews are listed in Documents/library.json.
//
//  FILE LAYOUT
//  -----------
//  1. ContentView        Root TabView: Home, Library, Selector, Search, Add (action tab)
//  2. Library data       Models (photos, tried drinks, reviews) and LibraryStore
//  3. Library screens    LibraryView, Photos page, Drink Collection page, review editor
//  4. PhotoPreviewSheet  Caption and save step after taking or picking a photo
//  5. CameraPicker       UIKit camera wrapped for SwiftUI
//  6. ScreenHeader       Large title row reused by every tab
//  7. Preview
//
//  NOTE: `Ring` is NOT defined here. It lives in its own file in your project.
//

import SwiftUI
import PhotosUI
import UIKit

// MARK: - 1. ROOT VIEW

struct ContentView: View {

    // MARK: State

    /// The tabs that can actually be selected.
    /// `.add` exists only so the Add tab has an identity. It is never stored as the
    /// current tab, see `tabSelection` below.
    private enum AppTab: Hashable {
        case home, library, selector, add, Search
    }

    /// What the user chose in the Add options sheet. The action runs AFTER the sheet
    /// has fully dismissed (see `runPendingAction`).
    private enum PendingAction {
        case camera
        case library
    }

    /// The tab currently on screen. Never `.add`.
    @State private var selectedTab: AppTab = .home

    /// Controls the account sheet.
    @State private var showMenu = false

    // Add flow state
    @State private var showPhotoOptions = false      // Take / Select / Cancel sheet
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var showPreview = false           // Shows the finished photo
    @State private var pendingAction: PendingAction?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImage: UIImage?

    /// False on the simulator and on devices without a camera.
    private let cameraAvailable = UIImagePickerController.isSourceTypeAvailable(.camera)

    /// Shared namespace for the zoom transition between the account button and the sheet.
    @Namespace private var animation

    /// Ring progress on the Home tab. Passed straight to your own Ring view.
    @State private var percentage1: Double = 0

    /// Library search text and focus state.
    @State private var searchText = ""
    @FocusState private var isSearchFocused: Bool

    /// The drink currently suggested by the Selector tab.
    @State private var selectedDrink: String?

    /// Photos, tried drinks and reviews. Shared with every tab through the
    /// environment (see `.environment(store)` below) and saved to disk automatically.
    @State private var store = LibraryStore()

    /// Names of the tried drinks, NEWEST FIRST. Used by the Selector tab.
    private var triedDrinks: [String] {
        store.tried.map(\.drink)
    }

    // MARK: Data

    /// Every drink in the collection. Each name must stay unique because
    /// the lists below use the name itself as the row identity.
    private let monsterDrinks = [
        "Monster Original",
        "Monster Lo-Carb",
        "Monster Zero Sugar",
        "Monster Absolutely Zero",
        "Monster Import",
        "Monster Assault",
        "Monster Mule",
        "Monster Gronk",
        "Monster Cuba-Lima",
        "Monster M-80",
        "Monster Heavy Metal",
        "Monster Unleaded",
        "Monster Dub Edition",
        "Monster Dub Edition Baller's Blend",
        "Monster Dub Edition Mad Dog",
        "Monster Hitman",
        "Monster BFC",
        "Monster Mega",
        "Monster Ubermonster",
        "Monster Nitrous Super Dry",
        "Monster Nitrous Killer-B",
        "Monster Nitrous Anti-Gravity",
        "Monster Nitrous Black Ice",
        "Monster Nitro Super Dry",
        "Monster Nitro Cosmic Peach",
        "Monster Nitro Blue Flash",
        "Monster Maxx Super Dry",
        "Monster Maxx Solaris",
        "Monster Maxx Eclipse",
        "Monster Maxx Mango Matic",
        "Monster Maxx Rad Red",
        "Monster Reserve White Pineapple",
        "Monster Reserve Watermelon",
        "Monster Reserve Orange Dreamsicle",
        "Monster Reserve Kiwi Strawberry",
        "Monster Reserve Peaches N' Creme",
        "Monster Electric Blue",
        "Monster Lando Norris",
        "Monster Ultra White",
        "Monster Ultra Red",
        "Monster Ultra Blue",
        "Monster Ultra Black",
        "Monster Ultra Violet",
        "Monster Ultra Sunrise",
        "Monster Ultra Citron",
        "Monster Ultra Paradise",
        "Monster Ultra Watermelon",
        "Monster Ultra Rosá",
        "Monster Ultra Fiesta",
        "Monster Ultra Fiesta Mango",
        "Monster Ultra Gold",
        "Monster Ultra Peachy Keen",
        "Monster Ultra Strawberry Dreams",
        "Monster Ultra Fantasy Ruby Red",
        "Monster Ultra Vice Guava",
        "Monster Ultra Blue Hawaiian",
        "Monster Ultra Wild Passion",
        "Monster Ultra Punk Punch",
        "Monster Ultra Red White Blue Razz",
        "Monster Mango Loco",
        "Monster Pipeline Punch",
        "Monster Pacific Punch",
        "Monster Khaos",
        "Monster Khaotic",
        "Monster Ripper",
        "Monster Mixxd",
        "Monster Mixxd Punch",
        "Monster Papillon",
        "Monster Monarch",
        "Monster Mariposa",
        "Monster Aussie Lemonade",
        "Monster Rio Punch",
        "Monster Bad Apple",
        "Monster Viking Berry",
        "Monster Voodoo Grape",
        "Monster Strawberry Lemonade",
        "Monster Mucho Loco",
        "Monster Lewis Hamilton 44",
        "Monster Lewis Hamilton Zero Sugar",
        "Monster The Doctor",
        "Monster Valentino Rossi VR46",
        "Monster Rehab Tea + Lemonade",
        "Monster Rehab Peach Tea",
        "Monster Rehab Raspberry Tea",
        "Monster Rehab Strawberry Lemonade",
        "Monster Rehab Watermelon",
        "Monster Rehab Wild Berry Tea",
        "Monster Rehab Green Tea",
        "Monster Rehab Rojo Tea",
        "Monster Rehab Pink Lemonade",
        "Monster Rehab Orangeade",
        "Monster Rehab Protean",
        "Monster Dragon Tea Green Tea",
        "Monster Dragon Tea White Tea",
        "Monster Dragon Tea Yerba Mate",
        "Monster Dragon Ice Tea Peach",
        "Monster Dragon Ice Tea Lemon",
        "Monster Java Mean Bean",
        "Monster Java Loca Moca",
        "Monster Java Salted Caramel",
        "Monster Java Irish Blend",
        "Monster Java Irish Crème",
        "Monster Java Kona Blend",
        "Monster Java Kona Cappuccino",
        "Monster Java Vanilla Light",
        "Monster Java Café Latte",
        "Monster Java Swiss Chocolate",
        "Monster Java French Vanilla",
        "Monster Java Oatmilk",
        "Monster Java Farmer's Oats",
        "Monster Java Cold Brew Sweet Black",
        "Monster Java Cold Brew Latte",
        "Monster Java Caffe Monster Vanilla",
        "Monster Java Caffe Monster Mocha",
        "Monster Java Caffe Monster Salted Caramel",
        "Monster Java Killer Brew",
        "Monster Java Dubai Chocolate",
        "Monster Espresso and Milk",
        "Monster Vanilla Espresso",
        "Monster Salted Caramel Espresso",
        "Monster Muscle Chocolate",
        "Monster Muscle Vanilla",
        "Monster Muscle Strawberry",
        "Monster Muscle Coffee",
        "Monster Muscle Banana",
        "Monster Hydro Blue Ice",
        "Monster Hydro Mean Green",
        "Monster Hydro Tropical Thunder",
        "Monster Hydro Melon Mania",
        "Monster Hydro Purple Passion",
        "Monster Hydro Zero Sugar",
        "Monster Hydro Manic Melon",
        "Monster Hydro Red Dawg",
        "Monster Hydro Blue Streak",
        "Monster Hydro Super Sport Blue Ice",
        "Monster Hydro Super Sport Red Dawg",
        "Monster Super Fuel Subzero",
        "Monster Super Fuel Watermelon",
        "Monster Super Fuel Blue Ice",
        "Monster Super Fuel Mean Green",
        "Monster Mutant Super Soda",
        "Monster Mutant Red Dawn",
        "Monster Mutant White Lightning",
        "Monster Tour Water Still",
        "Monster Tour Water Sparkling",
        "Monster The Beast Unleashed Mean Green",
        "Monster The Beast Unleashed White Haze",
        "Monster The Beast Unleashed Peach Perfect",
        "Monster The Beast Unleashed Scary Berries",
        "Monster Nasty Beast Hard Tea Original",
        "Monster Nasty Beast Hard Tea Peach",
        "Monster Nasty Beast Hard Tea Half & Half",
        "Monster Nasty Beast Hard Tea Green Tea"
    ]

    // MARK: Derived data

    /// Drinks matching the Library search text. Empty search returns everything.
    private var filteredDrinks: [String] {
        guard !searchText.isEmpty else { return monsterDrinks }
        return monsterDrinks.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    /// Drinks that are not yet in the tried list.
    private var untriedDrinks: [String] {
        let tried = Set(triedDrinks)          // Set makes the lookup fast
        return monsterDrinks.filter { !tried.contains($0) }
    }

    private var hasUntriedDrinks: Bool { !untriedDrinks.isEmpty }

    // MARK: Selector actions

    /// Picks a random untried drink.
    /// FIX: the old version could "pick another" and land on the same drink.
    /// The current suggestion is excluded from the pool.
    /// FIX: the old version animated here AND at the call site (nested animations).
    /// Animation now lives only inside these two functions.
    private func selectRandomDrink() {
        let pool = untriedDrinks.filter { $0 != selectedDrink }
        guard let next = pool.randomElement() else { return }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            selectedDrink = next
        }
    }

    /// Moves the current suggestion into the tried list (newest first).
    private func markSelectedAsTried() {
        guard let drink = selectedDrink else { return }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            store.markTried(drink)
            selectedDrink = nil
        }
    }

    // MARK: Tab selection

    /// Wraps `selectedTab` so the Add tab behaves like a button.
    ///
    /// Tapping Add never changes the selected tab. It only opens the options sheet,
    /// so it fires on EVERY tap, from any tab.
    ///
    /// Why: SwiftUI gives no callback when you tap a tab that is already selected,
    /// so "open the sheet whenever Add is pressed" is only reliable if Add never
    /// stays selected. The user stays on the tab they were on, and the sheet slides
    /// up over it.
    private var tabSelection: Binding<AppTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                if newTab == .add {
                    showPhotoOptions = true
                } else {
                    selectedTab = newTab
                }
            }
        )
    }

    // MARK: Body

    var body: some View {

        TabView(selection: tabSelection) {

            // MARK: HOME
            Tab("Home", systemImage: "house.fill", value: AppTab.home) {

                NavigationStack {

                    // FIX: the old GeometryReader + .position(...) with a hard-coded
                    // "minus 100" offset was fragile on different screen sizes.
                    // Spacers center the ring on any device.
                    VStack {
                        Spacer()

                        // Ring lives in its own file and is used exactly as before
                        // (same parameter labels, same tap behavior).
                        Ring(
                            lineWidth: 50,
                            backgroundcolor: Color.gray.opacity(0.2),
                            forgroundcolor: Color.blue,
                            percentage: percentage1
                        )
                        .frame(width: 300, height: 300)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 1.5)) {
                                percentage1 += 60
                            }
                        }

                        Spacer()
                        Spacer()
                        Spacer()
                        Spacer()// second spacer lifts the ring slightly above true center
                    }
                    .frame(maxWidth: .infinity)
                    .toolbar(.hidden, for: .navigationBar)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        ScreenHeader(title: "Home") { accountButton }
                    }
                }
            }

            // MARK: LIBRARY
            // Photos, Drink Collection, Memories and Reviews. See LibraryView below.
            Tab("Library", systemImage: "rectangle.stack.fill", value: AppTab.library) {
                LibraryView(drinks: monsterDrinks) { accountButton }
            }

            // MARK: SELECTOR
            Tab("Selector", systemImage: "shuffle", value: AppTab.selector) {

                NavigationStack {

                    ZStack {

                        // Background: history of tried drinks, newest first
                        if !triedDrinks.isEmpty {
                            ScrollView(showsIndicators: false) {
                                VStack(alignment: .leading, spacing: 0) {

                                    Text("RECENT SELECTIONS")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 18)
                                        .padding(.bottom, 8)

                                    // FIX: rows now use the drink name as identity
                                    // instead of the array offset, which breaks
                                    // animations and row reuse when the list changes.
                                    ForEach(triedDrinks, id: \.self) { drink in
                                        HStack(spacing: 14) {
                                            Image(systemName: "checkmark")
                                                .font(.body)
                                                .foregroundStyle(.secondary)

                                            Text(drink)
                                                .font(.body)
                                                .foregroundStyle(.primary.opacity(0.75))

                                            Spacer()
                                        }
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 14)
                                        // Long press a row to undo it
                                        .contextMenu {
                                            Button("Mark as not tried", role: .destructive) {
                                                withAnimation {
                                                    store.unmarkTried(drink)
                                                }
                                            }
                                        }

                                        // Divider between rows, none after the last one
                                        if drink != triedDrinks.last {
                                            Divider()
                                                .padding(.leading, 54)
                                        }
                                    }
                                }
                                // Space so rows scroll cleanly past the header and glass card
                                .padding(.top, 12)
                                .padding(.bottom, 320)
                            }
                        }

                        // Foreground: Liquid Glass card
                        VStack(spacing: 30) {

                            Spacer()

                            VStack(spacing: 16) {

                                // Icon fades out once a drink is suggested
                                if selectedDrink == nil {
                                    Image(systemName: "shuffle")
                                        .font(.system(size: 55))
                                        .foregroundStyle(.primary)
                                        .transition(.scale.combined(with: .opacity))
                                }

                                // Title morphs between prompt and suggested drink.
                                // FIX: .numericText() only animates numbers, so it did
                                // nothing for strings. .interpolate suits text changes.
                                Text(selectedDrink ?? (hasUntriedDrinks ? "What's Next?" : "Collection Complete"))
                                    .font(.system(size: 34, weight: .bold))
                                    .multilineTextAlignment(.center)
                                    .contentTransition(.interpolate)

                                // Subtitle fades out when a drink is suggested
                                if selectedDrink == nil {
                                    Text(hasUntriedDrinks
                                         ? "Decide your next Monster"
                                         : "You've tried every drink in the collection.")
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                        .transition(.opacity)
                                }

                                // Primary button: "Surprise Me" becomes "Select"
                                Button {
                                    withAnimation(.snappy) {
                                        if selectedDrink != nil {
                                            markSelectedAsTried()
                                        } else {
                                            selectRandomDrink()
                                        }
                                    }
                                } label: {
                                    Label(
                                        selectedDrink != nil ? "Select" : "Surprise Me",
                                        systemImage: selectedDrink != nil ? "checkmark" : "shuffle"
                                    )
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .foregroundStyle(selectedDrink != nil ? .white : Color(.systemBackground))
                                }
                                .buttonStyle(.glassProminent)
                                .tint(selectedDrink != nil ? .blue : .primary)
                                .disabled(selectedDrink == nil && !hasUntriedDrinks)

                                // Secondary button: same size as the primary one
                                if selectedDrink != nil {
                                    Button {
                                        withAnimation(.snappy) {
                                            selectRandomDrink()
                                        }
                                    } label: {
                                        Text("Pick Another")
                                            .fontWeight(.bold)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 8)
                                    }
                                    .buttonStyle(.glass)
                                    // Nothing else to pick when only one drink is left
                                    .disabled(untriedDrinks.count <= 1)
                                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                                }
                            }
                            .padding(28)
                            .frame(maxWidth: .infinity)
                            .glassEffect(
                                .regular.tint(Color(.systemBackground).opacity(0.65)),
                                in: .rect(cornerRadius: 59)
                            )
                            .padding(.horizontal)

                            Spacer()
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        ScreenHeader(title: "Selector") { accountButton }
                    }
                }
            }

            // MARK: Search
            Tab("Search", systemImage: "magnifyingglass", value: AppTab.Search) {

                NavigationStack {

                    VStack(spacing: 12) {

                        // Liquid Glass search bar
                        HStack(spacing: 10) {

                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundStyle(.secondary)

                                TextField("Search your drink", text: $searchText)
                                    .focused($isSearchFocused)
                                    .submitLabel(.search)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)

                                // Clear-text button, only shown when there is text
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

                            // Cancel button, only while the keyboard is up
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

                        // Drink list
                        List {
                            ForEach(filteredDrinks, id: \.self) { drink in
                                Text(drink)
                                    .padding(.vertical, 4)
                            }

                            // Shown when the search matches nothing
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
                        ScreenHeader(title: "Search")
                    }
                }
            }

            // MARK: ADD (action tab, never actually shown)
            Tab("Add", systemImage: "plus", value: AppTab.add, role: .prominent) {
                Color.clear
            }

        } // End TabView

        // MARK: Add flow presentations

        // 1. Options sheet. onDismiss runs the action the user picked.
        //    (Waiting for the dismissal avoids guessing a delay with asyncAfter.)
        .sheet(isPresented: $showPhotoOptions, onDismiss: runPendingAction) {
            photoOptionsSheet
        }

        // 2. Camera. When it closes with a photo, show the preview.
        .fullScreenCover(isPresented: $showCamera, onDismiss: {
            if selectedImage != nil { showPreview = true }
        }) {
            CameraPicker(selectedImage: $selectedImage, isPresented: $showCamera)
                .ignoresSafeArea()
                .preferredColorScheme(.dark)
        }

        // 3. Photo library
        .photosPicker(
            isPresented: $showLibrary,
            selection: $selectedPhoto,
            matching: .images
        )

        // Loads the picked photo. The task restarts whenever selectedPhoto changes.
        .task(id: selectedPhoto) {
            guard let item = selectedPhoto else { return }

            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                selectedImage = image
                showPreview = true
            }

            // Reset so picking the SAME photo again still triggers a change.
            selectedPhoto = nil
        }

        // 4. Preview of the photo that was just added
        .sheet(isPresented: $showPreview) {
            if let selectedImage {
                PhotoPreviewSheet(image: selectedImage)
            }
        }

        // MARK: Account sheet
        .sheet(isPresented: $showMenu) {
            NavigationStack {
                Text("Account sheet")
                    .navigationTitle("Account")
            }
            .navigationTransition(
                .zoom(sourceID: "Account", in: animation)
            )
        }

        // Makes the library store available to every tab and every sheet.
        // IMPORTANT: this must be the LAST modifier on the TabView. Environment
        // values only flow DOWN into views inside the modifier. Placed before the
        // .sheet modifiers, the sheets sit outside it and crash on launch with
        // "No Observable object of type LibraryStore found".
        .environment(store)
    } // End body

    // MARK: Add flow helpers

    /// Runs the action chosen in the options sheet, once the sheet is fully gone.
    private func runPendingAction() {
        // Clear the old photo so cancelling the camera cannot reopen a stale preview.
        selectedImage = nil

        switch pendingAction {
        case .camera:  showCamera = true
        case .library: showLibrary = true
        case nil:      break
        }
        pendingAction = nil
    }

    /// Bottom sheet with Take photo, Select photo, and Cancel.
    private var photoOptionsSheet: some View {

        VStack(spacing: 22) {

            // Grabber
            Capsule()
                .fill(.secondary.opacity(0.4))
                .frame(width: 38, height: 5)
                .padding(.top, 12)

            VStack(spacing: 7) {
                Text("Add picture")
                    .font(.title2.bold())

                Text("You can add pictures or take live photo")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {

                // Take photo
                Button {
                    pendingAction = .camera
                    showPhotoOptions = false
                } label: {
                    Label("Take photos", systemImage: "camera.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(.green, in: RoundedRectangle(cornerRadius: 30))
                        .foregroundStyle(.black)
                }
                .buttonStyle(.plain)
                .disabled(!cameraAvailable)
                .opacity(cameraAvailable ? 1 : 0.4)

                // Select from library
                Button {
                    pendingAction = .library
                    showPhotoOptions = false
                } label: {
                    Label("Select photos", systemImage: "photo.on.rectangle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 30))
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)

                // Cancel
                Button {
                    showPhotoOptions = false
                } label: {
                    Text("Cancel")
                        .font(.headline)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 30))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 12)
        .presentationDetents([.height(340)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(59)
    }

    // MARK: Account button

    /// Round glass profile button. Opens the account sheet with a zoom transition.
    private var accountButton: some View {
        Button {
            showMenu = true   // FIX: was toggle(), which could close the sheet by accident
        } label: {
            Image(systemName: "person.fill")
                .font(.system(size: 16, weight: .medium))
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.glass)
        .clipShape(Circle())
        .matchedTransitionSource(id: "Account", in: animation)
    }

} // End ContentView


// MARK: - 2. LIBRARY DATA

/// A photo the user added. The image file lives on disk, this is its metadata.
struct PhotoEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var fileName: String
    var caption: String
    var date: Date
}

/// A drink the user marked as tried.
struct TriedEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var drink: String
    var date: Date
}

/// The user's review of one drink. There is at most one review per drink.
struct Review: Identifiable, Codable, Hashable {
    var id = UUID()
    var drink: String
    var rating: Int          // 1 to 5
    var text: String
    var date: Date
}

/// One card in the Memories row (a photo) or the Tried row (a tried drink).
enum MemoryItem: Identifiable {
    case photo(PhotoEntry)
    case drink(TriedEntry)

    var id: String {
        switch self {
        case .photo(let photo): return "photo-\(photo.id)"
        case .drink(let entry): return "drink-\(entry.id)"
        }
    }

    var date: Date {
        switch self {
        case .photo(let photo): return photo.date
        case .drink(let entry): return entry.date
        }
    }
}

/// Wraps a drink name so it can drive `.sheet(item:)`.
struct ReviewTarget: Identifiable {
    let drink: String
    var id: String { drink }
}

extension String {
    /// "Monster Ultra Red" becomes "Ultra Red". Keeps cards and titles short.
    var withoutMonsterPrefix: String {
        hasPrefix("Monster ") ? String(dropFirst("Monster ".count)) : self
    }
}

extension UIImage {
    /// Shrinks big camera photos before saving so the app does not fill the phone.
    nonisolated func downscaled(maxDimension: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return self }

        let ratio = maxDimension / longest
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1   // pixel size equals point size
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

/// Reads and writes the photo files in the app's Documents folder.
enum PhotoDisk {

    nonisolated static var directory: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent("LibraryPhotos", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    /// Saves the image as a JPEG and returns the file name, or nil if it failed.
    nonisolated static func save(_ image: UIImage) -> String? {
        guard let data = image.downscaled(maxDimension: 2048).jpegData(compressionQuality: 0.85) else {
            return nil
        }
        let name = UUID().uuidString + ".jpg"
        do {
            try data.write(to: directory.appendingPathComponent(name), options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    nonisolated static func delete(_ fileName: String) {
        try? FileManager.default.removeItem(at: directory.appendingPathComponent(fileName))
    }

    /// Loads a photo already shrunk to `maxDimension`, so grids stay smooth.
    nonisolated static func loadImage(_ fileName: String, maxDimension: CGFloat) -> UIImage? {
        let path = directory.appendingPathComponent(fileName).path
        guard let image = UIImage(contentsOfFile: path) else { return nil }

        let longest = max(image.size.width, image.size.height)
        guard longest > maxDimension else { return image }

        let ratio = maxDimension / longest
        let target = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        return image.preparingThumbnail(of: target) ?? image
    }
}

/// Single source of truth for photos, tried drinks and reviews.
/// Saved to `library.json` in the Documents folder after every change.
/// Injected once in ContentView with `.environment(store)`.
@Observable
final class LibraryStore {

    var photos: [PhotoEntry] = []     // newest first
    var tried: [TriedEntry] = []      // newest first
    var reviews: [Review] = []        // newest first

    private struct Snapshot: Codable {
        var photos: [PhotoEntry]
        var tried: [TriedEntry]
        var reviews: [Review]
    }

    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("library.json")
    }

    init() {
        load()
        importLegacyTriedDrinks()
    }

    // MARK: Photos

    func addPhoto(_ image: UIImage, caption: String) {
        guard let fileName = PhotoDisk.save(image) else { return }
        let trimmed = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        photos.insert(PhotoEntry(fileName: fileName, caption: trimmed, date: .now), at: 0)
        save()
    }

    func deletePhoto(_ photo: PhotoEntry) {
        PhotoDisk.delete(photo.fileName)
        photos.removeAll { $0.id == photo.id }
        save()
    }

    // MARK: Tried drinks

    func isTried(_ drink: String) -> Bool {
        tried.contains { $0.drink == drink }
    }

    func markTried(_ drink: String) {
        guard !isTried(drink) else { return }
        tried.insert(TriedEntry(drink: drink, date: .now), at: 0)
        save()
    }

    func unmarkTried(_ drink: String) {
        tried.removeAll { $0.drink == drink }
        save()
    }

    // MARK: Reviews

    func review(for drink: String) -> Review? {
        reviews.first { $0.drink == drink }
    }

    /// Creates or replaces the review. Reviewing a drink also marks it as tried.
    func saveReview(drink: String, rating: Int, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        reviews.removeAll { $0.drink == drink }
        reviews.insert(Review(drink: drink, rating: rating, text: trimmed, date: .now), at: 0)
        markTried(drink)
        save()
    }

    func deleteReview(for drink: String) {
        reviews.removeAll { $0.drink == drink }
        save()
    }

    // MARK: Disk

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }
        photos = snapshot.photos
        tried = snapshot.tried
        reviews = snapshot.reviews
    }

    private func save() {
        let snapshot = Snapshot(photos: photos, tried: tried, reviews: reviews)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    /// One-time move of the old Selector history (a JSON string in UserDefaults)
    /// into this store, so nothing the user already tried is lost.
    private func importLegacyTriedDrinks() {
        let key = "triedDrinksJSON"
        guard let text = UserDefaults.standard.string(forKey: key),
              let data = text.data(using: .utf8),
              let names = try? JSONDecoder().decode([String].self, from: data)
        else { return }

        for (index, name) in names.enumerated() where !isTried(name) {
            // The old list was newest first, so older entries get older dates.
            tried.append(TriedEntry(drink: name, date: Date().addingTimeInterval(-Double(index))))
        }
        tried.sort { $0.date > $1.date }
        UserDefaults.standard.removeObject(forKey: key)
        save()
    }
}


// MARK: - 3. LIBRARY SCREENS

/// Where the Library tab can navigate to.
enum LibraryDestination: Hashable {
    case photos
    case collection
}

/// The Library tab. Top to bottom:
///  1. Two menu rows: Photos and Drink Collection
///  2. Memories: horizontal row of the user's photos (like Recently Played)
///  3. Tried: horizontal row of the drinks the user has tried
///  4. Reviews: every review the user wrote
struct LibraryView<Account: View>: View {

    /// The full drink catalog, passed in from ContentView.
    let drinks: [String]

    /// The round profile button, passed in so it keeps its zoom transition.
    @ViewBuilder var accountButton: () -> Account

    @Environment(LibraryStore.self) private var store
    @State private var reviewTarget: ReviewTarget?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    submenu
                    memoriesSection
                    triedSection
                    reviewsSection
                }
                .padding(.top, 12)
                .padding(.bottom, 120)    // room for the floating tab bar
            }
            .scrollIndicators(.hidden)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                ScreenHeader(title: "Library") { accountButton() }
            }
            // Pages the Library can push
            .navigationDestination(for: LibraryDestination.self) { destination in
                switch destination {
                case .photos:     PhotosGridView()
                case .collection: DrinkCollectionView(drinks: drinks)
                }
            }
            .navigationDestination(for: PhotoEntry.self) { photo in
                PhotoDetailView(photoID: photo.id)
            }
            .sheet(item: $reviewTarget) { target in
                ReviewEditorSheet(drink: target.drink)
            }
        }
    }

    // MARK: Submenu

    private var submenu: some View {
        VStack(spacing: 0) {
            NavigationLink(value: LibraryDestination.photos) {
                SubmenuRow(
                    title: "Photos",
                    icon: "photo.on.rectangle.angled",
                    color: .pink,
                    detail: "\(store.photos.count)"
                )
            }

            Divider().padding(.leading, 66)

            NavigationLink(value: LibraryDestination.collection) {
                SubmenuRow(
                    title: "Drink Collection",
                    icon: "bolt.fill",
                    color: .green,
                    detail: "\(store.tried.count) of \(drinks.count)"
                )
            }
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
        .padding(.horizontal)
    }

    // MARK: Memories (photos only)

    /// The user's photos, newest first, capped at 20.
    private var memories: [PhotoEntry] {
        Array(store.photos.prefix(20))
    }

    private var memoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Memories")

            if memories.isEmpty {
                Text("Photos you add will show up here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(memories) { photo in
                            // A photo card opens the photo.
                            NavigationLink(value: photo) {
                                MemoryCard(item: .photo(photo))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal)
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    // MARK: Tried (drinks)

    /// Drinks the user has tried, newest first, capped at 20.
    private var triedDrinks: [TriedEntry] {
        Array(store.tried.prefix(20))
    }

    private var triedSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Tried")

            if triedDrinks.isEmpty {
                Text("Drinks you mark as tried will show up here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(triedDrinks) { entry in
                            // A drink card opens that drink's review.
                            Button {
                                reviewTarget = ReviewTarget(drink: entry.drink)
                            } label: {
                                MemoryCard(item: .drink(entry))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal)
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    // MARK: Reviews

    private var reviewsSection: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Reviews")

            if store.reviews.isEmpty {
                Text("Open your Drink Collection and tap a drink to write your first review.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(store.reviews) { review in
                        Button {
                            reviewTarget = ReviewTarget(drink: review.drink)
                        } label: {
                            ReviewRow(review: review)
                        }
                        .buttonStyle(.plain)

                        if review.id != store.reviews.last?.id {
                            Divider().padding(.leading, 16)
                        }
                    }
                }
                .glassEffect(.regular, in: .rect(cornerRadius: 24))
                .padding(.horizontal)
            }
        }
    }
}

// MARK: Library building blocks

/// Bold section title ("Memories", "Reviews").
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.title2.bold())
            .padding(.horizontal)
    }
}

/// One row of the Photos / Drink Collection menu.
struct SubmenuRow: View {
    let title: String
    let icon: String
    let color: Color
    let detail: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            Text(title)
                .font(.body.weight(.medium))

            Spacer()

            Text(detail)
                .foregroundStyle(.secondary)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

/// Square artwork with a title and subtitle underneath, like an Apple Music card.
struct MemoryCard: View {
    let item: MemoryItem
    private let size: CGFloat = 160

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            art
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: size, alignment: .leading)
        }
    }

    @ViewBuilder
    private var art: some View {
        switch item {
        case .photo(let photo): StoredImage(fileName: photo.fileName, maxDimension: 400)
        case .drink(let entry): DrinkArt(name: entry.drink)
        }
    }

    private var title: String {
        switch item {
        case .photo(let photo): return photo.caption.isEmpty ? "Photo" : photo.caption
        case .drink(let entry): return entry.drink.withoutMonsterPrefix
        }
    }

    private var subtitle: String {
        let when = item.date.formatted(.relative(presentation: .named))
        switch item {
        case .photo: return "Photo, \(when)"
        case .drink: return "Tried, \(when)"
        }
    }
}

/// Colored artwork for a drink with no photo. The color comes from the name,
/// so each drink always gets the same one.
struct DrinkArt: View {
    let name: String

    /// Stable 0 to 1 value. (Swift's `hashValue` changes every launch, so it is not used.)
    private var hue: Double {
        let total = name.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) % 360 }
        return Double(total) / 360
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hue: hue, saturation: 0.65, brightness: 0.95),
                    Color(hue: (hue + 0.12).truncatingRemainder(dividingBy: 1), saturation: 0.85, brightness: 0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "bolt.fill")
                .font(.system(size: 54, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

/// One review in the Reviews list.
struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            HStack {
                Text(review.drink.withoutMonsterPrefix)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                Text(review.date.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            StarsView(rating: review.rating, size: 12)

            if !review.text.isEmpty {
                Text(review.text)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Read-only row of five stars.
struct StarsView: View {
    let rating: Int
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(.yellow)
            }
        }
    }
}

/// Loads a saved photo off the main thread, already shrunk, and fills its frame.
struct StoredImage: View {
    let fileName: String
    var maxDimension: CGFloat = 400
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?

    var body: some View {
        // The color sets the size (it fills whatever the parent offers) and the
        // image sits on top, so a photo can never push its parent bigger.
        (image == nil ? Color.secondary.opacity(0.15) : Color.clear)
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                }
            }
            .clipped()
            .task(id: fileName) {
                let name = fileName
                let limit = maxDimension
                image = await Task.detached(priority: .userInitiated) {
                    PhotoDisk.loadImage(name, maxDimension: limit)
                }.value
            }
    }
}

// MARK: Photos page

/// Every photo the user added, in a grid. Tap one to open it.
struct PhotosGridView: View {

    @Environment(LibraryStore.self) private var store
    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 3)]

    var body: some View {
        Group {
            if store.photos.isEmpty {
                ContentUnavailableView(
                    "No photos yet",
                    systemImage: "photo.on.rectangle",
                    description: Text("Photos you add with the Add tab will appear here.")
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 3) {
                        ForEach(store.photos) { photo in
                            NavigationLink(value: photo) {
                                StoredImage(fileName: photo.fileName, maxDimension: 400)
                                    .aspectRatio(1, contentMode: .fit)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .navigationTitle("Photos")
        .navigationBarTitleDisplayMode(.large)
    }
}

/// One photo, large, with its caption, date and a delete button.
struct PhotoDetailView: View {

    let photoID: UUID

    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmDelete = false

    private var photo: PhotoEntry? {
        store.photos.first { $0.id == photoID }
    }

    var body: some View {
        Group {
            if let photo {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {

                        StoredImage(fileName: photo.fileName, maxDimension: 1600, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .frame(height: 420)

                        if !photo.caption.isEmpty {
                            Text(photo.caption)
                                .font(.title3.weight(.semibold))
                        }

                        Text(photo.date.formatted(date: .long, time: .shortened))
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Photo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .confirmationDialog("Delete this photo?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let photo { store.deletePhoto(photo) }
                dismiss()
            }
        }
    }
}

// MARK: Drink Collection page

/// The whole catalog. Filter by tried or not tried, search, and tap a drink to review it.
struct DrinkCollectionView: View {

    let drinks: [String]

    @Environment(LibraryStore.self) private var store
    @State private var filter: Filter = .all
    @State private var searchText = ""
    @State private var reviewTarget: ReviewTarget?

    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case tried = "Tried"
        case notTried = "Not tried"
        var id: String { rawValue }
    }

    private func matchesFilter(_ drink: String) -> Bool {
        switch filter {
        case .all:      return true
        case .tried:    return store.isTried(drink)
        case .notTried: return !store.isTried(drink)
        }
    }

    private var visibleDrinks: [String] {
        drinks.filter { drink in
            matchesFilter(drink) &&
            (searchText.isEmpty || drink.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        List {
            Picker("Filter", selection: $filter) {
                ForEach(Filter.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .listRowSeparator(.hidden)

            ForEach(visibleDrinks, id: \.self) { drink in
                Button {
                    reviewTarget = ReviewTarget(drink: drink)
                } label: {
                    row(for: drink)
                }
                .buttonStyle(.plain)
                .swipeActions {
                    if store.isTried(drink) {
                        Button("Not tried") { store.unmarkTried(drink) }
                            .tint(.orange)
                    } else {
                        Button("Tried") { store.markTried(drink) }
                            .tint(.green)
                    }
                }
            }

            if visibleDrinks.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .navigationTitle("Drink Collection")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText)
        .sheet(item: $reviewTarget) { target in
            ReviewEditorSheet(drink: target.drink)
        }
    }

    private func row(for drink: String) -> some View {
        let isTried = store.isTried(drink)

        return HStack(spacing: 12) {
            Image(systemName: isTried ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isTried ? Color.green : Color.secondary)

            Text(drink)

            Spacer()

            if let review = store.review(for: drink) {
                StarsView(rating: review.rating, size: 11)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

// MARK: Review editor

/// Write, change or delete the review for one drink.
/// Saving a review also marks the drink as tried.
struct ReviewEditorSheet: View {

    let drink: String

    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var rating = 0
    @State private var text = ""
    @State private var didLoad = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Rating") {
                    starPicker
                        .frame(maxWidth: .infinity)
                }

                Section("Your review") {
                    TextEditor(text: $text)
                        .frame(minHeight: 120)
                }

                if store.review(for: drink) != nil {
                    Section {
                        Button("Delete review", role: .destructive) {
                            store.deleteReview(for: drink)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(drink.withoutMonsterPrefix)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.saveReview(drink: drink, rating: rating, text: text)
                        dismiss()
                    }
                    .disabled(rating == 0)   // a review needs at least one star
                }
            }
            .onAppear {
                // Load the existing review once, so editing keeps the old text.
                guard !didLoad else { return }
                didLoad = true
                if let existing = store.review(for: drink) {
                    rating = existing.rating
                    text = existing.text
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Five tappable stars. Tapping the current rating again clears it.
    private var starPicker: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { index in
                Button {
                    rating = (rating == index) ? 0 : index
                } label: {
                    Image(systemName: index <= rating ? "star.fill" : "star")
                        .font(.system(size: 30))
                        .foregroundStyle(.yellow)
                }
                .buttonStyle(.plain)
            }
        }
    }
}


// MARK: - 4. PHOTO PREVIEW

/// Shows the photo the user just took or picked, with an optional caption.
/// Save adds it to the Library (Photos page and Memories row).
struct PhotoPreviewSheet: View {

    let image: UIImage

    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var caption = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 24))

                    TextField("Add a caption (optional)", text: $caption, axis: .vertical)
                        .padding(14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
                .padding()
            }
            .navigationTitle("New photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Discard") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.addPhoto(image, caption: caption)
                        dismiss()
                    }
                }
            }
        }
    }
}


// MARK: - 5. CAMERA BRIDGE

/// Wraps UIKit's camera so SwiftUI can present it.
///
/// FIX: the old version dismissed through `@Environment(\.dismiss)` stored on a
/// copy of the struct inside the coordinator. That copy can go stale. A Binding
/// to the presentation flag always points at the live value.
struct CameraPicker: UIViewControllerRepresentable {

    /// Receives the captured photo.
    @Binding var selectedImage: UIImage?

    /// The flag that presents this view. Set to false to close the camera.
    @Binding var isPresented: Bool

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.cameraDevice = .rear
        picker.showsCameraControls = true
        picker.delegate = context.coordinator
        picker.view.backgroundColor = .black
        picker.modalPresentationStyle = .fullScreen
        return picker
    }

    /// Nothing to update, the picker manages itself.
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) { }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    /// Receives camera events from UIKit and forwards them to SwiftUI.
    final class Coordinator: NSObject,
                             UIImagePickerControllerDelegate,
                             UINavigationControllerDelegate {

        private let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        /// The user took a photo.
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.isPresented = false
        }

        /// The user tapped Cancel in the camera.
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.isPresented = false
        }
    }
}


// MARK: - 6. SHARED HEADER

/// Large bold title row used at the top of every tab.
///
/// FIX: the same HStack with the same magic paddings was copy-pasted four times.
/// Now there is one place to change the look.
/// Pass a trailing view (for example the account button), or none.
struct ScreenHeader<Trailing: View>: View {

    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .bottom) {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)

            Spacer()

            trailing()
        }
        .padding(.horizontal)
        .padding(.top, -10)
        .padding(.bottom, 8)
    }
}

/// Lets you write `ScreenHeader(title: "Library")` with no trailing content.
extension ScreenHeader where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = { EmptyView() }
    }
}


// MARK: - 7. PREVIEW

#Preview {
    ContentView()
}
