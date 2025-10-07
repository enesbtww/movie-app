// DEĞİŞİKLİK: Gerekli paket import edildi.
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../nav_bar/nav_bar_view.dart';

class UploadPhotoView extends StatefulWidget {
  const UploadPhotoView({super.key});

  @override
  State<UploadPhotoView> createState() => _UploadPhotoViewState();
}

class _UploadPhotoViewState extends State<UploadPhotoView> {
  File? _selectedImage;
  bool _isLoading = false;

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadImageAndNavigate() async {
    if (_selectedImage == null) return;

    setState(() { _isLoading = true; });

    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) throw Exception('token_not_found'.tr());

      String fileName = _selectedImage!.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(_selectedImage!.path, filename: fileName),
      });

      await _dio.post(
        'https://caseapi.servicelabs.tech/user/upload_photo',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (e) {
      print('Fotoğraf yükleme hatası: $e');
    } finally {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const NavBarView(initialIndex: 1)),
        );
      }
    }
  }

  void _skipAndNavigate() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const NavBarView(initialIndex: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isButtonActive = _selectedImage != null;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF400508), Colors.black],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            'add_photo_title'.tr(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 4, bottom: 4),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
                color: Colors.black.withOpacity(0.2),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const NavBarView(initialIndex: 1),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),
              Image.asset(
                'assets/icons/add_photo.png',
                height: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                'upload_photo_header'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'upload_photo_subtitle'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 48),
              Align(
                alignment: Alignment.center,
                child: _selectedImage == null
                    ? _buildPlaceholder()
                    : _buildSelectedImage(),
              ),
              const Spacer(flex: 3),
              ElevatedButton(
                onPressed: isButtonActive && !_isLoading ? _uploadImageAndNavigate : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isButtonActive
                      ? const Color(0xFFE50914)
                      : const Color(0xFFE50914).withOpacity(0.5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  disabledBackgroundColor: const Color(0xFFE50914).withOpacity(0.5),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  'continue_button'.tr(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _skipAndNavigate,
                child: Text('skip_button'.tr(), style: const TextStyle(fontSize: 18, color: Colors.white)),
              ),
              const SizedBox(height: 75),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return GestureDetector(
      onTap: _pickImage,
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(20),
        color: Colors.white54,
        strokeWidth: 2,
        dashPattern: const [8, 8],
        child: const SizedBox(
          height: 180,
          width: 180,
          child: Center(
            child: Icon(Icons.add, color: Colors.white, size: 40),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedImage() {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            _selectedImage!,
            height: 180,
            width: 180,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          bottom: -15,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedImage = null;
              });
            },
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              child: Icon(Icons.close, color: Colors.black, size: 24),
            ),
          ),
        ),
      ],
    );
  }
}