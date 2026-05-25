class Cache {
  Cache._privateConstructor();
  static final Cache instance = Cache._privateConstructor();

  final Map<int, String> _session = {};

  String getAccessToken(int userId) {
    return _session[userId] ?? '';
  }

  void setSession({required int userId, required String accessToken}) {
    _session[userId] = accessToken;
  }

  void deleteSession({required int userId}) {
    _session.remove(userId);
  }
}
