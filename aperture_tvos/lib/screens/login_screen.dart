import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/gallery_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dpad_focusable.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoggingIn = false;
  String? _loginError;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoggingIn) return;

    final loginText = _usernameController.text.trim();
    final passText = _passwordController.text.trim();

    if (loginText.isEmpty || passText.isEmpty) {
      setState(() {
        _loginError = 'Ingresa tu usuario/email y contraseña';
      });
      return;
    }

    setState(() {
      _isLoggingIn = true;
      _loginError = null;
    });

    final provider = Provider.of<GalleryProvider>(context, listen: false);
    final success = await provider.login(loginText, passText);

    if (!mounted) return;

    if (success) {
      widget.onLoginSuccess();
    } else {
      setState(() {
        _isLoggingIn = false;
        _loginError = provider.error ?? 'Credenciales inválidas';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkOnyx,
      body: Row(
        children: [
          // Left Showcase Panel ("Let the light in")
          Expanded(
            flex: 12,
            child: Container(
              color: const Color(0xFF0D0F12),
              padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 36.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Let the light in',
                    style: GoogleFonts.inter(
                      fontSize: 48.0,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.polarWhite,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Real login artwork from Aperture project assets
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildShowcaseCard(
                          'assets/login/Login_T.png',
                          width: 440,
                          height: 620,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'APERTURE',
                    style: GoogleFonts.inter(
                      fontSize: 36.0,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.polarWhite,
                      letterSpacing: 8.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '© Copyright 2026 Aperture',
                    style: GoogleFonts.inter(
                      fontSize: 16.0,
                      color: AppTheme.softAsh.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Dark Form Panel
          Expanded(
            flex: 10,
            child: Container(
              color: AppTheme.slateGray.withValues(alpha: 0.4),
              padding: const EdgeInsets.symmetric(horizontal: 64.0, vertical: 48.0),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'APERTURE',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 42.0,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.polarWhite,
                          letterSpacing: 4.0,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Error Message Display
                      if (_loginError != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.alertRed.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.alertRed.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.alertRed, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _loginError!,
                                  style: GoogleFonts.inter(fontSize: 18.0, color: AppTheme.alertRed),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Username / Email / Mobile Input
                      DpadFocusable(
                        autoFocus: true,
                        borderRadius: BorderRadius.circular(8.0),
                        child: TextField(
                          controller: _usernameController,
                          style: GoogleFonts.inter(fontSize: 20.0, color: AppTheme.polarWhite),
                          decoration: InputDecoration(
                            hintText: 'Mobile number, username or email',
                            hintStyle: GoogleFonts.inter(fontSize: 18.0, color: AppTheme.softAsh),
                            filled: true,
                            fillColor: const Color(0xFF14171D),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF2A2E38)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF2A2E38)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: AppTheme.apertureBlue, width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Password Input
                      DpadFocusable(
                        borderRadius: BorderRadius.circular(8.0),
                        child: TextField(
                          controller: _passwordController,
                          obscureText: true,
                          style: GoogleFonts.inter(fontSize: 20.0, color: AppTheme.polarWhite),
                          onSubmitted: (_) => _handleLogin(),
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: GoogleFonts.inter(fontSize: 18.0, color: AppTheme.softAsh),
                            filled: true,
                            fillColor: const Color(0xFF14171D),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF2A2E38)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF2A2E38)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: AppTheme.apertureBlue, width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Log In Button
                      DpadFocusable(
                        onPressed: _handleLogin,
                        borderRadius: BorderRadius.circular(24.0),
                        child: Container(
                          height: 60.0,
                          decoration: BoxDecoration(
                            color: _isLoggingIn
                                ? AppTheme.apertureBlue.withValues(alpha: 0.5)
                                : AppTheme.apertureBlue,
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                          alignment: Alignment.center,
                          child: _isLoggingIn
                              ? const SizedBox(
                                  width: 28, height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : Text(
                                  'Log in',
                                  style: GoogleFonts.inter(
                                    fontSize: 24.0,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.polarWhite,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Forgot Password Link
                      Center(
                        child: Text(
                          'Forgot password?',
                          style: GoogleFonts.inter(
                            fontSize: 18.0,
                            color: AppTheme.softAsh,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShowcaseCard(String imageAsset, {required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.slateGray,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 16.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppTheme.slateGray,
            child: const Center(
              child: Icon(Icons.camera_alt, color: AppTheme.softAsh, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}
