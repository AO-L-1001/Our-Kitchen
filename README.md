# Our Kitchen · 家庭厨房

面向家庭的原生 iPhone 食谱、备菜与点单应用。当前为 **R01 工程基线**，打开时仍是 YumPlz 的英文界面。尚未完成中文化、家庭点单或严格视频提取。请仅使用测试数据。

[本轮验收](docs/deliveries/R01.md) · [开发进度](docs/PROGRESS.md) · [32 轮计划](docs/ROADMAP.md) · [需求基线](docs/PRD.md) · [技术评估](docs/ARCHITECTURE.md) · [第三方许可](THIRD_PARTY_NOTICES.md)

## 本地检查

Python 3.10+，安装 PyYAML 6 后运行以下命令。检查工程引用、资源、App Group、许可、启动源码中的删库调用和文档编号。

```sh
python3 scripts/check.py
```

## 在 Mac 上编译并测试

准备完整 Xcode 16 或更新版本、Swift 6、一个已安装的 iOS 17+ iPhone 模拟器和 Python 3。建议使用最新兼容的 Xcode，最低可用版本仍待实测。首次运行需联网解析 Swift 包。

```sh
brew install xcodegen
scripts/test-ios.sh
```

脚本根据 project.yml 生成 Yumplz.xcodeproj，选择最新可用 iPhone 模拟器并执行 Debug 测试。设置 SIMULATOR_ID 可指定 UDID。成功标准是 xcodebuild 返回 0 且 XCTest 真实执行。需要查看界面时打开生成的工程，选择 Yumplz Scheme 和模拟器，按 ⌘R。工程文件由 XcodeGen 管理，不直接编辑。

[GitHub Actions](.github/workflows/ios.yml) 在涉及 iOS 工程的 main 推送、PR 或手动触发后运行同一脚本。无需真机签名。通过模拟器测试仍需要另行验证真机 App Group、APNs、Siri 与多账号共享。

## 目录

- `Yumplz/App` 管理启动、持久化与导航，`Features` 放界面，`Models` 放 SwiftData 模型，`Services` 放导入及推理服务。
- `YumplzShareExtension` 接收系统分享。与主应用共享 App Group。
- `YumplzTests` 是上游 XCTest 集合。联网和大模型实测需另行安排。
- `docs/upstream` 保存原始许可和上游说明，历史文档中的外部链接和脚本路径以原仓库为准。
