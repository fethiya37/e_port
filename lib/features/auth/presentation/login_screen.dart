import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_locale.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_status_badge.dart';
import '../data/auth_service.dart';
import 'widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLoginSuccess});

  final VoidCallback onLoginSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  static const Color _buttonColor = Color(0xFF075FCF);

  bool _loading = false;
  bool _showPassword = false;

  String? _error;

  Future<void> _submit() async {
    if (_loading) return;

    FocusScope.of(context).unfocus();

    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (!RegExp(r'^[0-9]{9}$').hasMatch(phone)) {
      setState(() {
        _error = AppLocale.translate(
          en: 'Enter a valid 9-digit phone number.',
          am: 'ትክክለኛ የ9 አሃዝ ስልክ ቁጥር ያስገቡ።',
        );
      });

      return;
    }

    if (password.length < 4) {
      setState(() {
        _error = AppLocale.translate(
          en: 'Password must contain at least 4 characters.',
          am: 'የይለፍ ቃል ቢያንስ 4 ቁምፊዎች ሊኖሩት ይገባል።',
        );
      });

      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await login('+251$phone', password);

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = result.error;
      });

      if (result.success) {
        widget.onLoginSuccess();
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = AppLocale.translate(
          en: 'Unable to connect. Please try again.',
          am: 'መገናኘት አልተቻለም። እባክዎን ደግመው ይሞክሩ።',
        );
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      resizeToAvoidBottomInset: true,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(child: LoginHeader()),
              SliverFillRemaining(
                hasScrollBody: false,
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                        child: _buildLoginForm(context),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                        child: Text(
                          '© E-PORT',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            AppFeedback(message: _error!, status: AppStatus.danger),
            const SizedBox(height: 20),
          ],
          _buildLabel(context, l10n.phoneNumber),
          const SizedBox(height: 9),
          _buildPhoneField(context),
          const SizedBox(height: 22),
          _buildLabel(context, l10n.password),
          const SizedBox(height: 9),
          _buildPasswordField(context),
          const SizedBox(height: 28),
          _buildSignInButton(context),
        ],
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
    );
  }

  Widget _buildPhoneField(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return TextField(
      controller: _phoneController,
      enabled: !_loading,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      style: theme.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration:
          _inputDecoration(
            context,
            hintText: '9XX XXX XXX',
            semanticLabel: l10n.phoneNumber,
          ).copyWith(
            prefixIconConstraints: const BoxConstraints(
              minWidth: 64,
              minHeight: 0,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.symmetric(vertical: 13),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Text(
                '+251',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return TextField(
      controller: _passwordController,
      enabled: !_loading,
      obscureText: !_showPassword,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: (_) => _submit(),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration:
          _inputDecoration(
            context,
            hintText: AppLocale.translate(
              en: 'Enter your password',
              am: 'የይለፍ ቃልዎን ያስገቡ',
            ),
            semanticLabel: l10n.password,
          ).copyWith(
            suffixIconConstraints: const BoxConstraints(
              minHeight: 48,
              minWidth: 48,
            ),
            suffixIcon: IconButton(
              onPressed: _loading
                  ? null
                  : () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
              tooltip: _showPassword
                  ? AppLocale.translate(en: 'Hide password', am: 'የይለፍ ቃል ደብቅ')
                  : AppLocale.translate(en: 'Show password', am: 'የይለፍ ቃል አሳይ'),
              icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hintText,
    required String semanticLabel,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border, width: 1),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      semanticCounterText: semanticLabel,
      constraints: const BoxConstraints(minHeight: 51),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: _buttonColor, width: 1.4),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
      ),
    );
  }

  Widget _buildSignInButton(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _loading ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: _buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _buttonColor.withValues(alpha: 0.7),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : Text(AppLocale.translate(en: 'Sign in', am: 'ግባ')),
      ),
    );
  }
}
