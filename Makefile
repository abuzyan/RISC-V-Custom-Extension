BITMANIP_RTL = rtl/custom_bitmanip.v
CORE_RTL     = processor/pc.v processor/reg_file.v processor/imm_gen.v \
               processor/alu.v processor/control_unit.v processor/rv32i_core.v
SOC_RTL      = $(BITMANIP_RTL) $(CORE_RTL) processor/rv32i_soc.v

.PHONY: all sim wave synth prog bench wave_cpu synth_compare clean

all: sim bench synth_compare

# --- Day 1: Standalone custom_bitmanip ---
sim:
	@mkdir -p results
	iverilog -g2012 -Wall -o results/custom_sim $(BITMANIP_RTL) tb/tb_custom_bitmanip.v
	vvp results/custom_sim

wave: sim
	gtkwave results/custom_bitmanip.vcd &

synth:
	@mkdir -p results
	yosys -p "read_verilog $(BITMANIP_RTL); hierarchy -check -top custom_bitmanip; \
	          synth -top custom_bitmanip; abc -g cmos2; opt_clean; stat; ltp" \
	          > results/synthesis_report.txt
	@grep -E "cells|Longest topological path" results/synthesis_report.txt | tail -n 10

# --- Day 3: Generate RV32I SW & Custom benchmark hex files ---
prog:
	@mkdir -p results
	python3 scripts/gen_benchmarks.py

# --- Day 4: Run full RV32I verification & cycle-count comparison ---
bench: prog
	iverilog -g2012 -Wall -o results/rv32i_bench $(SOC_RTL) tb/tb_rv32i_benchmark.v
	vvp results/rv32i_bench | tee results/benchmark_report.txt

wave_cpu: bench
	gtkwave results/rv32i_benchmark.vcd &

# --- Day 5: Synthesize Baseline RV32I vs Extended RV32I in Yosys (Flattened) ---
synth_compare:
	@mkdir -p results
	yosys -p "read_verilog $(BITMANIP_RTL) $(CORE_RTL); \
	          chparam -set ENABLE_BITMANIP 0 rv32i_core; \
	          hierarchy -check -top rv32i_core; \
	          synth -top rv32i_core -flatten; \
	          dfflegalize -cell \$$_DFF_PP0_ 01; \
	          abc -g cmos2; opt_clean; stat; \
	          async2sync; dfflegalize -cell \$$_DFF_P_ 01; ltp" \
	          > results/synth_rv32i_baseline.txt
	yosys -p "read_verilog $(BITMANIP_RTL) $(CORE_RTL); \
	          chparam -set ENABLE_BITMANIP 1 rv32i_core; \
	          hierarchy -check -top rv32i_core; \
	          synth -top rv32i_core -flatten; \
	          dfflegalize -cell \$$_DFF_PP0_ 01; \
	          abc -g cmos2; opt_clean; stat; \
	          async2sync; dfflegalize -cell \$$_DFF_P_ 01; ltp" \
	          > results/synth_rv32i_extended.txt
	@echo "=== BASELINE RV32I (ENABLE_BITMANIP=0) ==="
	@awk '/=== rv32i_core ===/{s=""} /^[[:space:]]+[0-9]+|=== rv32i_core ===/{s=s $$0 "\n"} /Longest topological path/{printf "%s%s\n", s, $$0; exit}' results/synth_rv32i_baseline.txt
	@echo "=== EXTENDED RV32I (ENABLE_BITMANIP=1) ==="
	@awk '/=== rv32i_core ===/{s=""} /^[[:space:]]+[0-9]+|=== rv32i_core ===/{s=s $$0 "\n"} /Longest topological path/{printf "%s%s\n", s, $$0; exit}' results/synth_rv32i_extended.txt