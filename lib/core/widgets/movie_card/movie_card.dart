import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_paddings.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../models/movie_model.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onFavoriteToggle;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final cardHeight = screenHeight * 0.92;

    return SizedBox(
      height: cardHeight,
      child: Card(
        color: AppColors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        elevation: 0,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              movie.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(child: Icon(Icons.error, color: AppColors.primaryRed));
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.all(AppPaddings.medium),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.transparent,
                      AppColors.darkBackground.withOpacity(0.8),
                      AppColors.darkBackground
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo2.png',
                          width: 48,
                          height: 40,
                        ),
                        const SizedBox(width: AppPaddings.small),
                        Expanded(
                          child: Text(
                            movie.title,
                            style: AppTextStyles.movieTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppPaddings.small),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.white.withOpacity(0.5),
                              width: 1,
                            ),
                            color: AppColors.darkBackground.withOpacity(0.05),
                          ),
                          child: IconButton(
                            padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
                            icon: Icon(
                              movie.isFavorited ? Icons.favorite : Icons.favorite_border,
                              color: movie.isFavorited ? AppColors.primaryRed : AppColors.white,
                            ),
                            onPressed: onFavoriteToggle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppPaddings.small),
                    ReadMoreText(
                      movie.description,
                      style: AppTextStyles.movieDescription,
                      trimLines: 2,
                      colorClickableText: AppColors.white,
                      trimMode: TrimMode.Line,
                      trimCollapsedText: 'read_more'.tr(),
                      trimExpandedText: 'show_less'.tr(),
                      moreStyle: AppTextStyles.readMore,
                      lessStyle: AppTextStyles.readMore,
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