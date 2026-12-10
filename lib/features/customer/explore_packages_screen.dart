import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';

class ExplorePackagesScreen extends ConsumerStatefulWidget {
  const ExplorePackagesScreen({super.key});

  @override
  ConsumerState<ExplorePackagesScreen> createState() =>
      _ExplorePackagesScreenState();
}

class _ExplorePackagesScreenState extends ConsumerState<ExplorePackagesScreen> {
  String _search = '';
  String _category = 'All';

  static const _categories = [
    'All',
    'Wedding',
    'Corporate',
    'Birthday',
  ];

  @override
  Widget build(BuildContext context) {
    final packages = ref
        .watch(packagesProvider)
        .where((p) =>
            p.isActive &&
            (_category == 'All' || p.eventType == _category) &&
            (_search.isEmpty ||
                p.name.toLowerCase().contains(_search.toLowerCase()) ||
                p.tagline.toLowerCase().contains(_search.toLowerCase())))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Stitch Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURATED BY FESHTA',
                        style: AppTypography.bodySmall(
                          color: const Color(0xFF474830),
                        ).copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Explore Packages',
                        style: AppTypography.heading1(),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                      backgroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {
                      ref.read(eventDraftProvider.notifier).reset();
                      context.push('/customer/wizard');
                    },
                    icon: const Icon(Icons.tune, size: 16),
                    label: const Text('Custom'),
                  ),
                ],
              ),
            ),
            // Search & Category Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search pre-made packages...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AppColors.softBeige),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AppColors.softBeige),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = _category == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.deepCharcoal
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? AppColors.deepCharcoal
                              : AppColors.softBeige,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: AppTypography.label(
                            color: selected
                                ? AppColors.white
                                : AppColors.charcoal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemCount: packages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final pkg = packages[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.softBeige),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          height: 165,
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF4A473E),
                                AppColors.deepCharcoal,
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F3D2),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'All-Inclusive ${pkg.eventType}',
                                      style: AppTypography.bodySmall(
                                        color: const Color(0xFF474830),
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEFD7),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      pkg.guestRange,
                                      style: AppTypography.bodySmall(
                                        color: const Color(0xFF271900),
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pkg.name,
                                    style: AppTypography.heading3(
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pkg.tagline,
                                    style: AppTypography.bodySmall(
                                      color: AppColors.warmIvory,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Package Price',
                                    style: AppTypography.bodySmall(),
                                  ),
                                  Text(
                                    Formatters.currency(pkg.basePrice),
                                    style: AppTypography.heading3(),
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: () {
                                  ref.read(eventDraftProvider.notifier).update(
                                        (d) => d.copyWith(
                                          eventType: pkg.eventType,
                                          targetBudget: pkg.basePrice,
                                        ),
                                      );
                                  context.push('/customer/wizard');
                                },
                                child: const Text('Book Package'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
