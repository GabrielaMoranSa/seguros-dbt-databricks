"""Tests de los recibos y los cobros del generador. Como los del generador: sin Databricks ni la cartera real."""
from datetime import date

from generar_lotes import escribir_lote_cobros, inventar_cobros, recibos_de, vida_poliza

CARTERA_DE_PRUEBA = [{"IDpol": str(i), "VehPower": "6", "BonusMalus": "70"} for i in range(1, 301)]


def test_cada_recibo_vence_con_la_poliza_en_vigor():
    for fila in CARTERA_DE_PRUEBA:
        movs, periodos = vida_poliza(fila, 7)
        for recibo in recibos_de(movs, periodos):
            assert any(inicio <= recibo["fecha_vencimiento"] < fin for inicio, fin in periodos)


def test_el_mismo_lote_de_cobros_sale_igual_dos_veces(tmp_path):
    recibos, cobros = inventar_cobros(CARTERA_DE_PRUEBA, semilla=7)
    fecha = date(2026, 2, 3)
    escribir_lote_cobros(fecha, recibos, cobros, tmp_path)
    primera = (tmp_path / f"cobros_{fecha}.csv").read_bytes()
    escribir_lote_cobros(fecha, recibos, cobros, tmp_path)
    assert (tmp_path / f"cobros_{fecha}.csv").read_bytes() == primera
