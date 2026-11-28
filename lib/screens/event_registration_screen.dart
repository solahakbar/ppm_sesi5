import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event_item.dart';
import '../models/registration_ticket.dart';

/// Pilihan seminar kit beserta harganya.
const Map<String, int> _kitOptions = {
  'Tanpa Seminar Kit': 0,
  'Kit Basic': 25000,
  'Kit Premium': 75000,
};

/// Formulir pendaftaran tiket seminar.
class EventRegistrationScreen extends StatefulWidget {
  const EventRegistrationScreen({super.key, required this.event});

  final EventItem event;

  @override
  State<EventRegistrationScreen> createState() =>
      _EventRegistrationScreenState();
}

class _EventRegistrationScreenState extends State<EventRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _waController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String _participantType = 'Mahasiswa';
  DateTime? _attendanceDate;
  String _kit = 'Tanpa Seminar Kit';
  double _donation = 0;
  bool _isLoading = false;

  int get _kitPrice => _kitOptions[_kit] ?? 0;
  int get _total => widget.event.price + _kitPrice + _donation.round();

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  // ---------- Validator ----------
  String? _validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Nama lengkap wajib diisi';
    if (text.length < 3) return 'Nama minimal 3 karakter';
    return null;
  }

  String? _validateNim(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'NIM wajib diisi';
    if (!RegExp(r'^\d{8,12}$').hasMatch(text)) {
      return 'NIM harus 8-12 digit angka';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(text)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validateWhatsapp(String? value) {
    final text = (value ?? '').replaceAll(' ', '');
    if (text.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (!RegExp(r'^(\+62|62|0)8[1-9][0-9]{7,10}$').hasMatch(text)) {
      return 'Contoh format: 081234567890';
    }
    return null;
  }

  // ---------- Aksi ----------
  Future<void> _pickDate() async {
    final event = widget.event;
    final picked = await showDatePicker(
      context: context,
      initialDate: _attendanceDate ?? event.date,
      firstDate: event.date,
      lastDate: event.endDate,
      helpText: 'Pilih tanggal kehadiran',
    );
    if (picked != null) {
      setState(() {
        _attendanceDate = picked;
        _dateController.text = formatTanggal(picked);
      });
    }
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Periksa kembali data yang belum valid.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    // Simulasi proses pengiriman data ke server.
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final now = DateTime.now();
    final ticket = RegistrationTicket(
      id: now.microsecondsSinceEpoch.toString(),
      event: widget.event,
      name: _nameController.text.trim(),
      nim: _nimController.text.trim(),
      email: _emailController.text.trim(),
      whatsapp: _waController.text.trim(),
      participantType: _participantType,
      attendanceDate: _attendanceDate!,
      kitName: _kit,
      kitPrice: _kitPrice,
      donation: _donation.round(),
      createdAt: now,
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pendaftaran berhasil! Tiket ${ticket.code} sudah aktif.',
        ),
      ),
    );
    Navigator.of(context).pop(ticket);
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendaftaran Tiket'),
        bottom: _isLoading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AbsorbPointer(
                absorbing: _isLoading,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ringkasan acara
                      Card(
                        margin: EdgeInsets.zero,
                        color: scheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Icon(event.icon, size: 36, color: event.color),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: scheme.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${event.dateLabel} · ${event.location}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: scheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Data diri
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateName,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nimController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'NIM',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateNim,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _waController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp',
                          hintText: '081234567890',
                          prefixIcon: Icon(Icons.chat),
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateWhatsapp,
                      ),
                      const SizedBox(height: 20),

                      // Tipe peserta
                      const Text(
                        'Tipe Peserta',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: 'Mahasiswa',
                            label: Text('Mahasiswa'),
                          ),
                          ButtonSegment(value: 'Dosen', label: Text('Dosen')),
                          ButtonSegment(value: 'Umum', label: Text('Umum')),
                        ],
                        selected: {_participantType},
                        onSelectionChanged: (value) {
                          setState(() => _participantType = value.first);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Tanggal kehadiran
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Kehadiran',
                          prefixIcon: Icon(Icons.calendar_month),
                          suffixIcon: Icon(Icons.arrow_drop_down),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Pilih tanggal kehadiran'
                            : null,
                      ),
                      const SizedBox(height: 20),

                      // Seminar kit
                      DropdownMenu<String>(
                        expandedInsets: EdgeInsets.zero,
                        label: const Text('Paket Seminar Kit'),
                        leadingIcon: const Icon(Icons.card_giftcard),
                        initialSelection: _kit,
                        dropdownMenuEntries: [
                          for (final entry in _kitOptions.entries)
                            DropdownMenuEntry(
                              value: entry.key,
                              label: entry.value == 0
                                  ? entry.key
                                  : '${entry.key} (+${formatRupiah(entry.value)})',
                            ),
                        ],
                        onSelected: (value) {
                          if (value != null) setState(() => _kit = value);
                        },
                      ),
                      const SizedBox(height: 20),

                      // Donasi
                      Text(
                        'Donasi sukarela: ${formatRupiah(_donation.round())}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Slider(
                        value: _donation,
                        min: 0,
                        max: 100000,
                        divisions: 20,
                        label: formatRupiah(_donation.round()),
                        onChanged: (value) => setState(() => _donation = value),
                      ),

                      // Persetujuan tata tertib
                      FormField<bool>(
                        initialValue: false,
                        validator: (value) => value == true
                            ? null
                            : 'Anda harus menyetujui tata tertib acara',
                        builder: (state) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: state.value ?? false,
                              onChanged: (value) => state.didChange(value),
                              title: const Text(
                                'Saya menyetujui tata tertib acara',
                              ),
                            ),
                            if (state.hasError)
                              Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Text(
                                  state.errorText!,
                                  style: TextStyle(
                                    color: scheme.error,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Ringkasan biaya
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total pembayaran',
                              style: TextStyle(
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              _total == 0 ? 'Gratis' : formatRupiah(_total),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tombol kirim
                      FilledButton.icon(
                        onPressed: _isLoading ? null : _submit,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.confirmation_number),
                        label: Text(
                          _isLoading ? 'Memproses...' : 'Daftar Sekarang',
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
