import 'package:material_ui/material_ui.dart';

import '../components/account/account_data_actions.dart';
import '../components/account/account_section.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../layouts/page_scaffold.dart';
import '../strings/app_strings.dart';
import '../theme/app_spacing.dart';

/// Settings → Account: signing up and in, the name and address, and the
/// person's data.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: AppStrings.of(context).accountSection,
        onBack: () => safeBack(context),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSection(),
                SizedBox(height: AppSpacing.xl),
                Divider(height: 1),
                AccountDataActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
