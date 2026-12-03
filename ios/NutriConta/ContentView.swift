import SwiftUI
import PhotosUI
import Vision
import UIKit

struct FoodEstimate: Identifiable {
    let id = UUID()
    let name: String
    let caloriesPer100g: Double
    let confidence: Double
    var grams: Double = 150
    var calories: Double { caloriesPer100g * grams / 100 }
}

struct FoodMatch {
    let name: String
    let kcal: Double
    let terms: [String]
}

@MainActor
final class CalorieViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var estimates: [FoodEstimate] = []
    @Published var isAnalyzing = false
    @Published var message: String?
    @Published var dailyGoal = 2000.0

    private let foods: [FoodMatch] = [
        .init(name: "Banana", kcal: 89, terms: ["banana", "plantain"]),
        .init(name: "Maçã", kcal: 52, terms: ["apple"]),
        .init(name: "Laranja", kcal: 47, terms: ["orange"]),
        .init(name: "Morango", kcal: 32, terms: ["strawberry"]),
        .init(name: "Abacate", kcal: 160, terms: ["avocado"]),
        .init(name: "Arroz cozido", kcal: 130, terms: ["rice"]),
        .init(name: "Feijão cozido", kcal: 76, terms: ["bean", "beans"]),
        .init(name: "Frango", kcal: 165, terms: ["chicken", "drumstick"]),
        .init(name: "Ovo", kcal: 155, terms: ["egg"]),
        .init(name: "Pão", kcal: 265, terms: ["bread", "bagel", "french loaf"]),
        .init(name: "Pizza", kcal: 266, terms: ["pizza"]),
        .init(name: "Hambúrguer", kcal: 295, terms: [" cheeseburger", "hamburger"]),
        .init(name: "Batata frita", kcal: 312, terms: ["french fries"]),
        .init(name: "Salada", kcal: 25, terms: ["salad", "lettuce"]),
        .init(name: "Salmão", kcal: 208, terms: ["salmon"]),
        .init(name: "Macarrão cozido", kcal: 157, terms: ["pasta", "spaghetti"]),
        .init(name: "Queijo", kcal: 300, terms: ["cheese"])
    ]

    func analyze(_ image: UIImage) {
        selectedImage = image
        estimates = []
        isAnalyzing = true
        message = nil
        guard let cgImage = image.cgImage else {
            isAnalyzing = false
            message = "Não foi possível ler esta imagem. Tente outra foto."
            return
        }
        let request = VNClassifyImageRequest()
        request.imageCropAndScaleOption = .centerCrop
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try VNImageRequestHandler(cgImage: cgImage).perform([request])
                let observations = (request.results ?? []).prefix(20)
                let matches = self.matchFoods(observations.map { ($0.identifier.lowercased(), Double($0.confidence)) })
                DispatchQueue.main.async {
                    self.isAnalyzing = false
                    self.estimates = matches
                    if matches.isEmpty {
                        self.message = "Não identificamos um alimento com confiança nesta foto. Tente uma imagem mais próxima, bem iluminada e com o alimento visível."
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isAnalyzing = false
                    self.message = "Não foi possível analisar a foto. Tente novamente."
                }
            }
        }
    }

    nonisolated private func matchFoods(_ labels: [(String, Double)]) -> [FoodEstimate] {
        let catalog: [(String, Double, [String])] = [
            ("Banana", 89, ["banana", "plantain"]), ("Maçã", 52, ["apple"]),
            ("Laranja", 47, ["orange"]), ("Morango", 32, ["strawberry"]),
            ("Abacate", 160, ["avocado"]), ("Arroz cozido", 130, ["rice"]),
            ("Feijão cozido", 76, ["bean", "beans"]), ("Frango", 165, ["chicken", "drumstick"]),
            ("Ovo", 155, ["egg"]), ("Pão", 265, ["bread", "bagel", "french loaf"]),
            ("Pizza", 266, ["pizza"]), ("Hambúrguer", 295, ["cheeseburger", "hamburger"]),
            ("Batata frita", 312, ["french fries"]), ("Salada", 25, ["salad", "lettuce"]),
            ("Salmão", 208, ["salmon"]), ("Macarrão cozido", 157, ["pasta", "spaghetti"]),
            ("Queijo", 300, ["cheese"])
        ]
        var found: [FoodEstimate] = []
        for (label, confidence) in labels {
            if let food = catalog.first(where: { item in item.2.contains(where: { label.contains($0) }) }),
               !found.contains(where: { $0.name == food.0 }) {
                found.append(FoodEstimate(name: food.0, caloriesPer100g: food.1, confidence: confidence))
            }
        }
        return Array(found.prefix(4))
    }

    var total: Double { estimates.reduce(0) { $0 + $1.calories } }
    func updateGrams(_ value: Double, for id: UUID) {
        guard let index = estimates.firstIndex(where: { $0.id == id }) else { return }
        estimates[index].grams = max(1, min(2000, value))
    }
}

