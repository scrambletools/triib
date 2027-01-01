# triib 的界面文本，简体中文。
# 术语见 docs/GLOSSARY.md 与 docs/glossary/zh-CN.md。

## Language

language-name = 简体中文

## Common

common-close = 关闭
common-more = 更多
common-keep-toolbar-shown = 始终显示工具栏
common-auto-hide-toolbar = 自动隐藏工具栏

## Settings

settings-title = 设置
settings-general = 通用
settings-appearance = 外观
settings-language = 语言
settings-language-system = 系统默认：{ $language }
settings-language-note = 文本框沿用系统的输入语言。
settings-appearance-system = 跟随系统
settings-appearance-light = 浅色
settings-appearance-dark = 深色
settings-colors = 颜色
settings-system-accent = 使用系统强调色
settings-accent-picked = triib 的配色由下方颜色生成。
settings-accent-omarchy = 来自 Omarchy 主题“{ $theme }”。
settings-accent-desktop = 来自桌面的强调色。
settings-accent-none = 桌面没有强调色，因此使用下方颜色。
settings-motion = 动效
settings-animations = 动画
settings-animations-note = 内容变化时以弹性和滑动效果过渡。
settings-animations-reduced = 桌面要求减弱动态效果，因此 triib 不播放动画。
settings-outside-control = 外部控制
settings-allow-outside-control = 允许外部控制
settings-allow-outside-control-note = Claude Code 等智能体可以通过 triib --mcp 查看和更改你的 AVB 网络。每个新智能体接入前，triib 都会先询问。
settings-allowed-agents = 已允许：{ $agents }
settings-forget-agents = 忘记
settings-phones = 手机和平板电脑
settings-allow-phones = 允许手机和平板电脑
settings-allow-phones-note = 手机或平板电脑上的 triib 应用可以在你的网络上找到这台电脑，并通过它查看和更改你的 AVB 网络。每台设备只需配对一次。
settings-phones-port = 如果手机无法连接 triib，请在这台电脑的防火墙中允许 TCP 端口 { $port }。
settings-phones-failed = 手机无法连接 triib：{ $error }
settings-phone-remove = 移除
update-restarts-entities = 更新还会重新启动本机的 AVB 实体，其流会短暂中断。
update-held-firmware = 有设备正在接收新固件。请在完成后再更新。
settings-storage = 存储位置
settings-storage-presets = 预设文件夹
settings-storage-apply = 应用
settings-storage-choose = 选择…
settings-storage-note = 已存放在旧位置的预设会留在原处；如需继续使用，请将它们移过去。triib 的设置保存在 { $file } 中。
dialog-choose-presets = 选择预设文件夹
settings-full-path = 请使用完整路径，例如 ~/Documents/triib。
settings-folder-missing = 文件夹 { $path } 不存在。请先创建它，或选择一个文件夹。
settings-path-is-file = { $path } 是文件，不是文件夹。
settings-cannot-write = triib 无法写入 { $path }：{ $error }。
app-file-dialog-failed = 无法显示文件对话框：{ $error }
agent-prompt-title = 允许 { $agent } 控制 triib？
agent-prompt-body = { $agent } 请求使用 triib 的外部控制：查看并更改你网络上的实体，连接流，设置格式、时钟和名称。你可以在“设置”中关闭外部控制。
agent-prompt-allow = 允许
agent-prompt-deny = 不允许

phone-prompt-title = 将 { $phone } 与 triib 配对？
phone-prompt-body = { $phone } 显示 { $digits }。仅当数字相同时才配对。配对后，它可以查看你的 AVB 网络并连接流。你可以在“设置”中将其移除。
phone-prompt-allow = 配对

common-cancel = 取消
common-save = 保存
common-not-set = 未设置
common-unnamed = 未命名
common-none = 无
common-mac-address = MAC 地址
common-list-separator = {"，"}

## Network interfaces

interface-up = 已连通
interface-link-down = 链路断开
interface-wireless = 无线
interface-hardware-clock = 硬件时钟
interface-hardware-clock-named = 硬件时钟 { $clock }
interface-virtual = 虚拟

## Toolbar

toolbar-choose-interface = 选择接口
toolbar-interface = 网络接口
toolbar-filter-interfaces = 筛选接口
toolbar-hide-virtual = 隐藏虚拟接口
toolbar-hide-wireless = 隐藏无线接口
toolbar-hide-unclocked = 隐藏没有硬件时钟的接口
toolbar-connections = 连接
toolbar-network = 网络
toolbar-entities = 实体
toolbar-rediscover = 请求所有实体重新通告
toolbar-rescan = 清除并重新扫描所有实体
toolbar-search = 搜索实体和流
toolbar-presets = 预设
toolbar-log = 日志
toolbar-inspector = 检查器
toolbar-settings = 设置
toolbar-close-window = 关闭窗口

## The macOS menu bar, named as in macOS's own apps

menu-about = 关于 triib
menu-settings = 设置…
menu-services = 服务
menu-hide = 隐藏 triib
menu-hide-others = 隐藏其他
menu-show-all = 全部显示
menu-quit = 退出 triib
menu-file = 文件
menu-presets = 预设…
menu-close-window = 关闭窗口
menu-edit = 编辑
menu-cut = 剪切
menu-copy = 拷贝
menu-paste = 粘贴
menu-select-all = 全选
menu-view = 显示
menu-full-screen = 进入全屏幕
menu-window = 窗口
menu-minimize = 最小化
menu-zoom = 缩放
menu-bring-all-to-front = 前置全部窗口
menu-help = 帮助
menu-website = triib 网站
menu-release-notes = 发行说明

