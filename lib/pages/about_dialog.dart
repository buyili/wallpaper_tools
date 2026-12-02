import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/release_service.dart';

/// 打开发布页。
Future<void> openReleasePage(String url) async {
  if (url.isEmpty) {
    return;
  }
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// 显示「关于」对话框：当前版本、检查更新与历史版本。
Future<void> showAboutDialogWidget(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => const AboutDialogWidget(),
  );
}

/// 启动时静默检查更新，仅在发现新版本时提示。
Future<void> checkForUpdatesOnStartup(BuildContext context) async {
  try {
    final info = await PackageInfo.fromPlatform();
    final release = await ReleaseService().findUpdate(info.version);
    if (release != null && context.mounted) {
      await showUpdateAvailableDialog(context, release, info.version);
    }
  } catch (_) {
    // 后台检查失败时静默忽略，不打扰用户。
  }
}

/// 提示发现新版本，可跳转到发布页下载。
Future<void> showUpdateAvailableDialog(
  BuildContext context,
  ReleaseInfo release,
  String currentVersion,
) {
  return showDialog<void>(
    context: context,
    builder:
        (dialogContext) => AlertDialog(
          title: Text('发现新版本 ${release.tagName}'),
          content: Text('当前版本 $currentVersion，最新版本 ${release.version}。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('稍后'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                openReleasePage(release.htmlUrl);
              },
              child: const Text('前往下载'),
            ),
          ],
        ),
  );
}

class AboutDialogWidget extends StatefulWidget {
  const AboutDialogWidget({super.key});

  @override
  State<AboutDialogWidget> createState() => _AboutDialogWidgetState();
}

class _AboutDialogWidgetState extends State<AboutDialogWidget> {
  String? _currentVersion;
  List<ReleaseInfo> _releases = const [];
  bool _loading = true;
  String? _error;
  String? _checkMessage;
  ReleaseInfo? _latest;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) {
      return;
    }
    setState(() => _currentVersion = info.version);
    await _loadReleases();
  }

  Future<void> _loadReleases() async {
    setState(() {
      _loading = true;
      _error = null;
      _checkMessage = null;
      _latest = null;
    });
    try {
      final releases = await ReleaseService().fetchReleases();
      if (!mounted) {
        return;
      }
      setState(() {
        _releases = releases;
        _loading = false;
      });
      _checkForUpdate(releases);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = '获取版本信息失败，请检查网络后重试';
        _loading = false;
      });
    }
  }

  void _checkForUpdate(List<ReleaseInfo> releases) {
    final current = _currentVersion;
    if (current == null) {
      return;
    }
    ReleaseInfo? latest;
    for (final release in releases) {
      if (release.prerelease || release.version.isEmpty) {
        continue;
      }
      if (latest == null ||
          compareVersions(release.version, latest.version) > 0) {
        latest = release;
      }
    }
    if (latest == null) {
      setState(() => _checkMessage = '暂无发布记录');
      return;
    }
    final latestRelease = latest;
    final hasUpdate = compareVersions(latestRelease.version, current) > 0;
    setState(() {
      _latest = hasUpdate ? latestRelease : null;
      _checkMessage = hasUpdate ? '发现新版本 ${latestRelease.tagName}' : '已是最新版本';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final releasesUrl =
        'https://github.com/${ReleaseService.owner}/${ReleaseService.repo}/releases';

    return AlertDialog(
      title: const Text('关于'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Wallpaper Tools', style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                _currentVersion == null ? '读取版本中…' : '当前版本 v$_currentVersion',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.tonalIcon(
                    onPressed: _loading ? null : _loadReleases,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('检查更新'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => openReleasePage(releasesUrl),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('发布页'),
                  ),
                ],
              ),
              if (_checkMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _checkMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        _latest == null
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.primary,
                  ),
                ),
                if (_latest != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => openReleasePage(_latest!.htmlUrl),
                      child: const Text('前往下载'),
                    ),
                  ),
              ],
              const Divider(height: 24),
              Text('历史版本', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                )
              else if (_releases.isEmpty)
                Text('暂无发布记录', style: theme.textTheme.bodyMedium)
              else
                ..._releases.map(_buildReleaseTile),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  Widget _buildReleaseTile(ReleaseInfo release) {
    final theme = Theme.of(context);
    final date =
        release.publishedAt == null
            ? ''
            : DateFormat('yyyy-MM-dd').format(release.publishedAt!.toLocal());
    final body = release.body.trim();

    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Row(
        children: [
          Text(
            release.tagName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (release.prerelease) ...[
            const SizedBox(width: 6),
            Text(
              '预发布',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const Spacer(),
          Text(date, style: theme.textTheme.bodySmall),
        ],
      ),
      subtitle:
          body.isEmpty
              ? null
              : Text(body, maxLines: 3, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.open_in_new, size: 16),
      onTap: () => openReleasePage(release.htmlUrl),
    );
  }
}
