Ejercicio 1 - Accumulator

El módulo accumulator implementa el circuito de la Figura 1.

El registro de realimentación es o_data. Se implementó con reset asincrónico activo bajo mediante la señal i_rst_n.

Cuando i_rst_n = 0, el registro o_data se limpia a 0 inmediatamente, sin esperar un flanco de clock. Cuando i_rst_n = 1, el registro carga el resultado de la suma en cada flanco positivo de clk.

El mux selecciona:

i_sel = 2'b00 -> i_data2
i_sel = 2'b01 -> i_data1 + i_data2
i_sel = 2'b10 -> i_data1
i_sel = 2'b11 -> 0

La salida o_overflow corresponde al bit más significativo de la suma interna:

o_overflow = sum[6]

El testbench verifica:
- funcionamiento del reset asincrónico;
- selección de cada entrada del mux;
- acumulación en el registro o_data;
- aparición del overflow.

Para el caso pedido por el enunciado:

i_sel   = 2'b01
i_data1 = 3'd1
i_data2 = 3'd1

El mux selecciona:

i_data1 + i_data2 = 1 + 1 = 2

Por lo tanto, el acumulador suma 2 en cada ciclo de reloj.

Como o_data tiene 6 bits, puede representar valores entre 0 y 63. Partiendo desde cero:

ciclo 1  -> o_data = 2
ciclo 2  -> o_data = 4
ciclo 3  -> o_data = 6
...
ciclo 31 -> o_data = 62

La siguiente suma intenta calcular:

62 + 2 = 64

El valor 64 requiere 7 bits:

64 = 7'b1000000

Por lo tanto, se activa o_overflow. Entonces se necesitan 32 ciclos de acumulación para producir overflow.

Aclaración: o_overflow es una señal combinacional. Por eso se observa activa cuando o_data vale 62 y la suma interna es 64, antes de que el registro cargue el valor truncado en el siguiente flanco de reloj.

Comandos utilizados para simular:

iverilog -o sim accumulator.v tb_accumulator.v
vvp sim