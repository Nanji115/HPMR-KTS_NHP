# Lab 5: Enhanced Processor (SystemVerilog)

Bo ma nguon SystemVerilog hoan chinh cho **Lab 5 - An Enhanced Processor**, to chuc theo dung cau truc module hoa:

## Cau truc thu muc

- `common/`: Cac khoi phan cung co ban
  - `regn.sv`: Thanh ghi N-bit co Enable va Resetn
  - `pc_counter.sv`: Bo dem chuong trinh R7 (PC) ho tro nap song song (`R7_in`) va tang (`incr_pc`)
  - `alu_addsub.sv`: Bo cong/tru 9-bit
  - `dec3to8.sv`: Bo giai ma 3-sang-8 cho Rx, Ry
  - `bus_mux.sv`: Multiplexer 10-sang-1 chon du lieu len Bus chinh
  - `synchronizer.sv`: Mach dong bo 2-FF cho ngo vao bat dong bo `Run` (SW9)
- `control_unit/`:
  - `control_unit.sv`: FSM 6 trang thai (`T0..T5`) ho tro du 7 lenh (`mv`, `mvi`, `add`, `sub`, `ld`, `st`, `mvnz`) va xu ly dung do tre 1 chu ky cua RAM dong bo
- `datapath/`:
  - `datapath.sv`: Ket noi Bus 9-bit giua `R0..R6`, `PC(R7)`, `A`, `G`, `ALU`, `IR`, `ADDR`, `DOUT`, `W` va `bus_mux`
- `peripherals/`:
  - `ram_1port.sv`: RAM dong bo 128 x 9-bit (registered input, unregistered output), tu dong nap `.mif` trong Quartus va `.mem` khi mo phong
  - `addr_decoder.sv`: Giai ma `A8A7 = 00` (RAM) va `A8A7 = 01` (LEDs)
  - `led_reg.sv`: Thanh ghi ngo ra 9-bit cho `LEDR[8:0]`
- `top/`:
  - `proc.sv`: Module bo xu ly (Hinh 1 - Lab 5)
  - `top_system.sv`: He thong hoan chinh (Hinh 2 - Lab 5)
  - `de_board_top.sv`: Wrapper gan chan `CLOCK_50`, `KEY[0]`, `SW[9]`, `LEDR[9:0]` cho kit DE-series
- `memory/`:
  - `inst_mem.mif` / `inst_mem.mem`: Chuong trinh goc Hinh 3 Lab 5 (chay that tren kit FPGA 50 MHz)
  - `inst_mem_sim.mif` / `inst_mem_sim.mem`: Ban rut ngan vong tre + test `st`/`ld` RAM cho mo phong waveform nhanh
- `tb/`:
  - `tb_proc.sv`: Testbench kiem tra doc lap bo xu ly (7 lenh)
  - `tb_top_system.sv`: Testbench kiem tra toan bo he thong (CPU + RAM + LEDs)
- `constraints/`:
  - `lab5_timing.sdc`: Rang buoc timing 50 MHz cho Quartus Timing Analyzer

## Huong dan su dung nhanh

1. **Mo phong trong Questa-Altera / ModelSim:**
   - Them toan bo file trong `common/`, `control_unit/`, `datapath/`, `peripherals/`, `top/`, va `tb/`.
   - Chay `tb_proc` de xem chi tiet 7 lenh tren `proc`.
   - Chay `tb_top_system` (dam bao thu muc lam viec chua thu muc `memory/inst_mem_sim.mem`) de xem `leds` dem tang dan va RAM doc/ghi thanh cong.
2. **Tong hop tren Quartus Prime:**
   - Them cac file trong `common/`, `control_unit/`, `datapath/`, `peripherals/`, `top/`, `constraints/lab5_timing.sdc`.
   - Copy `memory/inst_mem.mif` vao thu muc goc project Quartus (hoac chon `de_board_top` lam Top-Level Entity).
   - Neu giang vien yeu cau tao RAM bang **IP Catalog (RAM: 1-PORT)**, tao IP 9-bit x 128 words, **bo tick "Register q output port"**, tro toi `inst_mem.mif`, roi thay instance `u_ram` trong `top_system.sv`.
