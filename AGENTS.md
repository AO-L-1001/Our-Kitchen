# Our Kitchen 协作约定

先读 docs/PROGRESS.md、docs/ROADMAP.md 和 docs/PRD.md，按用户指定轮次开发。每轮交付后停止，收到继续指令再进入下一轮。修订用 Rxx.1。保留独立 Git 提交，更新进度、风险及 docs/deliveries 下的交付记录。

维护 project.yml，保留 docs/upstream/LICENSE。公开仓库中不放凭据、私人视频、家庭照片或真实账号。不得在数据库打开失败时删除用户数据。严格视频提取遵循 PRD 第 06 节，评价按订单与成员独立。

运行 python3 scripts/check.py。iOS 变更还需在 Mac 执行 scripts/test-ios.sh 或核对 CI。报告中区分静态检查、模拟器、原型及真机结果，未执行的不能标为通过。
