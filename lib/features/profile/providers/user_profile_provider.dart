import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../habits/providers/habits_provider.dart';
import '../models/user_profile.dart';

final userProfileStreamProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(firestoreServiceProvider).watchUserProfile();
});

final userProfileProvider = Provider<UserProfile?>((ref) {
  return ref.watch(userProfileStreamProvider).valueOrNull;
});
