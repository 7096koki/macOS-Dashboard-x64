import SwiftUI

struct TileGameWidget: View {
    @State private var tiles = (1...15).map { $0 } + [0]
    // タイル1枚のサイズを 44 に
    let tileSize: CGFloat = 44
    let spacing: CGFloat = 2

    // columns も連動させる
    let columns = Array(repeating: GridItem(.fixed(44), spacing: 2), count: 4)
    
    var body: some View {
        WidgetContainer(title: "Tile Game") {
            // ---- ここからが新しいZStackの追加！ ----
            ZStack {
                // これが「額縁」の背景色（タイル部分の背景色として機能）
                Color(white: 0.05) // 少し暗めのグレーで引き締める
                
                LazyVGrid(columns: columns, spacing: spacing) { // spacingは2で大丈夫
                    ForEach(tiles.indices, id: \.self) { index in
                        let tileNumber = tiles[index]
                        
                        if tileNumber != 0 {
                            TileGameView(number: tileNumber)
                                .onTapGesture { moveTile(at: index) }
                        } else {
                            Color.black.opacity(0.3)
                                .frame(width: tileSize, height: tileSize) // tileSizeを適用
                                .cornerRadius(2)
                        }
                    }
                }
                .padding(spacing) // LazyVGrid全体に外枠との隙間（spacingと同じ2pxが自然）
                
            } // 新しいZStackはここまで
            .cornerRadius(6) // 額縁自体の角丸
            // 額縁のボーダーライン（内側の線）
            .overlay(
                RoundedRectangle(cornerRadius: 6) // 角丸も合わせる
                    .stroke(Color.white.opacity(0.1), lineWidth: 1) // 細い白い線
            )
            // 額縁の影（少し浮き上がって見えるように）
            .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
            // ---- 新しいZStackの追加はここまで！ ----
        }
        .onAppear {
            shuffleTiles()
        }
    }
    
    // shuffleTiles関数を追加
    func shuffleTiles() {
        // 100回くらいランダムに動かす（解ける状態を維持するため）
        for _ in 0..<100 {
            let emptyIndex = tiles.firstIndex(of: 0)!
            let row = emptyIndex / 4
            let col = emptyIndex % 4
            
            // 隣接するタイルのインデックス候補
            var neighbors: [Int] = []
            if row > 0 { neighbors.append(emptyIndex - 4) } // 上
            if row < 3 { neighbors.append(emptyIndex + 4) } // 下
            if col > 0 { neighbors.append(emptyIndex - 1) } // 左
            if col < 3 { neighbors.append(emptyIndex + 1) } // 右
            
            if let randomIndex = neighbors.randomElement() {
                tiles.swapAt(emptyIndex, randomIndex)
            }
        }
    }
    
    // moveTile関数のロジックはそのまま
    func moveTile(at index: Int) {
        if let emptyIndex = tiles.firstIndex(of: 0) {
            let row = index / 4
            let col = index % 4
            let emptyRow = emptyIndex / 4
            let emptyCol = emptyIndex % 4
            
            if abs(row - emptyRow) + abs(col - emptyCol) == 1 {
                // バウンドさせず、シュパッと高速で滑らせる
                withAnimation(.easeOut(duration: 0.12)) {
                    tiles.swapAt(index, emptyIndex)
                }
            }
        }
    }
}

struct TileGameView: View {
    let number: Int
    let tileSize: CGFloat = 44 // ここを合わせる
    let imageName: String = "BigSur"
    
    var body: some View {
        let originalRow = (number - 1) / 4
        let originalCol = (number - 1) % 4
        
        // 全体の枠は (44 * 4) + (2 * 3) = 182
        let totalSize: CGFloat = 182
        
        ZStack {
            Color.black
            
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: totalSize, height: totalSize)
                .offset(
                    // 計算式：(列 * -1 * (サイズ+隙間)) + (全体の中央寄せ補正)
                    x: CGFloat(originalCol) * -46 + 69,
                    y: CGFloat(originalRow) * -46 + 69
                )
        }
        .frame(width: tileSize, height: tileSize)
        .clipped()
        .contentShape(Rectangle())
        .overlay(RoundedRectangle(cornerRadius: 0).stroke(Color.white.opacity(0.1), lineWidth: 0.5))
    }
}
