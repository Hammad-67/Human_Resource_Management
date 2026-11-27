import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({super.key});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _endsDateController = TextEditingController(text: 'Ends in 7 days');
  final List<TextEditingController> _optionControllers = [
    TextEditingController(text: 'Option 1'),
    TextEditingController(text: 'Option 2'),
  ];
  bool _creating = false;

  @override
  void dispose() {
    _questionController.dispose();
    _endsDateController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length < 5) {
      setState(() {
        _optionControllers.add(TextEditingController());
      });
    }
  }

  void _removeOption(int index) {
    if (_optionControllers.length > 2) {
      setState(() {
        final c = _optionControllers.removeAt(index);
        c.dispose();
      });
    }
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _creating = true);

    try {
      final options = _optionControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      await context.read<AppState>().createPoll(
        question: _questionController.text.trim(),
        endsDate: _endsDateController.text.trim(),
        options: options,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.successGreen,
            content: Text('Poll published and live for voting!'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.errorRed,
            content: Text('Error: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Create Company Poll'),
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: InfoCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Poll Configuration',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Question / Prompt',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _questionController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Which team lunch cuisine do you prefer?',
                    filled: true,
                    fillColor: AppTheme.pageBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 14),

                const Text(
                  'Duration Label',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _endsDateController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Ends in 3 days',
                    filled: true,
                    fillColor: AppTheme.pageBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Voting Options',
                      style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (_optionControllers.length < 5)
                      TextButton.icon(
                        onPressed: _addOption,
                        icon: const Icon(Icons.add, size: 16, color: AppTheme.teal),
                        label: const Text('Add Option', style: TextStyle(color: AppTheme.teal, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                ...List.generate(_optionControllers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppTheme.teal.withValues(alpha: 0.15),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(color: AppTheme.teal, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _optionControllers[index],
                            decoration: InputDecoration(
                              hintText: 'Option ${index + 1}',
                              filled: true,
                              fillColor: AppTheme.pageBackground,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty ? 'Option cannot be empty' : null,
                          ),
                        ),
                        if (_optionControllers.length > 2) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppTheme.errorRed, size: 20),
                            onPressed: () => _removeOption(index),
                          ),
                        ],
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 20),
                PrimaryButton(
                  label: _creating ? 'Publishing...' : 'Launch Poll',
                  icon: _creating ? null : Icons.how_to_vote,
                  onPressed: _creating ? null : _handleCreate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

