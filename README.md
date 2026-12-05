# wallpaper_tools

A new Flutter project.

## 开发环境

| 项 | 版本 / 配置 |
| --- | --- |
| Flutter | 3.35.7（stable，revision `fcf2c11572`） |
| Dart | 3.9.2（随 Flutter 3.35.7 的 Tools 提供） |
| Dart SDK 约束 | `^3.7.2`（见 `pubspec.yaml`） |
| 已启用平台 | Windows、Android、Web |
| Pub 镜像 | `PUB_HOSTED_URL=https://pub.flutter-io.cn` |
| Flutter 存储镜像 | `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` |
| 换行符 | 统一 LF，见 `.gitattributes` |

首次拉取依赖并运行：

```bash
flutter pub get
flutter run -d windows
```

### 依赖锁定说明

- `pubspec.lock` 由当前 Flutter SDK 决定：`flutter_test` 内部固定了 `async 2.13.0`、`fake_async 1.3.3`、`leak_tracker 10.0.9`、`vm_service 15.0.0` 等版本，换 Flutter 版本执行 `flutter pub get` 就会重写该文件。
- 请使用上表中的 Flutter 版本开发，不要执行 `flutter pub upgrade`，以保证 `pubspec.lock` 稳定。
- 需要升级依赖时，由同一 Flutter 版本执行 `flutter pub get` 后随提交一起更新，避免不同机器互相覆盖。

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
