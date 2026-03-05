//
//  LoopingVideoPlayer.swift
//  PlotPlayer
//
//  专注羊 - 循环播放视频（小羊翻书）
//

import SwiftUI
import AVKit

struct LoopingVideoPlayer: View {
    let resourceName: String
    let fileExtension: String
    var fallbackImage: String? = nil

    @State private var player: AVQueuePlayer?
    @State private var looper: AVPlayerLooper?
    @State private var loadFailed = false

    var body: some View {
        ZStack {
            if loadFailed, let fallback = fallbackImage {
                Image(fallback)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .grayscale(1)
                    .contrast(1.8)
            } else if let player = player {
                VideoPlayerLayerView(player: player)
            } else {
                // 加载中占位，避免空视图塌陷
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            setupPlayer()
        }
        .onDisappear {
            player?.pause()
        }
    }

    private func setupPlayer() {
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: fileExtension) else {
            loadFailed = true
            return
        }
        let playerItem = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: playerItem)
        queuePlayer.isMuted = true
        let loop = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        queuePlayer.play()
        player = queuePlayer
        looper = loop
    }
}

/// 使用 AVPlayerLayer 替代 AVPlayerViewController，在 SwiftUI 中更稳定
private struct VideoPlayerLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> UIView {
        let view = PlayerLayerView()
        view.player = player
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        (uiView as? PlayerLayerView)?.player = player
    }
}

private class PlayerLayerView: UIView {
    var player: AVPlayer? {
        didSet { playerLayer.player = player }
    }

    override static var layerClass: AnyClass { AVPlayerLayer.self }
    private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        playerLayer.videoGravity = .resizeAspect
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        playerLayer.videoGravity = .resizeAspect
    }
}
