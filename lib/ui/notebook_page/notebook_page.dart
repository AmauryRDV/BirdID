import 'dart:io';
import 'package:birdid/ui/scan_page/scan_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/notebook_page/detail_view.dart';
import 'package:birdid/core/app_colors.dart';

class NotebookPage extends StatelessWidget {
  const NotebookPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotebookViewModel>();

    if (viewModel.selectedObservation != null) {
      return DetailView(
        observation: viewModel.selectedObservation!,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.neutral,
      body: SafeArea(
        child: StreamBuilder<Map<String, List<Observation>>>(
          stream: viewModel.groupedObservationsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            final grouped = snapshot.data ?? {};
            if (grouped.isEmpty) return _buildEmptyState();

            final dates = grouped.keys.toList();

            return CustomScrollView(
              slivers: [
                _buildHeader(),
                _buildDescription(),
                _buildSortFilter(viewModel),

                for (var date in dates) ...[
                  _buildDateHeader(date),
                  _buildPhotoGrid(grouped[date]!),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 50)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ScanPage()),
          );
        },
        backgroundColor: AppColors.secondary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(top: 40, bottom: 20, left: 20, right: 20),
        child: Center(
          child: Text(
            "Mon carnet",
            style: TextStyle(
              fontSize: 32,
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: Text(
          "Explorez vos découvertes et vos moments en pleine nature.",
          style: TextStyle(fontSize: 14, color: AppColors.neutralDark),
        ),
      ),
    );
  }

  Widget _buildSortFilter(NotebookViewModel viewModel) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: InkWell(
          onTap: () => viewModel.toggleSortOrder(),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sort, color: AppColors.neutralDark, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      viewModel.isAscending 
                          ? "Plus ancien au plus récent" 
                          : "Plus récent au plus ancien",
                      style: const TextStyle(color: AppColors.neutralDark),
                    ),
                  ],
                ),
                Icon(
                  viewModel.isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: AppColors.neutralDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateHeader(String date) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 15),
        child: Text(
          date,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(List<Observation> observations) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) => _buildPhotoCard(context, observations[index]),
          childCount: observations.length,
        ),
      ),
    );
  }

  Widget _buildPhotoCard(BuildContext context, Observation obs) {
    final viewModel = context.read<NotebookViewModel>();
    return GestureDetector(
      onTap: () {
        viewModel.selectObservation(obs);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: obs.media != null
              ? Image.file(File(obs.media!), fit: BoxFit.cover)
              : const Icon(Icons.image_not_supported, size: 40, color: AppColors.neutralDark),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.camera_alt_outlined, size: 80, color: AppColors.neutralDark.withOpacity(0.6)),
          const SizedBox(height: 16),
          Text(
            "Aucune observation encore enregistrée.",
            style: TextStyle(fontSize: 16, color: AppColors.neutralDark),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