## The network's state, in place of a view

state-no-interface = 未选择接口
state-no-interface-note = 选择 AVB 网络上的接口以发现实体。
state-starting = 正在启动
state-starting-note = 正在打开 { $interface }。
state-listening = 正在监听
state-listening-note = { $interface } 上的实体发出通告后会显示在这里。
state-permission-needed = 需要权限
state-npcap-needed = 需要 Npcap
state-get-npcap = 获取 Npcap
state-copy-command = 复制命令
state-permission-watch = 命令运行后，triib会自动继续。
state-cannot-use = 无法使用 { $interface }
state-try-again = 重试

## Entity list

entities-none-yet = 尚无实体
entities-none-yet-note = 网络上的每个实体，及其角色、SR 类和时钟。
entities-filter = 筛选实体
entities-hide-others = 隐藏其他设备上的实体
entities-hide-controllers = 隐藏控制器
entities-hide-other-domains = 隐藏本机时钟域以外的实体
entities-hidden = 已隐藏 { $count } 个实体

## Inspector

inspector-title = 检查器
inspector-entity = 实体
inspector-streams = 流
inspector-controls = 控制项
inspector-diagnostics = 诊断
inspector-descriptors = 描述符
inspector-select = 选择一个实体以查看详情。
inspector-offline = { $entity } 已离线。
inspector-heard = 它不发布通告：triib 从它发送的命令中得知它，并在 5 分钟内没有命令时将其移出列表。
inspector-rename = 重命名
inspector-name = 名称
inspector-identify = 识别
inspector-model-not-read = 尚未读取其实体模型。
inspector-no-streams = 无流。
inspector-no-controls = 没有可显示的控制项。
inspector-no-diagnostics = 未报告任何接口或计数器。
inspector-reading = 正在读取描述符，已读取 { $count } 个。
inspector-read-failed = 无法读取实体模型：{ $reason }。

entity-section = 实体
entity-name = 名称
entity-triib-controller = triib 控制器
entity-triib-on = { $host } 上的 triib
entity-triib-here = 本机上的 triib
entity-controller-on = { $host } 上的控制器
entity-controller-here = 本机上的控制器
entity-controller-at = { $mac } 的控制器
entity-group = 组
entity-product = 产品
entity-firmware = 固件
entity-serial-number = 序列号
entity-configuration = 配置
entity-configuration-of = { $name }（{ $number }/{ $count }）
entity-configuration-holds = { $inputs } 入，{ $outputs } 出，{ $channels } 声道流
entity-configuration-holds-mixed = { $inputs } 入，{ $outputs } 出
entity-configuration-numbered = 配置 { $number }
entity-milan = Milan
entity-media-clock = 媒体时钟
entity-clock-domain = 时钟域
entity-sampling-rate = 采样率
clock-source-numbered = 时钟源 { $index }
rate-pull = pull 系数 { $pull }

stream-format = 格式
stream-picture-size = 画面尺寸
stream-id = 流 ID
stream-destination = 目标
stream-max-transit = 最大传输时间
stream-listeners = 收听方
stream-listener-gone = { $entity } 输入 { $input }，离线
stream-disconnect-listener = 断开
stream-preview = 预览
preview-stop = 停止
preview-waiting = 正在等待画面
preview-counts = 画面 { $pictures }，丢失帧 { $lost }，延迟 { $late }
preview-failed = 无法预览：{ $reason }

avb-interfaces = AVB 接口
avb-interface = 接口
avb-interface-clock-identity = 时钟标识
avb-interface-grandmaster = Grandmaster
avb-interface-grandmaster-domain = { $grandmaster }，域 { $domain }
avb-interface-peer-delay = 对等延迟
avb-interface-running = 正在运行
avb-interface-none-reported = 未报告
avb-interface-path = 路径
avb-interface-own-grandmaster = 自身即为 Grandmaster
avb-interface-hops = 距 Grandmaster { $count } 跳
avb-interface-link-up = 链路连通
avb-interface-link-down = 链路断开
avb-interface-grandmaster-changes = Grandmaster 变更次数
avb-interface-frames-sent = 已发送帧数
avb-interface-frames-received = 已接收帧数
avb-interface-crc-errors = CRC 错误

tree-firmware = 固件 { $version }
tree-descriptor-types = { $count } 种描述符类型
tree-clock = 时钟
tree-clock-source-from = { $kind }，来自 { $location } { $index }
tree-clock-domain-using = 使用 { $source }
tree-clusters = { $count } 个簇
tree-maps = { $count } 个映射

advert-not-advertised = 未通告
advert-identity = 身份
advert-entity-id = 实体 ID
advert-entity-model = 实体模型
advert-roles = 角色
advert-talker = 发送端
advert-listener = 接收端
advert-clock = 时钟
advert-gptp-domain = gPTP 域
advert-sr-classes = SR 类
advert-indexes = 实体模型索引
advert-identify-control = 识别控制项
advert-avb-interface = AVB 接口
advert-advertising = 通告
advert-valid-time = 有效时间
advert-available-index = 可用索引
advert-association = 关联
advert-capabilities = 能力

