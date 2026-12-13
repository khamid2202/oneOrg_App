import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';

import '../application/auth_controller.dart';
import 'google_mark.dart';

/// Sign-in, laid out like the web's `Login.jsx`: the logo, a title, labelled
/// fields, Sign in, then under "or": Google (when this build has its client
/// IDs) and — once a passkey is set up on this phone — passkey sign-in.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.controller});

  final AuthController controller;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.controller.isSubmitting) {
      return;
    }

    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    await widget.controller.signIn(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final errorMessage = widget.controller.offline
        ? l.loginOffline
        : widget.controller.googleNotLinked
        ? l.loginGoogleNotLinked
        : widget.controller.errorMessage;
    final isSubmitting = widget.controller.isSubmitting;
    final showPasskey = widget.controller.showPasskeySignIn;
    final showGoogle = widget.controller.showGoogleSignIn;

    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: theme.colorScheme.onSurface,
    );
    InputDecoration field(String hint, {Widget? suffix}) => InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.accent.solid, width: 1.5),
      ),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: OneOrgLogo(size: 48),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l.loginTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.loginSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.mutedText,
                        ),
                      ),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.colorScheme.error.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Text(
                            errorMessage,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Text(l.loginUsername, style: labelStyle),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('login-username'),
                        controller: _usernameController,
                        autofillHints: const [AutofillHints.username],
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        decoration: field(l.loginUsernameHint),
                        validator: (value) =>
                            value == null || value.trim().length < 3
                            ? l.loginUsernameShort
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(l.loginPassword, style: labelStyle),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const ValueKey('login-password'),
                        controller: _passwordController,
                        autofillHints: const [AutofillHints.password],
                        obscureText: !_showPassword,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: field(
                          l.loginPasswordHint,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _showPassword = !_showPassword),
                            tooltip: _showPassword
                                ? l.loginHidePassword
                                : l.loginShowPassword,
                            icon: Icon(
                              _showPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: colors.mutedText,
                            ),
                          ),
                        ),
                        validator: (value) => value == null || value.length < 6
                            ? l.loginPasswordShort
                            : null,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: isSubmitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: buttonShape,
                        ),
                        child: isSubmitting
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              )
                            : Text(
                                l.loginSignIn,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                      if (showPasskey || showGoogle) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: Divider(color: colors.line)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                l.loginOr,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.mutedText,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: colors.line)),
                          ],
                        ),
                      ],
                      if (showGoogle) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const ValueKey('login-google'),
                          onPressed: isSubmitting
                              ? null
                              : widget.controller.signInWithGoogle,
                          icon: const GoogleMark(),
                          label: Text(l.googleSignIn),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: buttonShape,
                            foregroundColor: theme.colorScheme.onSurface,
                            side: BorderSide(color: colors.line),
                          ),
                        ),
                      ],
                      if (showPasskey) ...[
                        SizedBox(height: showGoogle ? 12 : 16),
                        OutlinedButton.icon(
                          key: const ValueKey('login-passkey'),
                          onPressed: isSubmitting
                              ? null
                              : widget.controller.signInWithPasskey,
                          icon: const Icon(Icons.fingerprint_rounded),
                          label: Text(l.passkeySignIn),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: buttonShape,
                            foregroundColor: theme.colorScheme.onSurface,
                            side: BorderSide(color: colors.line),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The OneOrg "D" mark, drawn from the web's `/images/2.svg`.
class OneOrgLogo extends StatelessWidget {
  const OneOrgLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 261 / 292,
    height: size,
    child: const CustomPaint(painter: _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 261, size.height / 292);
    final body = Path()
      ..moveTo(98.2778, 291.532)
      ..cubicTo(67.9636, 291.526, 30.2397, 290.918, 0, 290.918)
      ..lineTo(0, 0)
      ..cubicTo(30.3906, 0, 90.427, 0.0228, 120.818, 0.0228)
      ..cubicTo(217.056, 0.0228, 261, 64.8391, 261, 145.459)
      ..cubicTo(261, 199.11, 231.758, 246.044, 183.83, 271.441)
      ..lineTo(183.83, 100.376)
      ..lineTo(98.2778, 65.9797)
      ..close();
    final fold = Path()
      ..moveTo(98.2778, 65.9795)
      ..lineTo(98.2784, 291.532)
      ..lineTo(0, 290.914)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFF623697));
    canvas.drawPath(fold, Paint()..color = const Color(0xFF4F1A84));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
