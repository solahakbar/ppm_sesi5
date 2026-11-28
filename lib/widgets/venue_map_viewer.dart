import 'package:flutter/material.dart';

/// Denah venue yang dapat digeser dan diperbesar (InteractiveViewer).
class VenueMapViewer extends StatefulWidget {
  const VenueMapViewer({super.key});

  @override
  State<VenueMapViewer> createState() => _VenueMapViewerState();
}

class _VenueMapViewerState extends State<VenueMapViewer> {
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Geser dan cubit untuk memperbesar denah.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            TextButton.icon(
              onPressed: () => _controller.value = Matrix4.identity(),
              icon: const Icon(Icons.zoom_out_map, size: 18),
              label: const Text('Reset'),
            ),
          ],
        ),
        Container(
          height: 320,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: InteractiveViewer(
              transformationController: _controller,
              constrained: false,
              minScale: 0.5,
              maxScale: 4,
              boundaryMargin: const EdgeInsets.all(100),
              child: SizedBox(
                width: 640,
                height: 420,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(color: scheme.surfaceContainerHighest),
                    ),
                    _room(context, 20, 20, 300, 170, 'Aula Utama',
                        Icons.groups, Colors.deepPurple),
                    _room(context, 340, 20, 130, 80, 'Workshop A',
                        Icons.laptop_mac, Colors.teal),
                    _room(context, 490, 20, 130, 80, 'Workshop B',
                        Icons.laptop_mac, Colors.blue),
                    _room(context, 340, 110, 130, 80, 'Lab IoT',
                        Icons.sensors, Colors.green),
                    _room(context, 490, 110, 130, 80, 'Lab Jaringan',
                        Icons.lan, Colors.blueGrey),
                    _room(context, 20, 230, 140, 70, 'Registrasi',
                        Icons.how_to_reg, Colors.orange),
                    _room(context, 180, 230, 200, 70, 'Food Court',
                        Icons.restaurant, Colors.brown),
                    _room(context, 400, 230, 100, 70, 'Musala',
                        Icons.mosque, Colors.cyan),
                    _room(context, 520, 230, 100, 70, 'Toilet',
                        Icons.wc, Colors.pink),
                    _room(context, 240, 340, 160, 56, 'Pintu Masuk',
                        Icons.door_front_door, Colors.red),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _room(
    BuildContext context,
    double left,
    double top,
    double width,
    double height,
    String label,
    IconData icon,
    Color color,
  ) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.18),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(6),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
