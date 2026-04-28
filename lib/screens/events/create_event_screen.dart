import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _maxAttCtrl = TextEditingController();
  String _category = 'Meetup';
  DateTime _startTime = DateTime.now().add(const Duration(days: 1, hours: 2));
  DateTime _endTime = DateTime.now().add(const Duration(days: 1, hours: 4));
  bool _isFree = true;
  double _ticketPrice = 0;
  File? _imageFile;
  bool _posting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _maxAttCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _posting = true);
    final host = context.read<AuthProvider>().user!;
    final ok = await context.read<EventProvider>().createEvent(
      host: host,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      location: _locationCtrl.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      maxAttendees: int.tryParse(_maxAttCtrl.text) ?? 0,
      isFree: _isFree,
      ticketPrice: _isFree ? null : _ticketPrice,
      imageFile: _imageFile,
    );
    if (ok && mounted) {
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event created! 🎉')),
      );
    }
    if (mounted) setState(() => _posting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Create Event'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                  image: _imageFile != null
                      ? DecorationImage(
                          image: FileImage(_imageFile!), fit: BoxFit.cover)
                      : null,
                ),
                child: _imageFile == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_rounded,
                              color: AppColors.textMuted, size: 40),
                          const SizedBox(height: 8),
                          const Text('Add event cover image',
                              style: TextStyle(color: AppColors.textMuted)),
                        ],
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            NexTextField(
              controller: _titleCtrl,
              label: 'Event Title',
              hint: 'Tech Meetup 2025',
              icon: Icons.title_rounded,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),

            const SizedBox(height: 14),

            // Category
            DropdownButtonFormField<String>(
              value: _category,
              dropdownColor: AppColors.card,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_rounded,
                    color: AppColors.textMuted, size: 20),
              ),
              items: AppConstants.eventCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),

            const SizedBox(height: 14),

            NexTextField(
              controller: _locationCtrl,
              label: 'Location',
              hint: 'Downtown Hub, Main St',
              icon: Icons.location_on_outlined,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),

            const SizedBox(height: 14),

            NexTextField(
              controller: _descCtrl,
              label: 'Description',
              hint: 'Tell people about this event...',
              icon: Icons.description_outlined,
              maxLines: 4,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),

            const SizedBox(height: 20),

            // Date/time
            Text('Date & Time', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DateTimePicker(
                    label: 'Start',
                    dateTime: _startTime,
                    onPicked: (dt) => setState(() => _startTime = dt),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateTimePicker(
                    label: 'End',
                    dateTime: _endTime,
                    onPicked: (dt) => setState(() => _endTime = dt),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Capacity
            NexTextField(
              controller: _maxAttCtrl,
              label: 'Max Attendees (0 = unlimited)',
              hint: '0',
              icon: Icons.people_outline_rounded,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            // Free / Paid
            Row(
              children: [
                const Text('Free Event',
                    style: TextStyle(color: AppColors.textSecond)),
                const Spacer(),
                Switch(
                  value: _isFree,
                  onChanged: (v) => setState(() => _isFree = v),
                  activeColor: AppColors.violet,
                ),
              ],
            ),

            const SizedBox(height: 32),

            NexButton(
              label: 'Publish Event',
              onPressed: _submit,
              loading: _posting,
              gradient: AppColors.amberGrad,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _DateTimePicker extends StatelessWidget {
  final String label;
  final DateTime dateTime;
  final ValueChanged<DateTime> onPicked;

  const _DateTimePicker({
    required this.label,
    required this.dateTime,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: dateTime,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.dark(primary: AppColors.violet),
            ),
            child: child!,
          ),
        );
        if (date == null) return;
        if (!context.mounted) return;
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(dateTime),
        );
        if (time == null) return;
        onPicked(DateTime(
            date.year, date.month, date.day, time.hour, time.minute));
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, h:mm a').format(dateTime),
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
