import 'package:flutter/material.dart';
import 'package:qribar_cocina/app/const/app_colors.dart';

/// Botón de diálogo reutilizable con estilo consistente.
///
/// Usado en diálogos de confirmación como [ExitAppDialog].
final class DialogActionButton extends StatelessWidget {
  /// Texto a mostrar en el botón.
  final String label;

  /// Color del texto.
  final Color textColor;

  /// Callback cuando se presiona el botón.
  final VoidCallback onPressed;

  const DialogActionButton({
    super.key,
    required this.label,
    required this.textColor,
    required this.onPressed,
  });

  /// Crea un botón de confirmación (acción destructiva).
  const DialogActionButton.confirm({
    super.key,
    required this.label,
    required this.onPressed,
  }) : textColor = AppColors.error;

  /// Crea un botón de cancelación.
  const DialogActionButton.cancel({
    super.key,
    required this.label,
    required this.onPressed,
  }) : textColor = AppColors.onPrimary;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      color: Colors.black26,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
        child: Text(label, style: TextStyle(color: textColor, fontSize: 18)),
      ),
    );
  }
}
