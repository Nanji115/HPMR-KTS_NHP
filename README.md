# Lab 5: Enhanced Processor (SystemVerilog)

Bộ mã nguồn SystemVerilog hoàn chỉnh cho bài thực hành **Lab 5 – An Enhanced Processor**, được thiết kế theo hướng mô-đun hóa rõ ràng, dễ đọc, dễ mô phỏng và thuận tiện bảo trì/tra cứu về sau.

---

## 1. Điểm nâng cấp chính từ Lab 4 lên Lab 5

So với bộ xử lý đơn giản ở Lab 4, phiên bản Enhanced Processor trong Lab 5 bổ sung các cải tiến cốt lõi:

* **Tích hợp Program Counter (`R7`):** Thay thế bộ đếm ngoài ở Lab 4. Thanh ghi `R7` vừa có khả năng tự tăng (`incr_pc`) khi nạp lệnh/hằng số, vừa cho phép nạp song song (`R7_in`) để hỗ trợ rẽ nhánh/nhảy.
* **Mở rộng tập lệnh (từ 4 lên 7 lệnh):**
  * Giữ nguyên: `mv` (`000`), `mvi` (`001`), `add` (`010`), `sub` (`011`).
  * Bổ sung: `ld Rx, [Ry]` (`100`), `st Rx, [Ry]` (`101`), `mvnz Rx, Ry` (`110` – chỉ thực thi khi `G != 0`).
* **Giao tiếp bộ nhớ ngoài (`ADDR`, `DOUT`, `W`):** Mọi thao tác đọc/ghi ra ngoại vi đều đi qua thanh ghi địa chỉ `ADDR`, thanh ghi dữ liệu `DOUT` và Flip-Flop cho phép ghi 1-bit `W` (được điều khiển bởi tín hiệu `W_D` từ FSM).
* **FSM 6 trạng thái (`T0..T5`):** Bổ sung chu kỳ chờ để khớp chính xác với timing của RAM đồng bộ (`RAM: 1-PORT` 128×9-bit có ngõ vào đăng ký và ngõ ra không đăng ký).
* **Memory-Mapped I/O & Đồng bộ hóa 50 MHz:** Giải mã `A8A7 = 00` cho RAM và `A8A7 = 01` cho thanh ghi LED (`LEDR[8:0]`), kèm mạch đồng bộ 2-FF cho tín hiệu bất đồng bộ `Run` (`SW[9]`).

---

## 2. Cấu trúc thư mục

