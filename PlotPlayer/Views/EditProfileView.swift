//
//  EditProfileView.swift
//  PlotPlayer
//
//  编辑资料：修改头像、用户名
//

import SwiftUI

struct EditProfileView: View {
    @Binding var nickname: String
    @Binding var avatar: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("用户名", text: $nickname)
                        .textContentType(.username)
                    TextField("头像（链接或占位）", text: $avatar)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                } header: {
                    Text("基本信息")
                } footer: {
                    Text("头像可填图片链接，留空则显示昵称首字。")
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
