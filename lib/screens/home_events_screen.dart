import 'package:flutter/material.dart';

import '../data/sample_events.dart';
import '../models/event_item.dart';
import '../models/registration_ticket.dart';
import '../widgets/event_card.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/venue_map_viewer.dart';
import 'event_registration_screen.dart';
import 'registered_tickets_screen.dart';

/// Layar utama dengan 3 tab: Seminar, Galeri & Denah, Tiket Terdaftar.
class HomeEventsScreen extends StatefulWidget {
  const HomeEventsScreen({super.key});

  @override
  State<HomeEventsScreen> createState() => _HomeEventsScreenState();
}

class _HomeEventsScreenState extends State<HomeEventsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  String _category = 'Semua';
  final List<RegistrationTicket> _tickets = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<EventItem> get _filteredEvents => _category == 'Semua'
      ? sampleEvents
      : sampleEvents.where((e) => e.category == _category).toList();

  Future<void> _openFilter() async {
    final result = await FilterBottomSheet.show(context, _category);
    if (result != null) {
      setState(() => _category = result);
    }
  }

  Future<void> _openRegistration(EventItem event) async {
    final ticket = await Navigator.of(context).push<RegistrationTicket>(
      MaterialPageRoute(builder: (_) => EventRegistrationScreen(event: event)),
    );
    if (ticket != null && mounted) {
      setState(() => _tickets.add(ticket));
      _tabController.animateTo(2);
    }
  }

  void _cancelTicket(RegistrationTicket ticket) {
    setState(() => _tickets.removeWhere((t) => t.id == ticket.id));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tiket ${ticket.code} dibatalkan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('NusaEvent Hub'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          tabs: [
            const Tab(icon: Icon(Icons.event), text: 'Seminar & Workshop'),
            const Tab(
              icon: Icon(Icons.photo_library),
              text: 'Galeri & Denah Venue',
            ),
            Tab(
              icon: Badge(
                label: Text('${_tickets.length}'),
                isLabelVisible: _tickets.isNotEmpty,
                child: const Icon(Icons.confirmation_number),
              ),
              text: 'Tiket Terdaftar',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _centered(_buildEventTab()),
          _centered(_buildGalleryTab()),
          _centered(
            RegisteredTicketsScreen(tickets: _tickets, onCancel: _cancelTicket),
          ),
        ],
      ),
    );
  }

  /// Membatasi lebar konten agar tetap nyaman di layar lebar.
  Widget _centered(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: child,
      ),
    );
  }

  // ---------- Tab 1: Seminar & Workshop ----------
  Widget _buildEventTab() {
    final events = _filteredEvents;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _category == 'Semua'
                      ? '${events.length} acara tersedia'
                      : '${events.length} acara · $_category',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _openFilter,
                icon: const Icon(Icons.filter_list),
                label: Text(_category == 'Semua' ? 'Filter' : _category),
              ),
            ],
          ),
        ),
        Expanded(
          child: events.isEmpty
              ? const Center(child: Text('Tidak ada acara untuk kategori ini'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EventCard(
                        event: event,
                        onTap: () => _openRegistration(event),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ---------- Tab 2: Galeri & Denah Venue ----------
  Widget _buildGalleryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Galeri Poster',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: sampleEvents.length,
          itemBuilder: (context, index) {
            final event = sampleEvents[index];
            return _PosterTile(
              event: event,
              onTap: () => _openRegistration(event),
            );
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Denah Venue',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const VenueMapViewer(),
      ],
    );
  }
}

/// Poster seminar pada galeri (memakai warna dan ikon sebagai pengganti gambar).
class _PosterTile extends StatelessWidget {
  const _PosterTile({required this.event, required this.onTap});

  final EventItem event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: event.color,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(event.icon, size: 40, color: Colors.white),
              const Spacer(),
              Text(
                event.category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                event.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
