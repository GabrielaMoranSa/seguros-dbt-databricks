| Proceso · grano | Póliza | Región | Área | Vehículo | Fecha |
|---|---|---|---|---|---|
| Cartera · una fila por póliza | ✓ | ✓ | ✓ | ✓ | — |
| Siniestros · una fila por siniestro con importe | ✓ | ✓ | ✓ | ✓ | — |
| Movimientos de póliza · una fila por movimiento de póliza | ✓ | ✓ | ✓ | ✓ | ✓ |
| Movimientos de siniestro · una fila por movimiento de siniestro | ✓ | ✓ | ✓ | ✓ | ✓ |
| Pagos (W6) · una fila por pago(movimiento_id)| ✓ | ✓ | ✓ | ✓ | ✓ |
| Cobros de primas (W7) · una fila por cobro | ✓ | ✓ | ✓ | ✓ | ✓ |
| Siniestralidad (W8) · una fila por region y mes | — | ✓ | — | — | ✓ |

Cliente:  no tiene información del cliente, lo traería una tabla de clientes donde traiga todo el perfil.
Vehículo: sale de la tabla de freq, se dejo combinada con 235 vehiculos para utilizarla en dimvehiculo
Región: sale de la tabla freq, en total son 22 regiones pero cada poliza tiene su region 
Fecha: se incorpora dentro las tablas de movimiento de polza, sinestro y pendiente aun la tabla de cobro de primas
Poliza: sale de la tabla de freq, mas las poliza que solo sale en sev 