## Status bar

status-entities = { $count } 个实体
status-not-discovering = 未在发现
status-discovering = 正在发现
status-discovering-as = 正在以 { $controller } 身份发现
status-stopped = 因错误而停止
status-alarm = 告警
status-alarm-of = { $entity }：{ $alarm }
status-alarm-more = { $alarm }，另有 { $count } 项

## Descriptions of entities, shared by the views

role-talker = 发送端 { $count }
role-listener = 接收端 { $count }
role-controller = 控制器
role-none = 无角色
classes-a-and-b = A 和 B
clock-no-gptp = 无 gPTP

read-not-read = 未读取
read-reading = 正在读取，已读取 { $count } 个
read-ready-unreadable = 就绪，{ $count } 个无法读取
read-ready-cached = 就绪，来自缓存
read-ready = 就绪
read-failed = 失败：{ $reason }

milan-no = 否
milan-before-1-3 = 1.3 之前
milan-certified = { $version }，已通过 { $certification } 认证
milan-not-certified = { $version }，未认证

outcome-status = 状态 { $status }
outcome-no-response = 无响应
outcome-not-possible = 无法执行
outcome-connect = 无法将 { $talker } 连接到 { $listener }：{ $reason }。
outcome-disconnect = 无法断开 { $listener } 的连接：{ $reason }。
outcome-disconnect-listener = 无法将 { $listener } 与 { $talker } 断开：{ $reason }。
outcome-identify = 无法让 { $entity } 执行识别：{ $reason }。
outcome-rename = 无法将 { $what } 重命名为“{ $name }”：{ $reason }。
outcome-rename-group = 无法将 { $entity } 的组重命名为“{ $name }”：{ $reason }。
outcome-format-streaming = 无法更改 { $stream } 的格式：该流正在传输。请先断开连接。
outcome-format = 无法更改 { $stream } 的格式：{ $reason }。
outcome-picture-size-streaming = 无法更改 { $stream } 的画面尺寸：该流正在传输。请先断开连接。
outcome-picture-size = 无法更改 { $stream } 的画面尺寸：{ $reason }。
outcome-max-transit-time = 无法更改 { $stream } 的最大传输时间：{ $reason }。
outcome-max-transit-time-streaming = 无法更改 { $stream } 的最大传输时间：该流正在传输。请先断开连接。
outcome-sampling-rate = 无法更改 { $entity } 的采样率：{ $reason }。
outcome-clock-source = 无法更改 { $entity } 的时钟源：{ $reason }。
outcome-configuration = 无法更改 { $entity } 的配置：{ $reason }。
outcome-configuration-streaming = { $entity } 在其流运行时保持配置不变：请先断开连接。
outcome-map = 无法在 { $entity } 上映射通道：{ $reason }。
outcome-unmap = 无法在 { $entity } 上取消通道映射：{ $reason }。
outcome-control = 无法在 { $entity } 上设置“{ $control }”：{ $reason }。
outcome-control-numbered = 无法在 { $entity } 上设置控制项 { $index }：{ $reason }。

stream-not-connected = 未连接
stream-from = 来自 { $stream }
stream-from-receiving = 来自 { $stream }，正在接收
stream-from-waiting = 来自 { $stream }，正在等待发送端
stream-from-failed = 来自 { $stream }，发送端的预留失败：{ $reason }
stream-sending-to = 正在发送至 { $destination }

failure-no-response = 未响应
failure-refused = 被拒绝，状态为 { $status }
failure-malformed = 响应无法解码
failure-on-this-computer = 它在本机上运行；请从另一台计算机读取

msrp-failure-1 = 带宽不足
msrp-failure-2 = 交换机资源不足
msrp-failure-3 = 该流量类别带宽不足
msrp-failure-4 = 流 ID 已被另一个发送端使用
msrp-failure-5 = 目标地址已被使用
msrp-failure-6 = 被更高等级的流抢占
msrp-failure-7 = 报告的延迟已改变
msrp-failure-8 = 出口端口不支持 AVB
msrp-failure-9 = 请使用其他目标地址
msrp-failure-10 = MSRP 资源耗尽
msrp-failure-11 = MMRP 资源耗尽
msrp-failure-12 = 无法存储目标地址
msrp-failure-13 = 优先级不是 SR 类优先级
msrp-failure-14 = 帧长度超出介质上限
msrp-failure-15 = 已达到扇入端口上限
msrp-failure-16 = 已注册流的首值发生变化
msrp-failure-17 = VLAN 在出口端口被阻塞
msrp-failure-18 = 出口端口禁用了 VLAN 标签
msrp-failure-19 = SR 类优先级不匹配
msrp-failure-unknown = 未知原因
msrp-failure-at = { $reason }，发生在交换机 { $bridge }

## Entity list columns

column-vendor = 厂商
column-entity-image = 实体图像
column-vendor-image = 厂商图像
column-model = 型号
column-state = 状态
column-entity-model-id = 实体模型 ID
column-talker-streams = 发送端流
column-listener-streams = 接收端流
column-avb-lite = AVB Lite
column-egress = 出口流量
column-wireless = 无线

## Settings file

settings-no-place = 没有可保存设置的位置：主文件夹未知。
settings-unusable = 无法使用 { $path }：{ $error }。
settings-unsaved = 无法保存 { $path }：{ $error }。

