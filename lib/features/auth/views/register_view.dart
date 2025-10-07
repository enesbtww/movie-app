import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

// GÜNCELLEME: Yeni sabit dosyalarını import ettik.
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_paddings.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/text_form_field/custom_text_field.dart';
import '../../upload_photo/upload_photo_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isAgreementChecked = false;
  bool _isLoading = false;

  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  String _errorMessage = '';

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() => _errorMessage = ''));
    _emailController.addListener(() => setState(() => _errorMessage = ''));
    _passwordController.addListener(() => setState(() => _errorMessage = ''));
    _confirmPasswordController.addListener(() => setState(() => _errorMessage = ''));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    final allFieldsFilled = _nameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty;

    if (!allFieldsFilled || !_isAgreementChecked) {
      setState(() {
        _errorMessage = 'error_fill_all_fields_and_agree'.tr();
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'error_passwords_do_not_match'.tr();
      });
      return;
    }

    final navContext = Navigator.of(context);
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _dio.post(
        'https://caseapi.servicelabs.tech/user/register',
        data: {
          'name': _nameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
        },
      );

      if ((response.statusCode == 200 || response.statusCode == 201) && response.data['data']['token'] != null) {
        final String newToken = response.data['data']['token'];
        await _storage.write(key: 'auth_token', value: newToken);

        navContext.pushReplacement(
          MaterialPageRoute(builder: (context) => const UploadPhotoView()),
        );
      }
    } on DioException catch (e) {
      String apiErrorMessage;
      if (e.response != null && e.response?.statusCode == 400) {
        apiErrorMessage = 'error_invalid_info_or_email_in_use'.tr();
      } else {
        apiErrorMessage = 'error_server_error'.tr();
      }
      if (mounted) {
        setState(() {
          _errorMessage = apiErrorMessage;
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

  void _showAgreementDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          // GÜNCELLEME: Renkler ve stiller sabitlerden çağrıldı.
          backgroundColor: AppColors.darkBackground.withOpacity(0.9),
          title: Text('agreement_dialog_title'.tr(), style: const TextStyle(color: AppColors.white)),
          content: SingleChildScrollView(
            child: Text(
              'agreement_dialog_content'.tr(),
              style: const TextStyle(color: AppColors.lightGrey),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('agreement_dialog_action'.tr(), style: const TextStyle(color: AppColors.primaryRed)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        // GÜNCELLEME: Renkler AppColors'tan çağrıldı.
        gradient: LinearGradient(
          colors: [AppColors.darkRed, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.50],
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              // GÜNCELLEME: Padding AppPaddings'ten çağrıldı.
              padding: const EdgeInsets.all(AppPaddings.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/images/logo.png', height: 100),
                  const SizedBox(height: AppPaddings.page),
                  // GÜNCELLEME: TextStyle AppTextStyles'tan çağrıldı.
                  Text('register_title'.tr(), textAlign: TextAlign.center, style: AppTextStyles.headlineLarge),
                  const SizedBox(height: AppPaddings.small),
                  Text('register_subtitle'.tr(), textAlign: TextAlign.center, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: AppPaddings.large),

                  CustomTextField(labelText: 'fullname_hint'.tr(), controller: _nameController, prefixIcon: Icons.person_outline),
                  const SizedBox(height: 16),
                  CustomTextField(labelText: 'email_hint'.tr(), controller: _emailController, prefixIcon: Icons.email_outlined),
                  const SizedBox(height: 16),
                  CustomTextField(
                    labelText: 'password_hint'.tr(),
                    isPassword: true,
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline,
                    obscureText: _isPasswordObscured,
                    onToggleVisibility: () => setState(() => _isPasswordObscured = !_isPasswordObscured),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    labelText: 'confirm_password_hint'.tr(),
                    isPassword: true,
                    controller: _confirmPasswordController,
                    prefixIcon: Icons.lock_outline,
                    obscureText: _isConfirmPasswordObscured,
                    onToggleVisibility: () => setState(() => _isConfirmPasswordObscured = !_isConfirmPasswordObscured),
                  ),
                  const SizedBox(height: AppPaddings.halfPage),
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: AppPaddings.small, bottom: AppPaddings.halfPage),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: AppColors.primaryRed, fontSize: 12),
                      ),
                    ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 24, height: 24, child: Checkbox(value: _isAgreementChecked, onChanged: (bool? value) { setState(() => _isAgreementChecked = value ?? false); }, activeColor: AppColors.primaryRed, side: const BorderSide(color: AppColors.lightGrey))),
                      const SizedBox(width: AppPaddings.halfPage),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
                            children: [
                              TextSpan(text: 'agreement_prefix'.tr()),
                              TextSpan(
                                text: 'agreement_link'.tr(),
                                style: AppTextStyles.link.copyWith(decoration: TextDecoration.underline, fontSize: 12),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = _showAgreementDialog,
                              ),
                              TextSpan(text: 'agreement_suffix'.tr()),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppPaddings.page),

                  ElevatedButton(
                    onPressed: _isLoading ? null : _registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryRed,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)), // 16px
                    ),
                    child: _isLoading ? const CircularProgressIndicator(color: AppColors.white) : Text('register_button'.tr(), style: AppTextStyles.button),
                  ),
                  const SizedBox(height: AppPaddings.large),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSocialButton('assets/icons/google.png'),
                      _buildSocialButton('assets/icons/apple.png'),
                      _buildSocialButton('assets/icons/facebook.png'),
                    ],
                  ),
                  const SizedBox(height: AppPaddings.large),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("have_account".tr(), style: AppTextStyles.bodyMedium),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('login_now'.tr(), style: AppTextStyles.link),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(String assetPath) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppPaddings.small),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(AppPaddings.halfPage),
        child: Image.asset(assetPath, height: 56),
      ),
    );
  }
}