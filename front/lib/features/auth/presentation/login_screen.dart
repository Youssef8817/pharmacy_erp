import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/theme/app_colors.dart';
import 'package:front/core/theme/design_tokens.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthCubit>().login(
      LoginRequest(
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
      ),
    );
  }

  void _showForgotPasswordSheet() {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.pureWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DesignTokens.dialogRadius),
        ),
      ),
      builder: (sheetContext) => _ForgotPasswordSheet(
        emailController: _emailController,
        onSubmitted: (email) async {
          Navigator.pop(sheetContext);
          try {
            await context.read<AuthCubit>().resetPassword(email);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.resetLinkSent),
                  backgroundColor: AppColors.successGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${l10n.resetFailed}: $e'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                  ),
                ),
              );
            }
          }
        },
      ),
    );
  }

  String? _required(String? value, AppLocalizations l10n) =>
      (value?.trim().isEmpty ?? true) ? l10n.requiredField : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          current is AuthError && previous is! AuthError ||
          (current is AuthError &&
              previous is AuthError &&
              current.message != previous.message),
      listener: (context, state) {
        if (state is! AuthError) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            ),
          ),
        );
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Card(
                      margin: const EdgeInsets.all(DesignTokens.space4),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          DesignTokens.dialogRadius,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(DesignTokens.space6),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Logo
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.electricTeal,
                                      AppColors.tealDark,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    DesignTokens.radiusXl,
                                  ),
                                ),
                                child: const Icon(
                                  LucideIcons.pill,
                                  size: 40,
                                  color: AppColors.pureWhite,
                                ),
                              ),
                              const SizedBox(height: DesignTokens.space5),
                              Text(
                                l10n.appTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: DesignTokens.weightExtraBold,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: DesignTokens.space2),
                              Text(
                                l10n.login,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: DesignTokens.space6),

                              // Email Field
                              TextFormField(
                                key: const ValueKey('login-email'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.username],
                                onFieldSubmitted: (_) =>
                                    _passwordFocusNode.requestFocus(),
                                decoration: InputDecoration(
                                  labelText: l10n.email,
                                  prefixIcon: const Icon(
                                    LucideIcons.mail,
                                    size: DesignTokens.iconMd,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      DesignTokens.inputRadius,
                                    ),
                                  ),
                                ),
                                validator: (v) => _required(v, l10n),
                              ),
                              const SizedBox(height: DesignTokens.space4),

                              // Password Field
                              TextFormField(
                                key: const ValueKey('login-password'),
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submitLogin(),
                                decoration: InputDecoration(
                                  labelText: l10n.password,
                                  prefixIcon: const Icon(
                                    LucideIcons.lock,
                                    size: DesignTokens.iconMd,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? l10n.showPassword
                                        : l10n.hidePassword,
                                    icon: Icon(
                                      _obscurePassword
                                          ? LucideIcons.eye
                                          : LucideIcons.eyeOff,
                                      size: DesignTokens.iconMd,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      DesignTokens.inputRadius,
                                    ),
                                  ),
                                ),
                                obscureText: _obscurePassword,
                                validator: (v) => _required(v, l10n),
                              ),
                              const SizedBox(height: DesignTokens.space3),

                              // Remember me & Forgot password
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 270,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Checkbox(
                                          value: _rememberMe,
                                          onChanged: (v) => setState(
                                            () => _rememberMe = v ?? false,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              DesignTokens.radiusSm,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            l10n.rememberMe,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _showForgotPasswordSheet,
                                    child: Text(l10n.forgotPassword),
                                  ),
                                ],
                              ),
                              const SizedBox(height: DesignTokens.space4),

                              // Login Button
                              BlocBuilder<AuthCubit, AuthState>(
                                buildWhen: (previous, current) =>
                                    current is AuthLoading ||
                                    previous is AuthLoading,
                                builder: (context, state) {
                                  final loading = state is AuthLoading;
                                  return SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: FilledButton(
                                      key: const ValueKey('login-submit'),
                                      onPressed: loading ? null : _submitLogin,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.electricTeal,
                                        foregroundColor: isDark
                                            ? AppColors.midnightNavy
                                            : AppColors.pureWhite,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            DesignTokens.buttonRadius,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: loading
                                          ? SizedBox(
                                              height: 22,
                                              width: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation(
                                                      isDark
                                                          ? AppColors
                                                                .midnightNavy
                                                          : AppColors.pureWhite,
                                                    ),
                                              ),
                                            )
                                          : Text(
                                              l10n.login,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight:
                                                    DesignTokens.weightSemiBold,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: DesignTokens.space4),

                              // Version info
                              Text(
                                'v1.0.0',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ForgotPasswordSheet extends StatefulWidget {
  final TextEditingController emailController;
  final void Function(String email) onSubmitted;

  const _ForgotPasswordSheet({
    required this.emailController,
    required this.onSubmitted,
  });

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.emailController.text;
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future.delayed(
      const Duration(milliseconds: 800),
    ); // Simulate API call
    if (mounted) {
      widget.onSubmitted(_emailController.text.trim().toLowerCase());
    }
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    if (value?.trim().isEmpty ?? true) return l10n.requiredField;
    final email = value!.trim().toLowerCase();
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return 'بريد إلكتروني غير صحيح';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: DesignTokens.space5,
        right: DesignTokens.space5,
        top: DesignTokens.space5,
        bottom: DesignTokens.space5 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: DesignTokens.space4),
            Text(
              l10n.resetPassword,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: DesignTokens.weightExtraBold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.space2),
            Text(
              'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: DesignTokens.space5),

            // Email Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.email,
                prefixIcon: const Icon(
                  LucideIcons.mail,
                  size: DesignTokens.iconMd,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.inputRadius),
                ),
              ),
              validator: (v) => _validateEmail(v, l10n),
            ),
            const SizedBox(height: DesignTokens.space5),

            // Submit Button
            FilledButton(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.electricTeal,
                foregroundColor: isDark
                    ? AppColors.midnightNavy
                    : AppColors.pureWhite,
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.space3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    DesignTokens.buttonRadius,
                  ),
                ),
                elevation: 0,
              ),
              child: _submitting
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(
                          isDark ? AppColors.midnightNavy : AppColors.pureWhite,
                        ),
                      ),
                    )
                  : Text(
                      l10n.sendResetLink,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: DesignTokens.weightSemiBold,
                      ),
                    ),
            ),
            const SizedBox(height: DesignTokens.space3),
          ],
        ),
      ),
    );
  }
}
