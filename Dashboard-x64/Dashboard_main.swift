import SwiftUI

struct DashboardMainView: View {
    var body: some View {
        ZStack {
            // あの「ドットメッシュ」背景
            DashboardBackgroundView()
            
            // ウィジェットを配置（ドラッグ可能にする前段階としてVStack/HStackで）
            VStack {
                VStack {
                    HStack(spacing: 40) {
                        TileGameWidget()
                        // 他のウィジェット
                    }
                }
                .fixedSize()
            }
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

struct DashboardBackgroundView: View {
    let dotSize: CGFloat = 5.0
    let spacing: CGFloat = 24.0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(white: 0.1) // 背景の黒
                
                // ドットを敷き詰める（Canvasの代わりにPathを使用）
                Path { path in
                    for x in stride(from: 0, to: geometry.size.width, by: spacing) {
                        for y in stride(from: 0, to: geometry.size.height, by: spacing) {
                            path.addEllipse(in: CGRect(x: x, y: y, width: dotSize, height: dotSize))
                        }
                    }
                }
                .fill(Color(white: 0.2)) // ドットの色
            }
        }
        .ignoresSafeArea()
    }
}

struct WidgetContainer<Content: View>: View {
    let title: String
    let content: Content

    // @ViewBuilderを使うと、中身を自由に記述できるようになります
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
            VStack(spacing: 5) { // タイトルと中身の隙間を少し詰めた
                Text(title)
                    .font(.system(size: 11, weight: .bold)) // 文字も小さめ
                    .foregroundColor(.white.opacity(0.8))
                    
                content
            }
            .padding(7)
            // ここを修正！opacityをなくすか、高くする
            .background(Color.black.opacity(0.95)) // ほぼ不透明な黒 (Tiger/Leopard風)
            // もしMojave以降のダークモードのベゼル感ならこれくらい
            // .background(Color(red: 0.15, green: 0.15, blue: 0.15))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}
