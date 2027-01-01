import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/theme/forkd_theme.dart';
import 'package:forkd/core/widgets/forkd_scaffold.dart';
import 'package:forkd/core/widgets/liquid_swipe.dart';
import 'package:forkd/features/auth/domain/entities/account_entity.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:forkd/features/auth/presentation/widgets/add_account_sheet.dart';
import 'package:forkd/features/dashboard/presentation/widgets/dashboard_states.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The You tab: the active account and saved accounts.
class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ForkdScaffold(
      appabar: AppBar(title: const Text('You')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) => state.map(
          loading: (_) => const Center(child: CircularProgressIndicator()),
          error: (e) => Center(
            child: DashboardErrorView(
              title: 'Failed to load accounts',
              message: e.error,
              color: Theme.of(context).colorScheme.error,
              onRetry: () =>
                  context.read<AuthBloc>().add(const AuthEvent.hydrate()),
            ),
          ),
          data: (data) {
            final active = data.activeAccount;
            return ListView(
              children: [
                if (active != null)
                  _ProfileHeader(account: active)
                else
                  const SizedBox(height: Gap.l),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.l,
                    Gap.s,
                    Gap.l,
                    Gap.s,
                  ),
                  child: Text(
                    'Accounts',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (data.accounts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Gap.l),
                    child: Text(
                      'No accounts yet',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                for (final account in data.accounts) ...[
                  _AccountRow(
                    account: account,
                    isActive: account.tokenHash == active?.tokenHash,
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: const Icon(Symbols.add),
                  title: const Text('Add account'),
                  onTap: () => showAddAccountSheet(context),
                ),
                const Divider(),
                if (active != null) ...[
                  _SignOutTile(account: active),
                  const Divider(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.account});

  final AccountEntity account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccountAvatar(account: account, size: 56),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayName(account),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text('@${_handle(account)}', style: meta),
                const SizedBox(height: 4),
                Text(
                  '${_platformLabel(account)} · ${account.domain}',
                  style: meta,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.isActive});

  final AccountEntity account;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return InkWell(
      onTap: isActive
          ? null
          : () => context.read<AuthBloc>().add(
              AuthEvent.setActiveAccount(account),
            ),
      child: LiquidSwipe(
        onComplete: () => _confirmRemove(context, account),
        color: ForkdColors.coral,
        icon: Symbols.delete,
        builder: (context, void Function() complete) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.l,
            vertical: Gap.s,
          ),
          child: Row(
            children: [
              AccountAvatar(account: account, size: 36),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName(account),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${_handle(account)} · ${account.domain}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: meta,
                    ),
                  ],
                ),
              ),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Active',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Remove ${_displayName(account)}',
                onPressed: () => _confirmRemove(context, account),
                icon: const Icon(Symbols.delete),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    AccountEntity account,
  ) async {
    final authBloc = context.read<AuthBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove account?'),
        content: Text(
          'Remove ${_displayName(account)} (${account.domain}) from Forkd? '
          'You will need to sign in again to use it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      authBloc.add(AuthEvent.removeforkdAccount(account));
    }
  }
}

class _SignOutTile extends StatelessWidget {
  const _SignOutTile({required this.account});

  final AccountEntity account;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Symbols.logout),
      title: const Text('Sign out'),
      onTap: () => _confirmSignOut(context),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: Text(
          'Sign out of ${_displayName(account)}? The account and its token '
          'stay saved on this device so you can switch back without signing '
          'in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      authBloc.add(const AuthEvent.signOut());
    }
  }
}

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, required this.account, required this.size});

  final AccountEntity account;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = account.avatarUrl.trim();
    final label = _initials(_displayName(account));

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: theme.colorScheme.primaryContainer,
      foregroundImage: url.isEmpty ? null : NetworkImage(url),
      onForegroundImageError: url.isEmpty ? null : (error, stackTrace) {},
      child: Text(
        label,
        style: theme.textTheme.labelLarge!.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontSize: size * 0.32,
        ),
      ),
    );
  }
}

String _displayName(AccountEntity account) => switch (account) {
  GitlabAccountEntity(:final name, :final username) =>
    name.trim().isEmpty ? username : name,
  GithubAccountEntity(:final login) => login,
  GiteeAccountEntity(:final login) => login,
};

String _handle(AccountEntity account) => switch (account) {
  GitlabAccountEntity(:final username) => username,
  GithubAccountEntity(:final login) => login,
  GiteeAccountEntity(:final login) => login,
};

String _platformLabel(AccountEntity account) => switch (account) {
  GitlabAccountEntity() => 'GitLab',
  GithubAccountEntity() => 'GitHub',
  GiteeAccountEntity() => 'Gitee',
};

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final part = parts.first;
    return part.substring(0, part.length < 2 ? part.length : 2).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}
