
import SwiftUI
import PhotosUI
import UIKit
struct ContentView: View {

    @State private var showMenu = false
    @Namespace private var animation
    @State private var percentage1: Double = 0
    @State private var searchText = ""
    @FocusState private var isSearchFocused: Bool
    @State private var triedDrinks: Set<String> = []
    @State private var selectedDrink: String?
    

    
    struct AddPhotoView: View {

        @State private var showPhotoOptions = false
        @State private var showCamera = false

        @State private var selectedPhoto: PhotosPickerItem?
        @State private var selectedImage: UIImage?

        var body: some View {

            NavigationStack {

                ZStack {

                    // EMPTY COLLECTION OR SELECTED PHOTO
                    if let selectedImage {

                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 400)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 24)
                            )
                            .padding()

                    } else {

                        ContentUnavailableView(
                            "No collection",
                            systemImage: "photo.on.rectangle",
                            description: Text("Your added photos will appear here.")
                        )
                    }
                }
                .toolbar(.hidden, for: .navigationBar)

                // HEADER
                .safeAreaInset(edge: .top, spacing: 0) {
                    HStack {
                        Text("Add")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, -10)
                    .padding(.bottom, 8)
                }

                // PHOTO OPTIONS SHEET
                .sheet(isPresented: $showPhotoOptions) {

                    VStack(spacing: 22) {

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

                            // TAKE PHOTO
                            Button {
                                showPhotoOptions = false

                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                        showCamera = true
                                    }
                                }
                            } label: {
                                Label("Take photos", systemImage: "camera.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        .green,
                                        in: RoundedRectangle(cornerRadius: 30)
                                    )
                                    .foregroundStyle(.black)
                            }
                            .buttonStyle(.plain)

                            // SELECT PHOTO
                            PhotosPicker(
                                selection: $selectedPhoto,
                                matching: .images
                            ) {
                                Label("Select photos", systemImage: "photo.on.rectangle")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        .ultraThickMaterial,
                                        in: RoundedRectangle(cornerRadius: 30)
                                    )
                                    .foregroundStyle(.primary)
                            }
                            .buttonStyle(.plain)
                            .onChange(of: selectedPhoto) { _, newItem in
                                guard let newItem else { return }

                                Task {
                                    if let data = try? await newItem.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        selectedImage = image
                                    }
                                }

                                showPhotoOptions = false
                            }

                            // CANCEL
                            Button {
                                showPhotoOptions = false
                            } label: {
                                Text("Cancel")
                                    .font(.headline)
                                    .foregroundStyle(.red)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(
                                        .ultraThickMaterial,
                                        in: RoundedRectangle(cornerRadius: 30)
                                    )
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

                // CAMERA
                .fullScreenCover(isPresented: $showCamera) {
                    CameraPicker(selectedImage: $selectedImage)
                        .ignoresSafeArea()
                        .preferredColorScheme(.dark)
                }

                // OPEN SHEET WHEN ADD TAB BECOMES ACTIVE
                .onAppear {
                    showPhotoOptions = true
                }
            }
        }
    }


    // MARK: - CAMERA PICKER

    
    struct CameraPicker: UIViewControllerRepresentable {

        @Binding var selectedImage: UIImage?
        @Environment(\.dismiss) private var dismiss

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

        func updateUIViewController(
            _ uiViewController: UIImagePickerController,
            context: Context
        ) { }

        func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }

        class Coordinator: NSObject,
                          UIImagePickerControllerDelegate,
                          UINavigationControllerDelegate {

            let parent: CameraPicker

            init(_ parent: CameraPicker) {
                self.parent = parent
            }

            func imagePickerController(
                _ picker: UIImagePickerController,
                didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
            ) {
                if let image = info[.originalImage] as? UIImage {
                    parent.selectedImage = image
                }

                parent.dismiss()
            }

            func imagePickerControllerDidCancel(
                _ picker: UIImagePickerController
            ) {
                parent.dismiss()
            }
        }
    }


    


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


    private var filteredDrinks: [String] {
        guard !searchText.isEmpty else {
            return monsterDrinks
        }

        return monsterDrinks.filter {
            $0.localizedCaseInsensitiveContains(searchText)
        }
    }
    private var untriedDrinks: [String] {
        monsterDrinks.filter { !triedDrinks.contains($0) }
    }

    private var hasUntriedDrinks: Bool {
        !untriedDrinks.isEmpty
    }
    private func selectRandomDrink() {
        guard !untriedDrinks.isEmpty else {
            selectedDrink = nil
            return
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            selectedDrink = untriedDrinks.randomElement()
        }
    }

    private func markSelectedAsTried() {
        guard let drink = selectedDrink else { return }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            triedDrinks.insert(drink)
            selectedDrink = nil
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
            
            Tab("Selector", systemImage: "shuffle") {
                NavigationStack {
                    ZStack {
                        // MARK: - GOOGLE SEARCH HISTORY STYLE BACKGROUND LIST
                        if !triedDrinks.isEmpty {
                            ScrollView(showsIndicators: false) {
                                VStack(alignment: .leading, spacing: 0) {
                                    Text("RECENT SELECTIONS")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 18)
                                        .padding(.bottom, 8)
                                    
                                    ForEach(Array(triedDrinks.reversed().enumerated()), id: \.offset) { index, drink in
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
                                        
                                        if index < triedDrinks.count - 1 {
                                            Divider()
                                                .padding(.leading, 54)
                                        }
                                    }
                                }
                                // Top & bottom padding so rows scroll cleanly past the header and glass card
                                .padding(.top, 12)
                                .padding(.bottom, 320)
                            }
                        }
                        
                        // MARK: - FOREGROUND UNIFIED LIQUID GLASS CARD
                        VStack(spacing: 30) {
                            
                            Spacer()
                            
                            VStack(spacing: 16) {
                                
                                if selectedDrink == nil {
                                    Image(systemName: "shuffle")
                                        .font(.system(size: 55))
                                        .foregroundStyle(.primary)
                                        .transition(.scale.combined(with: .opacity))
                                }
                                
                                // 1. Unified Title: Morphs from "What's Next?" into selectedDrink
                                Text(selectedDrink ?? (hasUntriedDrinks ? "What's Next?" : "Collection Complete"))
                                    .font(.system(size: 34, weight: .bold))
                                    .multilineTextAlignment(.center)
                                    .contentTransition(.numericText())
                                
                                // Subtitle (fades out when a drink is selected)
                                if selectedDrink == nil {
                                    Text(hasUntriedDrinks
                                         ? "Decide your next Monster"
                                         : "You've tried every drink in the collection.")
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .transition(.opacity)
                                }
                                
                                // 2. Unified Primary Button: Morphs from "Surprise Me" into "Select"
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
                                    .contentTransition(.numericText())
                                }
                                .buttonStyle(.glassProminent)
                                .tint(selectedDrink != nil ? .blue : .primary)
                                .disabled(selectedDrink == nil && !hasUntriedDrinks)
                                
                                // 3. Secondary Button: Exact same size as the Select button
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
                AddPhotoView()
            }

        } // End TabView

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

    } // End body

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

} // End ContentView

// MARK: - PREVIEW

#Preview {
    ContentView()
}
