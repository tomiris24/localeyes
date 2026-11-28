import 'package:flutter/material.dart';

import '../data/analytics.dart';
import '../models/account.dart';
import '../models/local_person.dart';
import '../models/meetup.dart';
import '../models/tour.dart';
import 'data_store.dart';

/// App-wide state shared by every screen: saved tours, saved locals, the
/// traveller's interests and the meetups they asked for.
///
/// None of it is invented on the phone any more. [hydrate] fills it from the
/// account the server returned at sign-in, and every change is written back
/// through [onSavedChanged] / [onInterestsChanged] — so a bookmark survives a
/// reinstall and follows the account to another phone.
///
/// The cart is deliberately not here — it lives in `CartBloc` and reaches the
/// tree through `BlocProvider`, so there is exactly one object that knows
/// what has been added.
class AppState extends ChangeNotifier {
  AppState({this.onSavedChanged, this.onInterestsChanged});

  /// Writes the two bookmark lists back to the account.
  final Future<void> Function(Set<String> tourIds, Set<String> localIds)?
  onSavedChanged;

  final Future<void> Function(Set<String> interests)? onInterestsChanged;

  final Set<String> _savedIds = <String>{};
  final Set<String> _savedLocalIds = <String>{};
  List<Meetup> _meetups = <Meetup>[];
  final Set<String> _myInterests = <String>{};

  /// Takes the lists off the account that just signed in.
  void hydrate(Account account) {
    _savedIds
      ..clear()
      ..addAll(account.savedTourIds);
    _savedLocalIds
      ..clear()
      ..addAll(account.savedLocalIds);
    _myInterests
      ..clear()
      ..addAll(account.interests);
    notifyListeners();
  }

  /// Back to an empty app when somebody signs out.
  void clear() {
    _savedIds.clear();
    _savedLocalIds.clear();
    _myInterests.clear();
    _meetups = <Meetup>[];
    notifyListeners();
  }

  void _persistSaved() {
    onSavedChanged?.call(savedIds, savedLocalIds);
  }

  Set<String> get savedIds => Set<String>.unmodifiable(_savedIds);

  List<Tour> get savedTours => DataStore.instance.tours
      .where((Tour t) => _savedIds.contains(t.id))
      .toList();

  bool isSaved(String tourId) => _savedIds.contains(tourId);

  /// Returns true when the tour ends up saved, so the UI can show the right message.
  bool toggleSaved(String tourId) {
    final bool nowSaved = !_savedIds.contains(tourId);
    if (nowSaved) {
      _savedIds.add(tourId);
    } else {
      _savedIds.remove(tourId);
    }
    notifyListeners();
    _persistSaved();
    if (nowSaved) Analytics.track('tour_saved');
    return nowSaved;
  }

  // --- Locals -------------------------------------------------------------

  Set<String> get savedLocalIds => Set<String>.unmodifiable(_savedLocalIds);
  Set<String> get myInterests => Set<String>.unmodifiable(_myInterests);
  List<Meetup> get meetups => List<Meetup>.unmodifiable(_meetups);

  List<LocalPerson> get savedLocals => DataStore.instance.people
      .where((LocalPerson p) => _savedLocalIds.contains(p.id))
      .toList();

  bool isLocalSaved(String localId) => _savedLocalIds.contains(localId);

  /// Returns true when the local ends up saved, so the UI can show the right
  /// message — the same contract as [toggleSaved].
  bool toggleSavedLocal(String localId) {
    final bool nowSaved = !_savedLocalIds.contains(localId);
    if (nowSaved) {
      _savedLocalIds.add(localId);
    } else {
      _savedLocalIds.remove(localId);
    }
    notifyListeners();
    _persistSaved();
    return nowSaved;
  }

  void toggleInterest(String interest) {
    if (!_myInterests.remove(interest)) _myInterests.add(interest);
    notifyListeners();
    onInterestsChanged?.call(myInterests);
  }

  // --- Meetups ------------------------------------------------------------

  /// The requests this account has sent, as the server knows them.
  void setMeetups(List<Meetup> meetups) {
    _meetups = meetups;
    notifyListeners();
  }

  void addMeetup(Meetup meetup) {
    _meetups = <Meetup>[
      meetup,
      ..._meetups.where((Meetup m) => m.localId != meetup.localId),
    ];
    notifyListeners();
  }

  bool hasPendingMeetupWith(String localId) => _meetups.any(
    (Meetup m) => m.localId == localId && m.status == MeetupStatus.pending,
  );
}

/// Makes [AppState] available to the whole widget tree without a state package.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final AppScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget');
    return scope!.notifier!;
  }
}