column-remove = 移除列
column-move-left = 左移
column-move-right = 右移
column-add = 添加列
common-percent = { $value }%

## Network view

netmap-empty = 暂无可显示的网络
netmap-empty-note = 实体被读取并报告其所在的时钟域后，会显示在这里。
netmap-focus-clock-path = { $name } 的时钟路径
netmap-focus-streams = { $name } 的流
netmap-showing = 正在显示 { $what }
netmap-devices = { $count } 台设备
netmap-bridges = { $count } 台交换机
netmap-help-toggle = 如何看拓扑图
stream-numbered = 流 { $index }
netmap-bridge = 交换机
netmap-access-point = 接入点
netmap-plain-switch = 非 AVB 交换机
netmap-device = 设备
netmap-this-computer = 本机
netmap-connected = 已连接
netmap-advertised = 已通告，无就绪的接收端
netmap-advertised-unknown-domain = 已通告，无就绪的接收端（{ $listener } 的时钟域未知）
netmap-failed-at = 在 { $bridge } 预留失败：{ $reason }
netmap-failed = 预留失败：{ $reason }
netmap-no-bridge-on = 在 { $interface } 上未检测到交换机
netmap-cannot-listen-on = 无法在 { $interface } 上监听 gPTP
netmap-behind-plain-switch = 位于非 AVB 交换机后
netmap-on-this-computer = 在本机上
netmap-path-not-reported = 未报告路径
netmap-gptp-not-reported = 未报告 gPTP
netmap-domain = gPTP 域 { $domain }
netmap-ptp-domain = PTP 域 { $domain }
netmap-domain-unknown = 域未知
netmap-synced = 已同步
netmap-sync = 同步
netmap-not-synced = 未同步
netmap-triib-on = { $interface } 上的 triib
netmap-through-count = 途经 { $count }
netmap-out = 发送 { $count }
netmap-in = 接收 { $count }
netmap-failed-count = 失败 { $count }
netmap-advertised-only = 仅通告
netmap-failed-state = 失败
netmap-stream-item = { $talker } → { $listener } · { $state }
netmap-sending-unheard = 正在发送，无已绑定的已知接收端
netmap-no-listener = 无已知接收端
netmap-apart-no-path = 未报告其路径；它跟随 Grandmaster { $grandmaster }
netmap-apart-unreported = 未报告其 gPTP 状态
netmap-apart-no-neighbor = 本机接口上未检测到交换机
netmap-apart-cannot-listen = 本机无法在其接口上监听 gPTP
netmap-apart-plain-switch = 这台电脑位于不参与 AVB 的交换机后，且共用该交换机的设备都未在那里运行 AVB Lite，因此它不属于任何域
netmap-apart-on-this-computer = 它在本机上运行；请从另一台计算机读取以查看其 gPTP 状态
netmap-switch-state = 不参与 AVB：代表下方设备前面的交换机，这些设备未找到 AVB 交换机，因而回退到 AVB Lite，并跟随同一个 PTP Grandmaster
netmap-clock-tree = 时钟树
netmap-no-grandmaster = 未检测到 Grandmaster
netmap-grandmaster-is = Grandmaster：{ $grandmaster }
netmap-needs-attention = 需要关注
netmap-nodes-below = 下游节点
netmap-bridges-below = 下游交换机
netmap-clock-path = 时钟路径
netmap-hops = 距 Grandmaster 跳数
netmap-link-delay = 链路延迟
netmap-bridge-port = 交换机端口
netmap-link-drops = 链路断开次数
netmap-synced-to-grandmaster = 已与 Grandmaster 同步
netmap-host-no-gptp = 未同步：本机未运行 gPTP
netmap-host-no-ptp = 未同步：本机未跟随此域的 Grandmaster
netmap-link-no-gptp = 未同步：其链路未运行 gPTP
netmap-ptp-offset-high = 未同步：相对 Grandmaster 偏移 { $offset }，超出 AVB Lite 允许的 50 µs
netmap-ptp-no-offset = 未同步：未测得相对 Grandmaster 的偏移
netmap-audio = 音频
netmap-video = 视频
netmap-media-clock-streams = 媒体时钟流
netmap-audio-streams = 音频流
netmap-video-streams = 视频流
netmap-bound = 已绑定 { $count } 个
netmap-flowing = 传输中
netmap-advertised-state = 已通告
netmap-media-clock-stream = 媒体时钟流
netmap-audio-stream = 音频流
netmap-reaches = 到达
netmap-passing-count = { $count } 个流途经此处
netmap-through = 途经
netmap-passing-through = 途经的流
netmap-sending = 发送
netmap-receiving = 接收
netmap-problems = 问题
netmap-help-clock = 时钟从 Grandmaster 出发，经过每台交换机到达树上的每个节点。灰色虚线表示未运行 gPTP 的链路。点击设备或其连线可检查其时钟路径；点击背景可清除。
netmap-help-domains = 每个区域是一个时钟域。在 gPTP 域中，时钟从 Grandmaster 经 AVB 交换机向下传递。在 PTP 域中，设备运行 AVB Lite，端到端地跟随其 Grandmaster，偏差在 50 µs 以内即为同步；虚线卡片代表不参与 AVB 的交换机，部分设备在其后方回退到了 AVB Lite。不与其他设备共享域的设备单独占一个区域。
netmap-help-media-clock = 仅显示媒体时钟（CRF）流，画法与音频相同：每个流在每条链路上的帧画成一条连线，按发送端着色。点击连线可检查其流，点击设备可查看其流；点击背景可清除。
netmap-help-video = 仅显示视频流，画法与音频相同：每个流在每条链路上的帧画成一条连线，按发送端着色。点击连线可检查其流，点击设备可查看其流；点击背景可清除。
netmap-help-audio = 每条连线表示一个流在一条链路上的帧，进出它经过的每台交换机。组播流在通往各接收端的路径重合时只有一条连线，路径分开处再分支；单播流（AVB Lite 可以发送）则从发送端到每个接收端各有一条自己的连线。颜色按发送端区分：每个发送端有一种色相，其每个流在每条分支上都是该色相的一种深浅。移动的圆点表示音频正在传输，即使发送端在没有已知接收端的情况下发送也是如此；静止的红线表示预留失败，静止的灰线表示已通告但无就绪的接收端；两者都止于预留停止之处。中间一列的设备直接接入 Grandmaster 所在的交换机。点击连线可检查其流，点击共用连线可查看其所有接收端，点击设备可查看其流；点击背景可清除。

