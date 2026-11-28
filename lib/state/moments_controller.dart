import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/trip_moment.dart';

/// The photo diary, kept on the phone the way the trip notes are.
///
/// The whole list is one JSON string in [LocalStore.momentsKey]: it is always
/// read together and one `setString` after a change is simpler — and atomic —
/// than a key per entry.
class MomentsController extends ChangeNotifier {
  MomentsController() {
    _moments = _read();
  }

  late List<TripMoment> _moments;

  /// Newest first — the diary is read from the top.
  List<TripMoment> get moments => List<TripMoment>.unmodifiable(_moments);

  bool get isEmpty => _moments.isEmpty;

  Future<void> add(TripMoment moment) {
    _moments = <TripMoment>[moment, ..._moments];
    notifyListeners();
    return _save();
  }

  Future<void> remove(String id) {
    _moments = _moments.where((TripMoment m) => m.id != id).toList();
    notifyListeners();
    return _save();
  }

  /// Puts an entry back where it was, for the UNDO on the delete SnackBar.
  Future<void> restore(TripMoment moment, int index) {
    final List<TripMoment> next = List<TripMoment>.of(_moments);
    next.insert(index.clamp(0, next.length), moment);
    _moments = next;
    notifyListeners();
    return _save();
  }

  /// Re-reads the disk — what a test uses to prove a second launch sees the
  /// same diary.
  void reload() {
    _moments = _read();
    notifyListeners();
  }

  List<TripMoment> _read() {
    final String? raw = LocalStore.momentsJson;
    if (raw == null || raw.isEmpty) return <TripMoment>[];

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <TripMoment>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TripMoment.fromJson)
          .toList();
    } on FormatException {
      // A half-written file should not take the screen down.
      return <TripMoment>[];
    }
  }

  Future<void> _save() => LocalStore.setMomentsJson(
    jsonEncode(<Map<String, dynamic>>[
      for (final TripMoment moment in _moments) moment.toJson(),
    ]),
  );
}
