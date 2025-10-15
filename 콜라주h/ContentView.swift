import SwiftUI
import PhotosUI
import UIKit
import CoreGraphics

struct ContentView: View {
    @State private var selectedImages: [UIImage] = []
    @State private var showPhotoPicker = false
    @State private var selectedLayout: Int? = nil

    var body: some View {
        VStack(spacing: 20) {
            Text("내 사진 콜라주")
                .font(.title)
                .bold()

            // ✅ 실제 레이아웃 이미지 썸네일 표시
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(1...5, id: \.self) { layout in
                        Button(action: { selectedLayout = layout }) {
                            Image("layout\(layout)") // Assets의 layout1~layout5 사용
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(selectedLayout == layout ? Color.blue : Color.clear, lineWidth: 3)
                                )
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal)
            }

            // ✅ 선택된 레이아웃 미리보기
            if let layout = selectedLayout {
                CollageLayoutView(images: selectedImages, layoutType: layout)
                    .frame(width: 350, height: 350)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
            } else {
                Text("레이아웃을 먼저 선택하세요.")
                    .foregroundColor(.gray)
                    .frame(width: 350, height: 350)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
            }

            // ✅ 사진 불러오기 버튼
            Button("사진 불러오기") {
                showPhotoPicker = true
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedLayout == nil)
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPickerView(selectedImages: $selectedImages)
            }
        }
        .padding()
    }
}

// MARK: - 콜라주 레이아웃 구성
struct CollageLayoutView: View {
    let images: [UIImage]
    let layoutType: Int

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            switch layoutType {
            case 1:
                if images.count > 0 {
                    Image(uiImage: images[0])
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()
                }

            case 2:
                HStack(spacing: 2) {
                    ForEach(0..<2, id: \.self) { i in
                        if i < images.count {
                            Image(uiImage: images[i])
                                .resizable()
                                .scaledToFill()
                                .frame(width: w/2 - 1, height: h)
                                .clipped()
                        }
                    }
                }

            case 3:
                VStack(spacing: 2) {
                    if images.count > 0 {
                        Image(uiImage: images[0])
                            .resizable()
                            .scaledToFill()
                            .frame(width: w, height: h * 0.5 - 1)
                            .clipped()
                    }
                    HStack(spacing: 2) {
                        ForEach(1..<3, id: \.self) { i in
                            if i < images.count {
                                Image(uiImage: images[i])
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: w/2 - 1, height: h * 0.5 - 1)
                                    .clipped()
                            }
                        }
                    }
                }

            case 4:
                VStack(spacing: 2) {
                    ForEach(0..<2, id: \.self) { row in
                        HStack(spacing: 2) {
                            ForEach(0..<2, id: \.self) { col in
                                let index = row * 2 + col
                                if index < images.count {
                                    Image(uiImage: images[index])
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: w/2 - 1, height: h/2 - 1)
                                        .clipped()
                                }
                            }
                        }
                    }
                }

            case 5:
                ZStack {
                    ForEach(0..<min(images.count, 5), id: \.self) { i in
                        let angle = Double(i) * (360.0 / 5.0)
                        let radius = w * 0.25
                        Image(uiImage: images[i])
                            .resizable()
                            .scaledToFill()
                            .frame(width: w/3, height: h/3)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .offset(x: CGFloat(cos(angle * .pi/180)) * radius,
                                    y: CGFloat(sin(angle * .pi/180)) * radius)
                    }
                }

            default:
                EmptyView()
            }
        }
    }
}

// MARK: - 사진 불러오기
struct PhotoPickerView: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.selectionLimit = 5
        config.filter = .images

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var parent: PhotoPickerView

        init(_ parent: PhotoPickerView) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)

            parent.selectedImages.removeAll()

            for result in results {
                if result.itemProvider.canLoadObject(ofClass: UIImage.self) {
                    result.itemProvider.loadObject(ofClass: UIImage.self) { image, _ in
                        if let uiImage = image as? UIImage {
                            DispatchQueue.main.async {
                                self.parent.selectedImages.append(uiImage)
                            }
                        }
                    }
                }
            }
        }
    }
}
