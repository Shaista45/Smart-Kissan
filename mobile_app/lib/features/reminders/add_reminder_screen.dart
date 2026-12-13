import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import 'reminders_provider.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  static const List<String> _taskTypes = [
    'Irrigation',
    'Fertilizer',
    'Pest Scouting',
    'Disease Re-Scan',
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _selectedType = 'Irrigation';
  String _selectedDateGroup = 'TODAY';
  DateTime? _customDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 30);

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _customDate = picked;
        _selectedDateGroup = 'CUSTOM';
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatDateLabel() {
    if (_customDate == null) return 'Custom Date';
    final d = _customDate!;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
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
        title: const Text(
          'Add Reminder',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildLabel('TASK TITLE'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _titleController,
            hintText: 'e.g., Spray Mancozeb 75% WP',
          ),
          const SizedBox(height: 20),

          _buildLabel('TASK TYPE'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _taskTypes.map((type) {
              final isSelected = _selectedType == type;
              return ChoiceChip(
                label: Text(type),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: AppColors.primaryOlive,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primaryOlive
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _selectedType = type),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          _buildLabel('SCHEDULE DATE'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildDateChip('TODAY', 'Today'),
              _buildDateChip('TOMORROW', 'Tomorrow'),
              ChoiceChip(
                label: Text(_formatDateLabel()),
                selected: _selectedDateGroup == 'CUSTOM',
                showCheckmark: false,
                selectedColor: AppColors.textDark,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: _selectedDateGroup == 'CUSTOM'
                      ? AppColors.textDark
                      : Colors.grey.shade300,
                ),
                labelStyle: TextStyle(
                  color: _selectedDateGroup == 'CUSTOM'
                      ? Colors.white
                      : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => _pickCustomDate(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildLabel('REMINDER TIME'),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.access_time,
                color: AppColors.primaryOlive,
              ),
              title: Text(
                _selectedTime.format(context),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              trailing: const Text(
                'Change',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryOlive,
                ),
              ),
              onTap: _pickTime,
            ),
          ),
          const SizedBox(height: 20),

          _buildLabel('NOTES'),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _notesController,
            hintText: 'Add field section, dosage, or instructions...',
            maxLines: 3,
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () async {
                final formattedTime = _selectedTime.format(context);
                await context.read<RemindersProvider>().addReminder(
                  title: _titleController.text,
                  subtitle: _notesController.text,
                  time: formattedTime,
                  dayGroup: _selectedDateGroup,
                  taskType: _selectedType,
                );
                if (context.mounted) {
                  Navigator.pop(context);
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
              child: const Text(
                'Save Reminder',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip(String value, String label) {
    final isSelected = _selectedDateGroup == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.textDark,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppColors.textDark : Colors.grey.shade300,
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textDark,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      onSelected: (_) => setState(() => _selectedDateGroup = value),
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
