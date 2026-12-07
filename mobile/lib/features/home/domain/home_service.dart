import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/home/domain/greeting.dart';

/// The user's profile as the phone keeps it.
abstract interface class LocalProfile {
  /// The name of the user with Firebase UID [userId], or null when the phone
  /// has no profile for them.
  Future<String?> nameOf(String userId);
}

/// What SCR-09 Home shows about the user. Used only while a user is signed
/// in.
final class HomeService {
  HomeService({
    required this._auth,
    required this._profile,
    required this._clock,
  });

  final AuthService _auth;
  final LocalProfile _profile;
  final Clock _clock;

  /// Greets the user by name for the part of the day on the phone's clock.
  /// Works offline: the name comes from the phone.
  Future<Greeting> greeting() async {
    final userId =
        _auth.currentUser?.id ??
        (throw StateError('Home is shown only while signed in.'));
    return Greeting(
      dayPart: DayPart.at(_clock.now().toLocal()),
      name: await _profile.nameOf(userId),
    );
  }
}
