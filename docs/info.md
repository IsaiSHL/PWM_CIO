<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project implements an 8-bit programmable Pulse Width Modulation (PWM) generator (tt_um_pwm_8bit).
Internally, an 8-bit free-running counter increments from 0 to 255 on every rising edge of the system clock (clk) and automatically wraps back to 0. On each clock cycle, the counter value is compared against the 8-bit input ui_in[7:0], which sets the desired duty cycle:
When counter < ui_in, the output uo_out[0] is driven high (1).
Otherwise, uo_out[0] is driven low (0).
The output is registered to prevent glitches on the physical pin, and an active-low synchronous reset (rst_n) clears both the counter and the output to 0. The remaining dedicated outputs (uo_out[7:1]) are tied to 0, and all bidirectional pins (uio) are unused and configured as inputs.

## How to test

Supply a clock signal to clk and ensure the design is enabled (ena = 1).
Pull rst_n low briefly and then release it high (1) to initialize the counter.
Set the 8-bit duty cycle using the ui_in[7:0] input switches:
0x00 (0): 0% duty cycle (always off)
0x40 (64): 25% duty cycle
0x80 (128): 50% duty cycle
0xC0 (192): 75% duty cycle
0xFF (255): ~99.6% duty cycle (255/256)
Observe uo_out[0]. On the Tiny Tapeout Demo Board, uo_out[0] drives the top segment (segment A) of the onboard 7-segment display, allowing you to see its brightness change smoothly as you adjust the input switches.

## External hardware

No external hardware is required. The design can be fully tested using the Tiny Tapeout Demo Board's built-in 8-bit DIP switches (ui_in[7:0]) and onboard 7-segment display (uo_out[0]).
Optionally, you can connect an oscilloscope or logic analyzer to uo_out[0] to measure the exact pulse width and frequency, or wire an external LED in series with a 330 Ω resistor to uo_out[0] and GND.
