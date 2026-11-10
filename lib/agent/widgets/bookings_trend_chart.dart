import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class BookingsTrendChart extends StatefulWidget {
  const BookingsTrendChart({super.key});

  @override
  State<BookingsTrendChart> createState() => _BookingsTrendChartState();
}

class _BookingsTrendChartState extends State<BookingsTrendChart> {
  int _selectedTab = 0; // 0: Last 1 Year (12 Months), 1: Last 3 Months

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF), // Unique Acoustic Soft Royal Blue Tint
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF93C5FD), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Title & Two Tabs Bar (Overflow-Proof Header Row)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    color: Color(0xFF2563EB),
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Bookings Trend & Velocity',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // MoM Growth Badge Right
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.trending_up_rounded, color: Color(0xFF16A34A), size: 12),
                        SizedBox(width: 3),
                        Text(
                          '+18.4% MoM',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Two Tabs (Last 3 Months & 12 Months Overview)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF93C5FD)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(0, 'Last 3 Months (Jun - Aug)'),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _buildTabButton(1, '12 Months Overview'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Metrics Summary Row (Without Avg. Pilgrim Val)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF93C5FD).withOpacity(0.6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMiniIndicator(
                  _selectedTab == 0 ? '3-Mo. Bookings' : 'Annual Total',
                  _selectedTab == 0 ? '688 Total' : '2,433 Bookings',
                  Icons.confirmation_number_outlined,
                ),
                Container(height: 20, width: 1, color: const Color(0xFFBFDBFE)),
                _buildMiniIndicator('Peak Month', 'June (248)', Icons.star_rounded),
                Container(height: 20, width: 1, color: const Color(0xFFBFDBFE)),
                _buildMiniIndicator('MoM Velocity', '+18.4% Growth', Icons.trending_up_rounded),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Render Flexible Height Chart with Ample Space for Text Badges
          if (_selectedTab == 0)
            _buildLast3MonthsChart()
          else
            _buildCurrentYear12MonthsChart(),
        ],
      ),
    );
  }

  Widget _buildMiniIndicator(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF2563EB), size: 12),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1E40AF),
            fontSize: 9.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // 1. Last 3 Months Chart View (Jun, Jul, Aug)
  Widget _buildLast3MonthsChart() {
    return SizedBox(
      height: 210, // Flexible, spacious height
      width: double.infinity,
      child: CustomPaint(
        painter: Last3MonthsTrendPainter(),
      ),
    );
  }

  // 2. Last 1 Year 12 Months Scrollable Chart View (Jan - Dec)
  Widget _buildCurrentYear12MonthsChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.swipe_left_rounded, color: Color(0xFF2563EB), size: 14),
            SizedBox(width: 4),
            Text(
              'Scroll horizontally to view all 12 months booking counts',
              style: TextStyle(
                color: Color(0xFF1E40AF),
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            height: 210, // Flexible, spacious height
            width: 650,
            child: CustomPaint(
              painter: CurrentYear12MonthsTrendPainter(),
            ),
          ),
        ),
      ],
    );
  }
}

