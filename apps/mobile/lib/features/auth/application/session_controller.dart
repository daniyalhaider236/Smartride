import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../data/auth_repository.dart';

/// Where the app is in the sign-in lifecycle.
sealed class SessionState {
  const SessionState();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

class SignedOut extends SessionState {
  const SignedOut({this.notice});
  final String? notice;
}

class SignedIn extends SessionState {
  const SignedIn(this.user);
  final User user;
  bool get isDriver => user.activeRole == Role.driver;
}

class SessionUnreachable extends SessionState {
  const SessionUnreachable(this.failure);
  final ApiFailure failure;
}

class SessionController extends Notifier<SessionState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  SessionState build() {
    ref.listen(sessionExpiredProvider, (_, _) => state = const SignedOut(notice: 'Your session ended. Please sign in again.'));
    Future.microtask(restore);
    return const SessionLoading();
  }

  Future<void> restore() async {
    state = const SessionLoading();
    try {
      final user = await _repo.restore();
      state = user == null ? const SignedOut() : SignedIn(user);
    } on ApiFailure catch (f) {
      state = SessionUnreachable(f);
    }
  }

  void signedIn(User user) => state = SignedIn(user);

  void updated(User user) => state = SignedIn(user);

  /// Deletes the account; on success the app returns to the welcome screen with a confirmation.
  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    state = const SignedOut(notice: 'Your SmartRide account was deleted.');
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const SignedOut();
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Lets GoRouter re-run redirects when the session changes.
class SessionListenable extends ChangeNotifier {
  SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}
