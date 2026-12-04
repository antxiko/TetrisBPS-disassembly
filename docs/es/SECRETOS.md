# Secretos

## La prueba de sonido

**Mantén pulsado el espacio (o cualquier tecla de juego) al encender, hasta que arranque el cartucho.** La puesta en marcha mira el teclado (`tecla_alguna` en 801D) y lo apunta en D3FA; la presentación, si lo encuentra, abre antes una ventana con las **7 canciones**: TITLE, TECHNOTRIS, KARINKA, TROIKA, RE.A, RE.B y HIGH SCORE (`prueba_sonido`, AAE2). Arriba y abajo cambian de canción y el espacio sale.

Comprobado en nuestro emulador y en openMSX (`tools/contraste.py sonido`, `tools/lanza_contraste.ps1 -modo sonido`): con el espacio mantenido, el programa pasa por AAE2; sin él, no. En openMSX hay que mantenerlo **durante el arranque del MSX2**, no unos segundos: el programa lo lee cuando ya ha arrancado.

## La demostración es tu última partida

Los dos guiones de la demostración (B94A para la ronda 0, BB3E para las demás) no son de solo lectura: al empezar cada fase, `guion_empieza` (CB2E) **reescribe** el de la ronda que se juega con la ronda, la fase y las filas de basura, y `guion_anade` (CC1C) le va añadiendo cada jugada: la cifra de cada pieza y su giro, L y R al mover, T al girar, D al dejar caer, + por cada fila que baja sola, S al posarse y X al acabar. La demostración siguiente juega lo grabado.

Comprobado en los dos emuladores, jugando a golpes de espacio hasta perder:

- nuestro emulador: el guion de la ronda 0 pasa de 471 caracteres ("00N50LLD41TTT...") a "00N20D12D02D23D11D30D31D11D10D43X", y la demostración siguiente lo lee entero;
- openMSX: "game over; guion de la ronda 0: 00N61D60D33D51D42D53D42D21D13D30D42X" y la demostración siguiente arranca con esa misma cadena.

Cada guion tiene 500 bytes; lo que no cabe ya no se graba. Como es RAM, al apagar vuelven los de la ROM.

## Las teclas

- **El teclado numérico** juega como los cursores: 4 y 6 mueven, 5 gira, 8 enseña la siguiente pieza.
- **En los menús** (la elección y el nombre de los records, `direccion_pulsada_b` 8ADF) el **2** numérico hace de **arriba** (8A9D), no el 8.
- **ESC** pone la pausa.
