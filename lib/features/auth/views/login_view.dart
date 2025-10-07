import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:movie_projectt/core/constants/app_radius.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_paddings.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/text_form_field/custom_text_field.dart';
import '../../nav_bar/nav_bar_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _isLoading = false;

  String _errorMessage = '';

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginUser() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      if (mounted) {
        setState(() {
          _errorMessage = 'error_all_fields_required'.tr();
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });
    }

    try {
      final response = await _dio.post(
        'https://caseapi.servicelabs.tech/user/login',
        data: {
          'email': _emailController.text,
          'password': _passwordController.text,
        },
      );

      final token = response.data['data']['token'];

      if (response.statusCode == 200 && token != null) {
        await _storage.write(key: AppStrings.authTokenKey, value: token);

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const NavBarView()),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = 'error_token_not_received'.tr();
          });
        }
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.response?.data['response']?['message'] ?? 'error_login_failed'.tr();
        });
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
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkRed, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.50],
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Lottie.asset(
                'assets/animations/login_animation.json',
                fit: BoxFit.cover,
                height: 200,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(AppPaddings.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 100),
                      Image.asset('assets/images/logo.png', height: 120),
                      const SizedBox(height: 0),
                      Text('login_title'.tr(), textAlign: TextAlign.center, style: AppTextStyles.headlineLarge),
                      const SizedBox(height: AppPaddings.small),
                      Text('login_subtitle'.tr(), textAlign: TextAlign.center, style: AppTextStyles.bodyLarge),
                      const SizedBox(height: AppPaddings.large),
                      CustomTextField(labelText: 'email_hint'.tr(), controller: _emailController, prefixIcon: Icons.email_outlined),
                      const SizedBox(height: AppPaddings.page - AppPaddings.small),
                      CustomTextField(
                        labelText: 'password_hint'.tr(),
                        isPassword: true,
                        controller: _passwordController,
                        prefixIcon: Icons.lock_outline,
                        obscureText: _isPasswordObscured,
                        onToggleVisibility: () => setState(() => _isPasswordObscured = !_isPasswordObscured),
                      ),
                      const SizedBox(height: 0),
                      if (_errorMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: AppPaddings.small),
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text('forgot_password'.tr(), style: const TextStyle(color: AppColors.white)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _loginUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: AppColors.white)
                            : Text('login_button'.tr(), style: AppTextStyles.button),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSocialButton('assets/icons/google.png'),
                          _buildSocialButton('assets/icons/apple.png'),
                          _buildSocialButton('assets/icons/facebook.png'),
                        ],
                      ),
                      const SizedBox(height: AppPaddings.small),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("no_account".tr(), style: AppTextStyles.bodyMedium),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegisterView()),
                              );
                            },
                            child: Text('register_now'.tr(), style: AppTextStyles.link),
                          ),
                        ],
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppPaddings.page),
                          child: PopupMenuButton<Locale>(
                            color: AppColors.darkBackground.withOpacity(0.85),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.dialog)),
                            offset: const Offset(0, 40),
                            itemBuilder: (BuildContext context) {
                              return EasyLocalization.of(context)!.supportedLocales.where((locale) => locale != context.locale).map((locale) {
                                return PopupMenuItem<Locale>(
                                  value: locale,
                                  child: Center(child: Text(locale.languageCode == 'tr' ? 'Türkçe' : 'English')),
                                );
                              }).toList();
                            },
                            onSelected: (Locale newLocale) {
                              context.setLocale(newLocale);
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.locale.languageCode == 'tr' ? 'Türkçe' : 'English',
                                  style: AppTextStyles.languageButton,
                                ),
                                const SizedBox(width: AppPaddings.small / 2),
                                const Icon(Icons.keyboard_arrow_down, color: AppColors.white, size: 20),
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton(String assetPath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppPaddings.halfPage),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(50),
        child: Image.asset(assetPath, height: 56),
      ),
    );
  }
}