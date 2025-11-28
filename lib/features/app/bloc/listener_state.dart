import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';

part 'listener_state.freezed.dart';

@freezed
sealed class ListenerState with _$ListenerState {
  const factory ListenerState.initial() = _Initial;
  const factory ListenerState.loading() = _Loading;
  const factory ListenerState.success() = _Success;
  const factory ListenerState.error({required RepositoryError error}) = _Error;

  const factory ListenerState.data({
    @Default([]) List<Product> productos,
    @Default([]) List<Pedido> pedidos,
    @Default([]) List<CategoriaProducto> categorias,
  }) = DataListenerState;
}