## Connections

matrix-nothing-shown = 没有可显示的流
matrix-nothing-shown-note = 更改搜索或筛选条件以查看更多流。
matrix-empty = 没有可连接的流
matrix-empty-note = 读取到带有流的实体后，发送端流和接收端流会在这里交汇。
matrix-all-streams = 所有流
matrix-filter = 筛选流
matrix-hide-unconnectable = 隐藏无法连接的流
matrix-hide-lite = 隐藏运行 AVB Lite 的实体
matrix-hide-wireless = 隐藏无线实体
matrix-hidden = 已隐藏 { $count } 个流
matrix-own = 实体的输出不能连接到其自身的输入。
matrix-working = 正在处理。
matrix-waiting-change = 正在等待此输入的上一次更改完成。
matrix-connected = 已连接并正在接收。点击断开连接。
matrix-bound-waiting = 已绑定，正在等待发送端的流。点击断开连接。
matrix-bound-failed = 已绑定，但发送端的预留失败：{ $reason }。点击断开连接。
matrix-bound-formats-differ = 已绑定，但格式不同：发送端发送 { $sent }，输入设置为 { $set }。点击断开连接。
matrix-formats-match = 格式匹配（{ $format }）。点击连接。
matrix-format-must-change = 该输入支持 { $sent }，但当前设置为 { $set }，因此在更改格式前可能无法播放。点击选择格式。
matrix-format-input = 将输入改为
matrix-format-both = 将两端都改为
matrix-format-talker-busy = 发送端正在向其他接收端发送流，因此保持其格式不变。
matrix-format-anyway = 不更改格式直接连接
matrix-incompatible = 该输入不支持 { $sent }，当前设置为 { $set }。
format-samples-per-frame = { $format }（每帧 { $count } 个采样）
matrix-other-domain = 二者处于不同的时钟域，因此彼此之间无法传递任何流。
matrix-group-none = 未连接。展开以逐一连接流。
matrix-group-connected = 已连接 { $count } 个。展开以查看每个连接。
matrix-outputs-expand = { $count } 个流输出。点击箭头展开，点击名称进行检查。
matrix-outputs-collapse = { $count } 个流输出。点击箭头折叠，点击名称进行检查。
matrix-inputs-expand = { $count } 个流输入。点击箭头展开，点击名称进行检查。
matrix-inputs-collapse = { $count } 个流输入。点击箭头折叠，点击名称进行检查。
matrix-stream-inspect = { $detail }点击以检查 { $entity }。
matrix-point = 指向一个单元格
matrix-point-note = 即可查看其发送端和接收端，以及二者格式是否匹配。
matrix-legend-waiting = 已绑定，正在等待流
matrix-legend-trouble = 已绑定，出现问题
matrix-legend-open = 可连接
matrix-legend-change = 需先更改输入格式
matrix-legend-incompatible = 格式无法匹配
matrix-legend-other-domain = 其他时钟域
matrix-talker-outputs = 发送端输出
matrix-listener-inputs = 接收端输入

common-thousands-separator = {","}
common-decimal-separator = {"."}

## Diagnostics

diag-since-start = 自实体启动以来的计数。
diag-stream-input = 流输入
diag-stream-output = 流输出
diag-locked = { $count ->
    [0] 未锁定
   *[other] 锁定 { $number } 次
}
diag-lost-lock = { $count ->
    [0] 未失锁
   *[other] 失锁 { $number } 次
}
diag-frames-in = 接收 { $number } 帧
diag-frames-out = 发送 { $number } 帧
diag-media-locked = { $count ->
    [0] 媒体未锁定
   *[other] 媒体锁定 { $number } 次
}
diag-lost-media-lock = { $count ->
    [0] 媒体未失锁
   *[other] 媒体失锁 { $number } 次
}
diag-interrupted = { $count ->
    [0] 未中断
   *[other] 中断 { $number } 次
}
diag-out-of-sequence = { $number } 帧乱序
diag-media-resets = 媒体重置 { $number } 次
diag-timestamps-uncertain = { $count ->
    [0] 时间戳未出现不确定
   *[other] 时间戳不确定 { $number } 次
}
diag-no-timestamp = { $number } 帧无时间戳
diag-unsupported-format = { $number } 帧格式不受支持
diag-late = { $number } 帧迟到
diag-early = { $number } 帧早到
diag-started = { $count ->
    [0] 未启动
   *[other] 启动 { $number } 次
}
diag-stopped = { $count ->
    [0] 未停止
   *[other] 停止 { $number } 次
}
diag-reservation-failed = 发送端的预留失败：{ $reason }
diag-latency = 累计延迟 { $microseconds } µs

