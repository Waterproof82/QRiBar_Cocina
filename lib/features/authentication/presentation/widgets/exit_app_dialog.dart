import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/l10n/app_localizations.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_event.dart';
import 'package:qribar_cocina/shared/widgets/dialog_action_button.dart';

Future<bool> showExitAppDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final authBloc = context.read<AuthBloc>();

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => _ExitAppDialog(
      l10n: l10n,
      onConfirm: () => _handleConfirmExit(dialogContext, authBloc),
      onCancel: () => Navigator.of(dialogContext).pop(false),
    ),
  );

  return result ?? false;
}

void _handleConfirmExit(BuildContext context, AuthBloc authBloc) {
  authBloc.add(const AuthEvent.logoutRequested());
  Navigator.of(context).pop(true);
  SystemNavigator.pop();
}

class _ExitAppDialog extends StatelessWidget {
  final AppLocalizations l10n;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _ExitAppDialog({
    required this.l10n,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      alignment: Alignment.center,
      title: Text(l10n.exitMenu, textAlign: TextAlign.center),
      content: Text(l10n.closeApp, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        DialogActionButton.confirm(label: l10n.yes, onPressed: onConfirm),
        DialogActionButton.cancel(label: l10n.no, onPressed: onCancel),
      ],
    );
  }
}
