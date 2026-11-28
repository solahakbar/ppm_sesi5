import 'event_item.dart';

/// Tiket hasil pendaftaran peserta.
class RegistrationTicket {
  const RegistrationTicket({
    required this.id,
    required this.event,
    required this.name,
    required this.nim,
    required this.email,
    required this.whatsapp,
    required this.participantType,
    required this.attendanceDate,
    required this.kitName,
    required this.kitPrice,
    required this.donation,
    required this.createdAt,
  });

  final String id;
  final EventItem event;
  final String name;
  final String nim;
  final String email;
  final String whatsapp;
  final String participantType;
  final DateTime attendanceDate;
  final String kitName;
  final int kitPrice;
  final int donation;
  final DateTime createdAt;

  /// Kode tiket yang ditampilkan ke pengguna.
  String get code => 'NEH-${id.substring(id.length - 6)}';

  int get total => event.price + kitPrice + donation;
}
