import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../authentication/auth_provider.dart';
import 'add_note_screen.dart';
import 'notes_provider.dart';

class NoteDetailScreen extends StatelessWidget {
  final String? noteId;
  final String title;
  final String date;
  final String section;
  final String body;
  final List<String> tags;

  const NoteDetailScreen({
    super.key,
    this.noteId,
    required this.title,
    required this.date,
    required this.section,
    required this.body,
    this.tags = const ['MAIZE', 'FERTILIZE', 'FIELD A'],
  });

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Farm Log'),
        content: const Text(
          'Are you sure you want to delete this farm log? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      if (noteId != null) {
        await context.read<NotesProvider>().deleteNote(noteId!);
      }
      if (context.mounted) {
        Navigator.maybePop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>().notes;
    FarmNote? liveNote;
    if (noteId != null) {
      for (final item in notes) {
        if (item.id == noteId) {
          liveNote = item;
          break;
        }
      }
    }

    final displayTitle = liveNote?.title ?? title;
    final displayDate = liveNote?.date ?? date;
    final displaySection = liveNote?.section ?? section;
    final displayBody = liveNote?.body ?? body;
    final displayTags = liveNote?.tags ?? tags;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'NOTE DETAIL',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.textDark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddNoteScreen(
                    noteId: noteId,
                    initialTitle: displayTitle,
                    initialSection: displaySection,
                    initialBody: displayBody,
                    initialTags: displayTags,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            displayTitle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildMetadataChip(Icons.calendar_today_outlined, displayDate),
              _buildMetadataChip(
                Icons.layers_outlined,
                displaySection.toUpperCase(),
              ),
              _buildMetadataChip(
                Icons.person_outline,
                '${context.watch<AuthProvider>().fullName} • $displaySection',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            displayBody,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'ATTACHED MEDIA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildPhotoPlaceholder('PHOTO 1')),
              const SizedBox(width: 12),
              Expanded(child: _buildPhotoPlaceholder('PHOTO 2')),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'TAGS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: displayTags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.creamWheat,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryOlive,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primaryOlive),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoPlaceholder(String label) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: AppColors.creamWheat.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.photo_camera_outlined,
            size: 28,
            color: AppColors.primaryOlive,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
