import 'package:flutter/material.dart';

import '../../../core/app_locale.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_status_badge.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/widgets/login_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _oldPassword = TextEditingController();
  final _newPassword = TextEditingController();

  bool _loading = false;
  bool _loggingOut = false;
  bool _showOldPassword = false;
  bool _showNewPassword = false;
  bool _success = false;
  bool _validationError = false;

  String? _error;

  bool get _busy => _loading || _loggingOut;

  Future<void> _changePassword() async {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    final oldPassword = _oldPassword.text.trim();
    final newPassword = _newPassword.text.trim();

    if (oldPassword.isEmpty || newPassword.length < 4) {
      setState(() {
        _validationError = true;
        _success = false;
        _error = null;
      });

      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _success = false;
      _validationError = false;
    });

    try {
      final result = await changePassword(oldPassword, newPassword);

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = result.error;
        _success = result.success;

        if (result.success) {
          _oldPassword.clear();
          _newPassword.clear();

          _showOldPassword = false;
          _showNewPassword = false;
        }
      });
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

  void _logout() {
    if (_busy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _loggingOut = true;
    });

    widget.onLogout();
  }

  String? get _displayError {
    if (_validationError) {
      return AppLocale.translate(
        en: 'Enter your current password and a new password of at least 4 characters.',
        am: 'የአሁኑን የይለፍ ቃል እና ቢያንስ 4 ቁምፊዎች ያሉት አዲስ የይለፍ ቃል ያስገቡ።',
      );
    }

    return _error;
  }

  @override
  void dispose() {
    _oldPassword.dispose();
    _newPassword.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    if (user == null) {
      return const AppLoading();
    }

    final name = user.name?.trim();
    final hasName = name != null && name.isNotEmpty;

    final displayName = hasName ? name : user.phoneNumber;

    final associationName = user.associationName?.trim();

    final association = associationName != null && associationName.isNotEmpty
        ? associationName
        : user.associationId != null
        ? '#${user.associationId}'
        : AppLocale.translate(
            en: 'No association assigned',
            am: 'ማኅበር አልተመደበም',
          );

    final headerSubtitle = [
      if (hasName) user.phoneNumber,
      association,
    ].join('\n');

    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: LoginHeader(
                  title: displayName,
                  subtitle: headerSubtitle,
                  alignContentToTop: true,
                  heightFactor: 0.39,
                  minHeight: 250,
                  maxHeight: 370,
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPasswordForm(context),
                        const SizedBox(height: 14),
                        _buildLogoutButton(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordForm(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = _displayError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          AppFeedback(message: error, status: AppStatus.danger),
          const SizedBox(height: 20),
        ],
        if (_success) ...[
          AppFeedback(
            message: AppLocale.translate(
              en: 'Password changed successfully.',
              am: 'የይለፍ ቃልዎ በተሳካ ሁኔታ ተቀይሯል።',
            ),
            status: AppStatus.success,
          ),
          const SizedBox(height: 20),
        ],
        _buildLabel(context, l10n.currentPassword),
        const SizedBox(height: 9),
        _buildPasswordField(
          context,
          controller: _oldPassword,
          visible: _showOldPassword,
          label: l10n.currentPassword,
          hintText: AppLocale.translate(
            en: 'Enter current password',
            am: 'የአሁኑን የይለፍ ቃል ያስገቡ',
          ),
          textInputAction: TextInputAction.next,
          onToggleVisibility: () {
            setState(() {
              _showOldPassword = !_showOldPassword;
            });
          },
        ),
        const SizedBox(height: 22),
        _buildLabel(context, l10n.newPassword),
        const SizedBox(height: 9),
        _buildPasswordField(
          context,
          controller: _newPassword,
          visible: _showNewPassword,
          label: l10n.newPassword,
          hintText: AppLocale.translate(
            en: 'Enter new password',
            am: 'አዲስ የይለፍ ቃል ያስገቡ',
          ),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _changePassword(),
          onToggleVisibility: () {
            setState(() {
              _showNewPassword = !_showNewPassword;
            });
          },
        ),
        const SizedBox(height: 28),
        _buildChangePasswordButton(context),
      ],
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

  Widget _buildPasswordField(
    BuildContext context, {
    required TextEditingController controller,
    required bool visible,
    required String label,
    required String hintText,
    required TextInputAction textInputAction,
    required VoidCallback onToggleVisibility,
    ValueChanged<String>? onSubmitted,
  }) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      enabled: !_busy,
      obscureText: !visible,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: onSubmitted,
      onChanged: (_) {
        if (_success) {
          setState(() {
            _success = false;
          });
        }
      },
      style: theme.textTheme.bodyMedium?.copyWith(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration:
          _inputDecoration(
            context,
            hintText: hintText,
            semanticLabel: label,
          ).copyWith(
            suffixIconConstraints: const BoxConstraints(
              minHeight: 48,
              minWidth: 48,
            ),
            suffixIcon: IconButton(
              onPressed: _busy ? null : onToggleVisibility,
              tooltip: visible
                  ? AppLocale.translate(en: 'Hide password', am: 'የይለፍ ቃል ደብቅ')
                  : AppLocale.translate(en: 'Show password', am: 'የይለፍ ቃል አሳይ'),
              icon: Icon(
                visible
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
        borderSide: const BorderSide(color: LoginColors.button, width: 1.4),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
      ),
    );
  }

  Widget _buildChangePasswordButton(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: _busy ? null : _changePassword,
        style: FilledButton.styleFrom(
          backgroundColor: LoginColors.button,
          foregroundColor: Colors.white,
          disabledBackgroundColor: LoginColors.button.withValues(alpha: 0.7),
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
            : Text(l10n.changePassword),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _busy ? null : _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          minimumSize: const Size(double.infinity, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppColors.danger, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: theme.textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: _loggingOut
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: AppColors.danger,
                  strokeWidth: 2.2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout_rounded, size: 19),
                  const SizedBox(width: 9),
                  Text(l10n.logout),
                ],
              ),
      ),
    );
  }
}
