import 'dart:io';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NotebookPage extends StatelessWidget {
  const NotebookPage({super.key});

  Map<String, List<Observation>> _groupObservations(List<Observation> observations) {
    Map<String, List<Observation>> grouped = {};
    for (var obs in observations) {
      String dateKey = DateFormat('dd/MM/yyyy').format(obs.date);
      if (grouped[dateKey] == null) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(obs);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: StreamBuilder<List<Observation>>(
          stream: database.observationsDao.watchAllObservations(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final observations = snapshot.data ?? [];
            if (observations.isEmpty) return _buildEmptyState();

            final grouped = _groupObservations(observations);
            final dates = grouped.keys.toList();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40, bottom: 20),
                    child: Center(
                      child: Text(
                        "Mon carnet",
                        style: TextStyle(
                          fontSize: 32,
                          color: const Color(0xFF006688),
                          fontFamily: 'Cursive',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Row(
                      children: [
                        const Text("Par ordre", style: TextStyle(color: Colors.grey)),
                        const SizedBox(width: 8),
                        const Icon(Icons.keyboard_arrow_down, color: Color(0xFF4A89BF), size: 20),
                      ],
                    ),
                  ),
                ),

                for (var date in dates) ...[
                  SliverToBoxAdapter(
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
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final obs = grouped[date]![index];
                          return _buildPhotoCard(obs);
                        },
                        childCount: grouped[date]!.length,
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 50)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhotoCard(Observation obs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black87, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: obs.media != null
            ? Image.file(
                File(obs.media!),
                fit: BoxFit.cover,
              )
            : const Center(
                child: Text(
                  "Photo",
                  style: TextStyle(
                    color: Color(0xFF1F4362),
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Aucune observation"));
  }
}
