import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/common/strings.dart';
import 'package:forkd/core/utils/constants.dart';
import 'package:forkd/core/widgets/forkd_text_field.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the platform picker and the GitLab token / OAuth dialog.
Future<void> showAddAccountSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    isScrollControlled: true,
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: defaultPadding,
          child: ListTile(
            leading: const Icon(Symbols.fork_right_sharp),
            title: const Text('Gitlab'),
            subtitle: const Text('Gitlab.com'),
            onTap: () async {
              Navigator.of(sheetContext).pop();
              await showDialog<void>(
                context: context,
                builder: (_) => const _GitlabDetailsDialog(),
              );
            },
          ),
        ),
      );
    },
  );
}

class _GitlabDetailsDialog extends StatefulWidget {
  const _GitlabDetailsDialog();

  @override
  State<_GitlabDetailsDialog> createState() => _GitlabDetailsDialogState();
}

class _GitlabDetailsDialogState extends State<_GitlabDetailsDialog> {
  final _tokenController = TextEditingController();
  final _domainController = TextEditingController();
  final _clientIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _isDomainExpanded = ValueNotifier(false);

  @override
  void dispose() {
    _tokenController.dispose();
    _domainController.dispose();
    _clientIdController.dispose();
    _isDomainExpanded.dispose();
    super.dispose();
  }

  /// Strips protocol schemes, whitespace, paths, and trailing slashes, then
  /// returns a clean bare hostname (e.g. "gitlab.company.com").
  String _sanitizeDomain(String raw) {
    var value = raw.trim();
    value = value.replaceFirst(RegExp('^https?://'), '');
    value = value.split('/').first.split('?').first.split('#').first;
    return value.toLowerCase();
  }

  /// Returns an error string if [value] is not a valid hostname,
  /// or null when the field is empty (custom domain is optional).
  String? _validateDomain(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final sanitized = _sanitizeDomain(value);
    final hostnameRegex = RegExp(
      r'^(?:[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\.)+[a-z]{2,}$',
    );
    if (!hostnameRegex.hasMatch(sanitized)) {
      return 'Enter a valid domain (e.g. gitlab.company.com)';
    }
    return null;
  }

  String _domain() => _domainController.text.trim().isEmpty
      ? 'gitlab.com'
      : _sanitizeDomain(_domainController.text);

  void _submitOAuth() {
    final domain = _domain();
    final clientId = _clientIdController.text.trim();
    final error =
        _validateDomain(_domainController.text) ??
        (domain != 'gitlab.com' && clientId.isEmpty
            ? 'Client ID is required for a custom domain'
            : null);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final authBloc = context.read<AuthBloc>();
    Navigator.of(context).pop();
    authBloc.add(
      AuthEvent.addGitlabOAuthAccount(
        domain: domain,
        clientId: clientId.isEmpty ? gitlabClientId : clientId,
      ),
    );
  }

  void _submitToken() {
    if (!_formKey.currentState!.validate()) return;
    final authBloc = context.read<AuthBloc>();
    final domain = _domain();
    final token = _tokenController.text.trim();
    Navigator.of(context).pop();
    authBloc.add(AuthEvent.addGitlabTokenAccount(token: token, domain: domain));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Add token', style: theme.textTheme.headlineSmall),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ForkdTextField(
                hintText: 'Token',
                obscureText: true,
                prefixIcon: Symbols.lock_clock_rounded,
                controller: _tokenController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Token cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  trailing: ValueListenableBuilder<bool>(
                    valueListenable: _isDomainExpanded,
                    builder: (context, expanded, _) => AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Symbols.expand_more),
                    ),
                  ),
                  onExpansionChanged: (expanded) =>
                      _isDomainExpanded.value = expanded,
                  childrenPadding: EdgeInsets.zero,
                  leading: Icon(
                    Symbols.dns_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  title: Text(
                    'Custom domain',
                    style: theme.textTheme.bodyMedium,
                  ),
                  subtitle: Text(
                    'Self-hosted GitLab instance',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  children: [
                    const SizedBox(height: 8),
                    ForkdTextField(
                      hintText: 'gitlab.company.com',
                      prefixIcon: Symbols.link_rounded,
                      controller: _domainController,
                      onChanged: (value) {
                        if (value == null) return;
                        final sanitized = _sanitizeDomain(value);
                        if (sanitized != value) {
                          _domainController.value = _domainController.value
                              .copyWith(
                                text: sanitized,
                                selection: TextSelection.collapsed(
                                  offset: sanitized.length,
                                ),
                              );
                        }
                      },
                      validator: _validateDomain,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Leave blank to use gitlab.com',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ForkdTextField(
                      hintText: 'OAuth Client ID',
                      prefixIcon: Symbols.key_rounded,
                      controller: _clientIdController,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Application ID from your GitLab instance (OAuth)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _submitOAuth,
                  style: theme.textButtonTheme.style,
                  child: const Text('Use OAuth instead'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submitToken, child: const Text('Add')),
      ],
    );
  }
}
