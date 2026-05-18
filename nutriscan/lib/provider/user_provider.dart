import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserState {
  final int? userId;
  final String? name;
  final String? email;

  UserState({this.userId, this.name, this.email});
}

class UserNotifier extends StateNotifier<UserState> {
  UserNotifier() : super(UserState());

  void setUser(int userId, String name, String email) {
    state = UserState(userId: userId, name: name, email: email);
  }

  void logout() {
    state = UserState();
  }
}

final userProvider = StateNotifierProvider<UserNotifier, UserState>(
  (ref) => UserNotifier(),
);
