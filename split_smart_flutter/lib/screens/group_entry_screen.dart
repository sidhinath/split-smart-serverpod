import 'package:flutter/material.dart';
import 'package:split_smart_client/split_smart_client.dart';

import '../main.dart' show client;
import '../services/active_group_store.dart';
import 'expense_home_screen.dart';

/// First screen of the app: lets the user create or join a group before
/// viewing the shared dashboard.
class GroupEntryScreen extends StatefulWidget {
  const GroupEntryScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.autoOpenStoredGroup = true,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  /// When true, a group saved from a previous session is opened immediately.
  /// Set to false when switching groups so the form is shown instead.
  final bool autoOpenStoredGroup;

  @override
  State<GroupEntryScreen> createState() => _GroupEntryScreenState();
}

class _GroupEntryScreenState extends State<GroupEntryScreen> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isCheckingStoredGroup = false;
  bool _isCreating = false;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoOpenStoredGroup) {
      _isCheckingStoredGroup = true;
      _openStoredGroup();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _openStoredGroup() async {
    final group = await ActiveGroupStore.load();
    if (!mounted) return;
    if (group != null) {
      await _goToDashboard(group);
      return;
    }
    setState(() => _isCheckingStoredGroup = false);
  }

  Future<void> _goToDashboard(ActiveGroup group) async {
    await ActiveGroupStore.save(group);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExpenseHomePage(
          group: group,
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  void _showError(Object error) {
    if (!mounted) return;
    final message = error.toString().replaceFirst('Exception: ', '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message.isEmpty ? 'Something went wrong. Please try again.' : message,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError('Enter a group name first.');
      return;
    }

    setState(() => _isCreating = true);
    try {
      final group = await client.expense.createGroup(name);
      final id = group.id;
      if (id == null) {
        throw Exception('The server did not return a group id.');
      }
      if (!mounted) return;
      setState(() => _isCreating = false);
      await _goToDashboard(
        ActiveGroup(id: id, name: group.name, code: group.code),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCreating = false);
      _showError(e);
    }
  }

  Future<void> _joinGroup() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      _showError('Enter the 6-digit code shared with you.');
      return;
    }

    setState(() => _isJoining = true);
    try {
      final group = await client.expense.joinGroup(code);
      final id = group.id;
      if (id == null) {
        throw Exception('The server did not return a group id.');
      }
      if (!mounted) return;
      setState(() => _isJoining = false);
      await _goToDashboard(
        ActiveGroup(id: id, name: group.name, code: group.code),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isJoining = false);
      _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SplitSmart'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 28,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: _isCheckingStoredGroup
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 64,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Choose your group',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Create a new group or join friends with a 6-digit code.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 19,
                            height: 1.4,
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.group_add_rounded,
                                      size: 28,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text(
                                        'Create New Group',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                TextField(
                                  controller: _nameController,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _createGroup(),
                                  style: const TextStyle(fontSize: 22),
                                  decoration: const InputDecoration(
                                    labelText: 'Group name',
                                    hintText: 'e.g. Manali Trip',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton.icon(
                                  onPressed: _isCreating ? null : _createGroup,
                                  icon: _isCreating
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colorScheme.onPrimary,
                                          ),
                                        )
                                      : const Icon(Icons.add_rounded, size: 26),
                                  label: Text(
                                    _isCreating
                                        ? 'Creating group...'
                                        : 'Create New Group',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(child: Divider(color: theme.dividerColor)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                'OR',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: theme.dividerColor)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.login_rounded,
                                      size: 28,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text(
                                        'Join with 6-Digit Code',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                TextField(
                                  controller: _codeController,
                                  maxLength: 6,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _joinGroup(),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 6,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: '6-digit group code',
                                    hintText: 'ABC123',
                                    prefixIcon: Icon(Icons.key_outlined),
                                    counterText: '',
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton.icon(
                                  onPressed: _isJoining ? null : _joinGroup,
                                  icon: _isJoining
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colorScheme.onPrimary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.login_rounded,
                                          size: 26,
                                        ),
                                  label: Text(
                                    _isJoining
                                        ? 'Joining group...'
                                        : 'Join with 6-Digit Code',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
