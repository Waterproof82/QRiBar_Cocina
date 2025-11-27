import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/cocina/widgets/lista_productos_pedidos.dart';
// import 'package:qribar_cocina/shared/app_exports.dart'; // Tus utils de tamaño

class CocinaPedidosScreen extends StatelessWidget {
  const CocinaPedidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos cambios en navegación para redibujar si cambia mesa/ticket
    final navegacionModel = Provider.of<NavigationProvider>(context);
    final double ancho = MediaQuery.of(context).size.width;
    final double alto = MediaQuery.of(context).size.height;

    return BlocBuilder<ListenerBloc, ListenerState>(
      builder: (context, state) {
        return state.maybeWhen(
          data: (_, pedidos, __) =>
              _buildContent(pedidos, navegacionModel, ancho, alto),
          orElse: () => const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildContent(
    List<Pedido> todosLosPedidos,
    NavigationProvider navegacionModel,
    double ancho,
    double alto,
  ) {
    if (todosLosPedidos.isEmpty) return const SizedBox.shrink();

    // 1. Lógica de Filtro: Mesas Disponibles
    // Filtramos solo pedidos de cocina y no bloqueados
    final pedidosValidos = todosLosPedidos
        .where(
          (p) => p.lineas.any(
            (l) =>
                l.envio == 'cocina' &&
                l.estado != EstadoPedidoEnum.bloqueado.name,
          ),
        )
        .toList();

    final List<String> mesasDisponibles =
        pedidosValidos.map((p) => p.mesa).toSet().toList()..sort(
          (a, b) => int.tryParse(a)?.compareTo(int.tryParse(b) ?? 0) ?? 0,
        );

    String mesaActual = navegacionModel.mesaActual;
    if (!mesasDisponibles.contains(mesaActual) && mesasDisponibles.isNotEmpty) {
      mesaActual = mesasDisponibles.first;
    }

    // 2. Lógica de Filtro: Tickets de esa Mesa
    final pedidosDeLaMesa = pedidosValidos
        .where((p) => p.mesa == mesaActual)
        .toList();

    final int maxTicket = pedidosDeLaMesa.isNotEmpty
        ? pedidosDeLaMesa.map((p) => p.numPedido).reduce(max)
        : 0;

    // 3. Lógica de Filtro: Pedidos Finales a Mostrar
    final int ticketSeleccionado = navegacionModel.idPedidoSelected;

    final List<Pedido> pedidosAMostrar = pedidosDeLaMesa
        .where((p) => p.numPedido == ticketSeleccionado)
        .toList();

    return Stack(
      children: [
        // Menú Mesas
        _PedidosMesasListMenu(
          mesas: mesasDisponibles,
          mesaSeleccionada: mesaActual,
          onMesaTap: (mesa) {
            navegacionModel.mesaActual = mesa;
            navegacionModel.idPedidoSelected = 1;
          },
        ),

        // Menú Tickets
        _PedidosListMenu(
          cantidad: maxTicket,
          ticketSeleccionado: ticketSeleccionado,
          onTicketTap: (ticket) {
            navegacionModel.idPedidoSelected = ticket;
          },
        ),

        ListaProductosPedidos(
          itemPedidos: pedidosAMostrar,
          ancho: ancho,
          alto: alto,
          topMargin: 130,
        ),
      ],
    );
  }
}

// --- Widgets de Menú Simplificados ---

class _PedidosMesasListMenu extends StatelessWidget {
  final List<String> mesas;
  final String mesaSeleccionada;
  final ValueChanged<String> onMesaTap;

  const _PedidosMesasListMenu({
    required this.mesas,
    required this.mesaSeleccionada,
    required this.onMesaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 5),
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mesas.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final mesa = mesas[index];
          final isSelected = mesa == mesaSeleccionada;

          return Container(
            width: 100,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            child: FloatingActionButton(
              heroTag: 'mesa_$mesa',
              elevation: 1,
              backgroundColor: isSelected ? Colors.greenAccent : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onPressed: () => onMesaTap(mesa),
              child: Text(
                'Mesa $mesa',
                style: GoogleFonts.notoSans(
                  color: Colors.black,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PedidosListMenu extends StatelessWidget {
  final int cantidad;
  final int ticketSeleccionado;
  final ValueChanged<int> onTicketTap;

  const _PedidosListMenu({
    required this.cantidad,
    required this.ticketSeleccionado,
    required this.onTicketTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 65),
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: cantidad,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final numTicket = index + 1;
          final isSelected = numTicket == ticketSeleccionado;

          return Container(
            width: 100,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            child: FloatingActionButton(
              heroTag: 'ticket_$numTicket',
              elevation: 1,
              backgroundColor: isSelected
                  ? const Color.fromARGB(255, 30, 62, 97)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onPressed: () => onTicketTap(numTicket),
              child: Text(
                'Pedido $numTicket',
                style: GoogleFonts.notoSans(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
