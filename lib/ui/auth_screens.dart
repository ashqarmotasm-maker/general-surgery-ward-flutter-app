import 'dart:async';

import 'package:flutter/material.dart';

import '../data/ward_data.dart';
import 'home_board_screens.dart';
import 'ward_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.data});
  final WardData data;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginPage(data: widget.data)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WardMark(width: 110, height: 82),
            SizedBox(height: 18),
            Text(
              'Opening the ward...',
              style: TextStyle(
                color: kMuted,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 14),
            SizedBox(
              width: 170,
              height: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  color: kTeal,
                  backgroundColor: Color(0xFFD5EBF3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.data});
  final WardData data;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _idCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _signingIn = false;
  bool _obscurePw = true;

  void _signIn() {
    if (_signingIn) return;
    setState(() => _signingIn = true);
    Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Shell(data: widget.data)),
      );
    });
  }

  void _showForgotPasswordSheet() {
    final idCtrl = TextEditingController(text: _idCtrl.text);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reset password',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kNavy,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Enter your national ID to send a recovery link to your registered email, or contact the head of department.',
              style: TextStyle(fontSize: 14, color: kMuted, height: 1.35),
            ),
            SizedBox(height: 14),
            AppInputField(
              controller: idCtrl,
              hint: 'National ID',
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            PrimaryGradientButton(
              label: 'Send recovery link',
              icon: Icons.mail_outline_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Recovery link sent to ${widget.data.email}',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top header with decorative teal orbs
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  boxShadow: kCardShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      top: -45,
                      right: -30,
                      child: Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF8CD7E0).withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 52,
                      right: 45,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFA6E1E8).withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(22, 26, 22, 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const WardMark(width: 78, height: 58),
                          SizedBox(height: 18),
                          Text(
                            'Welcome',
                            style: TextStyle(
                              fontSize: 15,
                              color: kMuted,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'General Surgery Ward',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: kNavy,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Sign in with your national ID.',
                            style: TextStyle(fontSize: 14.5, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 22),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: CardBox(
                  padding: EdgeInsets.all(20),
                  radius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'National ID',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: kNavy,
                        ),
                      ),
                      SizedBox(height: 8),
                      AppInputField(
                        controller: _idCtrl,
                        hint: 'Enter your national ID',
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 18),
                      Text(
                        'Password',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: kNavy,
                        ),
                      ),
                      SizedBox(height: 8),
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          AppInputField(
                            controller: _pwCtrl,
                            hint: 'Enter your password',
                            obscure: _obscurePw,
                          ),
                          IconButton(
                            icon: Icon(
                              _obscurePw
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: kMuted,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePw = !_obscurePw),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPasswordSheet,
                          child: Text(
                            'Forgot password?',
                            style: TextStyle(
                              color: kBlue,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      PrimaryGradientButton(
                        label: _signingIn ? 'Signing in...' : 'Sign in',
                        icon: Icons.arrow_forward_rounded,
                        disabled: _signingIn,
                        onPressed: _signIn,
                      ),
                      SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _signIn,
                          icon: Icon(Icons.fingerprint_rounded, size: 20),
                          label: Text(
                            'Sign in with biometrics',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kBlue,
                            side: BorderSide(color: kLine, width: 1.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SetupAccountPage(data: widget.data),
                  ),
                ),
                child: Text(
                  'First time? Set up your account',
                  style: TextStyle(
                    color: kBlue,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class SetupAccountPage extends StatefulWidget {
  const SetupAccountPage({super.key, required this.data});
  final WardData data;

  @override
  State<SetupAccountPage> createState() => _SetupAccountPageState();
}

class _SetupAccountPageState extends State<SetupAccountPage> {
  final _idCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  int _step = 1; // 1 or 2

  @override
  void dispose() {
    _idCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Set up your account',
              subtitle: 'Step $_step of 2',
              onBack: () {
                if (_step == 2) {
                  setState(() => _step = 1);
                } else {
                  Navigator.maybePop(context);
                }
              },
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _step / 2,
                  minHeight: 5,
                  color: kBlue,
                  backgroundColor: kSoftBlue,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: CardBox(
                padding: EdgeInsets.all(20),
                radius: 24,
                child: _step == 1
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find your invitation',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: kNavy,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'The head of department invites each member of staff by national ID.',
                            style: TextStyle(
                              fontSize: 14.5,
                              color: kMuted,
                              height: 1.35,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'National ID',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: kNavy,
                            ),
                          ),
                          SizedBox(height: 8),
                          AppInputField(
                            controller: _idCtrl,
                            hint: 'Enter any national ID',
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 18),
                          PrimaryGradientButton(
                            label: 'Find my invitation',
                            icon: Icons.search_rounded,
                            onPressed: () => setState(() => _step = 2),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: kSoftGreen,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: kGreen,
                                  size: 22,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Invitation found!',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: kGreen,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      Text(
                                        '${widget.data.staff} · ${widget.data.role} · ${widget.data.unit}',
                                        style: TextStyle(
                                          color: kText,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Create a password',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: kNavy,
                            ),
                          ),
                          SizedBox(height: 8),
                          AppInputField(
                            controller: _pwCtrl,
                            hint: 'Choose a password',
                            obscure: true,
                          ),
                          SizedBox(height: 18),
                          PrimaryGradientButton(
                            label: 'Activate & enter ward',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () => Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Shell(data: widget.data),
                              ),
                              (_) => false,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
