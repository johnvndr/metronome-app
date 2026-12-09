import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/setlist_manager.dart';
import '../../core/models/song.dart';
import '../../shared/theme/app_theme.dart';

class SetlistScreen extends StatelessWidget {
  const SetlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SetlistManager>(
      builder: (context, manager, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Setlists',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showCreateSetlistDialog(context, manager),
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppTheme.primaryOrange,
                        iconSize: 28,
                      ),
                    ],
                  ),
                ),

                if (manager.setlists.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.queue_music,
                            size: 64,
                            color: AppTheme.beatInactive,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No setlists yet',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Create a setlist to save your\nsongs and tempo settings',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: manager.setlists.length,
                      itemBuilder: (context, index) {
                        final setlist = manager.setlists[index];
                        return _SetlistCard(
                          setlist: setlist,
                          isActive: index == manager.currentSetlistIndex,
                          onTap: () {
                            manager.selectSetlist(index);
                            _showSetlistDetail(context, manager, setlist);
                          },
                          onDelete: () => manager.deleteSetlist(setlist.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateSetlistDialog(BuildContext context, SetlistManager manager) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('New Setlist', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Setlist name',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                manager.createSetlist(controller.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showSetlistDetail(
      BuildContext context, SetlistManager manager, Setlist setlist) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return _SetlistDetailSheet(
            setlist: setlist,
            manager: manager,
            scrollController: scrollController,
          );
        },
      ),
    );
  }
}

class _SetlistCard extends StatelessWidget {
  final Setlist setlist;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SetlistCard({
    required this.setlist,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(12),
          border: isActive
              ? Border.all(color: AppTheme.primaryOrange, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.queue_music,
              color: isActive ? AppTheme.primaryOrange : AppTheme.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    setlist.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${setlist.songs.length} songs',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 20),
              color: Colors.red.shade300,
            ),
          ],
        ),
      ),
    );
  }
}

class _SetlistDetailSheet extends StatelessWidget {
  final Setlist setlist;
  final SetlistManager manager;
  final ScrollController scrollController;

  const _SetlistDetailSheet({
    required this.setlist,
    required this.manager,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                setlist.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => _showAddSongDialog(context),
                icon: const Icon(Icons.add),
                color: AppTheme.primaryOrange,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: setlist.songs.isEmpty
                ? const Center(
                    child: Text(
                      'Add songs to this setlist',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                : ReorderableListView.builder(
                    scrollController: scrollController,
                    itemCount: setlist.songs.length,
                    onReorder: (oldIndex, newIndex) {
                      manager.reorderSong(setlist.id, oldIndex, newIndex);
                    },
                    itemBuilder: (context, index) {
                      final song = setlist.songs[index];
                      return _SongTile(
                        key: ValueKey(song.id),
                        song: song,
                        index: index,
                        isActive: index == manager.currentSongIndex,
                        onTap: () => manager.selectSong(index),
                        onDelete: () => manager.removeSong(setlist.id, index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddSongDialog(BuildContext context) {
    final nameController = TextEditingController();
    final bpmController = TextEditingController(text: '120');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text('Add Song', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Song name',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bpmController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'BPM',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final song = Song(
                  name: nameController.text,
                  bpm: double.tryParse(bpmController.text) ?? 120,
                );
                manager.addSong(setlist.id, song);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SongTile({
    super.key,
    required this.song,
    required this.index,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primaryOrange.withValues(alpha: 0.1)
              : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(10),
          border: isActive
              ? Border.all(color: AppTheme.primaryOrange.withValues(alpha: 0.5))
              : null,
        ),
        child: Row(
          children: [
            Text(
              '${index + 1}',
              style: TextStyle(
                color: isActive ? AppTheme.primaryOrange : AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${song.bpm.round()} BPM • ${song.timeSignature}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.drag_handle, color: AppTheme.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
