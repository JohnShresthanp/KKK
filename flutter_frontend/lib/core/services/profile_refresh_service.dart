import 'package:flutter/foundation.dart';

/// A simple notification service that lets the profile screen
/// refresh when data changes elsewhere (reviews, watchlist, likes).
class ProfileRefreshService {
  ProfileRefreshService._();

  static final ProfileRefreshService instance = ProfileRefreshService._();

  /// Trigger this to tell profile to refresh.
  final ValueNotifier<int> refreshTrigger = ValueNotifier(0);

  /// Call this from any screen that changes profile-related data.
  void notifyRefresh() {
    refreshTrigger.value++;
  }
}
