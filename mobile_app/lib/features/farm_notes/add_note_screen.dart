import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import 'notes_provider.dart';

class AddNoteScreen extends StatefulWidget {
  final String? noteId;
  final String? initialTitle;
  final String? initialSection;
  final String? initialBody;
  final List<String>? initialTags;

  const AddNoteScreen({
    super.key,
    this.noteId,
    this.initialTitle,
    this.initialSection,
    this.initialBody,
    this.initialTags,
  });

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  static const List<String> _sections = ['Section A-2', 'East Patch', 'Field B'];
  static const List<String> _availableTags = [
    'MAIZE',
    'SORGHUM',
    'FERTILIZE',
    'IRRIGATION',
    'PEST',
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  final ImagePicker _picker = ImagePicker();

  late String _selectedSection;
  late Set<String> _selectedTags;
  Uint8List? _photoBytes;
  bool _photoAttached = false;

  bool get _isEditing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _notesController = TextEditingController(text: widget.initialBody ?? '');
    final initSec = widget.initialSection;
    _selectedSection =
        (initSec != null && _sections.contains(initSec)) ? initSec : 'Section A-2';
    _selectedTags = widget.initialTags != null
        ? widget.initialTags!
            .where(_availableTags.contains)
            .toSet()
        : {'MAIZE', 'FERTILIZE'};
    if (_selectedTags.isEmpty) {
      _selectedTags = {'MAIZE'};
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoAttached = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _photoAttached = true);
    }
  }

  void _showPhotoPickerOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryOlive,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primaryOlive,
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
              if (_photoAttached)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _photoBytes = null;
                      _photoAttached = false;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Farm Log' : 'Add Farm Log',
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildLabel('NOTE TITLE'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _titleController,
            hintText: 'e.g., Fertilizer Application',
          ),
          const SizedBox(height: 20),

          _buildLabel('FIELD / SECTION'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sections.map((section) {
              final isSelected = _selectedSection == section;
              return ChoiceChip(
                label: Text(section),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: AppColors.textDark,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.textDark
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                onSelected: (_) => setState(() => _selectedSection = section),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          _buildLabel('OBSERVATION NOTES'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _notesController,
            hintText:
                'Record soil moisture, leaf condition, or inputs applied...',
            maxLines: 4,
          ),
          const SizedBox(height: 20),

          _buildLabel('PHOTO ATTACHMENT'),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _showPhotoPickerOptions,
            child: Container(
              height: _photoBytes != null ? 150 : 96,
              decoration: BoxDecoration(
                color: _photoAttached
                    ? AppColors.accentLime.withValues(alpha: 0.18)
                    : AppColors.creamWheat.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _photoAttached
                      ? AppColors.primaryOlive
                      : Colors.grey.shade300,
                ),
              ),
              child: _photoBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_photoBytes!, fit: BoxFit.cover),
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text(
                                'Change Photo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _photoAttached
                              ? Icons.check_circle_outline
                              : Icons.add_a_photo_outlined,
                          color: AppColors.primaryOlive,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _photoAttached
                              ? 'Field Photo Attached (Tap to change)'
                              : 'Attach Field Photo',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryOlive,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),

          _buildLabel('TAGS'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableTags.map((tag) {
              final isSelected = _selectedTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: AppColors.creamWheat,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primaryOlive
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? AppColors.primaryOlive
                      : AppColors.textMuted,
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedTags.add(tag);
                    } else {
                      _selectedTags.remove(tag);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                final provider = context.read<NotesProvider>();
                if (_isEditing) {
                  await provider.updateNote(
                    id: widget.noteId!,
                    title: _titleController.text,
                    section: _selectedSection,
                    body: _notesController.text,
                    tags: _selectedTags.toList(),
                    hasPhoto: _photoAttached,
                  );
                } else {
                  await provider.addNote(
                    title: _titleController.text,
                    section: _selectedSection,
                    body: _notesController.text,
                    tags: _selectedTags.toList(),
                    hasPhoto: _photoAttached,
                  );
                }
                if (context.mounted) {
                  Navigator.maybePop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textDark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _isEditing ? 'Update Farm Log' : 'Save Farm Log',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.7,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 14,
        color: AppColors.textDark,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primaryOlive,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
