import 'package:flutter/material.dart';

import '../models/sensor.dart';

class SensorCard extends StatelessWidget {
  final Sensor sensor;
  const SensorCard({super.key, required this.sensor});

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.sensors)),
      title: Text(sensor.namaSensor),
      subtitle: Text(
        '${sensor.jenisSensor} • ${sensor.lokasiLahan}\nAmbang batas: ${sensor.ambangBatas ?? '-'}',
      ),
      isThreeLine: true,
    ),
  );
}