```text
lab5_enhanced_processor/
├── common/                 # Các khối phần cứng cơ bản
│   ├── regn.sv             # Thanh ghi N-bit có Enable và Resetn (tái sử dụng cho R0..R6, A, G, IR, ADDR, DOUT, W)
│   ├── pc_counter.sv       # Bộ đếm chương trình R7 (PC), hỗ trợ load (R7_in) và tăng (incr_pc)
│   ├── alu_addsub.sv       # Bộ cộng/trừ 9-bit (0: cộng, 1: trừ)
│   ├── dec3to8.sv          # Bộ giải mã 3-sang-8 cho trường Rx, Ry
│   ├── bus_mux.sv          # Multiplexer 10-sang-1 chọn nguồn dữ liệu lên Bus chính (R0..R7, G, DIN)
│   └── synchronizer.sv     # Mạch đồng bộ 2 tầng Flip-Flop cho ngõ vào bất đồng bộ Run (SW9)
├── control_unit/           # Khối điều khiển
│   └── control_unit.sv     # FSM 6 trạng thái (T0..T5) tách 3 khối always rõ ràng, tránh phát sinh latch
├── datapath/               # Đường dữ liệu
│   └── datapath.sv         # Kết nối Bus 9-bit giữa các thanh ghi, PC, ALU, IR, ADDR, DOUT, FF W và cờ g_not_zero
├── peripherals/            # Bộ nhớ và ngoại vi
│   ├── ram_1port.sv        # RAM đồng bộ 128x9-bit (registered input, unregistered output)
│   ├── addr_decoder.sv     # Mạch giải mã địa chỉ: A8A7=00 (RAM), A8A7=01 (LEDs)
│   └── led_reg.sv          # Thanh ghi ngõ ra 9-bit điều khiển LEDR[8:0]
├── top/                    # Các module đỉnh (Top-level)
│   ├── proc.sv             # Bộ xử lý độc lập (Hình 1 – Lab 5)
│   ├── top_system.sv       # Hệ thống đầy đủ: CPU + RAM + Addr Decoder + LEDs (Hình 2 – Lab 5)
│   └── de_board_top.sv     # Wrapper gắn chân chuẩn DE-series (CLOCK_50, KEY[0], SW[9], LEDR[9:0])
├── memory/                 # Dữ liệu khởi tạo bộ nhớ
│   ├── inst_mem.mif        # Chương trình gốc Hình 3 Lab 5 (dùng cho Quartus tổng hợp chạy 50 MHz)
│   ├── inst_mem.mem        # Bản nhị phân thô của inst_mem.mif (dùng cho mô phỏng $readmemb)
│   ├── inst_mem_sim.mif    # Bản rút gọn vòng lặp trễ + test st/ld RAM (dùng mô phỏng nhanh)
│   └── inst_mem_sim.mem    # Bản nhị phân thô của inst_mem_sim.mif
├── tb/                     # Testbench kiểm chứng
│   ├── tb_proc.sv          # Testbench kiểm tra độc lập cả 7 lệnh trên proc
│   └── tb_top_system.sv    # Testbench kiểm tra toàn hệ thống top_system
└── constraints/            # Ràng buộc thời gian
    └── lab5_timing.sdc     # Ràng buộc clock 50 MHz (20.000 ns) cho Quartus Timing Analyzer
```

---

## 3. Tóm tắt tập lệnh & bảng trạng thái FSM

Định dạng mã lệnh 9-bit: `III XXX YYY` (`III`: Opcode, `XXX`: `Rx`, `YYY`: `Ry`).

| Trạng thái | Lệnh áp dụng | Tín hiệu điều khiển kích hoạt | Chức năng / Ghi chú timing |
| :--- | :--- | :--- | :--- |
| **`T0`** | Mọi lệnh (khi `Run=1`) | `R7_out`, `ADDR_in`, `incr_pc` | Nạp `PC` vào `ADDR` và đồng thời tăng `PC` lên `PC + 1` |
| **`T1`** | Mọi lệnh | *(chờ 1 clock)* | Chờ thanh ghi địa chỉ nội bộ của RAM chốt `ADDR` |
| **`T2`** | Mọi lệnh | `IR_in` | Nạp mã lệnh từ `DIN` vào thanh ghi `IR` |
| **`T3`** | `mv` (`000`) | `Ry_out`, `Rx_in`, `Done` | `Rx ← Ry` (quay về `T0`) |
| **`T3`** | `mvnz` (`110`) | Nếu `G != 0`: `Ry_out`, `Rx_in`; luôn bật `Done` | Chuyển có điều kiện (quay về `T0`) |
| **`T3`** | `mvi` (`001`) | `R7_out`, `ADDR_in`, `incr_pc` | Đưa địa chỉ hằng số `#D` vào `ADDR`, tăng `PC` |
| **`T3`** | `add` / `sub` (`010`/`011`) | `Rx_out`, `A_in` | Nạp toán hạng thứ nhất `Rx` vào thanh ghi `A` |
| **`T3`** | `ld` / `st` (`100`/`101`) | `Ry_out`, `ADDR_in` | Đưa địa chỉ bộ nhớ đích `[Ry]` vào `ADDR` |
| **`T4`** | `mvi` / `ld` | *(chờ 1 clock)* | Chờ RAM chốt địa chỉ `#D` hoặc `Ry` |
| **`T4`** | `add` / `sub` | `Ry_out`, `G_in`, `AddSub` (`0`: cộng, `1`: trừ) | Tính `A ± Ry` và lưu kết quả vào `G` |
| **`T4`** | `st` (`101`) | `Rx_out`, `DOUT_in`, `W_D` | Chốt `Rx` vào `DOUT` và đặt `W ← 1` ở cạnh lên cuối `T4` |
| **`T5`** | `mvi` / `ld` | `DIN_out`, `Rx_in`, `Done` | Nạp `#D` hoặc `RAM[Ry]` từ `DIN` vào `Rx` (quay về `T0`) |
| **`T5`** | `add` / `sub` | `G_out`, `Rx_in`, `Done` | Ghi kết quả từ `G` về `Rx` (quay về `T0`) |
| **`T5`** | `st` (`101`) | `Done` (`W_D = 0`) | `ADDR=Ry`, `DOUT=Rx`, `W=1` ổn định để RAM/LED ghi ở cạnh lên cuối `T5` |

