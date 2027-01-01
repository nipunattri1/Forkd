import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forkd/core/common/strings.dart';
import 'package:forkd/core/extensions/theme_context.dart';
import 'package:forkd/core/widgets/forkd_scaffold.dart';
import 'package:forkd/core/widgets/forkd_sliver_list.dart';
import 'package:forkd/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:forkd/features/auth/presentation/widgets/add_account_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AddAccountScreen extends StatelessWidget {
  const AddAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ForkdScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                appName,
                style: context.theme.textTheme.displayMedium,
              ),
              expandedTitleScale: 1,
              titlePadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            expandedHeight: kToolbarHeight * 3,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'add an account',
                style: context.theme.textTheme.headlineMedium,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsetsGeometry.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            sliver: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                return ForkdList.sliver(
                  tileData: [
                    ...state.map(
                      loading: (_) => [
                        const ForkdListTileData.custom(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: LinearProgressIndicator(),
                          ),
                        ),
                      ],
                      data: (data) => data.accounts
                          .map(
                            (account) => ForkdListTileData(
                              title: Text(account.platform.name),
                              subtitle: Text(account.domain),
                              decoration: false,
                              leading: CircleAvatar(
                                backgroundImage: account.avatarUrl.isEmpty
                                    ? null
                                    : NetworkImage(account.avatarUrl),
                              ),
                              onTap: () {
                                context.read<AuthBloc>().add(
                                  AuthEvent.setActiveAccount(account),
                                );
                              },
                            ),
                          )
                          .toList(),
                      error: (err) => [],
                    ),
                    ForkdListTileData(
                      title: const Text('Add new Account'),
                      leading: const Icon(Symbols.add),
                      onTap: () => showAddAccountSheet(context),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
