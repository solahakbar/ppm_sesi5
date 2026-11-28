import 'package:flutter/material.dart';

/// Kategori yang tersedia untuk filter seminar.
const List<String> eventCategories = ['AI', 'Mobile', 'IoT', 'Cybersecurity'];

const List<String> _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh hasil: 5 Des 2026
String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Contoh hasil: Rp 75.000
String formatRupiah(int nilai) {
  final s = nilai.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

/// Data satu seminar / workshop.
class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.category,
    required this.speaker,
    required this.date,
    required this.days,
    required this.location,
    required this.description,
    required this.price,
    required this.quota,
    required this.color,
    required this.icon,
  });

  final String id;
  final String title;
  final String category;
  final String speaker;

  /// Tanggal hari pertama acara.
  final DateTime date;

  /// Lama acara dalam hari (minimal 1).
  final int days;
  final String location;
  final String description;

  /// Harga tiket dasar (0 = gratis).
  final int price;
  final int quota;

  /// Warna dan ikon dipakai sebagai pengganti gambar poster.
  final Color color;
  final IconData icon;

  DateTime get endDate => date.add(Duration(days: days - 1));

  String get dateLabel => days > 1
      ? '${formatTanggal(date)} - ${formatTanggal(endDate)}'
      : formatTanggal(date);

  String get priceLabel => price == 0 ? 'Gratis' : formatRupiah(price);
}
