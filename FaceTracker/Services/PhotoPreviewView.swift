import SwiftUI

struct PhotoPreviewView: View {

    let image: CGImage?

    let onUse: () -> Void

    @Environment(\.dismiss)
    private var dismiss

    var body: some View {

        NavigationStack {

            VStack {

                if let image {

                    Image(
                        image,
                        scale: 1,
                        label: Text("")
                    )
                    .resizable()
                    .scaledToFit()
                    .rotationEffect(.degrees(180))
                }

                Spacer()

                HStack {

                    Button("Переснять") {

                        dismiss()
                    }

                    Spacer()

                    Button("Использовать фото") {

                        onUse()
                    }
                }
                .padding()
            }
            .navigationTitle(
                "Фото сотрудника"
            )
        }
    }
}
