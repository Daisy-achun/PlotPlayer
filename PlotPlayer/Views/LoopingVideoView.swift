import SwiftUI
import AVKit

/// UIKit 承载视图：纯展示 AVPlayerLayer，不带任何系统控制 UI
private final class PlayerContainerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

private struct PlayerContainerRepresentable: UIViewRepresentable {
    let player: AVPlayer?

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.playerLayer.videoGravity = .resizeAspectFill
        view.isUserInteractionEnabled = false  // 禁止点击交互
        view.playerLayer.player = player
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        uiView.playerLayer.player = player
    }
}

/// 简单的本地 mp4 播放组件，传入不带扩展名的文件名即可（例如 "sheep_adventurer"）
/// 不显示系统播放控制 UI，点击也不会弹出播放器界面
struct LoopingVideoView: View {
    let name: String
    /// 是否循环播放（新建冒险页可传 false，专注成功/失败可以传 true）
    var shouldLoop: Bool = true

    @State private var player: AVPlayer?

    var body: some View {
        PlayerContainerRepresentable(player: player)
            // 按 16:9 比例放大裁切，去掉左右黑边
            .aspectRatio(16.0 / 9.0, contentMode: .fill)
            .clipped()
            .onAppear {
                if player == nil {
                    if let url = Bundle.main.url(forResource: name, withExtension: "mp4") {
                        let p = AVPlayer(url: url)
                        p.actionAtItemEnd = .none
                        if shouldLoop {
                            NotificationCenter.default.addObserver(
                                forName: .AVPlayerItemDidPlayToEndTime,
                                object: p.currentItem,
                                queue: .main
                            ) { _ in
                                p.seek(to: .zero)
                                p.play()
                            }
                        }
                        player = p
                        p.play()
                    }
                } else {
                    player?.play()
                }
            }
            .onDisappear {
                player?.pause()
            }
    }
}

