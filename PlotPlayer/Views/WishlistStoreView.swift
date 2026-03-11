//
//  WishlistStoreView.swift
//  PlotPlayer
//
//  愿望清单商店：录入想买/想玩的奖励，用专注币兑换
//

import SwiftUI
import PhotosUI

struct WishlistStoreView: View {
    @Environment(\.userProfileStore) private var userProfileStore
    @Environment(\.dismiss) private var dismiss
    @Bindable var wishlistStore: WishlistStore

    @State private var showAddSheet = false
    @State private var newName = ""
    @State private var newPriceStr = ""
    @State private var newImageData: Data?
    @State private var selectedImageItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    descriptionSection
                    storeGridSection
                }
                .padding()
                .padding(.bottom, 32)
            }
            if showAddSheet {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { showAddSheet = false }
                addItemPopup
                    .padding(.horizontal, 32)
            }
        }
        .background(AppTheme.background)
        .navigationTitle("愿望清单商店")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// 顶部专注币与标题区域
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("专注集市")
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primaryText)
            Text("用专注换来的专注币，在这里兑换属于你的奖励。")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("专注币余额")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                    HStack(spacing: 6) {
                        Text("💰")
                            .font(.title3)
                        Text("\(userProfileStore.focusCoins)")
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
                Spacer()
                Button {
                    showAddSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                        Text("添加愿望")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.primary.opacity(0.1))
                    .foregroundStyle(AppTheme.primary)
                    .clipShape(Capsule())
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [AppTheme.cardBackground, AppTheme.secondaryBackground],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }

    /// 文案说明
    private var descriptionSection: some View {
        Text("把想买的东西、想做的娱乐（看电影、喝奶茶等）明码标价录入，用专注任务赚来的专注币兑换，让每一次娱乐都理直气壮。")
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)
    }

    /// 2D 商店陈列区
    private var storeGridSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("陈列架")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                if !wishlistStore.items.isEmpty {
                    Text("共 \(wishlistStore.items.count) 件商品")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }

            if wishlistStore.items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "shippingbox")
                        .font(.largeTitle)
                        .foregroundStyle(AppTheme.secondaryText)
                    Text("还没有摆上任何奖励")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                    Text("先为自己设定几个想要兑换的「商品」吧")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .background(AppTheme.cardBackground)
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
            } else {
                let spacing: CGFloat = 16
                let columns = [
                    GridItem(.flexible(), spacing: spacing),
                    GridItem(.flexible(), spacing: spacing)
                ]
                LazyVGrid(columns: columns, alignment: .leading, spacing: spacing) {
                    ForEach(wishlistStore.items) { item in
                        storeItemCard(item: item)
                    }
                }
            }
        }
    }

    /// 单个商品卡片（固定比例图片区 + 底部文字区，保证不同图片尺寸下文字都完整显示）
    private func storeItemCard(item: WishlistItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.secondaryBackground)
                    if let data = item.imageData,
                       let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                LinearGradient(
                                    colors: [Color.clear, Color.black.opacity(0.85)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            )
                            .overlay(
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.name)
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                        .lineLimit(2)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .multilineTextAlignment(.leading)
                                    Text("\(item.price) 专注币")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.95))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12),
                                alignment: .bottomLeading
                            )
                    } else {
                        VStack(spacing: 6) {
                            Image(systemName: "gift.fill")
                                .font(.title3)
                                .foregroundStyle(AppTheme.primary)
                            Text(item.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .aspectRatio(4/5, contentMode: .fit)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    wishlistStore.removeItem(id: item.id)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                        .padding(6)
                }
            }
            HStack {
                if item.imageData == nil {
                    Text("\(item.price) 专注币")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                } else {
                    Spacer(minLength: 0)
                }
                Spacer()
                if userProfileStore.focusCoins >= item.price {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            if userProfileStore.spendCoins(item.price) {
                                wishlistStore.removeItem(id: item.id)
                            }
                        }
                    } label: {
                        Text("兑换")
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.primary)
                } else {
                    Text("币不足")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }
        }
        .padding(10)
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: wishlistStore.items)
    }

    /// 添加愿望的小弹窗（小羊IP + 输入）
    private var addItemPopup: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image("SheepFocusing")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 4) {
                    Text("添加愿望")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("把想要的奖励告诉小羊，用专注来兑换～")
                        .font(.caption)
                        .foregroundStyle(AppTheme.mutedText)
                }
                Spacer()
            }
            VStack(alignment: .leading, spacing: 12) {
                Text("愿望名称")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                TextField("例如：一杯奶茶、看电影、买键盘", text: $newName)
                    .textFieldStyle(.roundedBorder)
                Text("专注币价格")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                TextField("例如：100", text: $newPriceStr)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                PhotosPicker(selection: $selectedImageItem, matching: .images) {
                    HStack {
                        if let data = newImageData,
                           let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 40, height: 40)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            Image(systemName: "photo.on.rectangle")
                                .foregroundStyle(AppTheme.mutedText)
                        }
                        Text("选择奖励图片（可选）")
                            .font(.caption)
                    }
                }
                .onChange(of: selectedImageItem) { item in
                    guard let item else { return }
                    _Concurrency.Task {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            await MainActor.run {
                                newImageData = data
                            }
                        }
                    }
                }
            }
            Text("明码标价：完成专注任务赚专注币，再来兑换这些奖励。")
                .font(.caption2)
                .foregroundStyle(AppTheme.mutedText)
            HStack {
                Button("取消") {
                    showAddSheet = false
                    newName = ""
                    newPriceStr = ""
                    newImageData = nil
                    selectedImageItem = nil
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
                Button("保存") {
                    if let price = Int(newPriceStr), price > 0 {
                        wishlistStore.addItem(name: newName, price: price, imageData: newImageData)
                        showAddSheet = false
                        newName = ""
                        newPriceStr = ""
                        newImageData = nil
                        selectedImageItem = nil
                    }
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty || Int(newPriceStr) == nil)
            }
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius))
    }
}
