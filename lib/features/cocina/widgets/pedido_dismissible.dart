import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qribar_cocina/app/enums/app_route_enum.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/app/enums/selection_type_enum.dart';
import 'package:qribar_cocina/app/extensions/app_route_extension.dart';
import 'package:qribar_cocina/app/l10n/app_localizations.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart'; // Entidad Pedido
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart'; // Contrato del BLoC
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';

/// A final [StatelessWidget] that represents a dismissible order item in a list.
///
/// This widget allows users to dismiss an order to change its status (e.g., "cocinado").
/// It displays order details and provides navigation functionality.
final class PedidoDismissible extends StatelessWidget {
  /// El Agregado Raiz completo (para obtener metadata: mesa, numPedido, id).
  final Pedido itemPedido;

  /// La Entidad de la linea que este widget representa.
  final LineaPedido itemLinea;

  /// Indica si la orden esta actualmente "en progreso" (Propiedad del Agregado Raiz).
  final bool enMarcha;

  // Propiedades de UI/Estilo
  final double ancho;
  final double alto;
  final Color colorLineaCocina;
  final Color marchando;

  const PedidoDismissible({
    super.key,
    required this.itemPedido,
    required this.itemLinea,
    required this.enMarcha,
    required this.ancho,
    required this.alto,
    required this.colorLineaCocina,
    required this.marchando,
  });

  /// Toggles the category selection in [NavigationProvider] and navigates
  /// to the appropriate screen ([AppRouteEnum.cocinaPedidos] or [AppRouteEnum.cocinaGeneral]).
  void _toggleCategoria(BuildContext context, NavigationProvider nav) {
    final isGeneral =
        nav.categoriaSelected == SelectionTypeEnum.generalScreen.name;

    // Update navigation provider state, usando campos del Agregado Raiz.
    nav
      ..mesaActual = itemPedido.mesa
      ..idPedidoSelected = itemPedido.numPedido
      ..categoriaSelected = isGeneral
          ? SelectionTypeEnum.pedidosScreen.name
          : SelectionTypeEnum.generalScreen.name;

    // Navigate to the corresponding route
    context.goTo(
      isGeneral ? AppRouteEnum.cocinaPedidos : AppRouteEnum.cocinaGeneral,
      extra: isGeneral ? itemPedido.numPedido : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = Provider.of<NavigationProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);

    // Extraccion de datos de las Entidades de Dominio para UI
    final listSelCant = itemLinea.cantidad;
    final listSelName = itemLinea.nombreProducto;
    final pedidoNum = itemPedido.numPedido;
    final mesaVar = itemPedido.mesa;

    return Dismissible(
      // CRÍTICO: Usamos el ID de la LÍNEA, ya que es el elemento que se "elimina" visualmente.
      key: ValueKey(itemLinea.id),

      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          return false;
        }
        if (direction == DismissDirection.endToStart) {
          // Swipe from right to left (mark as cooked/served)
          // CRÍTICO: El comando de actualizacion usa el ID de la LÍNEA y metadata del PEDIDO.
          context.read<ListenerBloc>().add(
            ListenerEvent.updateEstadoPedido(
              // mesa: itemPedido.mesa,
              idPedido:
                  itemLinea.id, // ID de la Línea que se va a mutar en la BD
              nuevoEstado: EstadoPedidoEnum.cocinado.name,
              idMesa: mesaVar,
            ),
          );
          return true; // Allow dismiss
        }
        return false; // Default: do not dismiss
      },

      onDismissed: (_) {},
      // Background for swipe from left to right (e.g., cancel)
      background: Container(
        color: Colors.redAccent,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(Icons.cancel_outlined, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Text(
              l10n.cancelOrder,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w400,
                fontSize: 22,
              ),
            ),
          ],
        ),
      ),
      // Background for swipe from right to left (e.g., served)
      secondaryBackground: Container(
        color: Colors.green,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              l10n.served,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w400,
                fontSize: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.check_sharp, color: Colors.white, size: 24),
          ],
        ),
      ),
      // The actual content of the dismissible item
      child: Container(
        decoration: BoxDecoration(
          color: colorLineaCocina,
          border: Border.all(width: enMarcha ? 4 : 2, color: marchando),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(blurRadius: 5, spreadRadius: -5)],
        ),
        height: alto * 0.05,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Quantity display on the left
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(5),
                bottomLeft: Radius.circular(5),
              ),
              child: Container(
                width: ancho > 450 ? 65 : 45,
                height: double.infinity,
                color: Colors.red[200],
                child: Center(
                  child: Text(
                    ' x$listSelCant ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.notoSans(
                      fontSize: ancho > 450 ? 28 : 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            // Product name in the middle, takes available space
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    ' $listSelName',
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.left,
                    style: GoogleFonts.notoSans(
                      color: Colors.white,
                      fontSize: ancho > 450 ? 26 : 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
            // Order and table number on the right
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(5),
                bottomRight: Radius.circular(5),
              ),
              child: Container(
                height: double.infinity,
                color: Colors.red[300],
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _toggleCategoria(context, nav),
                      child: Container(
                        width: ancho > 450 ? 120 : 90,
                        alignment: Alignment.center,
                        child: RichText(
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'P$pedidoNum/',
                                style: GoogleFonts.notoSans(
                                  color: Colors.black,
                                  fontSize: ancho > 450 ? 24 : 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(
                                text: 'M${int.tryParse(mesaVar) ?? mesaVar}',
                                style: GoogleFonts.notoSans(
                                  fontSize: ancho > 450 ? 24 : 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
