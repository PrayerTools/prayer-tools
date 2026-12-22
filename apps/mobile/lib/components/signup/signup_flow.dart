import 'package:flutter/widgets.dart';

/// The two steps of a sign-up, one shown at a time: the prayer [times], then
/// the [details] once there are any to show. The times stay as chosen behind
/// the second step, for going back to them.
class SignupFlow extends StatelessWidget {
  const SignupFlow({super.key, required this.times, required this.details});

  final Widget times;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Visibility(visible: details == null, maintainState: true, child: times),
        ?details,
      ],
    );
  }
}
