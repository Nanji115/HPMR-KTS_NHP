# =============================================================================
# File : lab5_timing.sdc
# Mo ta: Rang buoc thoi gian cho clock 50 MHz (chu ky 20 ns) theo yeu cau Lab 5.
# =============================================================================

# Khai bao xung clock 50 MHz tren cong CLOCK_50 (hoac doi thanh clk neu top la top_system)
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]

# Tu dong tinh clock uncertainty
derive_clock_uncertainty

# Khai bao duong false path cho tin hieu bat dong bo SW9 va KEY0
set_false_path -from [get_ports {SW[*]}]
set_false_path -from [get_ports {KEY[*]}]
set_false_path -to   [get_ports {LEDR[*]}]
