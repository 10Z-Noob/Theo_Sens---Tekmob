import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter_compass/flutter_compass.dart';

void main() => runApp(const SensorFusionApp());

class SensorFusionApp extends StatelessWidget {
  const SensorFusionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensor Fusion',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const SensorFusionPage(),
    );
  }
}

class SensorFusionPage extends StatefulWidget {
  const SensorFusionPage({super.key});

  @override
  State<SensorFusionPage> createState() => _SensorFusionPageState();
}

class _SensorFusionPageState extends State<SensorFusionPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  double accelX = 0, accelY = 0, accelZ = 0;
  double gyroX = 0, gyroY = 0, gyroZ = 0;
  double heading = 0;

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _compassSub;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _accelSub = accelerometerEventStream().listen((e) {
      setState(() {
        accelX = e.x;
        accelY = e.y;
        accelZ = e.z;
      });
    });

    _gyroSub = gyroscopeEventStream().listen((e) {
      setState(() {
        gyroX = e.x;
        gyroY = e.y;
        gyroZ = e.z;
      });
    });

    _compassSub = FlutterCompass.events?.listen((e) {
      setState(() {
        heading = e.heading ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _compassSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Fusion'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.speed), text: 'Accelerometer'),
            Tab(icon: Icon(Icons.rotate_right), text: 'Gyroscope'),
            Tab(icon: Icon(Icons.explore), text: 'Compass'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: TabBarView(
              controller: _tabController,
              children: [
                _AccelerometerTab(
                    accelX: accelX, accelY: accelY, accelZ: accelZ),
                _GyroscopeTab(gyroX: gyroX, gyroY: gyroY, gyroZ: gyroZ),
                _CompassTab(heading: heading),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: _Cube3DVisualization(
              pitch: gyroX,
              roll: gyroY,
              heading: heading,
              accelX: accelX,
              accelY: accelY,
              accelZ: accelZ,
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final String title;
  final String xLabel, yLabel, zLabel;
  final double x, y, z;
  final IconData icon;

  const _SensorCard({
    required this.title,
    required this.xLabel,
    required this.yLabel,
    required this.zLabel,
    required this.x,
    required this.y,
    required this.z,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            _buildRow(xLabel, x, Colors.red),
            const SizedBox(height: 8),
            _buildRow(yLabel, y, Colors.green),
            const SizedBox(height: 8),
            _buildRow(zLabel, z, Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, double value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$label: ',
            style: TextStyle(
                fontSize: 18, color: color, fontWeight: FontWeight.bold)),
        Text(
          value.toStringAsFixed(2),
          style: const TextStyle(fontSize: 22, fontFamily: 'monospace'),
        ),
      ],
    );
  }
}

class _AccelerometerTab extends StatelessWidget {
  final double accelX, accelY, accelZ;

  const _AccelerometerTab(
      {required this.accelX, required this.accelY, required this.accelZ});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _SensorCard(
        title: 'Accelerometer (m/s\u00b2)',
        xLabel: 'X',
        yLabel: 'Y',
        zLabel: 'Z',
        x: accelX,
        y: accelY,
        z: accelZ,
        icon: Icons.speed,
      ),
    );
  }
}

class _GyroscopeTab extends StatelessWidget {
  final double gyroX, gyroY, gyroZ;

  const _GyroscopeTab(
      {required this.gyroX, required this.gyroY, required this.gyroZ});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _SensorCard(
        title: 'Gyroscope (rad/s)',
        xLabel: 'Pitch',
        yLabel: 'Roll',
        zLabel: 'Yaw',
        x: gyroX,
        y: gyroY,
        z: gyroZ,
        icon: Icons.rotate_right,
      ),
    );
  }
}

class _CompassTab extends StatelessWidget {
  final double heading;

  const _CompassTab({required this.heading});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.explore, size: 28),
                  SizedBox(width: 8),
                  Text('Compass',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 200,
                height: 200,
                child: CustomPaint(
                  painter: _CompassPainter(heading: heading),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${heading.toStringAsFixed(1)}\u00b0',
                style: const TextStyle(fontSize: 32, fontFamily: 'monospace'),
              ),
              Text(
                _directionLabel(heading),
                style: TextStyle(fontSize: 18, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _directionLabel(double h) {
    if (h >= 337.5 || h < 22.5) return 'North';
    if (h >= 22.5 && h < 67.5) return 'NE';
    if (h >= 67.5 && h < 112.5) return 'East';
    if (h >= 112.5 && h < 157.5) return 'SE';
    if (h >= 157.5 && h < 202.5) return 'South';
    if (h >= 202.5 && h < 247.5) return 'SW';
    if (h >= 247.5 && h < 292.5) return 'West';
    return 'NW';
  }
}

class _CompassPainter extends CustomPainter {
  final double heading;

  _CompassPainter({required this.heading});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final bgPaint = Paint()
      ..color = Colors.grey[850]!
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, borderPaint);

    for (int i = 0; i < 36; i++) {
      final angle = (i * 10 - heading) * pi / 180;
      final isMain = i % 9 == 0;
      final inner = radius * (isMain ? 0.8 : 0.85);
      final outer = radius * (isMain ? 0.9 : 0.88);
      canvas.drawLine(
        center + Offset(cos(angle) * inner, sin(angle) * inner),
        center + Offset(cos(angle) * outer, sin(angle) * outer),
        Paint()
          ..color = isMain ? Colors.white : Colors.grey
          ..strokeWidth = isMain ? 2 : 1,
      );
    }

    const labels = ['N', 'E', 'S', 'W'];
    for (int i = 0; i < 4; i++) {
      final angle = (i * 90.0 - heading) * pi / 180;
      final pos = center +
          Offset(cos(angle) * radius * 0.65, sin(angle) * radius * 0.65);
      final tp = TextPainter(
        text: TextSpan(
            text: labels[i],
            style: TextStyle(
                color: i == 0 ? Colors.red : Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    final needleAngle = (-heading) * pi / 180;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(needleAngle);
    canvas.drawLine(
      const Offset(0, 0) - Offset(0, radius * 0.3),
      const Offset(0, 0) - Offset(0, radius * 0.85),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(0, 0) + Offset(0, radius * 0.3),
      const Offset(0, 0) + Offset(0, radius * 0.85),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(0, 0), 5, Paint()..color = Colors.grey[300]!);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) => old.heading != heading;
}

class _Cube3DVisualization extends StatefulWidget {
  final double pitch;
  final double roll;
  final double heading;
  final double accelX;
  final double accelY;
  final double accelZ;

  const _Cube3DVisualization({
    required this.pitch,
    required this.roll,
    required this.heading,
    required this.accelX,
    required this.accelY,
    required this.accelZ,
  });

  @override
  State<_Cube3DVisualization> createState() => _Cube3DVisualizationState();
}

class _Cube3DVisualizationState extends State<_Cube3DVisualization>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              '3D Orientation',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: _CubePainter(
                      pitch: widget.pitch,
                      roll: widget.roll,
                      heading: widget.heading,
                      accelX: widget.accelX,
                      accelY: widget.accelY,
                      accelZ: widget.accelZ,
                      time: _animController.value,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CubePainter extends CustomPainter {
  final double pitch;
  final double roll;
  final double heading;
  final double accelX;
  final double accelY;
  final double accelZ;
  final double time;

  _CubePainter({
    required this.pitch,
    required this.roll,
    required this.heading,
    required this.accelX,
    required this.accelY,
    required this.accelZ,
    required this.time,
  });

  static const _vertices = [
    -1.0, -1.0, -1.0,
     1.0, -1.0, -1.0,
     1.0,  1.0, -1.0,
    -1.0,  1.0, -1.0,
    -1.0, -1.0,  1.0,
     1.0, -1.0,  1.0,
     1.0,  1.0,  1.0,
    -1.0,  1.0,  1.0,
  ];

  static const _edges = [
    [0, 1], [1, 2], [2, 3], [3, 0],
    [4, 5], [5, 6], [6, 7], [7, 4],
    [0, 4], [1, 5], [2, 6], [3, 7],
  ];

  static const _faces = [
    [0, 1, 2, 3],
    [4, 5, 6, 7],
    [0, 1, 5, 4],
    [2, 3, 7, 6],
    [0, 3, 7, 4],
    [1, 2, 6, 5],
  ];

  static const _faceColors = [
    Color(0x4DFF0000), Color(0x4D0000FF), Color(0x4D00FF00),
    Color(0x4DFFFF00), Color(0x4D800080), Color(0x4DFFA500),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final s = min(size.width, size.height) * 0.25;

    final rx = pitch * 0.5 + sin(time * 2 * pi) * 0.1;
    final ry = roll * 0.5 + cos(time * 2 * pi) * 0.1;
    final rz = heading * pi / 180;
    final cosRz = cos(rz), sinRz = sin(rz);
    final cosRy = cos(ry), sinRy = sin(ry);
    final cosRx = cos(rx), sinRx = sin(rx);

    final projected = List<_V3>.generate(8, (i) {
      var x = _vertices[i * 3], y = _vertices[i * 3 + 1], z = _vertices[i * 3 + 2];

      var tx = x * cosRz - y * sinRz;
      var ty = x * sinRz + y * cosRz;

      var ttx = tx * cosRy + z * sinRy;
      z = -tx * sinRy + z * cosRy;
      tx = ttx;

      var tty = ty * cosRx - z * sinRx;
      z = ty * sinRx + z * cosRx;
      ty = tty;

      final scale = 1.0 / (1.0 + z * 0.3);
      return _V3(cx + tx * s * scale, cy + ty * s * scale, z);
    });

    final order = List.generate(6, (i) => i);
    order.sort((a, b) {
      final za = _faces[a].map((i) => projected[i].z).reduce((a,b) => a+b) / 4;
      final zb = _faces[b].map((i) => projected[i].z).reduce((a,b) => a+b) / 4;
      return zb.compareTo(za);
    });

    for (final fi in order) {
      final face = _faces[fi];
      final path = Path();
      path.moveTo(projected[face[0]].x, projected[face[0]].y);
      for (int j = 1; j < face.length; j++) {
        path.lineTo(projected[face[j]].x, projected[face[j]].y);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = _faceColors[fi]);
    }

    for (final edge in _edges) {
      canvas.drawLine(
        Offset(projected[edge[0]].x, projected[edge[0]].y),
        Offset(projected[edge[1]].x, projected[edge[1]].y),
        Paint()..color = Colors.white..strokeWidth = 2,
      );
    }

    final gAngle = atan2(accelY, accelX);
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + cos(gAngle) * 30, cy + sin(gAngle) * 30),
      Paint()
        ..color = Colors.cyan
        ..strokeWidth = 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _CubePainter oldDelegate) => true;
}

class _V3 {
  final double x, y, z;
  const _V3(this.x, this.y, this.z);
}
