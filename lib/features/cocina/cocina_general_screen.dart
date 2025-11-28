import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/const/globals.dart';
import 'package:qribar_cocina/app/l10n/app_localizations.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_state.dart';
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_bloc.dart';
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_event.dart';
import 'package:qribar_cocina/features/cocina/widgets/barra_superior_tiempo.dart';
import 'package:qribar_cocina/features/cocina/widgets/lista_productos_pedidos.dart';
import 'package:qribar_cocina/features/cocina/widgets/modifiers_options.dart';
import 'package:qribar_cocina/features/cocina/widgets/pedido_dismissible.dart';
import 'package:qribar_cocina/features/login/presentation/widgets/login_form.dart';
import 'package:qribar_cocina/shared/app_exports.dart';

/// A final [StatelessWidget] representing the main kitchen general view.
/// This screen displays a time bar and a list of filtered orders,
/// reacting to changes in the [ListenerBloc] state for orders.
final class CocinaGeneralScreen extends StatelessWidget {
  /// Creates a constant instance of [CocinaGeneralScreen].
  const CocinaGeneralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (_, state) {
            // debugPrint('👀 AuthBloc emitió nuevo estado: $state');

            state.maybeWhen(
              biometricSetupRequired: (email, password) {
                // debugPrint('🚨 Ejecutando biometricSetupRequired listener');

                context.read<BiometricAuthBloc>().add(
                  PromptForSetup(email: email, password: password),
                );
                showBiometricSetupDialog(
                  navigatorKey: Globals.navigatorKey,
                  bloc: context.read<BiometricAuthBloc>(),
                  l10n: AppLocalizations.of(context),
                  email: email,
                  password: password,
                );
              },
              orElse: () {},
            );
          },
        ),
      ],

      child: LayoutBuilder(
        builder: (context, constraints) {
          final double ancho = constraints.maxWidth;
          final double alto = constraints.maxHeight;

          return Stack(
            children: [
              BarraSuperiorTiempo(ancho: ancho),

              BlocConsumer<ListenerBloc, ListenerState>(
                listener: (context, state) {
                  // ... (listener de logging)
                },
                builder: (context, state) {
                  return state.maybeWhen(
                    data: (productos, pedidos, categorias) {
                      return _buildPedidos(pedidos, ancho, alto);
                    },
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPedidos(
    List<Pedido> pedidosFiltrados,
    double ancho,
    double alto,
  ) {
    return ListaProductosPedidos(
      itemPedidos: pedidosFiltrados,
      ancho: ancho,
      alto: alto,
    );
  }
}

/// A final [StatefulWidget] that represents a single product line in an order.
/// This widget displays order details, handles the "in progress" status toggle,
/// and calculates dynamic colors based on time elapsed.
final class LineaProducto extends StatefulWidget {
  final LineaPedido itemLinea;
  final Pedido itemPedidoMetadata;
  final double ancho;
  final double alto;

  /// Creates a constant instance of [LineaProducto].
  const LineaProducto({
    super.key,
    required this.itemLinea,
    required this.itemPedidoMetadata,
    required this.ancho,
    required this.alto,
  });

  @override
  State<LineaProducto> createState() => _LineaProductoState();
}

/// The state class for [LineaProducto].
class _LineaProductoState extends State<LineaProducto> {
  late DateTime _now;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Color _getColorLineaCocina(Duration diff) {
    if (diff.inMinutes > 30) {
      return const Color.fromARGB(255, 255, 0, 0);
    } else if (diff.inMinutes > 20) {
      return const Color.fromRGBO(242, 132, 64, 1);
    } else if (diff.inMinutes > 9) {
      return Colors.amber;
    }
    return Colors.black;
  }

  @override
  Widget build(BuildContext context) {
    final double ancho = widget.ancho;
    final double alto = widget.alto;

    final LineaPedido itemLinea = widget.itemLinea;
    final Pedido itemPedidoMetadata = widget.itemPedidoMetadata;

    final String listSelName = itemLinea.nombreProducto;
    final String estadoLinea = itemLinea.estado;

    final String mesaVar = itemPedidoMetadata.mesa;
    final bool enMarcha = widget.itemLinea.enMarcha;

    final DateTime rstHora = itemPedidoMetadata.fechaHora;

    final Duration diff = _now.difference(rstHora);
    final Color colorLineaCocina = _getColorLineaCocina(diff);
    final Color marchando = enMarcha
        ? const Color.fromARGB(255, 7, 255, 19)
        : Colors.white;

    return GestureDetector(
      onTap: () {
        context.read<ListenerBloc>().add(
          ListenerEvent.updateEnMarchaPedido(
            idMesa: mesaVar,
            idPedido: itemLinea.id,
            enMarcha: !enMarcha,
          ),
        );
      },
      child: Column(
        children: [
          Container(
            width: ancho,
            decoration: BoxDecoration(
              color: estadoLinea != EstadoPedidoEnum.cocinado.name
                  ? Colors.white
                  : const Color.fromARGB(255, 23, 82, 47),
              borderRadius: BorderRadius.circular(100),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 5,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: PedidoDismissible(
              itemPedido: itemPedidoMetadata,
              itemLinea: itemLinea,
              enMarcha: enMarcha,
              ancho: ancho,
              alto: alto,
              colorLineaCocina: colorLineaCocina,
              marchando: marchando,
            ),
          ),
          ModifiersOptions(
            ancho: ancho,
            modifiers: itemLinea.modifiers,
            mainModifierName: listSelName,
          ),
        ],
      ),
    );
  }
}
