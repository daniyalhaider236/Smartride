import 'package:smartride_api/smartride_api.dart';

/// Pure wording and next-step rules for a live trip (Task-4.6 / Task-4.14), kept apart from widgets for tests.

/// The driver's next tap for a rider, or null when nothing is left to do for them.
({String action, String label})? nextStep(TripMember m) => switch (m.status) {
      MemberStatus.waiting => (action: 'arrived', label: "I've arrived"),
      MemberStatus.driverArrived => (action: 'onboard', label: 'Rider on board'),
      MemberStatus.onboard => (action: 'dropped_off', label: 'Dropped off'),
      _ => null,
    };

String memberStatusLabel(MemberStatus s) => switch (s) {
      MemberStatus.waiting => 'Waiting at pickup',
      MemberStatus.driverArrived => 'Driver arrived',
      MemberStatus.onboard => 'On board',
      MemberStatus.droppedOff => 'Dropped off',
      MemberStatus.noShow => 'Missed',
      _ => '',
    };

/// The line a rider sees at the top of the live trip.
String riderHeadline(Trip trip) {
  if (trip.status == TripStatus.cancelled) return 'This trip was cancelled';
  final me = trip.members.isEmpty ? null : trip.members.first;
  if (me?.status == MemberStatus.noShow) return 'You were marked as missed';
  if (trip.status == TripStatus.completed || me?.status == MemberStatus.droppedOff) return "You've arrived";
  if (trip.status == TripStatus.planned) return "Your driver hasn't set off yet";
  return switch (me?.status) {
    MemberStatus.driverArrived => 'Your driver is here',
    MemberStatus.onboard => 'On your way',
    _ => 'Your driver is on the way',
  };
}

/// The line a driver sees at the top of the live trip.
String driverHeadline(Trip trip) => switch (trip.status) {
      TripStatus.planned => 'Ready when you are',
      TripStatus.inProgress => trip.members.any((m) => nextStep(m) != null) ? 'Trip in progress' : 'All riders done',
      TripStatus.completed => 'Trip complete',
      _ => 'This trip was cancelled',
    };

/// Driver may complete once nobody is still on board (waiting riders become missed).
bool canComplete(Trip trip) =>
    trip.status == TripStatus.inProgress && trip.members.every((m) => m.status != MemberStatus.onboard);

/// Completion summary for the driver, e.g. "2 dropped off · 1 missed".
String completionSummary(Trip trip) {
  final done = trip.members.where((m) => m.status == MemberStatus.droppedOff).length;
  final missed = trip.members.where((m) => m.status == MemberStatus.noShow).length;
  final parts = ['$done dropped off', if (missed > 0) '$missed missed'];
  return parts.join(' · ');
}

/// A position older than 60 s is shown as a weak signal (realtime.md).
bool isStale(VehiclePosition p, DateTime now) => now.difference(p.eventTime).inSeconds > 60;

/// Short duration text for the summary, e.g. "18 min".
String tripDuration(Trip trip) {
  final s = trip.startedAt, e = trip.completedAt;
  if (s == null || e == null) return '';
  final m = e.difference(s).inMinutes;
  return m < 1 ? 'under a minute' : '$m min';
}
