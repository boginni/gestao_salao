import 'package:flutter/material.dart';

/// The sign-in page, with the other accounts saved on this device under it,
/// for going back after "Add account".
class SignInWithSavedAccountsComponent extends StatelessWidget {
  const SignInWithSavedAccountsComponent({
    super.key,
    required this.signIn,
    required this.savedAccounts,
    this.maxWidth = 480,
  });

  final Widget signIn;

  final Widget savedAccounts;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Expanded(child: signIn),
          SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: savedAccounts,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
