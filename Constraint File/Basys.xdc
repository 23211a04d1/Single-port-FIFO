set_property PACKAGE_PIN Y9       [get_ports clk]
set_property IOSTANDARD  LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## ------------------------------------------------------------
## RESET â€” Push Button BTNC â€” Pin P16
## ------------------------------------------------------------
set_property PACKAGE_PIN P16      [get_ports rst]
set_property IOSTANDARD  LVCMOS33 [get_ports rst]

## ------------------------------------------------------------
## WRITE ENABLE â€” Slide Switch SW0 â€” Pin F22
## ------------------------------------------------------------
set_property PACKAGE_PIN F22      [get_ports wr_en]
set_property IOSTANDARD  LVCMOS18 [get_ports wr_en]

## ------------------------------------------------------------
## READ ENABLE â€” Slide Switch SW1 â€” Pin G22
## ------------------------------------------------------------
set_property PACKAGE_PIN G22      [get_ports rd_en]
set_property IOSTANDARD  LVCMOS18 [get_ports rd_en]

## ------------------------------------------------------------
## SHARED DATA BUS [7:0] â€” PMOD JA Header
## ------------------------------------------------------------
set_property PACKAGE_PIN Y11      [get_ports {data_bus[0]}]
set_property PACKAGE_PIN AA11     [get_ports {data_bus[1]}]
set_property PACKAGE_PIN Y10      [get_ports {data_bus[2]}]
set_property PACKAGE_PIN AA9      [get_ports {data_bus[3]}]
set_property PACKAGE_PIN AB11     [get_ports {data_bus[4]}]
set_property PACKAGE_PIN AB10     [get_ports {data_bus[5]}]
set_property PACKAGE_PIN AB9      [get_ports {data_bus[6]}]
set_property PACKAGE_PIN AA8      [get_ports {data_bus[7]}]

set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[4]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[5]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[6]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {data_bus[7]}]

set_property DRIVE       8        [get_ports {data_bus[*]}]
set_property SLEW        SLOW     [get_ports {data_bus[*]}]

## ------------------------------------------------------------
## STATUS LEDs â€” Verified ZED Board LED Pin Names
## LD0 â†’ T22
## LD1 â†’ T21
## LD2 â†’ U22
## LD3 â†’ U21
## LD4 â†’ V22
## LD5 â†’ V20   â†� corrected from V21
## LD6 â†’ W22
## LD7 â†’ W21
## ------------------------------------------------------------

## FULL FLAG â†’ LED LD0
set_property PACKAGE_PIN T22      [get_ports full]
set_property IOSTANDARD  LVCMOS33 [get_ports full]

## EMPTY FLAG â†’ LED LD1
set_property PACKAGE_PIN T21      [get_ports empty]
set_property IOSTANDARD  LVCMOS33 [get_ports empty]

## FIFO COUNT â†’ LEDs LD2 to LD5
set_property PACKAGE_PIN U22      [get_ports {fifo_cnt[0]}]
set_property PACKAGE_PIN U21      [get_ports {fifo_cnt[1]}]
set_property PACKAGE_PIN V22      [get_ports {fifo_cnt[2]}]
set_property PACKAGE_PIN V20      [get_ports {fifo_cnt[3]}]

set_property IOSTANDARD  LVCMOS33 [get_ports {fifo_cnt[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {fifo_cnt[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {fifo_cnt[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {fifo_cnt[3]}]

## ------------------------------------------------------------
## FALSE PATHS â€” Remove timing from all external IO
## Buttons/switches â†’ async human operated
## LEDs â†’ visual output only
## PMOD data_bus â†’ external device, system level timing
## ------------------------------------------------------------
set_false_path -from [get_ports rst]
set_false_path -from [get_ports wr_en]
set_false_path -from [get_ports rd_en]
set_false_path -from [get_ports {data_bus[*]}]

set_false_path -to   [get_ports full]
set_false_path -to   [get_ports empty]
set_false_path -to   [get_ports {fifo_cnt[*]}]
set_false_path -to   [get_ports {data_bus[*]}]
