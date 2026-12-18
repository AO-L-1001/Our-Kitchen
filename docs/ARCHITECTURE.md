# R01 工程评估与取舍

## 结论

保留原生工程进行小步改造。优先验证模拟器编译、App 启动和 CookModeTests，再确认复用成本。上游 SwiftData 结构不包含家庭订单和独立评价。家庭服务方案留待 R04 对比服务端角色校验、跨账号同步及迁移成本。R01 没有部署后端。

## 可复用与需要替换的部分

| 源码位置（相对 Yumplz/） | 处理 | 原因与验收点 |
|---|---|---|
| Features/Library、Models/Recipe.swift、Models/Ingredient.swift | R05–08 保留基础编辑与存储 | originalText 可保留原文。缺失数量、单位和时间不能用默认值代替 |
| Features/CookMode | R09–12 复用勾选、计时、前进与回退 | 现有 MiseEnPlaceViewModel 使用份量换算和临时 UUID。严格模式保留原文，任务进度需稳定 ID |
| App/MainTabView.swift、Features/Discover、Plan、Grocery | R03 移除发现、周计划与购物入口，替换品牌和示例菜谱 | 先检查引用和迁移，再移除关联的持久化实体 |
| App/RootView.swift、Features/Onboarding | R03 调整首次进入路径，R26 接入真实身份 | 上游登录界面不证明有家庭身份校验 |
| Services/Import、分享扩展 | R21–25 复用接收和处理状态 | 草稿与已发布菜单分离，保留来源时间戳和人工确认 |
| Services/Inference/RecipeParseSchema.swift | 禁用原提示词的估算要求 | 要求每种食材都有数量，且要求猜测缺失时间，违反规则 A |
| Services/Import/RecipeImportSanitizer.swift → RecipeImportEnricher.swift | 严格路径跳过补全、归一化和时长推断 | “两勺”原样展示，模糊冲突留空；同时检查 ServingsScaler |
| Services/Inference/WhisperTranscriptionService.swift | 换用验证过的中文转写方案 | 上游 openai_whisper-base.en 为英文模型。用真实视频比对语音、字幕和画面 |
| App/YumplzApp.swift | R01 已移除启动失败时删库重试和用户内存回退 | R04 再补迁移与恢复，需用不可读库验证保留文件且阻止误写 |

## 构建与依赖

project.yml 声明 iPhone、iOS 17、Swift 6 严格并发、XcodeGen、三个目标及一个共享方案。已核对下列起始版本的 Package.swift 声明。版本是 SwiftPM 范围下限，尚无解析后的 Package.resolved，不能声称可完全复现二进制。首次成功构建后保存解析结果并检查传递依赖。

| 包 | 上游范围 | 已核对 | 风险 |
|---|---|---|---|
| [llama.swift](https://github.com/mattt/llama.swift/blob/2.9055.0/Package.swift) | 2.9055.0 至 3.0.0 之前 | LlamaSwift，Swift tools 6，iOS 16+ | 起始版本下载带校验和的 llama.cpp b9055 XCFramework，需访问 GitHub Releases |
| [argmax-oss-swift](https://github.com/argmaxinc/argmax-oss-swift/blob/v1.0.0/Package.swift) | 1.0.0 至 2.0.0 之前 | WhisperKit，Swift tools 5.10，iOS 16+ | Core ML 模型需另行准备，须实测下载及内存占用 |

系统框架包括 SwiftUI、SwiftData、AVFoundation、PhotosUI、Vision、AuthenticationServices、UserNotifications。ModelDownloadManager 指向 Hugging Face 上的 Llama 3.2 3B Instruct GGUF 和 whisperkit-coreml；模型与中文视频服务均未验证。禁止把服务密钥写进 iOS 包。真机前统一更换主应用、扩展、App Group、深链和签名团队，检查源码中的 com.abhishekbiju 字符串。CloudKit 配置仍是注释。

## 家庭点菜设计边界

[GanCook 数据库](https://github.com/Gloridust/GanCook/blob/03bd9b5cc1562f120c26abb53f62bec3ae64460a/lib/db/schema.ts) 与 lib/actions/meals.ts、reviews.ts 可参考饭局认领与评价流程。其订单按饭局、菜、用户唯一并累加份数，评价按饭局与用户唯一，删除菜品还会级联影响订单。直接沿用会违反 AC-08、09、12。

Our Kitchen 将用家庭 ID 隔离数据。一次主动点单产生新订单 ID 和请求 ID，重试沿用请求 ID 并在服务端去重。订单保存菜谱版本快照，归档保留历史。评价按订单与用餐成员唯一，照片属于评价，写操作检查当前成员与订单参与关系。通知仅在订单成功提交后触发。
