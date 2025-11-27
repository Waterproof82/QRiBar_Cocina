import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/cocina/cocina_general_screen.dart';
import 'package:qribar_cocina/shared/app_exports.dart';

class ListaProductosPedidos extends StatelessWidget {
  final List<Pedido> itemPedidos;
  final double ancho;
  final double alto;
  final double topMargin;

  const ListaProductosPedidos({
    super.key,
    required this.itemPedidos,
    required this.ancho,
    required this.alto,
    this.topMargin = 60.0,
  });

  @override
  Widget build(BuildContext context) {
    final PageController pageController = context
        .read<NavigationProvider>()
        .pageController;

    final List<Pedido> pedidosOrdenados = [...itemPedidos]
      ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));

    return Container(
      color: Colors.black,
      margin: EdgeInsets.only(top: topMargin),
      child: ListView.builder(
        controller: pageController,
        physics: const BouncingScrollPhysics(),
        itemCount: pedidosOrdenados.length,
        itemBuilder: (_, int index) {
          final Pedido pedido = pedidosOrdenados[index];

          return Column(
            children: pedido.lineas.map((linea) {
              if (linea.estado == EstadoPedidoEnum.cocinado.name) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Column(
                  children: [
                    LineaProducto(
                      itemLinea: linea,
                      itemPedidoMetadata: pedido,
                      ancho: ancho,
                      alto: alto,
                    ),
                    if (linea.nota != null && linea.nota!.trim().isNotEmpty)
                      _NotaBar(linea.nota!, ancho),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _NotaBar extends StatelessWidget {
  final String nota;
  final double ancho;

  const _NotaBar(this.nota, this.ancho);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ancho,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [BoxShadow(blurRadius: 5)],
      ),
      child: Row(
        children: [
          const Icon(Icons.note_alt_outlined, size: 20, color: Colors.red),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              nota,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: GoogleFonts.notoSans(
                color: Colors.black,
                fontSize: ancho > 450 ? 22 : 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
