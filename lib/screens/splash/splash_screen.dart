
import 'package:material_ui/material_ui.dart';
import '../login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color primaryBlue = Color(0xFF0755D9);
  static const Color darkBlue = Color(0xFF082D64);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFDCEEFF),
                    Color(0xFFB6D7FA),
                    Color(0xFF6BA6E8),
                    Color(0xFF0755D9),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: RoadBackgroundPainter(),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),

                      // RoadFix Logo
                      const RoadFixLogo(),

                      const SizedBox(height: 18),

                      // App name
                      const Text(
                        'Road Damage Detection\nand Reporting System',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                          height: 1.4,
                        ),
                      ),

                      const Spacer(flex: 5),

                      // Tagline
                      const Text(
                        'Safer Roads,\nA Better Nepal 🇳🇵',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Get Started Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                         onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginScreen(),
    ),
  );
},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Started',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward_rounded),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// RoadFix Logo Widget
class RoadFixLogo extends StatelessWidget {
  const RoadFixLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.landscape_rounded,
              size: 115,
              color: Color(0xFF0755D9),
            ),
            Positioned(
              right: 5,
              top: 5,
              child: Icon(
                Icons.location_on,
                size: 42,
                color: Colors.red.shade600,
              ),
            ),
            const Positioned(
              bottom: 2,
              child: Icon(
                Icons.alt_route_rounded,
                size: 53,
                color: Color(0xFF172D48),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Road',
                style: TextStyle(
                  fontSize: 43,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF10243D),
                ),
              ),
              TextSpan(
                text: 'Fix',
                style: TextStyle(
                  fontSize: 43,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0755D9),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Mountain and Road Background Painter
class RoadBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Mountain 1
    final mountainPaint = Paint()
      ..color = const Color(0xFF6A9BD0);

    final mountain1 = Path()
      ..moveTo(0, size.height * 0.53)
      ..lineTo(size.width * 0.25, size.height * 0.32)
      ..lineTo(size.width * 0.45, size.height * 0.49)
      ..lineTo(size.width * 0.68, size.height * 0.29)
      ..lineTo(size.width, size.height * 0.48)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(0, size.height * 0.68)
      ..close();

    canvas.drawPath(mountain1, mountainPaint);

    // Mountain 2
    final mountain2Paint = Paint()
      ..color = const Color(0xFF477FB8);

    final mountain2 = Path()
      ..moveTo(0, size.height * 0.60)
      ..lineTo(size.width * 0.35, size.height * 0.42)
      ..lineTo(size.width * 0.60, size.height * 0.57)
      ..lineTo(size.width * 0.85, size.height * 0.39)
      ..lineTo(size.width, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.72)
      ..lineTo(0, size.height * 0.72)
      ..close();

    canvas.drawPath(mountain2, mountain2Paint);

    // Road
    final roadPaint = Paint()
      ..color = const Color(0xFF263B52)
      ..style = PaintingStyle.fill;

    final road = Path()
      ..moveTo(size.width * 0.43, size.height)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.84,
        size.width * 0.65,
        size.height * 0.76,
        size.width * 0.52,
        size.height * 0.65,
      )
      ..lineTo(size.width * 0.60, size.height * 0.65)
      ..cubicTo(
        size.width * 0.84,
        size.height * 0.80,
        size.width * 0.51,
        size.height * 0.88,
        size.width * 0.60,
        size.height,
      )
      ..close();

    canvas.drawPath(road, roadPaint);

    // Road center marking
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadLine = Path()
      ..moveTo(size.width * 0.55, size.height * 0.73)
      ..lineTo(size.width * 0.53, size.height * 0.78)
      ..lineTo(size.width * 0.51, size.height * 0.84);

    canvas.drawPath(roadLine, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
