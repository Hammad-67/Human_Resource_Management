import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isPinned = false;
  bool _posting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _handlePost() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _posting = true);

    try {
      await context.read<AppState>().postAnnouncement(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        isPinned: _isPinned,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.successGreen,
            content: Text('Announcement published company-wide!'),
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
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: const Text('Post Announcement'),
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
                  'Announcement Details',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Headline / Title',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Annual Townhall & Strategy Q4',
                    filled: true,
                    fillColor: AppTheme.pageBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                const Text(
                  'Message Body',
                  style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _contentController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Enter full text of the memo or update...',
                    filled: true,
                    fillColor: AppTheme.pageBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Pin to Top of Feed',
                    style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Pinned announcements stay highlighted on the home dashboard',
                    style: TextStyle(color: AppTheme.mutedText, fontSize: 12),
                  ),
                  value: _isPinned,
                  activeThumbColor: AppTheme.teal,
                  onChanged: (val) => setState(() => _isPinned = val),
                ),
                const SizedBox(height: 24),

                PrimaryButton(
                  label: _posting ? 'Publishing...' : 'Broadcast Announcement',
                  icon: _posting ? null : Icons.send,
                  onPressed: _posting ? null : _handlePost,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
