# Las piezas

[![Las siete piezas con sus cuatro giros](../imagenes/piezas_tele.png)](../imagenes/piezas.png)

*Las siete piezas con sus giros, de la tabla B912 (28 punteros: pieza × 4 + giro) a los dibujos de 4 × 4 de B7E2, cada cuadro con el bloque de su color (página 6). En este orden: O, I, S, Z, L, J, T.*

## Los giros

Cada pieza tiene **cuatro entradas** en la tabla, pero no cuatro dibujos: la O repite el mismo los cuatro, la I, la S y la Z alternan dos, y la L, la J y la T tienen cuatro. **19 dibujos** en total. Girar es pasar a la entrada siguiente (`girar`, C65E: giro + 1, y de 3 a 0), así que **solo se gira en un sentido**. Si la pieza girada no cabe (`cabe`, C70E), no gira: no hay empujones contra las paredes.

## La siguiente pieza

Cuando sale una pieza, la siguiente se elige con **`rand(7)`** y su giro con **`rand(4)`** (BF1E): las piezas aparecen ya giradas al azar. `rand` (DDE1) es la de la biblioteca del compilador de C con un detalle: mezcla en la semilla el **registro R** del Z80, que cambia con cada instrucción ejecutada, así que la secuencia depende de cuánto ha tardado todo lo anterior.

Las piezas salen en la columna 3 y la fila 4 del pozo (BF12).

## El pozo

El pozo son **24 filas de 10 casillas** (D098). Se juega de la fila 4 a la 0x17 (20 filas): las cuatro de arriba son la salida. Cada casilla guarda 0 (vacía) o el color, 1-7: el de la pieza + 1 al fijarla (`fija`, C7CB).

`lineas` (C8AC) busca las filas completas, las hace **parpadear** (colores 7 y 1, dos veces, con el efecto de sonido 4), baja lo de encima y devuelve cuántas eran: 1, 2, 3 o 4.

## La basura

Al empezar una fase, `pozo_nuevo` (CC9F) pone abajo las filas de basura de la ronda: en cada una, de derecha a izquierda, **rand(5) + 3** casillas llenas repartidas a cara o cruz, cada una de **rand(7) + 1** colores. Tras una fase superada, en lugar de basura nueva se repone lo que quedó en el pozo al acabar la anterior (`pozo_guarda`, CE0C, lo copia en D188).

## Las caídas

- Cada fila que baja sola (C1FC: `bajar`) suma una al guion de la demostración (`+`).
- El espacio **deja caer** la pieza hasta abajo (`dejar_caer`, C4EB): las filas bajadas se suman a la Y y a los **DROPS** del resumen.
