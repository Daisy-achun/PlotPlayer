# API 配置说明

## 0. 常见错误

**HTTP 404 ModelNotOpen**：火山方舟图像模型未激活。请到 [火山方舟控制台](https://console.volcengine.com/ark) → **开通管理** → 搜索 `seedream` → 开通「豆包·图像创作」相关模型。

**续写剧情/故事不生效**：检查 GLM5APIKey 是否来自 [智谱 open.bigmodel.cn](https://open.bigmodel.cn/)（不是火山方舟的 Key）。若 Key 填反，请交换 GLM5APIKey 与 ArkImageAPIKey。

---

## 1. Secrets.plist 配置

在 `PlotPlayer/Secrets.plist` 中配置：

```xml
<key>GLM5APIKey</key>
<string>智谱 API Key（故事、剧情、配图均可用）</string>
<key>ArkImageAPIKey</key>
<string>火山方舟 Key（可选，配图备选）</string>
<key>ImageProvider</key>
<string>zhipu</string>
```

- **ImageProvider**：`zhipu` 使用智谱 glm-image 生成配图，`ark` 使用火山 Ark。默认：有 GLM5APIKey 时用智谱。

⚠️ **注意**：不要用 API 密钥作为 plist 的 key 名，要把密钥填在 `<string>` 的值里。

## 2. 智谱 GLM（故事 / 剧情）

- 获取地址：https://open.bigmodel.cn/
- 用于：新建冒险时拆解目标、专注结束后续写剧情

## 3. 火山方舟 Ark（配图）

- 获取地址：https://console.volcengine.com/ark
- 用于：故事开场的场景配图
- **必须**：控制台 → 开通管理 → 开通 Seedream 图像模型（如 doubao-seedream-3-0-t2i-250415）
- 可选：Secrets.plist 中配置 `ArkImageModel` 指定已开通的模型名

## 4. 检查配置是否生效

进入 App **设置 → API 状态**：

- 绿色 ✓：已配置
- 橙色 ⚠：未配置

若显示「Secrets.plist 未加载」，请在 Xcode 中：
1. 选中 PlotPlayer target
2. Build Phases → Copy Bundle Resources
3. 确认 `Secrets.plist` 在列表中，若没有则点击 + 添加

## 5. Debug 调试

Debug 模式下，控制台会输出：
- `[SecretsLoader]`：plist 加载失败时
- `[ImageGenerator]`：图片生成 API 错误（HTTP 状态码、响应内容）
