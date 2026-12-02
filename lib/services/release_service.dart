import 'dart:convert';

import 'package:http/http.dart' as http;

/// GitHub Releases 中的一条发布记录。
class ReleaseInfo {
  const ReleaseInfo({
    required this.tagName,
    required this.name,
    required this.body,
    required this.htmlUrl,
    required this.publishedAt,
    required this.prerelease,
  });

  factory ReleaseInfo.fromJson(Map<String, dynamic> json) {
    return ReleaseInfo(
      tagName: json['tag_name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      body: json['body'] as String? ?? '',
      htmlUrl: json['html_url'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
      prerelease: json['prerelease'] as bool? ?? false,
    );
  }

  final String tagName;
  final String name;
  final String body;
  final String htmlUrl;
  final DateTime? publishedAt;
  final bool prerelease;

  /// 去掉 tag 前缀 v 后的版本号。
  String get version => tagName.replaceFirst(RegExp(r'^[vV]'), '');
}

/// 读取 GitHub Releases，用于版本信息、历史版本与更新检查。
class ReleaseService {
  ReleaseService({http.Client? client}) : _client = client ?? http.Client();

  static const String owner = 'buyili';
  static const String repo = 'wallpaper_tools';

  final http.Client _client;

  /// 拉取最近的发布记录，按发布时间从新到旧。
  Future<List<ReleaseInfo>> fetchReleases() async {
    final uri = Uri.parse(
      'https://api.github.com/repos/$owner/$repo/releases?per_page=20',
    );
    final response = await _client
        .get(uri, headers: {'Accept': 'application/vnd.github+json'})
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('GitHub API ${response.statusCode}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map(ReleaseInfo.fromJson)
        .toList();
  }

  /// 返回最新的、比 [currentVersion] 更新的正式版本，没有则返回 null。
  Future<ReleaseInfo?> findUpdate(String currentVersion) async {
    final releases = await fetchReleases();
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
    if (latest == null ||
        compareVersions(latest.version, currentVersion) <= 0) {
      return null;
    }
    return latest;
  }
}

/// 比较版本号，返回 1 / 0 / -1，忽略 build 后缀。
int compareVersions(String a, String b) {
  List<int> parse(String value) =>
      value
          .split('+')
          .first
          .split('.')
          .map((segment) => int.tryParse(segment) ?? 0)
          .toList();

  final left = parse(a);
  final right = parse(b);
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) {
      return l.compareTo(r);
    }
  }
  return 0;
}
