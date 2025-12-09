Estructura y tipos de datos del JSON utilizado en la BBDD
##  Estructura de Datos (Esquema del JSON)

El JSON raíz es un objeto que contiene 11 claves principales. La mayoría de estas claves son mapas (diccionarios) donde la clave es el identificador del local (ej. `Campero`, `Lacondesa`, `Serendipia`) y el valor es el conjunto de datos específico para ese local.

---

### 1. `anuncios`
Almacena los anuncios activos para cada local.

* `[nombre_local]` (ej. "Campero"): `Objeto`
    * `ficha_anuncio`: `Objeto`
        * `categoria`: `String` (Categoría del anuncio)
        * `contador`: `Number` (Contador de vistas/clics)
        * `foto_url`: `String` (URL de la imagen)
        * `limite_anuncios`: `Number` (Límite de impresiones)
        * `nuevo_anuncio`: `String` (Texto del anuncio)

---

### 2. `cuentas`
Contiene la información de configuración y detalles de la cuenta de cada local.

* `[nombre_local]` (ej. "Lacondesa"): `Objeto`
    * `bloqueo_pedidos`: `Boolean`
    * `carpeta_cloudinary`: `String`
    * `clave_acceso`: `String` (Opcional)
    * `color1`: `String` (Valor Hex, ej. "#1c1b1a")
    * `color2`: `String` (Valor de color, ej. "white")
    * `direccion`: `String`
    * `dispositivos`: `Number`
    * `email`: `String`
    * `estado`: `String` (ej. "on", "read")
    * `fuente`: `String` (Nombre de la fuente)
    * `google_reviews`: `String` (URL)
    * `logo`: `String` (URL)
    * `nif`: `String`
    * `nom_carpeta`: `String`
    * `nom_local`: `String` (Nombre comercial)
    * `nombre_sociedad`: `String` (Nombre legal)
    * `reduced_version`: `Boolean`
    * `telefono`: `String`
    * `web_local`: `String` (URL)

---

### 3. `ficha_local`
Define elementos específicos del menú y la configuración del mapa de mesas de cada local.

* `[nombre_local]`: `Objeto`
    * `categoria_productos`: `Objeto` (Mapa de categorías)
        * `[id_categoria_dinamico]` (ej. "-NA597..."): `Objeto`
            * `categoria`: `String`
            * `categoria_de`: `String` (Traducción Alemán)
            * `categoria_en`: `String` (Traducción Inglés)
            * `envio`: `String` (Destino, ej. "cocina", "barra")
            * `img_vertical`: `Boolean`
            * `orden`: `Number`
            * `drink`: `Boolean` (Opcional)
            * `visible`: `Boolean` (Opcional)
    * `mapa_objetos`: `Objeto` (Mapa de objetos del plano)
        * `[id_objeto_dinamico]` (ej. "-KJBKB..."): `Objeto`
            * `existe`: `Boolean`
            * `item_sel`: `String` (Nombre del asset, ej. "window.png")
            * `num_mesa`: `String`
            * `pos_hueco`: `Number` (Posición en la cuadrícula)
    * `move_table`: `Boolean`

---

### 4. `gestion_local`
Gestiona el estado en tiempo real de las mesas de cada local.

* `[nombre_local]`: `Objeto` (Mapa de mesas)
    * `[id_mesa]` (ej. "1", "016"): `Objeto`
        * `callCamarero`: `Boolean` (Llamar al camarero)
        * `estado`: `String` (ej. "nulo", "activa", "pendiente")
        * `hora`: `String` (Hora de apertura/actividad)
        * `horaUltimoPago`: `String` (Opcional)
        * `horaUltimoPedido`: `String`
        * `nombre`: `String` (Nombre del cliente)
        * `personas`: `Number` (Número de comensales)
        * `positionMap`: `Number` (Posición en la cuadrícula del mapa)
        * `qr_link`: `String` (Opcional)
        * `sala`: `String` (Nombre de la zona, ej. "Terraza")

---

### 5. `gestion_pedidos`
Almacena los pedidos que están pendientes de ser aceptados por el local.
*Nota: La estructura usa un Objeto (mapa)*

* `[nombre_local]`: `Objeto` o `Array`
        * `[id_mesa]` (ej. "016"): `Objeto` (Mapa de ítems del pedido)
            * `[id_item_pedido]` (ej. "-Odd1ln..."): `Objeto` (Detalle del ítem)
                * `cantidad`: `Number`
                * `estado_linea`: `String` (ej. "pendiente")
                * `fecha`: `String` (DD-MM-YYYY)
                * `hora`: `String` (HH:MM:SS)
                * `id`: `String` (ID del ítem)
                * `idProducto`: `String`
                * `mesa`: `String`
                * `numPedido`: `Number`
                * `racion`: `Boolean`
                * `modifiers`: `Array` (Opcional)
                    * `[index]`: `Objeto`
                        * `increment`: `Number`
                        * `name`: `String`