---

## 4. Quy ước ánh xạ địa chỉ (Memory-Mapped I/O)

* **`ADDR[8:7] = 2'b00` (`0x000` – `0x07F`):** Truy cập **RAM 128×9-bit** (`ram_wr_en = W`).
* **`ADDR[8:7] = 2'b01` (`0x080` – `0x0FF`):** Ghi ra **thanh ghi LEDs** (`led_en = W`, nối tới `LEDR[8:0]`).

---

## 5. Hướng dẫn mô phỏng & tổng hợp

### A. Mô phỏng trên Questa-Altera / ModelSim
1. Thêm toàn bộ các file `.sv` trong các thư mục: `common/`, `control_unit/`, `datapath/`, `peripherals/`, `top/`, và `tb/`.
2. Chạy **`tb_proc`** để kiểm tra độc lập từng lệnh của bộ xử lý (`mvi`, `mv`, `add`, `sub`, `st`, `ld`, `mvnz`).
3. Chạy **`tb_top_system`** để kiểm chứng toàn hệ thống (CPU + RAM + LEDs). Đảm bảo thư mục làm việc (working directory) chứa đúng thư mục `memory/inst_mem_sim.mem` để hàm `$readmemb` nạp dữ liệu thành công.

### B. Tổng hợp và nạp board trên Quartus Prime
1. Thêm toàn bộ file `.sv` trong `common/`, `control_unit/`, `datapath/`, `peripherals/`, `top/` cùng file ràng buộc `constraints/lab5_timing.sdc`.
2. Đặt **`de_board_top`** làm Top-Level Entity (nếu chạy trên kit DE-series với `CLOCK_50`, `KEY[0]`, `SW[9]`, `LEDR[9:0]`).
3. Copy `memory/inst_mem.mif` ra thư mục gốc project Quartus (cùng cấp file `.qpf`) để RAM tự khởi tạo đúng chương trình.
4. Gán chân (Pin Assignments) tương ứng với board của bạn, biên dịch và mở **Timing Analyzer** để kiểm tra slack ở tần số `50 MHz`.

> **Lưu ý khi dùng IP Catalog:** Nếu yêu cầu bài lab bắt buộc khởi tạo RAM bằng **IP Catalog → `RAM: 1-PORT`**, hãy cấu hình độ rộng **9-bit**, độ sâu **128 words**, **bỏ chọn** *"Register 'q' output port"*, trỏ file khởi tạo về `inst_mem.mif`, sau đó thay thế instance `u_ram` trong `top/top_system.sv`.

---

## 6. Ghi chú phân biệt `.mif` và `.mem`

* **`.mif` (Memory Initialization File):** Định dạng chuẩn của Quartus Prime dùng khi tổng hợp mạch thật lên Block RAM của FPGA.
* **`.mem` (Raw Binary File):** Chỉ chứa các dòng dữ liệu nhị phân 9-bit thuần túy để hàm `$readmemb` của SystemVerilog đọc trực tiếp khi mô phỏng.