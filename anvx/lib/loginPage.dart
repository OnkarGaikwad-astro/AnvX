import 'package:anvx/onboardingPage.dart';
import 'package:anvx/rootpage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AppState _state = AppState.instance;
  bool _isSigningIn = false;

  void _goNextAfterAuth() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _state.hasCompletedOnboarding
            ? Rootpage(username: _state.farmerName)
            : const FarmOnboardingPage(),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);
    try {
      await _state.signInWithDirectGoogle();
      if (!mounted) return;
      _goNextAfterAuth();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: kSmartSurface,
            content: Text(
              e.toString().replaceFirst('Exception: ', ''),
              style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 12.5),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _handleGuestSignIn() async {
    setState(() => _isSigningIn = true);
    await _state.signInAsGuest();
    if (!mounted) return;
    _goNextAfterAuth();
  }

  Future<void> _handleEmailAuth() async {
    final nameCtrl = TextEditingController(text: _state.farmerName);
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool isSignUp = false;
    bool loading = false;
    String? errMsg;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSmartSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isSignUp ? "Create AnvX Account" : "Sign In with Email",
                      style: GoogleFonts.josefinSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Secured by Supabase Auth • Syncs your orchard & forum threads",
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isSignUp) ...[
                      TextField(
                        controller: nameCtrl,
                        style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13.5),
                        decoration: InputDecoration(
                          labelText: "Farmer Name",
                          labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                          filled: true,
                          fillColor: kSmartSurface2,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        labelText: "Email",
                        hintText: "farmer@example.com",
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                        filled: true,
                        fillColor: kSmartSurface2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        labelText: "Password (min 6 chars)",
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                        filled: true,
                        fillColor: kSmartSurface2,
                      ),
                    ),
                    if (errMsg != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errMsg!,
                        style: GoogleFonts.josefinSans(
                          fontSize: 12,
                          color: kSmartDanger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SkeuoButton(
                      onPressed: loading
                          ? null
                          : () async {
                              if (emailCtrl.text.trim().isEmpty || passCtrl.text.length < 6) {
                                setModalState(() => errMsg = "Enter a valid email and 6+ char password.");
                                return;
                              }
                              setModalState(() {
                                loading = true;
                                errMsg = null;
                              });
                              try {
                                if (isSignUp) {
                                  final signedIn = await _state.signUpWithSupabase(
                                    email: emailCtrl.text,
                                    password: passCtrl.text,
                                    farmerName: nameCtrl.text,
                                  );
                                  if (!ctx.mounted) return;
                                  if (!signedIn) {
                                    setModalState(() {
                                      loading = false;
                                      isSignUp = false;
                                      errMsg = "Check your email to confirm, then sign in.";
                                    });
                                    return;
                                  }
                                } else {
                                  await _state.signInWithSupabase(
                                    email: emailCtrl.text,
                                    password: passCtrl.text,
                                  );
                                }
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);
                                if (!mounted) return;
                                _goNextAfterAuth();
                              } catch (e) {
                                setModalState(() {
                                  loading = false;
                                  errMsg = e.toString().replaceFirst('Exception: ', '');
                                });
                              }
                            },
                      color: kSmartPrimary,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Center(
                        child: Text(
                          loading
                              ? "Please wait..."
                              : (isSignUp ? "Create Account" : "Sign In"),
                          style: GoogleFonts.josefinSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setModalState(() {
                        isSignUp = !isSignUp;
                        errMsg = null;
                      }),
                      child: Text(
                        isSignUp
                            ? "Already have an account? Sign In"
                            : "New farmer? Create an account",
                        style: GoogleFonts.josefinSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: kPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const Spacer(),
              // App Icon
              SizedBox(
                width: 84,
                height: 84,
                child: Image.asset(
                  "assets/icons/Pomo_icon.png",
                  fit: BoxFit.contain,
                  cacheWidth: 168,
                  cacheHeight: 168,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      color: kSmartPrimary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Anv",
                    style: GoogleFonts.moiraiOne(
                      color: kTextPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "X",
                    style: GoogleFonts.moiraiOne(
                      color: kSmartPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Agricultural Network for Visionary eXploration",
                textAlign: TextAlign.center,
                style: GoogleFonts.josefinSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: kTextSecondary,
                ),
              ),
              const Spacer(),
              // Auth Card
              SkeuoCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Welcome",
                      style: GoogleFonts.josefinSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Sign in with Google or continue as a guest to manage your orchard.",
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SkeuoButton(
                      onPressed: _isSigningIn ? null : _handleEmailAuth,
                      color: kSmartPrimary,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.mail_outline_rounded, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            "Sign In / Register with Email",
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SkeuoButton(
                      onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                      color: kSmartSecondary,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "G",
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kSmartPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Continue with Google",
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SkeuoCard(
                      onTap: _isSigningIn ? null : _handleGuestSignIn,
                      color: kSmartSurface2,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_outline_rounded, size: 18, color: kTextPrimary),
                          const SizedBox(width: 8),
                          Text(
                            "Continue as Guest",
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: kTextPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
