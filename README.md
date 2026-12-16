<div align="center">
  <img src="./images/icon.png" alt="诗芸" width="96" />
  <h1>诗芸 (swing)</h1>
  <p>中国古典诗词阅读与交流社区 iOS 客户端</p>
  <p>
    <a href="https://apps.apple.com/cn/app/%E8%AF%97%E8%8A%B8/id1424887123">前往 App Store 下载</a>
  </p>
</div>

## 应用预览

| 今日 | 发现 | 文库 | 我 |
| :---: | :---: | :---: | :---: |
| <img src="./images/home.png" alt="今日" width="180" /> | <img src="./images/discover.png" alt="发现" width="180" /> | <img src="./images/wiki.png" alt="文库" width="180" /> | <img src="./images/mine.png" alt="我" width="180" /> |

## 功能简介

- **今日**：每日朝 / 夕「五时一刻」诗词卡片、社区阅读排行与热门动态。
- **发现**：诗友动态交流，支持发帖、点赞、评论与分享，内置「藏头诗」与「诗词消消看」。
- **文库**：按分类、书籍与作者浏览古典诗词，支持全文检索、赏析译注、收藏与纠错。
- **我**：账号管理、诗单收藏、阅读记录、私信与消息通知，支持浅色 / 深色模式。

## 环境要求

- Xcode（iOS 13.0+，Swift 5）
- [CocoaPods](https://cocoapods.org/)

## 快速开始

```bash
cd swing
pod install
open swing.xcworkspace
```

> 请打开 `swing.xcworkspace` 而非 `.xcodeproj`；运行前请按需调整 `swing/swing/Config.swift` 中的服务端地址。

## 项目结构

```text
swing/
├── images/                     # 应用图标与界面截图
└── swing/
    ├── Podfile                 # CocoaPods 依赖配置
    ├── swing.xcworkspace       # Xcode 工作区
    └── swing/
        ├── AppDelegate.swift   # 应用入口与初始化
        ├── Config.swift        # 环境配置
        ├── controllers/        # 视图控制器（home / discover / wiki / mine / chat / setting / public）
        ├── games/              # 诗词消消看模块
        ├── models/             # 数据模型
        ├── services/           # 网络接口与实时消息服务
        ├── style/              # 主题样式与公共 UI 辅助
        ├── utils/              # 网络封装、本地存储与通用工具
        ├── views/              # 自定义视图与组件
        └── widgets/            # 状态视图与图片浏览组件
```

## 主要依赖

- **网络与实时通信**：`Alamofire`、`PromiseKit`、`SwiftyJSON`、`Socket.IO-Client-Swift`、`ReachabilitySwift`
- **布局与 UI**：`SnapKit`、`IoniconsKit`、`SwiftIcons`、`VisualEffectView`、`ActiveLabel`、`KMPlaceholderTextView`、`TextFieldEffects`、`LCActionSheet`、`PullToRefresher`、`URefresher`、`UToast`、`ZLSwipeableViewSwift`
- **媒体与图片**：`DKImagePickerController`、`HXPhotoPicker`、`ZLPhotoBrowser`、`JXPhotoBrowser`、`HanekeSwift`
- **登录、分享与工具**：`WechatOpenSDK-XCFramework`、`RCWeibo_SDK`、`TencentOpenAPI_iOS`、`OpenShare`、`SwiftDate`、`DeviceKit`、`STRegex`、`ExtensionKit`、`Bugly`
