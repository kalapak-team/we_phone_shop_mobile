import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/images/network_image_widget.dart';
import '../../domain/entities/category_entity.dart';

class CategoryGrid extends StatelessWidget {
  final List<CategoryEntity> categories;

  const CategoryGrid({super.key, required this.categories});

  static const _gradients = [
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFFF093FB), Color(0xFFF5576C)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    [Color(0xFFA8EB12), Color(0xFF43E97B)],
    [Color(0xFFFDCB6E), Color(0xFFE17055)],
    [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    [Color(0xFFFA709A), Color(0xFFFEE140)],
    [Color(0xFF0ED2F7), Color(0xFF09AFF4)],
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final colors = _gradients[i % _gradients.length];
          return GestureDetector(
            onTap: () =>
                context.push('${RouteNames.products}?category=${cat.slug}'),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: colors[0].withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: cat.image != null
                        ? ClipOval(
                            child: NetworkImageWidget(
                              imageUrl: cat.image!,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  colors[0].withValues(alpha: 0.15),
                                  colors[1].withValues(alpha: 0.08),
                                ],
                              ),
                            ),
                            child: Icon(
                              Icons.phone_android,
                              color: colors[0],
                              size: 26,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cat.name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
