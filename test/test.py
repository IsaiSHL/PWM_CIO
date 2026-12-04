# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, ReadOnly


async def verificar_ciclo_pwm(dut, duty_esperado):
    """Mide cuántos ciclos está en alto uo_out[0] durante un periodo de 256 relojes."""
    dut.ui_in.value = duty_esperado
    # Esperamos un ciclo completo de 256 relojes para que el contador se sincronice
    await ClockCycles(dut.clk, 256)

    pulsos_altos = 0
    for _ in range(256):
        await ClockCycles(dut.clk, 1)
        await ReadOnly()
        # Extraemos el bit 0 de uo_out (pwm_out)
        if (int(dut.uo_out.value) & 1) == 1:
            pulsos_altos += 1

    dut._log.info(f"ui_in = {duty_esperado} -> Pulsos altos medidos: {pulsos_altos}/256")
    assert pulsos_altos == duty_esperado, (
        f"Error en PWM: se esperaban {duty_esperado} pulsos altos, se midieron {pulsos_altos}"
    )


@cocotb.test()
async def test_project(dut):
    dut._log.info("Iniciando simulación de tt_um_pwm_8bit")

    # Reloj de 50 MHz (periodo de 20 ns)
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # 1. Inicialización y Reset
    dut._log.info("Aplicando Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # Verificar que los pines bidireccionales estén en 0 (modo entrada)
    await ReadOnly()
    assert int(dut.uio_oe.value) == 0, "uio_oe debe ser 0"
    assert int(dut.uio_out.value) == 0, "uio_out debe ser 0"

    # 2. Pruebas de distintos ciclos de trabajo (0%, 25%, 50%, 75%, ~100%)
    for valor_pwm in [0, 64, 128, 192, 255]:
        await verificar_ciclo_pwm(dut, valor_pwm)

    dut._log.info("Todas las pruebas de PWM pasaron exitosamente.")
