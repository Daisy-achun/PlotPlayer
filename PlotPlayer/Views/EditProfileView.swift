//
//  EditProfileView.swift
//  PlotPlayer
//
//  编辑资料：修改头像、用户名
//

import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Binding var nickname: String
    @Binding var avatar: String
    @Binding var avatarImageData: Data?
    @Environment(\.dismiss) private var dismiss
    @State private var selectedImageItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.secondaryBackground)
                                .frame(width: 56, height: 56)
                            if let data = avatarImageData,
                               let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .clipShape(Circle())
                            } else if !avatar.isEmpty {
                                Text(avatar)
                                    .font(.title2)
                            } else {
                                Text(String(nickname.prefix(1)))
                                    .font(.title2.bold())
                                    .foregroundStyle(AppTheme.primaryText)
                            }
                        }
                        PhotosPicker(selection: $selectedImageItem, matching: .images) {
                            Text("选择头像图片")
                                .font(.subheadline)
                        }
                    }
                } header: {
                    Text("头像")
                } footer: {
                    Text("从相册中选择一张图片作为头像，留空则使用昵称首字或占位符。")
                }

                Section {
                    TextField("用户名", text: $nickname)
                        .textContentType(.username)
                    TextField("头像占位字符（可选）", text: $avatar)
                } header: {
                    Text("基本信息")
                }
            }
            .onChange(of: selectedImageItem) { item in
                guard let item else { return }
                _Concurrency.Task {
                    if let data = try? await item.loadTransferable(type: Data.self) {
                        await MainActor.run {
                            avatarImageData = data
                        }
                    }
                }
            }
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(AppTheme.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
    }
}
