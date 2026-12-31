import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';

/// Screen 4 – Form to create a new task saved to `users/{uid}/tasks`.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({
    super.key,
    this.onTaskSaved,
  });

  /// Optional callback invoked when the user taps "View Tasks" after saving.
  final VoidCallback? onTaskSaved;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedPriority = TaskPriority.medium;
  DateTime? _selectedDueDate = DateTime.now().add(const Duration(days: 1));
  String? _dateError;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = _selectedDueDate != null &&
            !_selectedDueDate!.isBefore(today)
        ? _selectedDueDate!
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(today.year + 5, 12, 31),
      helpText: 'Select task due date',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDueDate = picked;
        _dateError = null;
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedPriority = TaskPriority.medium;
      _selectedDueDate = DateTime.now().add(const Duration(days: 1));
      _dateError = null;
    });
  }

  Future<void> _handleSaveTask() async {
    // Prevent duplicate submissions from rapid taps.
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasValidDate = _selectedDueDate != null;

    setState(() {
      _dateError = hasValidDate ? null : 'Please select a due date.';
    });

    if (!isFormValid || !hasValidDate) {
      return;
    }

    final currentUser = context.read<AuthService>().getCurrentUser();
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please log in again.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await context.read<FirestoreService>().addTask(
            uid: currentUser.uid,
            title: _titleController.text,
            description: _descriptionController.text,
            priority: _selectedPriority,
            dueDate: _selectedDueDate!,
          );

      if (!mounted) return;
      _resetForm();

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Task saved successfully!'),
            backgroundColor: AppColors.success,
            action: widget.onTaskSaved != null
                ? SnackBarAction(
                    label: 'View Tasks',
                    textColor: Colors.white,
                    onPressed: widget.onTaskSaved!,
                  )
                : null,
          ),
        );
    } on FirestoreFailure catch (e) {
      if (!mounted) return;
      // Preserve entered form values so the user can retry without retyping.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              elevation: 0,
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Create a New Task',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'New tasks start with status Pending.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: _titleController,
                        label: 'Task Title *',
                        hint: 'e.g., Prepare presentation slides',
                        prefixIcon: Icons.title_rounded,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        maxLength: 120,
                        enabled: !_isLoading,
                        validator: Validators.validateTaskTitle,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _descriptionController,
                        label: 'Description (optional)',
                        hint: 'Add helpful context or checklist notes...',
                        prefixIcon: Icons.notes_rounded,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        maxLines: 4,
                        maxLength: 1000,
                        enabled: !_isLoading,
                        validator: Validators.validateTaskDescription,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Priority',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: TaskPriority.all
                            .map(
                              (priority) => ButtonSegment<String>(
                                value: priority,
                                label: Text(priority),
                              ),
                            )
                            .toList(growable: false),
                        selected: <String>{_selectedPriority},
                        onSelectionChanged: _isLoading
                            ? null
                            : (selection) {
                                setState(() {
                                  _selectedPriority = selection.first;
                                });
                              },
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor:
                              AppColors.priorityBackground(_selectedPriority),
                          selectedForegroundColor:
                              AppColors.priorityForeground(_selectedPriority),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Due Date',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _isLoading ? null : _pickDueDate,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.calendar_today_rounded),
                            suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
                            filled: true,
                            fillColor: _isLoading
                                ? const Color(0xFFF0F1F5)
                                : AppColors.surface,
                            errorText: _dateError,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                          ),
                          child: Text(
                            _selectedDueDate != null
                                ? TaskModel.formatShortDate(_selectedDueDate!)
                                : 'Select a due date',
                            style: TextStyle(
                              fontSize: 15,
                              color: _selectedDueDate != null
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _isLoading ? null : _handleSaveTask,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          _isLoading ? 'Saving Task...' : 'Save Task',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