struct ContentView: View {
    @StateObject private var model = CalorieViewModel()
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showGoal = false
    @State private var goalText = "2000"

    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.97, blue: 0.94).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    goalCard
                    photoCard
                    if model.isAnalyzing { ProgressView("Analisando sua foto…").frame(maxWidth: .infinity).padding() }
                    if let message = model.message { Text(message).font(.subheadline).foregroundStyle(.secondary).padding().frame(maxWidth: .infinity, alignment: .leading).background(.white, in: RoundedRectangle(cornerRadius: 18)) }
                    if !model.estimates.isEmpty { resultsCard }
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 36)
            }
        }
        .preferredColorScheme(.light)
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    model.analyze(image)
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker { image in model.analyze(image) }.ignoresSafeArea()
        }
        .alert("Meta diária", isPresented: $showGoal) {
            TextField("Calorias", text: $goalText).keyboardType(.numberPad)
            Button("Salvar") { if let value = Double(goalText), value > 0 { model.dailyGoal = value } }
            Button("Cancelar", role: .cancel) {}
        } message: { Text("Defina sua meta diária de calorias.") }
    }

    private var header: some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: "leaf.fill").font(.title2).foregroundStyle(.white).frame(width: 42, height: 42).background(Color(red: 0.14, green: 0.39, blue: 0.27), in: RoundedRectangle(cornerRadius: 14))
                Text("nutriconta").font(.system(size: 22, weight: .bold, design: .rounded)).tracking(-0.7)
            }
            Spacer()
            Text(Date.now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)).capitalized)
                .font(.caption.weight(.medium)).foregroundStyle(.secondary)
        }
    }

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SEU DIÁRIO ALIMENTAR").font(.caption2.weight(.bold)).tracking(1.5).foregroundStyle(Color(red: 0.72, green: 0.86, blue: 0.55))
                    Text("Sua alimentação,
no seu ritmo.").font(.system(size: 29, weight: .bold, design: .rounded)).foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "camera.macro").font(.system(size: 43)).foregroundStyle(.white.opacity(0.85))
            }
            HStack(alignment: .firstTextBaseline) {
                Text("0").font(.system(size: 35, weight: .bold, design: .rounded))
                Text("kcal registradas").font(.subheadline).foregroundStyle(.white.opacity(0.75))
                Spacer()
                Button { goalText = String(Int(model.dailyGoal)); showGoal = true } label: {
                    Text("Meta: \(Int(model.dailyGoal))").font(.caption.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 8).background(.white.opacity(0.14), in: Capsule())
                }.foregroundStyle(.white)
            }
        }
        .padding(20).background(Color(red: 0.14, green: 0.39, blue: 0.27), in: RoundedRectangle(cornerRadius: 24))
    }

    private var photoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("O que tem no seu prato?").font(.title3.weight(.bold))
                Text("Fotografe sua refeição para identificar alimentos.").font(.subheadline).foregroundStyle(.secondary)
            }
            if let image = model.selectedImage {
                Image(uiImage: image).resizable().scaledToFill().frame(height: 190).frame(maxWidth: .infinity).clipped().clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                VStack(spacing: 9) {
                    Image(systemName: "viewfinder").font(.system(size: 35)).foregroundStyle(Color(red: 0.17, green: 0.43, blue: 0.29))
                    Text("Sua foto aparece aqui").font(.subheadline.weight(.semibold))
                    Text("Prefira fotos claras e de cima do prato").font(.caption).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity).frame(height: 145).background(Color(red: 0.94, green: 0.96, blue: 0.91), in: RoundedRectangle(cornerRadius: 16))
            }
            HStack(spacing: 10) {
                Button { showCamera = true } label: {
                    Label("Tirar foto", systemImage: "camera.fill").frame(maxWidth: .infinity).padding(.vertical, 14)
                }.buttonStyle(.borderedProminent).tint(Color(red: 0.14, green: 0.39, blue: 0.27))
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Galeria", systemImage: "photo.on.rectangle").frame(maxWidth: .infinity).padding(.vertical, 14)
                }.buttonStyle(.bordered).tint(Color(red: 0.14, green: 0.39, blue: 0.27))
            }
        }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private var resultsCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Alimentos identificados").font(.title3.weight(.bold))
                Spacer()
                Text("ESTIMATIVA").font(.caption2.weight(.bold)).tracking(1).foregroundStyle(.secondary)
            }
            Text("Confira os itens e ajuste a quantidade em gramas para melhorar o cálculo.")
                .font(.caption).foregroundStyle(.secondary)
            ForEach(model.estimates) { item in
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text(item.name).font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(Int(item.calories.rounded())) kcal").font(.subheadline.weight(.bold)).foregroundStyle(Color(red: 0.14, green: 0.39, blue: 0.27))
                    }
                    HStack {
                        Text("Porção").font(.caption).foregroundStyle(.secondary)
                        Slider(value: Binding(get: { item.grams }, set: { model.updateGrams($0, for: item.id) }), in: 20...500, step: 5).tint(Color(red: 0.14, green: 0.39, blue: 0.27))
                        Text("\(Int(item.grams)) g").font(.caption.monospacedDigit()).frame(width: 48, alignment: .trailing)
                    }
                    Text("Confiança da identificação: \(Int(item.confidence * 100))%").font(.caption2).foregroundStyle(.secondary)
                }
                Divider()
            }
            HStack {
                Text("Total estimado").font(.headline)
                Spacer()
                Text("\(Int(model.total.rounded())) kcal").font(.title2.bold()).foregroundStyle(Color(red: 0.14, green: 0.39, blue: 0.27))
            }
            Text("Estimativa visual baseada em reconhecimento de imagem e valores médios por 100 g. A porção precisa ser conferida pelo usuário; ingredientes e preparo podem alterar o resultado.")
                .font(.caption2).foregroundStyle(.secondary)
        }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 22))
    }

    private var footer: some View {
        Text("Seus dados e fotos são processados no dispositivo. As calorias são aproximadas e não substituem uma avaliação nutricional.")
            .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.horizontal, 12)
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onImage(image) }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}