// Custom Painter for Last 3 Months (Jun, Jul, Aug)
class Last3MonthsTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double leftPadding = 35.0;
    final double topPadding = 32.0; // Generous space above peak points
    final double bottomPadding = 25.0;
    final double chartWidth = size.width - leftPadding - 20.0;
    final double chartHeight = size.height - bottomPadding - topPadding;

    // Y-Axis grid lines & labels (250, 200, 150, 100, 50, 0)
    final yLabels = ['250', '200', '150', '100', '50', '0'];
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFBFDBFE).withOpacity(0.6)
      ..strokeWidth = 1.0;

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < yLabels.length; i++) {
      final y = topPadding + chartHeight * (i / (yLabels.length - 1));

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width, y),
        gridPaint,
      );

      textPainter.text = TextSpan(
        text: yLabels[i],
        style: const TextStyle(
          color: Color(0xFF1E40AF),
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPadding - textPainter.width - 6, y - textPainter.height / 2),
      );
    }

    // 3 Months X-Axis Labels (Jun, Jul, Aug)
    final xLabels = ['Jun', 'Jul', 'Aug'];

    for (int i = 0; i < xLabels.length; i++) {
      final x = leftPadding + chartWidth * (i / (xLabels.length - 1));

      textPainter.text = TextSpan(
        text: xLabels[i],
        style: const TextStyle(
          color: Color(0xFF1E40AF),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, topPadding + chartHeight + 8),
      );
    }

    // 3 Months Values: Jun (248), Jul (210), Aug (230)
    final List<double> values = [248, 210, 230];

    final List<Offset> points = [];
    for (int i = 0; i < values.length; i++) {
      final x = leftPadding + chartWidth * (i / (values.length - 1));
      final y = topPadding + chartHeight * (1 - values[i] / 280); // Scaled to 280 for 30px top room
      points.add(Offset(x, y));
    }

    // Column Bars
    final double barWidth = 32.0;
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final RRect barRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pt.dx - barWidth / 2, pt.dy, barWidth, (topPadding + chartHeight) - pt.dy),
        const Radius.circular(8),
      );
      final Paint barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3B82F6).withOpacity(0.35),
            const Color(0xFF3B82F6).withOpacity(0.08),
          ],
        ).createShader(Rect.fromLTWH(pt.dx - barWidth / 2, pt.dy, barWidth, (topPadding + chartHeight) - pt.dy));
      canvas.drawRRect(barRRect, barPaint);
    }

    // Cubic Bezier Curve
    final Path curvePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      curvePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    // Curve Line
    final Paint linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(curvePath, linePaint);

    // Glowing Dot Nodes & Tooltip Values
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final valStr = values[i].toInt().toString();
      final isPeak = i == 0; // Jun peak

      canvas.drawCircle(pt, 5.5, Paint()..color = const Color(0xFF1E40AF));
      canvas.drawCircle(pt, 3.5, Paint()..color = const Color(0xFF2563EB));

      final TextPainter valPainter = TextPainter(
        text: TextSpan(
          text: isPeak ? '$valStr (Peak)' : valStr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      valPainter.layout();

      final double ttWidth = valPainter.width + 14;
      final double ttHeight = valPainter.height + 6;
      final double ttX = pt.dx - ttWidth / 2;
      final double ttY = pt.dy - ttHeight - 8;

      final RRect ttRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(ttX, ttY, ttWidth, ttHeight),
        const Radius.circular(6),
      );

      canvas.drawRRect(
        ttRRect,
        Paint()..color = isPeak ? const Color(0xFF1E40AF) : const Color(0xFF2563EB),
      );

      valPainter.paint(
        canvas,
        Offset(ttX + 7, ttY + 3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom Painter for Last 1 Year 12 Months (Jan - Dec with Ample Space Above Peak Points)
class CurrentYear12MonthsTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double leftPadding = 35.0;
    final double topPadding = 32.0; // Generous space above peak points
    final double bottomPadding = 25.0;
    final double chartWidth = size.width - leftPadding - 20.0;
    final double chartHeight = size.height - bottomPadding - topPadding;

    // Y-Axis grid lines & labels (250, 200, 150, 100, 50, 0)
    final yLabels = ['250', '200', '150', '100', '50', '0'];
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFBFDBFE).withOpacity(0.6)
      ..strokeWidth = 1.0;

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < yLabels.length; i++) {
      final y = topPadding + chartHeight * (i / (yLabels.length - 1));

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width, y),
        gridPaint,
      );

      textPainter.text = TextSpan(
        text: yLabels[i],
        style: const TextStyle(
          color: Color(0xFF1E40AF),
          fontSize: 10,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPadding - textPainter.width - 6, y - textPainter.height / 2),
      );
    }

    // 12 Months X-Axis Labels
    final xLabels = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    for (int i = 0; i < xLabels.length; i++) {
      final x = leftPadding + chartWidth * (i / (xLabels.length - 1));

      textPainter.text = TextSpan(
        text: xLabels[i],
        style: const TextStyle(
          color: Color(0xFF1E40AF),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, topPadding + chartHeight + 8),
      );
    }

    // Points for 12 months booking data
    final List<double> values = [
      50,
      85,
      120,
      160,
      175,
      248,
      210,
      230,
      195,
      220,
      240,
      250,
    ];

    final List<Offset> points = [];
    for (int i = 0; i < values.length; i++) {
      final x = leftPadding + chartWidth * (i / (values.length - 1));
      final y = topPadding + chartHeight * (1 - values[i] / 280); // Scaled to 280 for 30px top room
      points.add(Offset(x, y));
    }

    // Draw Column Bars under each month point
    final double barWidth = 24.0;
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final RRect barRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pt.dx - barWidth / 2, pt.dy, barWidth, (topPadding + chartHeight) - pt.dy),
        const Radius.circular(6),
      );
      final Paint barPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF3B82F6).withOpacity(0.30),
            const Color(0xFF3B82F6).withOpacity(0.06),
          ],
        ).createShader(Rect.fromLTWH(pt.dx - barWidth / 2, pt.dy, barWidth, (topPadding + chartHeight) - pt.dy));
      canvas.drawRRect(barRRect, barPaint);
    }

    // Cubic Bezier Curve
    final Path curvePath = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      curvePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    // Curve Line
    final Paint linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(curvePath, linePaint);

    // Draw Nodes and Monthly Booking Count Badges for EVERY Month!
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final valStr = values[i].toInt().toString();
      final isPeak = i == 5; // Jun peak (248)

      canvas.drawCircle(pt, 4.5, Paint()..color = const Color(0xFF1E40AF));
      canvas.drawCircle(pt, 2.8, Paint()..color = const Color(0xFF2563EB));

      final TextPainter valPainter = TextPainter(
        text: TextSpan(
          text: valStr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      valPainter.layout();

      final double ttWidth = valPainter.width + 10;
      final double ttHeight = valPainter.height + 4;
      final double ttX = pt.dx - ttWidth / 2;
      final double ttY = pt.dy - ttHeight - 6;

      final RRect ttRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(ttX, ttY, ttWidth, ttHeight),
        const Radius.circular(5),
      );

      canvas.drawRRect(
        ttRRect,
        Paint()..color = isPeak ? const Color(0xFF1E40AF) : const Color(0xFF2563EB),
      );

      valPainter.paint(
        canvas,
        Offset(ttX + 5, ttY + 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
