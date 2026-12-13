import 'import_snapshot.dart';
import 'user.dart';

/// In-memory debug fixtures and report ordering, separate from persisted imports.
class DebugAppState {
  const DebugAppState({
    this.sort = SortOption.dateDesc,
    this.followers = const {},
    this.following = const {},
    this.whitelist = const {},
    this.viewed = const {},
    this.timeline = const [],
    this.profileChanges,
  });
  final SortOption sort;
  final Map<String, InstagramUser> followers;
  final Map<String, InstagramUser> following;
  final Set<String> whitelist;
  final Set<String> viewed;
  final List<UnfollowInterval> timeline;
  final UnfollowInterval? profileChanges;

  Map<String, dynamic> toJson() => {
    'sort': sort.name,
    'followers': followers.values.map((user) => user.toJson()).toList(),
    'following': following.values.map((user) => user.toJson()).toList(),
    'whitelist': whitelist.toList(),
    'viewed': viewed.toList(),
    'timeline': timeline.map(_intervalJson).toList(),
    'profileChanges': profileChanges == null
        ? null
        : _intervalJson(profileChanges!),
  };

  factory DebugAppState.fromJson(Map<String, dynamic> json) => DebugAppState(
    sort: SortOption.values.byName(json['sort'] as String),
    followers: decodeUsers(json['followers']),
    following: decodeUsers(json['following']),
    whitelist: decodeNames(json['whitelist']),
    viewed: decodeNames(json['viewed']),
    timeline: (json['timeline'] as List)
        .map((value) => _interval(Map<String, dynamic>.from(value as Map)))
        .toList(),
    profileChanges: json['profileChanges'] == null
        ? null
        : _interval(Map<String, dynamic>.from(json['profileChanges'] as Map)),
  );

  static bool validName(Object? value) =>
      value is String && RegExp(r'^[A-Za-z0-9_.]{1,128}$').hasMatch(value);
  static Set<String> decodeNames(Object? value) {
    final names = (value as List).cast<String>();
    if (!names.every(validName)) throw const FormatException('Invalid profile');
    return names.toSet();
  }

  static Map<String, InstagramUser> decodeUsers(Object? value) {
    final users = <String, InstagramUser>{};
    for (final item in value as List) {
      final name = item['username'];
      final timestamp = item['timestamp'];
      if (!validName(name) ||
          timestamp is! int ||
          (timestamp < -8640000000000 || timestamp > 8640000000000) ||
          users.containsKey(name)) {
        throw const FormatException('Invalid profile');
      }
      users[name as String] = InstagramUser(
        username: name,
        timestamp: timestamp,
      );
    }
    return users;
  }

  static Map<String, dynamic> _intervalJson(UnfollowInterval interval) => {
    'previousDate': interval.previousDate.toIso8601String(),
    'currentDate': interval.currentDate.toIso8601String(),
    'previousCount': interval.previousFollowerCount,
    'currentCount': interval.currentFollowerCount,
    'estimated': interval.estimatedDate,
    'users': interval.users.map((user) => user.toJson()).toList(),
    'profiles': [
      for (final profile in interval.profiles)
        {
          'user': profile.user.toJson(),
          'kind': profile.kind.name,
          'previousUsername': profile.previousUsername,
        },
    ],
  };
  static UnfollowInterval _interval(Map<String, dynamic> json) {
    final users = decodeUsers(json['users']);
    final profiles = <TimelineProfile>[];
    for (final profile in json['profiles'] as List) {
      final previous = profile['previousUsername'];
      if (previous != null && !validName(previous)) {
        throw const FormatException('Invalid profile');
      }
      profiles.add(
        TimelineProfile(
          user: decodeUsers([profile['user']]).values.single,
          kind: TimelineProfileKind.values.byName(profile['kind'] as String),
          previousUsername: previous as String?,
        ),
      );
    }
    final result = UnfollowInterval.restored(
      previousDate: DateTime.parse(json['previousDate'] as String),
      currentDate: DateTime.parse(json['currentDate'] as String),
      previousFollowerCount: json['previousCount'] as int,
      currentFollowerCount: json['currentCount'] as int,
      estimatedDate: json['estimated'] as bool,
      users: users.values.toList(),
      profiles: profiles,
    );
    if (result.currentDate.isBefore(result.previousDate) ||
        result.previousFollowerCount < users.length ||
        result.currentFollowerCount < 0 ||
        result.newFollowerCount < 0) {
      throw const FormatException('Invalid timeline');
    }
    return result;
  }
}
