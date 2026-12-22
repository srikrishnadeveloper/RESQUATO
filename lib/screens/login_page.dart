import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme.dart';
import 'registration_page.dart';

import 'package:resquato/main.dart'; // Import MainNavigation

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _demoMode = String.fromEnvironment('RESQUATO_DEMO') == 'true';

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    if (_demoMode) {
      _usernameController.text = 'demo';
      _passwordController.text = 'demo';
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (_demoMode) {
      if (username == 'demo' && password == 'demo') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainNavigation(username: 'demo'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demo build: use demo / demo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    final supabase = Supabase.instance.client;

    try {
      final response =
          await supabase
              .from('user_credentials')
              .select('id, username')
              .eq('username', username)
              .eq('password', password)
              .maybeSingle();

      if (response != null) {
        final loggedInUsername = response['username'];
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MainNavigation(username: loggedInUsername),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid username or password.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login failed: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ResqColors.paper, Color(0xFFF1E5D3)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 680;
              final compact =
                  constraints.maxHeight < 520 || constraints.maxWidth < 680;
              final hero = _HeroPanel(compact: compact);
              final form = Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: _buildSignInCard(compact: compact),
                ),
              );
              final verticalPadding = compact ? 8.0 : 24.0;
              final minimumContentHeight =
                  (constraints.maxHeight - verticalPadding * 2)
                      .clamp(0.0, double.infinity)
                      .toDouble();

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 22 : 18,
                  vertical: verticalPadding,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minimumContentHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child:
                          wide
                              ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(flex: 5, child: hero),
                                  const SizedBox(width: 18),
                                  Expanded(flex: 6, child: form),
                                ],
                              )
                              : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  hero,
                                  const SizedBox(height: 18),
                                  form,
                                ],
                              ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSignInCard({required bool compact}) {
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 22),
      decoration: BoxDecoration(
        color: ResqColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE4D8C7)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sign in',
              style: TextStyle(
                color: ResqColors.ink,
                fontSize: compact ? 22 : 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: compact ? 4 : 5),
            const Text(
              'Dispatch fuel, roadside help and service bookings from one account.',
              style: TextStyle(
                color: ResqColors.muted,
                fontSize: 13.5,
                height: 1.35,
              ),
            ),
            if (_demoMode) ...[
              SizedBox(height: compact ? 10 : 14),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: compact ? 7 : 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3D7),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFFEACB82)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 17,
                      color: Color(0xFF8A5A00),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'explicit demo mode · credentials prefilled as demo / demo',
                        style: TextStyle(
                          color: Color(0xFF735014),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: compact ? 12 : 18),
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.person_outline),
              ),
              autofillHints: const [AutofillHints.username],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your username';
                }
                return null;
              },
            ),
            SizedBox(height: compact ? 10 : 14),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.password],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
            ),
            SizedBox(height: compact ? 12 : 20),
            SizedBox(
              height: compact ? 44 : 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _login,
                icon:
                    _isLoading
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                        : const Icon(Icons.arrow_forward, size: 19),
                label: Text(_isLoading ? 'Checking credentials' : 'Sign in'),
              ),
            ),
            TextButton(
              style:
                  compact
                      ? TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                      )
                      : null,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const RegistrationPage(),
                  ),
                );
              },
              child: const Text("Don't have an account? Register"),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final bool compact;

  const _HeroPanel({required this.compact});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        color: ResqColors.asphalt,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 42 : 50,
                height: compact ? 42 : 50,
                decoration: BoxDecoration(
                  color: ResqColors.rescue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.car_repair,
                  color: Colors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RESQUATO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    Text(
                      'rapid roadside dispatch',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFB9C2D4),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 18 : 28),
          Semantics(
            header: true,
            child: Text(
              'Roadside help,\nwithout the wait.',
              style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 26 : 33,
                height: 1.02,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 13),
            const Text(
              'Request fuel, book a mechanic and follow every rescue from one live status trail.',
              style: TextStyle(
                color: Color(0xFFC5CCDA),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ],
          SizedBox(height: compact ? 16 : 24),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ServiceChip(
                icon: Icons.local_gas_station,
                label: 'fuel delivery',
              ),
              _ServiceChip(icon: Icons.build_outlined, label: 'road service'),
              _ServiceChip(
                icon: Icons.location_on_outlined,
                label: 'live status',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ServiceChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ResqColors.asphaltSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF40516E)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: ResqColors.amber, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
