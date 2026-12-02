import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:window_manager/window_manager.dart';

import 'main_page/file_drop.dart';
import 'main_page/resize_opt.dart';
import 'about_dialog.dart';

var pattern1 = 'yyyy-MM-dd_HH-mm-ss';
var pattern2 = 'yyyyMMdd-HHmmss';

String generatePhotoName(String pattern) {
  var now = DateTime.now();
  var formatter = DateFormat(pattern);
  String formattedTime = formatter.format(now);
  return "photo_$formattedTime";
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // selected apk files
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // 启动后静默检查一次更新，仅在发现新版本时提示。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        checkForUpdatesOnStartup(context);
      }
    });
  }

  void copyToClipboard(String text, {String? snackBarText}) async {
    await Clipboard.setData(ClipboardData(text: text));
    // 可选：显示一个提示给用户，告诉他们文本已经被复制
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(snackBarText ?? "Text copied to clipboard")),
    );
  }

  Future<void> _confirmExit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('退出'),
            content: const Text('确定要退出应用吗？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('退出'),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: scaffoldMessengerKey,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wallpaper Tools'),
          actions: [
            IconButton(
              tooltip: '关于',
              onPressed: () => showAboutDialogWidget(context),
              icon: const Icon(Icons.info_outline),
            ),
            IconButton(
              tooltip: '退出',
              onPressed: _confirmExit,
              icon: const Icon(Icons.power_settings_new),
            ),
          ],
        ),
        body: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(flex: 8, child: FileDropWidget()),
                    Flexible(flex: 5, child: ResizeOpt()),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton(
                    onPressed: () {
                      // Take a photo and save it to the device
                      String photoName = generatePhotoName(pattern1);

                      copyToClipboard(
                        photoName,
                        snackBarText: "Photo saved as $photoName",
                      );
                    },
                    child: Text("Take a photo name by pattern1"),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: () {
                      // Take a photo and save it to the device
                      String photoName = generatePhotoName(pattern2);

                      copyToClipboard(
                        photoName,
                        snackBarText: "Photo saved as $photoName",
                      );
                    },
                    child: Text("Take a photo name by pattern2"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
