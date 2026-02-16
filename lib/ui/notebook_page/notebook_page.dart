import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/notebook_page/detail_view.dart';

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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder<Map<String, List<Observation>>>(
          stream: viewModel.groupedObservationsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final grouped = snapshot.data ?? {};
            if (grouped.isEmpty) return _buildEmptyState();

            final dates = grouped.keys.toList();

            return CustomScrollView(
              slivers: [
                _buildHeader(),
                _buildSortFilter(),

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
    );
  }

  Widget _buildHeader() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(top: 40, bottom: 20),
        child: Center(
          child: Text(
            "Mon carnet",
            style: TextStyle(
              fontSize: 32,
              color: Color(0xFF006688),
              fontFamily: 'Cursive',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortFilter() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Row(
          children: [
            Text("Par ordre", style: TextStyle(color: Colors.grey)),
            SizedBox(width: 8),
            Icon(Icons.keyboard_arrow_down, color: Color(0xFF4A89BF), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeader(String date) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 30, 40, 15),
        child: Text(
          date,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F4362),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(List<Observation> observations) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black87, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: obs.media != null
              ? Image.file(File(obs.media!), fit: BoxFit.cover)
              : const Icon(Icons.image_not_supported, size: 20),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Aucune observation encore enregistrée."));
  }
}