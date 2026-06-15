import SwiftUI

struct EmployeeImageView: View {

    let fileName: String

    var size: CGFloat = 60

    var body: some View {

        let url =
            FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask
            )[0]
            .appendingPathComponent(fileName)

        if let data = try? Data(contentsOf: url),
           let uiImage = UIImage(data: data) {

            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(
                    width: size,
                    height: size
                )
                .clipShape(Circle())
                .rotationEffect(.degrees(180))

        } else {

            Circle()
                .fill(Color.gray)
                .frame(
                    width: size,
                    height: size
                )
                .rotationEffect(.degrees(180))
        }
    }
}