---

### 6. `modifier_translations`
Un mapa global para traducciones de modificadores de productos.

* `[nombre_modificador_es]` (ej. "Afrutado"): `Objeto`
    * `de`: `String` (Alemán)
    * `en`: `String` (Inglés)
    * `en ` (Nota: Algunas claves pueden tener espacios extra)

---

### 7. `pedidos_activos`
Almacena los productos que un cliente ha añadido a su cesta (pedido "en curso" antes de enviar).
*Nota: Similar a `gestion_pedidos`, la estructura Objeto*

* `[nombre_local]`: `Objeto`
    * (La estructura interna por mesa e ítem es idéntica a la de `gestion_pedidos`, pero los modificadores (`modifiers`) tienen una estructura ligeramente diferente).
    * Ej. `modifiers`:
        * `[index]`: `Objeto`
            * `increment`: `Number`
            * `mainProduct`: `String` (ID del producto principal)
            * `name`: `String`

---

### 8. `pedidos_cancelados`
Un log de todos los ítems de pedidos que han sido cancelados.

* `[nombre_local]`: `Objeto` (Mapa de ítems cancelados)
    * `[id_cancelacion]` (ej. "-ORfO2..."): `Objeto`
        * `cantidad`: `Number`
        * `fecha`: `String`
        * `hora`: `String`
        * `mesa`: `String`
        * `numPedido`: `Number`
        * `precio_producto`: `Number`
        * `titulo`: `String` (Nombre del producto)
        * `modifiers`: `Array` (Opcional)

---

### 9. `pedidos_procesados`
Un log histórico de todos los ítems de pedidos que han sido completados y pagados.

* `[nombre_local]`: `Objeto` (Mapa de ítems procesados)
    * `[id_procesado]` (ej. "-OaVnC..."): `Objeto`
        * `cantidad`: `Number`
        * `categoria_producto`: `String`
        * `fecha`: `String`
        * `hora`: `String`
        * `id`: `Number` (Timestamp)
        * `mesa`: `String`
        * `precio_producto`: `Number`
        * `tipoPago`: `String` (ej. "Tarjeta", "Efectivo")
        * `titulo`: `String` (Nombre del producto)
        * `modifiers`: `Array` (Opcional)

---

### 10. `productos`
La base de datos de todos los productos (carta/menú) de cada local.

* `[nombre_local]`: `Objeto` (Mapa de productos)
    * `[id_producto_dinamico]` (ej. "-MiScd..."): `Objeto`
        * `categoria_producto`: `String`
        * `disponible`: `Boolean`
        * `foto_url`: `String` (URL, Opcional)
        * `nombre_producto`: `String`
        * `precio_producto`: `Number` (Precio base o de ración completa)
        * `tipo`: `Number` (Indica el tipo de producto, ej. 1: Simple, 2: Con modificadores, 3: Combo, 4: Modificadores)
        * `coste_producto`: `Number` (Opcional)
        * `descripcion_producto`: `String` (Opcional)
        * `alergogenos`: `Objeto` (Mapa, Opcional)
            * `[nombre_alergeno]`: `Boolean`
        * **Si `tipo` es 2 o 4 (Modificadores):**
            * `modifiers`: `Objeto` (Mapa)
                * `[nombre_modificador]`: `Number` (Incremento de precio)
        * **Si `tipo` es 3 (Combo):**
            * `complementos`: `Objeto` (Mapa)
                * `[id_producto_complemento]`: `Objeto`
                    * `incremento`: `Boolean`
        * **Si tiene dos precios (Ración / Media):**
            * `nombre_racion`: `String` (ej. "Botella")
            * `nombre_racion_media`: `String` (ej. "Copa")
            * `precio_producto2`: `Number` (Precio de media ración/copa)
        * (También pueden existir claves de traducción como `nombre_producto_de`, `descripcion_producto_en`, etc.)

---

### 11. `usuarios`
Mapea los IDs de usuario (UIDs) a las mesas que están ocupando.

* `[nombre_local]`: `Array` (Sparse, puede empezar con `null`)
    * `[indice]` (Generalmente coincide con el `id_mesa`): `Objeto` (Mapa de usuarios) o `null`
        * `[id_usuario_uid]` (ej. "V84NYL..."): `Objeto`
            * `mesa`: `String` (ID de la mesa)
            * `uid`: `String` (ID del usuario)