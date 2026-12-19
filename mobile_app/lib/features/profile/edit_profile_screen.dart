import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../authentication/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _nameUrController;
  late final TextEditingController _emailController;
  late final TextEditingController _locationController;

  late final List<String> _crops;
  final ImagePicker _picker = ImagePicker();
  Uint8List? _avatarBytes;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameController = TextEditingController(text: auth.fullName);
    _nameUrController = TextEditingController(text: auth.fullNameUr);
    _emailController = TextEditingController(text: auth.email);
    _locationController = TextEditingController(text: auth.location);
    _crops = List<String>.from(auth.primaryCrops);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrController.dispose();
    _emailController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _avatarBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to access photo picker')),
      );
    }
  }

  void _showAvatarOptions() {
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
                  _pickAvatar(ImageSource.gallery);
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
                  _pickAvatar(ImageSource.camera);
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
    final l10n = AppLocalizations.of(context)!;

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
          l10n.editProfile,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.creamWheat,
                  backgroundImage: _avatarBytes != null
                      ? MemoryImage(_avatarBytes!)
                      : null,
                  child: _avatarBytes == null
                      ? const Icon(
                          Icons.person,
                          size: 46,
                          color: AppColors.primaryOlive,
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _showAvatarOptions,
                  child: const Text(
                    'Change Photo',
                    style: TextStyle(
                      color: AppColors.primaryOlive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildFieldLabel('FULL NAME'),
          const SizedBox(height: 8),
          _buildTextField(_nameController),
          const SizedBox(height: 18),
          _buildFieldLabel('NAME IN URDU (اردو نام)'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameUrController,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoNastaliqUrdu(
              color: AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.85,
            ),
            decoration: InputDecoration(
              hintText: 'مثلاً شائستہ نورین',
              hintTextDirection: TextDirection.rtl,
              hintStyle: GoogleFonts.notoNastaliqUrdu(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.85,
              ),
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
          ),
          const SizedBox(height: 18),
          _buildFieldLabel('EMAIL ADDRESS'),
          const SizedBox(height: 8),
          _buildTextField(
            _emailController,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 18),
          _buildFieldLabel('LOCATION'),
          const SizedBox(height: 8),
          _buildTextField(_locationController),
          const SizedBox(height: 22),
          _buildFieldLabel('PRIMARY CROPS'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _crops
                .map(
                  (crop) => Chip(
                    label: Text(
                      crop,
                      style: const TextStyle(
                        color: AppColors.primaryOlive,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    backgroundColor: AppColors.creamWheat,
                    side: BorderSide.none,
                    deleteIcon: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.primaryOlive,
                    ),
                    onDeleted: () {
                      setState(() {
                        _crops.remove(crop);
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                await context.read<AuthProvider>().updateProfile(
                  fullName: _nameController.text,
                  fullNameUr: _nameUrController.text,
                  email: _emailController.text,
                  location: _locationController.text,
                  primaryCrops: _crops,
                );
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
                l10n.saveChanges,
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

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.7,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, {
    TextInputType? keyboardType,
    TextDirection? textDirection,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: textDirection,
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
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