## AVB Lite

lite-active = 已激活
lite-active-untagged = 已激活，不带标签
lite-active-vlan = 已激活，VLAN { $vlan }
lite-capable = 支持
lite-mode = 模式
lite-mode-capable = AVB（支持 AVB Lite）
lite-because = 原因
lite-fallback-none = 未给出原因
lite-fallback-endpoint = 收到了另一个终端的声明，因此两者之间没有 AVB 交换机
lite-fallback-unanswered = 九次对等延迟请求均未得到响应
lite-fallback-responders = 一次对等延迟请求收到两个或以上的响应，因此该交换机不是 AVB 交换机
lite-fallback-configured = 由操作员或控制器设置
lite-fallback-other = 该规范未定义的原因
lite-other-profile = 其他规范
lite-ptp-domain = { $profile }，域 { $domain }
lite-offset = 偏移
lite-offset-from = 相对 { $grandmaster } 偏移 { $offset }
lite-media-vlan = 媒体 VLAN
lite-untagged = 不带标签
lite-unicast = 单播
lite-fanout = 每个流最多逐一发送给 { $count } 个接收端，之后改用组播
lite-link = 链路
lite-bandwidth = 带宽
lite-egress-of = { $used }（共 { $link }），{ $share }
lite-egress-of-assumed = { $used }（共 { $link }），{ $share }，按千兆链路估算
lite-egress-reported = 根据实体统计的已准入流。
lite-egress-worked-out = 根据已连接流输出的格式推算。
lite-alarm-offset = PTP 偏移 { $offset }，超出 AVB Lite 允许的 50 µs
lite-alarm-egress = 出口流量达到链路的 { $share }，超出流可占用的 { $limit }

## AVB Wireless

wireless-station = 站点
wireless-access-point = 接入点
wireless-role = 角色
wireless-mode = 模式
wireless-time = 时间
wireless-mode-a-ftm = Mode A，基于 FTM 的 802.1AS
wireless-mode-a-tm = Mode A，基于 TM 的 802.1AS
wireless-mode-b = Mode B，基于信标
wireless-no-time = 无时间同步
wireless-other-mode = 该规范未定义的模式
wireless-locked = 已锁定
wireless-holdover = 保持中
wireless-not-locked = 未锁定
wireless-row-locked = 站点，已锁定
wireless-row-holdover = 站点，保持中
wireless-row-not-locked = 站点，未锁定
wireless-row-access-point = 接入点，{ $count } 个站点
wireless-link = 链路
wireless-channel = 信道 { $channel }
wireless-not-known = 未知
wireless-signal = 信号强度
wireless-rate = 发送速率
wireless-ftm-valid = 有效率 { $share }
wireless-rtt = 往返时间 { $rtt }
wireless-bursts = 每次突发 { $count } 帧
wireless-not-as-capable = FALSE，{ $reason }
wireless-reason-bursts = 接入点分配的 FTM 突发既非 3 帧也非 2 帧
wireless-reason-measurement = 与接入点之间既无 FTM 也无 TM
wireless-reason-signaling = 接入点未发出支持 gPTP 的 Signaling 消息
wireless-reason-other = 该规范未定义的原因
wireless-servo = 伺服误差
wireless-stations = 站点
wireless-station-count = { $count } 个站点
wireless-no-ftm = 不支持 FTM
wireless-unserved = 未获服务的接收端
wireless-frame-budget = 帧预算
wireless-frame-use = 每秒 { $used } / { $budget } 帧
wireless-stream-frames = 流数据帧
wireless-frames-of = 发往站点 { $readdressed }，无接收端 { $unmapped }，丢弃 { $dropped }，来自站点 { $restored }
wireless-class-a-allowed = 允许
wireless-class-a-not-allowed = 不允许
wireless-alarm-not-locked = Wi-Fi 时间未锁定到接入点
wireless-alarm-holdover = Wi-Fi 时间处于保持状态，已与接入点失锁
wireless-alarm-unserved = Wi-Fi 端口上有 { $count } 个接收端未获服务，超出单播上限

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = 固件更新
firmware-image = 固件
firmware-takes = 最多 { $size }
firmware-update = 从文件更新…
firmware-stop = 停止更新
firmware-dismiss = 清除
firmware-choose-title = 为 { $image } 选择文件
firmware-read-failed = 无法读取 { $file }：{ $error }
firmware-empty = { $file } 为空。
firmware-too-large = { $file } 大小为 { $size }，超过“{ $image }”可接收的 { $most }。
firmware-no-network = triib 未连接到网络。
firmware-busy = 其更新已在进行中。
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = 正在使用 { $file } 开始更新…
firmware-sending = 正在发送 { $file }：{ $percent }%
firmware-stopping = 正在停止…
firmware-storing-percent = 正在存储：{ $percent }%
firmware-storing = 正在存储…
firmware-restarting = 已存储。正在重新启动…
firmware-updated = 已使用 { $file } 更新
firmware-checking = 已使用 { $file } 更新。正在确认它是否保留新固件…
firmware-went-back = 它已回到原有固件 { $version }：新固件未能持续运行。
firmware-came-back-other = 它恢复后运行的是 { $version }，而不是新固件。
firmware-stopped = 已停止。它仍保留原有固件。
firmware-failed-size = 文件超出了它可接收的大小。
firmware-failed-locked = 另一个控制器已将其锁定。
firmware-failed-no-response = 它已停止响应。
firmware-failed-gone = 它已离线。
firmware-failed = 无法更新：{ $reason }。
firmware-failed-write = 它在字节 { $offset } 处拒绝了该文件：{ $reason }。
firmware-failed-rejected = 它检查了该文件并拒绝接收。它仍保留原有固件。
firmware-failed-no-status = 它没有说明是否已存储该文件。
firmware-confirm-title = 更新固件？
firmware-confirm-body = { $entity } 将接收 { $file }（{ $size }）作为其“{ $image }”，然后用新固件重新启动。它当前运行的是 { $version }。在它恢复之前，其流会停止，因此请保持它通电并连接网络。
firmware-confirm-cancel = 取消
firmware-confirm-update = 更新
firmware-confirm-anyway = 仍然更新
firmware-file = 该文件是适用于 { $chip } 的 { $project } { $version }，ELF { $elf }。
firmware-confirm-coprocessor = 协处理器可能不保留原有固件的任何副本：如果此文件无法运行，恢复设备可能需要连接线缆。请只发送已在此设备上测试过的文件。
firmware-doubt-coprocessor = 此文件属于协处理器，而“{ $image }”不是。
firmware-doubt-not-coprocessor = 此文件看起来不属于协处理器，而“{ $image }”是协处理器的。
firmware-doubt-learned = 上次，“{ $image }”接收的是适用于 { $chip } 的 { $project }。
firmware-doubt-other = 此文件与“{ $image }”上次接收的文件相似。
firmware-unsigned = 该文件未签名：会检查签名的设备将拒绝它。
firmware-runs-already = 它已在运行此文件。

