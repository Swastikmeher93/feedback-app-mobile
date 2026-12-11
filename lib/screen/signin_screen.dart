import 'package:flutter/material.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  static const _ink = Color(0xFF17211D);
  static const _green = Color(0xFF236B52);
  static const _paper = Color(0xFFF7F8F4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BrandMark(),
                    SizedBox(height: constraints.maxHeight < 700 ? 42 : 72),
                    const _FeedbackIllustration(),
                    const SizedBox(height: 38),
                    const Text(
                      'Make your\nvoice count.',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 42,
                        height: 1.08,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sign in to share feedback, track your ideas, and help us make things better.',
                      style: TextStyle(
                        color: Color(0xFF69736D),
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: OutlinedButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Google sign-in is not configured yet.',
                              ),
                            ),
                          ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _ink,
                          side: const BorderSide(color: Color(0xFFE0E5DF)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.network(
                              'https://developers.google.cn/static/identity/images/g-logo.png',
                              width: 20,
                              height: 20,
                              semanticLabel: 'Google',
                            ),
                            SizedBox(width: 12),
                            Text('Continue with Google'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'By continuing, you agree to our Terms of Service and Privacy Policy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF89928C),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: SignInScreen._green,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.forum_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 11),
        const Text(
          'Feedback',
          style: TextStyle(
            color: SignInScreen._ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _FeedbackIllustration extends StatelessWidget {
  const _FeedbackIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0E8),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 35,
            top: 32,
            child: _bubble(
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: Color(0xFFCC9A3B),
              ),
              const Color(0xFFFFF8E8),
            ),
          ),
          Positioned(
            right: 34,
            top: 40,
            child: _bubble(
              const Icon(Icons.favorite_rounded, color: Color(0xFFD77A6B)),
              const Color(0xFFFFEFEC),
            ),
          ),
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: SignInScreen._green,
              borderRadius: BorderRadius.circular(36),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33236B52),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.chat_bubble_rounded,
              color: Colors.white,
              size: 49,
            ),
          ),
          Positioned(
            left: 55,
            bottom: 25,
            child: _bubble(
              const Icon(Icons.check_rounded, color: SignInScreen._green),
              const Color(0xFFF2FAF3),
            ),
          ),
          Positioned(
            right: 57,
            bottom: 24,
            child: _bubble(
              const Icon(Icons.star_rounded, color: Color(0xFFD5A541)),
              const Color(0xFFFFF8E8),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _bubble(Widget icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(15),
    ),
    child: icon,
  );
}
