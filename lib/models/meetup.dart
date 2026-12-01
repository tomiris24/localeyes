import 'json.dart';

/// Where a "let's meet" request stands. A local is a person with a job, not a
/// business, so "declined" is a normal outcome and the app says so plainly.
enum MeetupStatus { pending, accepted, declined }

extension MeetupStatusLabel on MeetupStatus {
  String get label => switch (this) {
    MeetupStatus.pending => 'Waiting for a reply',
    MeetupStatus.accepted => 'Confirmed',
    MeetupStatus.declined => 'Declined',
  };
}

/// One request to meet a local, as the server stores it.
class Meetup {
  const Meetup({
    required this.id,
    required this.localId,
    required this.travellerId,
    required this.travellerName,
    required this.when,
    required this.meetingPlace,
    required this.message,
    required this.status,
  });

  factory Meetup.fromJson(Map<String, dynamic> json) => Meetup(
    id: asString(json['_id'], asString(json['id'])),
    localId: asString(json['localId']),
    travellerId: asString(json['travellerId']),
    travellerName: asString(json['travellerName'], 'A traveller'),
    when: asString(json['when']),
    meetingPlace: asString(json['meetingPlace']),
    message: asString(json['message']),
    status: asEnum(json['status'], MeetupStatus.values, MeetupStatus.pending),
  );

  final String id;
  final String localId;

  /// The account that asked. Empty when the request predates accounts — the
  /// local can still read it, but there is nobody to open a chat with.
  final String travellerId;

  final String travellerName;
  final String when;
  final String meetingPlace;
  final String message;
  final MeetupStatus status;
}