## Device log

device-log-section = 设备日志
device-log-log = 日志
device-log-show = 显示日志
device-log-title = { $entity } 的日志
device-log-following = 实时
device-log-paused = 已暂停
device-log-away = 离线
device-log-copy = 复制
device-log-save = 保存…
device-log-empty = 读取到的设备日志会显示在这里。
device-log-boot = 启动 { $boot }，已运行 { $seconds } 秒
device-log-boot-reason = ，重置原因 { $reason }
device-log-boot-resets = ，意外重置 { $count } 次
device-log-restarted = 设备已重新启动。
device-log-lost = 丢失 { $count } 字节，写入快于读取。
device-log-dropped = 设备丢弃了 { $count } 行。
device-log-went-away = 设备已离线。
device-log-came-back = 设备已重新上线。
device-log-save-title = 保存 { $entity } 的日志
device-log-saved = 已保存到 { $path }
device-log-save-failed = 无法保存到 { $path }：{ $error }
device-log-crash = 崩溃转储
device-log-crash-kept = { $size } 字节
device-log-crash-empty = 无
device-log-crash-starting = 正在读取…
device-log-crash-reading = 正在读取：{ $done } / { $total } 字节
device-log-crash-saved = 已将 { $size } 字节保存到 { $path }
device-log-crash-erasing = 正在擦除…
device-log-crash-erased = 已擦除
device-log-crash-none = 它未保留崩溃转储。
device-log-crash-busy = 正在读取另一个崩溃转储。
device-log-crash-save = 保存到文件…
device-log-crash-save-title = 保存 { $entity } 的崩溃转储
device-log-crash-erase = 擦除
device-log-erase-title = 擦除崩溃转储？
device-log-erase-body = { $entity } 将不再保留其现有的崩溃转储。如需调查崩溃原因，请先保存。
device-log-erase-cancel = 取消
device-log-erase-confirm = 擦除
device-log-network-stopped = triib 的网络已停止。

## Log

log-all = 全部
log-warnings = 警告
log-pause = 暂停
log-resume = 继续
log-clear = 清除
log-empty = triib 发送和收到的每个 ATDECC 帧都会显示在这里，最新的在最前。
log-none-match = 已保存的帧中没有符合筛选条件的。
log-frames = { $count } 帧
log-shown-of = { $shown } / { $all } 帧
log-sent = 发送
log-heard = 收到
log-not-decoded = 未解码
log-warning-short = 其 control_data_length 声明的长度超出帧末尾 { $missing } 个字节。
log-warning-undecodable = 无法解码：{ $error }。
log-warning-long-acmp = 此帧采用长格式 ACMP，Milan 实体不得发送此格式（Milan 1.3，5.5.2.2）。

## Channel mappings

mapping-section = 通道映射
mapping-inputs = 输入
mapping-outputs = 输出
mapping-port = 端口 { $number }
mapping-fixed = 固定
mapping-not-read = 尚未读取。
mapping-no-clusters = 无簇。
mapping-no-streams = 无音频流。
mapping-none = 无映射。
mapping-not-mapped = 未映射
mapping-cluster-numbered = 簇 { $index }

## Presets

