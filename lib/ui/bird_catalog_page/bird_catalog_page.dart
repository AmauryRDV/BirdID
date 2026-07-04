import 'dart:io';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/bird_catalog_page/view_models/bird_catalog_view_model.dart';
import 'package:birdid/ui/common_widgets/bird_photo_placeholder.dart';
import 'package:birdid/ui/common_widgets/gradient_progress_header.dart';
import 'package:birdid/ui/common_widgets/section_label.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BirdCatalogPage extends StatefulWidget {
  const BirdCatalogPage({super.key});

  @override
  State<BirdCatalogPage> createState() => _BirdCatalogPageState();
}

class _BirdCatalogPageState extends State<BirdCatalogPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BirdCatalogViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BirdCatalogViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF2F4F8),
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: _buildHeader(vm)),
                    if (vm.seenCount > 0) ...[
                      SliverToBoxAdapter(
                          child: SectionLabel(
                              label: 'OBSERVÉS', count: vm.seenCount)),
                      _buildGrid(vm.seenBirds, vm, seen: true),
                    ],
                    if (vm.unseenCount > 0) ...[
                      SliverToBoxAdapter(
                          child: SectionLabel(
                              label: 'À DÉCOUVRIR', count: vm.unseenCount)),
                      _buildGrid(vm.unseenBirds, vm, seen: false),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildHeader(BirdCatalogViewModel vm) {
    final progress = vm.totalCount > 0 ? vm.seenCount / vm.totalCount : 0.0;

    return GradientProgressHeader(
      leading: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 4),
          const Text(
            'Ma Collection',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
      icon: Icons.flutter_dash,
      subtitle: Text(
        '${vm.seenCount} / ${vm.totalCount} espèces observées',
        style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      progress: progress,
    );
  }

  Widget _buildGrid(List<Bird> birds, BirdCatalogViewModel vm,
      {required bool seen}) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _BirdGridCard(
            bird: birds[index],
            seen: seen,
            media: seen ? vm.mediaFor(birds[index].id) : null,
          ),
          childCount: birds.length,
        ),
      ),
    );
  }
}

class _BirdGridCard extends StatelessWidget {
  final Bird bird;
  final bool seen;
  final String? media;

  const _BirdGridCard({required this.bird, required this.seen, this.media});

  @override
  Widget build(BuildContext context) {
    final placeholder = seen
        ? BirdPhotoPlaceholder(
            iconSize: 32,
            background: Colors.blue.shade50,
            iconColor: Colors.blue.shade200,
          )
        : BirdPhotoPlaceholder(
            iconSize: 30,
            background: Colors.grey.shade300,
            iconColor: Colors.grey.shade400,
          );

    return Semantics(
      label: seen
          ? 'Oiseau observé : ${bird.birdName}'
          : 'Oiseau non observé : ${bird.birdName}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            media != null
                ? Image.file(
                    File(media!),
                    fit: BoxFit.cover,
                    cacheWidth: 300,
                    cacheHeight: 300,
                    errorBuilder: (_, __, ___) => placeholder,
                  )
                : placeholder,
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 16, 6, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(seen ? 0.65 : 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text(
                  bird.birdName,
                  style: TextStyle(
                    color: seen ? Colors.white : Colors.white.withOpacity(0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    shadows: const [
                      Shadow(color: Colors.black45, blurRadius: 4)
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (!seen)
              Positioned(
                top: 6,
                right: 6,
                child: Icon(Icons.lock_outline,
                    color: Colors.white.withOpacity(0.85), size: 15),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    if (!seen) {
      return Container(
        color: Colors.grey.shade300,
        child: Icon(Icons.flutter_dash, size: 30, color: Colors.grey.shade400),
      );
    }
    return Container(
      color: Colors.blue.shade50,
      child: Icon(Icons.flutter_dash, size: 32, color: Colors.blue.shade200),
    );
  }
}
