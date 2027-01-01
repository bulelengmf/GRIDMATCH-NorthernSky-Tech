import 'package:drift/drift.dart';

import 'match_events_table.dart';

/// Tabel vektor coret video (telestration) terikat ke event_id & video_ms.
@DataClassName('EventDrawingRecord')
class EventDrawings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventId => text()
      .named('event_id')
      .references(MatchEvents, #id, onDelete: KeyAction.cascade)();
  IntColumn get videoMs => integer().named('video_ms')();
  TextColumn get tool => text()();
  TextColumn get colorHex => text().named('color')();
  RealColumn get strokeWidth =>
      real().named('stroke_width').withDefault(const Constant(4.0))();
  TextColumn get pointsJson => text().named('points')();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
}