presets-note = 预设保存每个实体的时钟源、采样率、流格式、控制项和连接。调用时只更改有差异的部分。
presets-none = 尚未保存预设。
presets-connections = { $count } 个连接
presets-recall = 调用
presets-delete = 删除
presets-no-place = 没有可保存预设的位置：主文件夹未知。
presets-undeletable = 无法删除 { $path }：{ $error }。
presets-saved = 已保存“{ $name }”，包含 { $count } 个实体。
presets-nothing-differs = 与“{ $name }”没有差异。
presets-recalling = 正在调用“{ $name }”：{ $count } 项更改。
presets-missing = { $report }以下实体不在此处或尚未读取：{ $missing }。
presets-locked = 已被另一个控制器锁定：{ $locked }。锁定解除后，其更改将会生效。
presets-deleted = 已删除“{ $name }”。
presets-host-note = 也会保存本机自己的实体，并在调用时重新启动它们。
presets-host-endpoints = 本机 { $count } 个
presets-starting-host = 正在为“{ $name }”启动本机的实体；它们恢复后再应用其余部分。

## Controls

control-numbered = 控制项 { $index }
control-not-shown = 此处不显示
control-option = 选项 { $number }

## Network errors

network-permission = triib 需要权限才能收发原始以太网帧。
network-needs-npcap = triib 需要 Npcap 才能收发原始以太网帧。
network-npcap-administrators = Npcap 仅允许管理员收发原始以太网帧。请以管理员身份运行 triib，或在不勾选“仅限管理员”选项的情况下重新安装 Npcap。

matrix-stream-format = { $format }。
matrix-stream-format-state = { $format }。{ $state }。

## This computer's own entities

host-add-entity = 添加实体
host-new-entity = 主机实体 { $number }
host-failed = 无法添加到本机：{ $reason }
host-needs-clock = 本机自己的实体需要带 PTP 硬件时钟的有线接口
host-no-endpointd = 本机自己的实体需要 avb-endpointd，但尚未安装
host-gptpd-silent = gptpd 没有应答，本机的流无法保持 gPTP 时间
host-starting = 正在启动
host-starting-entity = 正在启动 { $name }
host-setting-up = 正在为 AVB 设置 { $interface }
host-no-link = { $interface } 没有链路
host-starting-gptpd = 正在启动 gptpd
host-no-gptpd = 未安装 gptpd，本机的流无法保持 gPTP 时间。请从 triib 或 plaa 的发布版本中安装 gptpd。
host-gptpd-refused = { $interface } 上运行着另一个 PTP 程序，例如手动运行的 ptp4l，因此 gptpd 不会启动
host-waiting-network = 正在等待网络
host-elsewhere = avb-endpointd 正以其他用户或 root 身份在 { $interface } 上运行，因此本机的实体在那里运行，而不是在这里
host-foreign-mrp = 另一个程序正从本机的地址在 { $interface } 上发出 MSRP 或 MVRP 声明，可能撤回本机的流所需的内容
host-alarm-foreign-mrp = 本机上的另一个程序在 { $interface } 上发出 MSRP 或 MVRP 声明
host-state = 状态
host-streaming = 正在发送
host-waiting = 正在等待接收端
host-listening = 正在监听
host-bound = 已绑定，正在等待发送端
host-unbound = 未绑定
host-audio-from = 音频来自
host-audio-to = 音频送往
host-channels = 声道数
host-virtual-device = 虚拟设备
host-add-stream = 添加流
host-add-audio-input = 音频输入
host-add-audio-output = 音频输出
host-add-clock-input = 媒体时钟输入
host-add-clock-output = 媒体时钟输出
host-remove-stream = 移除流
host-silence = 静音
host-tone = 测试音
host-nowhere = 不输出
host-default-device = 默认设备
host-remove = 从本机移除

mac-audio-device = 音频设备
mac-no-audio-device = 没有流连接时无
mac-entity-note = 此实体由 macOS 运行。只要其中一个流已连接，macOS 就会创建供 App 播放和录音的音频设备，每个方向的声道数由配置决定。
mac-open-audio-midi-setup = 打开“音频 MIDI 设置”
mac-avb-off = { $interface } 上的 AVB 已关闭，因此这台 Mac 没有自己的 AVB 实体。请在“音频 MIDI 设置”的网络设备浏览器中打开它。
mac-avb-held = triib 打开时，这台 Mac 自己在 { $interface } 上的 AVB 不会响应其他控制器。
mac-alarm-own-clock = 跟随 { $clock } 时会丢失接收到的音频
mac-follow-clock = 跟随 { $source }

listen-section = 监听
listen-start = 监听
listen-stop = 停止监听
listen-source = 监听内容
listen-received = 它接收的内容
listen-sent = 它在流 { $number } 上发送的内容（{ $channels } 声道）
listen-sent-needs-macos = 收听这台 Mac 发送的内容需要 macOS 14.2 或更高版本。
listen-channels = 声道
listen-channel = 声道 { $number }
listen-channel-pair = 声道 { $first }–{ $last }
listen-output = 输出
listen-default-output = 默认输出
listen-gain = 增益
listen-gain-db = { $db } dB
listen-starting = 正在启动…
listen-waiting-input = 正在等待 { $device }，只要该实体的某个流已连接，macOS 就会创建它。
listen-waiting-output = 正在等待 { $device }。
listen-playing = 正在播放，峰值 { $db } dB
listen-playing-silent = 正在播放，无声
