import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_paddings.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/models/movie_model.dart';
import '../../core/models/user_model.dart';
import '../../core/widgets/bottom_sheet/limited_offer_sheet.dart';
import '../auth/views/login_view.dart';
import '../upload_photo/upload_photo_view.dart';

class ProfileView extends StatefulWidget {
  final Function(bool isSheetVisible) onSheetVisibilityChanged;
  const ProfileView({super.key, required this.onSheetVisibilityChanged});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isSheetVisible = false;
  String? _localProfileImagePath;

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  UserProfile? _userProfile;
  List<Movie> _favoriteMovies = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    if (!mounted) return;
    setState(() { _isLoading = true; });
    try {
      await Future.wait([
        _fetchUserProfile(),
        _fetchFavoriteMovies(),
      ]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'error_profile_load_failed'.tr();
        });
      }
      print('Profil verisi çekme hatası: $e');
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  Future<void> _fetchUserProfile() async {
    final token = await _storage.read(key: 'auth_token');
    if (token == null) throw Exception('token_not_found'.tr());

    final response = await _dio.get(
      'https://caseapi.servicelabs.tech/user/profile',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      final userData = response.data['data'];
      if (mounted) {
        setState(() {
          _userProfile = UserProfile(
            id: userData['id'],
            name: userData['name'],
            email: userData['email'],
            photoUrl: userData['photoUrl'],
          );
        });
      }
    }
  }

  Future<void> _fetchFavoriteMovies() async {
    final token = await _storage.read(key: 'auth_token');
    if (token == null) throw Exception('token_not_found'.tr());

    final response = await _dio.get(
      'https://caseapi.servicelabs.tech/movie/favorites',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      final List<dynamic> movieData = response.data['data'];
      if(mounted) {
        setState(() {
          _favoriteMovies = movieData.map((json) => Movie(
            id: json['id'] ?? '',
            title: json['Title'] ?? 'no_title'.tr(),
            imageUrl: (json['Poster'] ?? '').replaceAll('http://', 'https://'),
            rating: 0.0,
            description: json['Plot'] ?? 'no_description'.tr(),
            genre: (json['Genre'] ?? 'unknown_genre'.tr()).split(',').first.trim(),
          )).toList();
        });
      }
    }
  }

  void _updateSheetVisibility(bool isVisible) {
    setState(() {
      _isSheetVisible = isVisible;
    });
    widget.onSheetVisibilityChanged(isVisible);
  }

  void _navigateAndSetPhoto(BuildContext context) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const UploadPhotoView()),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _localProfileImagePath = result;
      });
      // TODO: API'a yükleme işlemi
    }
  }

  Future<void> _logoutUser() async {
   await _storage.delete(key: AppStrings.authTokenKey);

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginView()),
            (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.darkRedGradientStart, AppColors.darkBackground],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.6],
            ),
          ),
        ),
        Scaffold(
          backgroundColor: AppColors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text('profile_title'.tr(), style: AppTextStyles.headlineMedium),
            backgroundColor: AppColors.transparent,
            elevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppPaddings.small),
                child: ElevatedButton.icon(
                  onPressed: () => _updateSheetVisibility(true),
                  icon: const Icon(Icons.diamond_outlined, size: 22),
                  label: Text('limited_offer'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRed,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
                  ),
                ),
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryRed))
              : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: AppColors.primaryRed)))
              : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppPaddings.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.darkGreyContainer,
                      backgroundImage: _localProfileImagePath != null
                          ? FileImage(File(_localProfileImagePath!)) as ImageProvider
                          : (_userProfile?.photoUrl != null && _userProfile!.photoUrl!.isNotEmpty)
                          ? NetworkImage(_userProfile!.photoUrl!)
                          : null,
                      child: (_localProfileImagePath == null && (_userProfile?.photoUrl == null || _userProfile!.photoUrl!.isEmpty))
                          ? const Icon(Icons.person, size: 40, color: AppColors.lightGrey)
                          : null,
                    ),
                    const SizedBox(width: AppPaddings.medium),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(_userProfile?.name ?? 'username_fallback'.tr(), style: AppTextStyles.titleLarge),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'logout') _logoutUser();
                              },
                              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.white),
                              color: AppColors.darkBackground.withOpacity(0.8),
                              elevation: 0,
                              offset: const Offset(0, 28),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.dialog)),
                              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                PopupMenuItem<String>(
                                  value: 'logout',
                                  padding: EdgeInsets.zero,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: AppPaddings.medium, vertical: 10),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.logout, color: AppColors.primaryRed, size: 20),
                                        const SizedBox(width: AppPaddings.small),
                                        Text('logout'.tr(), style: const TextStyle(color: AppColors.primaryRed, fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${'user_id_prefix'.tr()}${_userProfile?.id.substring(0, 6) ?? '...'}', style: AppTextStyles.bodySmall),
                      ],
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _navigateAndSetPhoto(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.white,
                        backgroundColor: AppColors.white.withOpacity(0.1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
                      ),
                      child: Text('add_photo'.tr()),
                    ),
                  ],
                ),
                const SizedBox(height: AppPaddings.large),
                Text('my_likes'.tr(), style: AppTextStyles.titleMedium),
                const SizedBox(height: AppPaddings.medium),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _favoriteMovies.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppPaddings.medium,
                    mainAxisSpacing: AppPaddings.medium,
                    childAspectRatio: 2 / 3.5,
                  ),
                  itemBuilder: (context, index) {
                    final movie = _favoriteMovies[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.small),
                            child: movie.imageUrl.isNotEmpty
                                ? Image.network(movie.imageUrl, fit: BoxFit.cover, width: double.infinity)
                                : Container(color: AppColors.darkGreyContainer, child: const Icon(Icons.movie, color: AppColors.white)),
                          ),
                        ),
                        const SizedBox(height: AppPaddings.small),
                        Text(movie.title, style: AppTextStyles.cardTitle),
                        Text(movie.genre, style: AppTextStyles.cardSubtitle),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
        if (_isSheetVisible)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              color: Colors.black.withOpacity(0.6),
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        LimitedOfferSheet(
          isVisible: _isSheetVisible,
          onClose: () => _updateSheetVisibility(false),
        ),
      ],
    );
  }
}