/// A doctor visit (FR-22).
class Appointment {
  const Appointment({required this.id, required this.title, required this.dateTime, this.place, this.notes});

  final int id;
  final String title;
  final DateTime dateTime;
  final String? place;
  final String? notes;
}
