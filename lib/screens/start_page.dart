import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../widgets/custom_button.dart';

// شاشة البداية
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  // Check if user is already authenticated
  void _checkAuthState() {
    final session = Supabase.instance.client.auth.currentSession;
    if (session?.user != null) {
      // User is already authenticated, navigate to main app
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/');
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // خلفية متدرجة
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF211D11), Color(0xFF3A3422)],
              ),
            ),
          ),
          // جزيئات متحركة
          ...List.generate(50, (index) {
            return Positioned(
              top: -100.0 +
                  (MediaQuery.of(context).size.height + 200) * (index / 50),
              left: MediaQuery.of(context).size.width * (index % 5) / 5,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _animation.value * 20),
                    child: Opacity(
                      opacity: 0.1,
                      child: Container(
                        width: 5.0 + (index % 10),
                        height: 5.0 + (index % 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE5AF24),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          // المحتوى الرئيسي
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _animation.value * -20),
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE5AF24), Color(0xFFF4D03F)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.science,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'GeoLabPro',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'المعمل الجيوتقني الذكي',
                        style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFFD1D5DB),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 64),
                CustomButton(
                  text: 'ابدأ',
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  width: 200,
                ),
                const SizedBox(height: 64),
                const Text(
                  'إصدار 1.0.0',
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
