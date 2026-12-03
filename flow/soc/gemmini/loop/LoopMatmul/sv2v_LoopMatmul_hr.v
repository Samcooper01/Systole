module Queue2_GemminiCmd_hr (
	clock,
	ce,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_cmd_inst_funct,
	io_enq_bits_cmd_inst_rs2,
	io_enq_bits_cmd_inst_rs1,
	io_enq_bits_cmd_inst_xd,
	io_enq_bits_cmd_inst_xs1,
	io_enq_bits_cmd_inst_xs2,
	io_enq_bits_cmd_inst_rd,
	io_enq_bits_cmd_inst_opcode,
	io_enq_bits_cmd_rs1,
	io_enq_bits_cmd_rs2,
	io_enq_bits_cmd_status_debug,
	io_enq_bits_cmd_status_cease,
	io_enq_bits_cmd_status_wfi,
	io_enq_bits_cmd_status_isa,
	io_enq_bits_cmd_status_dprv,
	io_enq_bits_cmd_status_dv,
	io_enq_bits_cmd_status_prv,
	io_enq_bits_cmd_status_v,
	io_enq_bits_cmd_status_sd,
	io_enq_bits_cmd_status_zero2,
	io_enq_bits_cmd_status_mpv,
	io_enq_bits_cmd_status_gva,
	io_enq_bits_cmd_status_mbe,
	io_enq_bits_cmd_status_sbe,
	io_enq_bits_cmd_status_sxl,
	io_enq_bits_cmd_status_uxl,
	io_enq_bits_cmd_status_sd_rv32,
	io_enq_bits_cmd_status_zero1,
	io_enq_bits_cmd_status_tsr,
	io_enq_bits_cmd_status_tw,
	io_enq_bits_cmd_status_tvm,
	io_enq_bits_cmd_status_mxr,
	io_enq_bits_cmd_status_sum,
	io_enq_bits_cmd_status_mprv,
	io_enq_bits_cmd_status_xs,
	io_enq_bits_cmd_status_fs,
	io_enq_bits_cmd_status_mpp,
	io_enq_bits_cmd_status_vs,
	io_enq_bits_cmd_status_spp,
	io_enq_bits_cmd_status_mpie,
	io_enq_bits_cmd_status_ube,
	io_enq_bits_cmd_status_spie,
	io_enq_bits_cmd_status_upie,
	io_enq_bits_cmd_status_mie,
	io_enq_bits_cmd_status_hie,
	io_enq_bits_cmd_status_sie,
	io_enq_bits_cmd_status_uie,
	io_enq_bits_rob_id_valid,
	io_enq_bits_rob_id_bits,
	io_enq_bits_from_matmul_fsm,
	io_enq_bits_from_conv_fsm,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_cmd_inst_funct,
	io_deq_bits_cmd_inst_rs2,
	io_deq_bits_cmd_inst_rs1,
	io_deq_bits_cmd_inst_xd,
	io_deq_bits_cmd_inst_xs1,
	io_deq_bits_cmd_inst_xs2,
	io_deq_bits_cmd_inst_rd,
	io_deq_bits_cmd_inst_opcode,
	io_deq_bits_cmd_rs1,
	io_deq_bits_cmd_rs2,
	io_deq_bits_cmd_status_debug,
	io_deq_bits_cmd_status_cease,
	io_deq_bits_cmd_status_wfi,
	io_deq_bits_cmd_status_isa,
	io_deq_bits_cmd_status_dprv,
	io_deq_bits_cmd_status_dv,
	io_deq_bits_cmd_status_prv,
	io_deq_bits_cmd_status_v,
	io_deq_bits_cmd_status_sd,
	io_deq_bits_cmd_status_zero2,
	io_deq_bits_cmd_status_mpv,
	io_deq_bits_cmd_status_gva,
	io_deq_bits_cmd_status_mbe,
	io_deq_bits_cmd_status_sbe,
	io_deq_bits_cmd_status_sxl,
	io_deq_bits_cmd_status_uxl,
	io_deq_bits_cmd_status_sd_rv32,
	io_deq_bits_cmd_status_zero1,
	io_deq_bits_cmd_status_tsr,
	io_deq_bits_cmd_status_tw,
	io_deq_bits_cmd_status_tvm,
	io_deq_bits_cmd_status_mxr,
	io_deq_bits_cmd_status_sum,
	io_deq_bits_cmd_status_mprv,
	io_deq_bits_cmd_status_xs,
	io_deq_bits_cmd_status_fs,
	io_deq_bits_cmd_status_mpp,
	io_deq_bits_cmd_status_vs,
	io_deq_bits_cmd_status_spp,
	io_deq_bits_cmd_status_mpie,
	io_deq_bits_cmd_status_ube,
	io_deq_bits_cmd_status_spie,
	io_deq_bits_cmd_status_upie,
	io_deq_bits_cmd_status_mie,
	io_deq_bits_cmd_status_hie,
	io_deq_bits_cmd_status_sie,
	io_deq_bits_cmd_status_uie,
	io_deq_bits_rob_id_valid,
	io_deq_bits_rob_id_bits,
	io_deq_bits_from_matmul_fsm,
	io_deq_bits_from_conv_fsm
);
	input clock;
	input ce;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [6:0] io_enq_bits_cmd_inst_funct;
	input [4:0] io_enq_bits_cmd_inst_rs2;
	input [4:0] io_enq_bits_cmd_inst_rs1;
	input io_enq_bits_cmd_inst_xd;
	input io_enq_bits_cmd_inst_xs1;
	input io_enq_bits_cmd_inst_xs2;
	input [4:0] io_enq_bits_cmd_inst_rd;
	input [6:0] io_enq_bits_cmd_inst_opcode;
	input [63:0] io_enq_bits_cmd_rs1;
	input [63:0] io_enq_bits_cmd_rs2;
	input io_enq_bits_cmd_status_debug;
	input io_enq_bits_cmd_status_cease;
	input io_enq_bits_cmd_status_wfi;
	input [31:0] io_enq_bits_cmd_status_isa;
	input [1:0] io_enq_bits_cmd_status_dprv;
	input io_enq_bits_cmd_status_dv;
	input [1:0] io_enq_bits_cmd_status_prv;
	input io_enq_bits_cmd_status_v;
	input io_enq_bits_cmd_status_sd;
	input [22:0] io_enq_bits_cmd_status_zero2;
	input io_enq_bits_cmd_status_mpv;
	input io_enq_bits_cmd_status_gva;
	input io_enq_bits_cmd_status_mbe;
	input io_enq_bits_cmd_status_sbe;
	input [1:0] io_enq_bits_cmd_status_sxl;
	input [1:0] io_enq_bits_cmd_status_uxl;
	input io_enq_bits_cmd_status_sd_rv32;
	input [7:0] io_enq_bits_cmd_status_zero1;
	input io_enq_bits_cmd_status_tsr;
	input io_enq_bits_cmd_status_tw;
	input io_enq_bits_cmd_status_tvm;
	input io_enq_bits_cmd_status_mxr;
	input io_enq_bits_cmd_status_sum;
	input io_enq_bits_cmd_status_mprv;
	input [1:0] io_enq_bits_cmd_status_xs;
	input [1:0] io_enq_bits_cmd_status_fs;
	input [1:0] io_enq_bits_cmd_status_mpp;
	input [1:0] io_enq_bits_cmd_status_vs;
	input io_enq_bits_cmd_status_spp;
	input io_enq_bits_cmd_status_mpie;
	input io_enq_bits_cmd_status_ube;
	input io_enq_bits_cmd_status_spie;
	input io_enq_bits_cmd_status_upie;
	input io_enq_bits_cmd_status_mie;
	input io_enq_bits_cmd_status_hie;
	input io_enq_bits_cmd_status_sie;
	input io_enq_bits_cmd_status_uie;
	input io_enq_bits_rob_id_valid;
	input [5:0] io_enq_bits_rob_id_bits;
	input io_enq_bits_from_matmul_fsm;
	input io_enq_bits_from_conv_fsm;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [6:0] io_deq_bits_cmd_inst_funct;
	output wire [4:0] io_deq_bits_cmd_inst_rs2;
	output wire [4:0] io_deq_bits_cmd_inst_rs1;
	output wire io_deq_bits_cmd_inst_xd;
	output wire io_deq_bits_cmd_inst_xs1;
	output wire io_deq_bits_cmd_inst_xs2;
	output wire [4:0] io_deq_bits_cmd_inst_rd;
	output wire [6:0] io_deq_bits_cmd_inst_opcode;
	output wire [63:0] io_deq_bits_cmd_rs1;
	output wire [63:0] io_deq_bits_cmd_rs2;
	output wire io_deq_bits_cmd_status_debug;
	output wire io_deq_bits_cmd_status_cease;
	output wire io_deq_bits_cmd_status_wfi;
	output wire [31:0] io_deq_bits_cmd_status_isa;
	output wire [1:0] io_deq_bits_cmd_status_dprv;
	output wire io_deq_bits_cmd_status_dv;
	output wire [1:0] io_deq_bits_cmd_status_prv;
	output wire io_deq_bits_cmd_status_v;
	output wire io_deq_bits_cmd_status_sd;
	output wire [22:0] io_deq_bits_cmd_status_zero2;
	output wire io_deq_bits_cmd_status_mpv;
	output wire io_deq_bits_cmd_status_gva;
	output wire io_deq_bits_cmd_status_mbe;
	output wire io_deq_bits_cmd_status_sbe;
	output wire [1:0] io_deq_bits_cmd_status_sxl;
	output wire [1:0] io_deq_bits_cmd_status_uxl;
	output wire io_deq_bits_cmd_status_sd_rv32;
	output wire [7:0] io_deq_bits_cmd_status_zero1;
	output wire io_deq_bits_cmd_status_tsr;
	output wire io_deq_bits_cmd_status_tw;
	output wire io_deq_bits_cmd_status_tvm;
	output wire io_deq_bits_cmd_status_mxr;
	output wire io_deq_bits_cmd_status_sum;
	output wire io_deq_bits_cmd_status_mprv;
	output wire [1:0] io_deq_bits_cmd_status_xs;
	output wire [1:0] io_deq_bits_cmd_status_fs;
	output wire [1:0] io_deq_bits_cmd_status_mpp;
	output wire [1:0] io_deq_bits_cmd_status_vs;
	output wire io_deq_bits_cmd_status_spp;
	output wire io_deq_bits_cmd_status_mpie;
	output wire io_deq_bits_cmd_status_ube;
	output wire io_deq_bits_cmd_status_spie;
	output wire io_deq_bits_cmd_status_upie;
	output wire io_deq_bits_cmd_status_mie;
	output wire io_deq_bits_cmd_status_hie;
	output wire io_deq_bits_cmd_status_sie;
	output wire io_deq_bits_cmd_status_uie;
	output wire io_deq_bits_rob_id_valid;
	output wire [5:0] io_deq_bits_rob_id_bits;
	output wire io_deq_bits_from_matmul_fsm;
	output wire io_deq_bits_from_conv_fsm;
	wire [273:0] _ram_ext_R0_data;
	reg wrap;
	reg wrap_1;
	reg maybe_full;
	wire ptr_match = wrap == wrap_1;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire do_enq = ~full & io_enq_valid;
	wire do_deq = io_deq_ready & ~empty;
	always @(posedge clock)
		if (ce) begin
			if (reset) begin
				wrap <= 1'h0;
				wrap_1 <= 1'h0;
				maybe_full <= 1'h0;
			end
			else begin
				if (do_enq)
					wrap <= wrap - 1'h1;
				if (do_deq)
					wrap_1 <= wrap_1 - 1'h1;
				if (~(do_enq == do_deq))
					maybe_full <= do_enq;
			end
		end
	ram_2x274_hr ram_ext(
		.ce(ce),
		.R0_addr(wrap_1),
		.R0_en(1'h1),
		.R0_clk(clock),
		.R0_data(_ram_ext_R0_data),
		.W0_addr(wrap),
		.W0_en(do_enq),
		.W0_clk(clock),
		.W0_data({io_enq_bits_from_conv_fsm, io_enq_bits_from_matmul_fsm, io_enq_bits_rob_id_bits, io_enq_bits_rob_id_valid, io_enq_bits_cmd_status_uie, io_enq_bits_cmd_status_sie, io_enq_bits_cmd_status_hie, io_enq_bits_cmd_status_mie, io_enq_bits_cmd_status_upie, io_enq_bits_cmd_status_spie, io_enq_bits_cmd_status_ube, io_enq_bits_cmd_status_mpie, io_enq_bits_cmd_status_spp, io_enq_bits_cmd_status_vs, io_enq_bits_cmd_status_mpp, io_enq_bits_cmd_status_fs, io_enq_bits_cmd_status_xs, io_enq_bits_cmd_status_mprv, io_enq_bits_cmd_status_sum, io_enq_bits_cmd_status_mxr, io_enq_bits_cmd_status_tvm, io_enq_bits_cmd_status_tw, io_enq_bits_cmd_status_tsr, io_enq_bits_cmd_status_zero1, io_enq_bits_cmd_status_sd_rv32, io_enq_bits_cmd_status_uxl, io_enq_bits_cmd_status_sxl, io_enq_bits_cmd_status_sbe, io_enq_bits_cmd_status_mbe, io_enq_bits_cmd_status_gva, io_enq_bits_cmd_status_mpv, io_enq_bits_cmd_status_zero2, io_enq_bits_cmd_status_sd, io_enq_bits_cmd_status_v, io_enq_bits_cmd_status_prv, io_enq_bits_cmd_status_dv, io_enq_bits_cmd_status_dprv, io_enq_bits_cmd_status_isa, io_enq_bits_cmd_status_wfi, io_enq_bits_cmd_status_cease, io_enq_bits_cmd_status_debug, io_enq_bits_cmd_rs2, io_enq_bits_cmd_rs1, io_enq_bits_cmd_inst_opcode, io_enq_bits_cmd_inst_rd, io_enq_bits_cmd_inst_xs2, io_enq_bits_cmd_inst_xs1, io_enq_bits_cmd_inst_xd, io_enq_bits_cmd_inst_rs1, io_enq_bits_cmd_inst_rs2, io_enq_bits_cmd_inst_funct})
	);
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_cmd_inst_funct = _ram_ext_R0_data[6:0];
	assign io_deq_bits_cmd_inst_rs2 = _ram_ext_R0_data[11:7];
	assign io_deq_bits_cmd_inst_rs1 = _ram_ext_R0_data[16:12];
	assign io_deq_bits_cmd_inst_xd = _ram_ext_R0_data[17];
	assign io_deq_bits_cmd_inst_xs1 = _ram_ext_R0_data[18];
	assign io_deq_bits_cmd_inst_xs2 = _ram_ext_R0_data[19];
	assign io_deq_bits_cmd_inst_rd = _ram_ext_R0_data[24:20];
	assign io_deq_bits_cmd_inst_opcode = _ram_ext_R0_data[31:25];
	assign io_deq_bits_cmd_rs1 = _ram_ext_R0_data[95:32];
	assign io_deq_bits_cmd_rs2 = _ram_ext_R0_data[159:96];
	assign io_deq_bits_cmd_status_debug = _ram_ext_R0_data[160];
	assign io_deq_bits_cmd_status_cease = _ram_ext_R0_data[161];
	assign io_deq_bits_cmd_status_wfi = _ram_ext_R0_data[162];
	assign io_deq_bits_cmd_status_isa = _ram_ext_R0_data[194:163];
	assign io_deq_bits_cmd_status_dprv = _ram_ext_R0_data[196:195];
	assign io_deq_bits_cmd_status_dv = _ram_ext_R0_data[197];
	assign io_deq_bits_cmd_status_prv = _ram_ext_R0_data[199:198];
	assign io_deq_bits_cmd_status_v = _ram_ext_R0_data[200];
	assign io_deq_bits_cmd_status_sd = _ram_ext_R0_data[201];
	assign io_deq_bits_cmd_status_zero2 = _ram_ext_R0_data[224:202];
	assign io_deq_bits_cmd_status_mpv = _ram_ext_R0_data[225];
	assign io_deq_bits_cmd_status_gva = _ram_ext_R0_data[226];
	assign io_deq_bits_cmd_status_mbe = _ram_ext_R0_data[227];
	assign io_deq_bits_cmd_status_sbe = _ram_ext_R0_data[228];
	assign io_deq_bits_cmd_status_sxl = _ram_ext_R0_data[230:229];
	assign io_deq_bits_cmd_status_uxl = _ram_ext_R0_data[232:231];
	assign io_deq_bits_cmd_status_sd_rv32 = _ram_ext_R0_data[233];
	assign io_deq_bits_cmd_status_zero1 = _ram_ext_R0_data[241:234];
	assign io_deq_bits_cmd_status_tsr = _ram_ext_R0_data[242];
	assign io_deq_bits_cmd_status_tw = _ram_ext_R0_data[243];
	assign io_deq_bits_cmd_status_tvm = _ram_ext_R0_data[244];
	assign io_deq_bits_cmd_status_mxr = _ram_ext_R0_data[245];
	assign io_deq_bits_cmd_status_sum = _ram_ext_R0_data[246];
	assign io_deq_bits_cmd_status_mprv = _ram_ext_R0_data[247];
	assign io_deq_bits_cmd_status_xs = _ram_ext_R0_data[249:248];
	assign io_deq_bits_cmd_status_fs = _ram_ext_R0_data[251:250];
	assign io_deq_bits_cmd_status_mpp = _ram_ext_R0_data[253:252];
	assign io_deq_bits_cmd_status_vs = _ram_ext_R0_data[255:254];
	assign io_deq_bits_cmd_status_spp = _ram_ext_R0_data[256];
	assign io_deq_bits_cmd_status_mpie = _ram_ext_R0_data[257];
	assign io_deq_bits_cmd_status_ube = _ram_ext_R0_data[258];
	assign io_deq_bits_cmd_status_spie = _ram_ext_R0_data[259];
	assign io_deq_bits_cmd_status_upie = _ram_ext_R0_data[260];
	assign io_deq_bits_cmd_status_mie = _ram_ext_R0_data[261];
	assign io_deq_bits_cmd_status_hie = _ram_ext_R0_data[262];
	assign io_deq_bits_cmd_status_sie = _ram_ext_R0_data[263];
	assign io_deq_bits_cmd_status_uie = _ram_ext_R0_data[264];
	assign io_deq_bits_rob_id_valid = _ram_ext_R0_data[265];
	assign io_deq_bits_rob_id_bits = _ram_ext_R0_data[271:266];
	assign io_deq_bits_from_matmul_fsm = _ram_ext_R0_data[272];
	assign io_deq_bits_from_conv_fsm = _ram_ext_R0_data[273];
endmodule
module ram_2x274_hr (
	R0_addr,
	R0_en,
	R0_clk,
	R0_data,
	W0_addr,
	W0_en,
	W0_clk,
	ce,
	W0_data
);
	input R0_addr;
	input R0_en;
	input R0_clk;
	output wire [273:0] R0_data;
	input W0_addr;
	input W0_en;
	input W0_clk;
	input ce;
	input [273:0] W0_data;
	reg [273:0] Memory [0:1];
	always @(posedge W0_clk)
		if (ce) begin
			if (W0_en & 1'h1)
				Memory[W0_addr] <= W0_data;
		end
	assign R0_data = (R0_en ? Memory[R0_addr] : 274'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
endmodule
module Arbiter5_RoCCCommand (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_inst_funct,
	io_in_0_bits_rs1,
	io_in_0_bits_rs2,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_inst_funct,
	io_in_1_bits_rs1,
	io_in_1_bits_rs2,
	io_in_2_ready,
	io_in_2_valid,
	io_in_2_bits_inst_funct,
	io_in_2_bits_rs1,
	io_in_2_bits_rs2,
	io_in_3_ready,
	io_in_3_valid,
	io_in_3_bits_inst_funct,
	io_in_3_bits_rs1,
	io_in_3_bits_rs2,
	io_in_4_ready,
	io_in_4_valid,
	io_in_4_bits_inst_funct,
	io_in_4_bits_rs1,
	io_in_4_bits_rs2,
	io_out_ready,
	io_out_valid,
	io_out_bits_inst_funct,
	io_out_bits_rs1,
	io_out_bits_rs2
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [6:0] io_in_0_bits_inst_funct;
	input [63:0] io_in_0_bits_rs1;
	input [63:0] io_in_0_bits_rs2;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [6:0] io_in_1_bits_inst_funct;
	input [63:0] io_in_1_bits_rs1;
	input [63:0] io_in_1_bits_rs2;
	output wire io_in_2_ready;
	input io_in_2_valid;
	input [6:0] io_in_2_bits_inst_funct;
	input [63:0] io_in_2_bits_rs1;
	input [63:0] io_in_2_bits_rs2;
	output wire io_in_3_ready;
	input io_in_3_valid;
	input [6:0] io_in_3_bits_inst_funct;
	input [63:0] io_in_3_bits_rs1;
	input [63:0] io_in_3_bits_rs2;
	output wire io_in_4_ready;
	input io_in_4_valid;
	input [6:0] io_in_4_bits_inst_funct;
	input [63:0] io_in_4_bits_rs1;
	input [63:0] io_in_4_bits_rs2;
	input io_out_ready;
	output wire io_out_valid;
	output wire [6:0] io_out_bits_inst_funct;
	output wire [63:0] io_out_bits_rs1;
	output wire [63:0] io_out_bits_rs2;
	wire _grant_T = io_in_0_valid | io_in_1_valid;
	wire _grant_T_1 = _grant_T | io_in_2_valid;
	wire _io_out_valid_T = _grant_T_1 | io_in_3_valid;
	assign io_in_0_ready = io_out_ready;
	assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
	assign io_in_2_ready = ~_grant_T & io_out_ready;
	assign io_in_3_ready = ~_grant_T_1 & io_out_ready;
	assign io_in_4_ready = ~_io_out_valid_T & io_out_ready;
	assign io_out_valid = _io_out_valid_T | io_in_4_valid;
	assign io_out_bits_inst_funct = (io_in_0_valid ? io_in_0_bits_inst_funct : (io_in_1_valid ? io_in_1_bits_inst_funct : (io_in_2_valid ? io_in_2_bits_inst_funct : (io_in_3_valid ? io_in_3_bits_inst_funct : io_in_4_bits_inst_funct))));
	assign io_out_bits_rs1 = (io_in_0_valid ? io_in_0_bits_rs1 : (io_in_1_valid ? io_in_1_bits_rs1 : (io_in_2_valid ? io_in_2_bits_rs1 : (io_in_3_valid ? io_in_3_bits_rs1 : io_in_4_bits_rs1))));
	assign io_out_bits_rs2 = (io_in_0_valid ? io_in_0_bits_rs2 : (io_in_1_valid ? io_in_1_bits_rs2 : (io_in_2_valid ? io_in_2_bits_rs2 : (io_in_3_valid ? io_in_3_bits_rs2 : io_in_4_bits_rs2))));
endmodule
module LoopMatmul (
	clock,
	reset,
	io_in_ready,
	io_in_valid,
	io_in_bits_cmd_inst_funct,
	io_in_bits_cmd_inst_rs2,
	io_in_bits_cmd_inst_rs1,
	io_in_bits_cmd_inst_xd,
	io_in_bits_cmd_inst_xs1,
	io_in_bits_cmd_inst_xs2,
	io_in_bits_cmd_inst_rd,
	io_in_bits_cmd_inst_opcode,
	io_in_bits_cmd_rs1,
	io_in_bits_cmd_rs2,
	io_in_bits_cmd_status_debug,
	io_in_bits_cmd_status_cease,
	io_in_bits_cmd_status_wfi,
	io_in_bits_cmd_status_isa,
	io_in_bits_cmd_status_dprv,
	io_in_bits_cmd_status_dv,
	io_in_bits_cmd_status_prv,
	io_in_bits_cmd_status_v,
	io_in_bits_cmd_status_sd,
	io_in_bits_cmd_status_zero2,
	io_in_bits_cmd_status_mpv,
	io_in_bits_cmd_status_gva,
	io_in_bits_cmd_status_mbe,
	io_in_bits_cmd_status_sbe,
	io_in_bits_cmd_status_sxl,
	io_in_bits_cmd_status_uxl,
	io_in_bits_cmd_status_sd_rv32,
	io_in_bits_cmd_status_zero1,
	io_in_bits_cmd_status_tsr,
	io_in_bits_cmd_status_tw,
	io_in_bits_cmd_status_tvm,
	io_in_bits_cmd_status_mxr,
	io_in_bits_cmd_status_sum,
	io_in_bits_cmd_status_mprv,
	io_in_bits_cmd_status_xs,
	io_in_bits_cmd_status_fs,
	io_in_bits_cmd_status_mpp,
	io_in_bits_cmd_status_vs,
	io_in_bits_cmd_status_spp,
	io_in_bits_cmd_status_mpie,
	io_in_bits_cmd_status_ube,
	io_in_bits_cmd_status_spie,
	io_in_bits_cmd_status_upie,
	io_in_bits_cmd_status_mie,
	io_in_bits_cmd_status_hie,
	io_in_bits_cmd_status_sie,
	io_in_bits_cmd_status_uie,
	io_in_bits_from_matmul_fsm,
	io_in_bits_from_conv_fsm,
	io_out_ready,
	io_out_valid,
	io_out_bits_cmd_inst_funct,
	io_out_bits_cmd_inst_rs2,
	io_out_bits_cmd_inst_rs1,
	io_out_bits_cmd_inst_xd,
	io_out_bits_cmd_inst_xs1,
	io_out_bits_cmd_inst_xs2,
	io_out_bits_cmd_inst_rd,
	io_out_bits_cmd_inst_opcode,
	io_out_bits_cmd_rs1,
	io_out_bits_cmd_rs2,
	io_out_bits_cmd_status_debug,
	io_out_bits_cmd_status_cease,
	io_out_bits_cmd_status_wfi,
	io_out_bits_cmd_status_isa,
	io_out_bits_cmd_status_dprv,
	io_out_bits_cmd_status_dv,
	io_out_bits_cmd_status_prv,
	io_out_bits_cmd_status_v,
	io_out_bits_cmd_status_sd,
	io_out_bits_cmd_status_zero2,
	io_out_bits_cmd_status_mpv,
	io_out_bits_cmd_status_gva,
	io_out_bits_cmd_status_mbe,
	io_out_bits_cmd_status_sbe,
	io_out_bits_cmd_status_sxl,
	io_out_bits_cmd_status_uxl,
	io_out_bits_cmd_status_sd_rv32,
	io_out_bits_cmd_status_zero1,
	io_out_bits_cmd_status_tsr,
	io_out_bits_cmd_status_tw,
	io_out_bits_cmd_status_tvm,
	io_out_bits_cmd_status_mxr,
	io_out_bits_cmd_status_sum,
	io_out_bits_cmd_status_mprv,
	io_out_bits_cmd_status_xs,
	io_out_bits_cmd_status_fs,
	io_out_bits_cmd_status_mpp,
	io_out_bits_cmd_status_vs,
	io_out_bits_cmd_status_spp,
	io_out_bits_cmd_status_mpie,
	io_out_bits_cmd_status_ube,
	io_out_bits_cmd_status_spie,
	io_out_bits_cmd_status_upie,
	io_out_bits_cmd_status_mie,
	io_out_bits_cmd_status_hie,
	io_out_bits_cmd_status_sie,
	io_out_bits_cmd_status_uie,
	io_out_bits_from_matmul_fsm,
	io_out_bits_from_conv_fsm,
	io_ld_completed,
	io_st_completed,
	io_ex_completed,
	io_busy
);
	input clock;
	input reset;
	output wire io_in_ready;
	input io_in_valid;
	input [6:0] io_in_bits_cmd_inst_funct;
	input [4:0] io_in_bits_cmd_inst_rs2;
	input [4:0] io_in_bits_cmd_inst_rs1;
	input io_in_bits_cmd_inst_xd;
	input io_in_bits_cmd_inst_xs1;
	input io_in_bits_cmd_inst_xs2;
	input [4:0] io_in_bits_cmd_inst_rd;
	input [6:0] io_in_bits_cmd_inst_opcode;
	input [63:0] io_in_bits_cmd_rs1;
	input [63:0] io_in_bits_cmd_rs2;
	input io_in_bits_cmd_status_debug;
	input io_in_bits_cmd_status_cease;
	input io_in_bits_cmd_status_wfi;
	input [31:0] io_in_bits_cmd_status_isa;
	input [1:0] io_in_bits_cmd_status_dprv;
	input io_in_bits_cmd_status_dv;
	input [1:0] io_in_bits_cmd_status_prv;
	input io_in_bits_cmd_status_v;
	input io_in_bits_cmd_status_sd;
	input [22:0] io_in_bits_cmd_status_zero2;
	input io_in_bits_cmd_status_mpv;
	input io_in_bits_cmd_status_gva;
	input io_in_bits_cmd_status_mbe;
	input io_in_bits_cmd_status_sbe;
	input [1:0] io_in_bits_cmd_status_sxl;
	input [1:0] io_in_bits_cmd_status_uxl;
	input io_in_bits_cmd_status_sd_rv32;
	input [7:0] io_in_bits_cmd_status_zero1;
	input io_in_bits_cmd_status_tsr;
	input io_in_bits_cmd_status_tw;
	input io_in_bits_cmd_status_tvm;
	input io_in_bits_cmd_status_mxr;
	input io_in_bits_cmd_status_sum;
	input io_in_bits_cmd_status_mprv;
	input [1:0] io_in_bits_cmd_status_xs;
	input [1:0] io_in_bits_cmd_status_fs;
	input [1:0] io_in_bits_cmd_status_mpp;
	input [1:0] io_in_bits_cmd_status_vs;
	input io_in_bits_cmd_status_spp;
	input io_in_bits_cmd_status_mpie;
	input io_in_bits_cmd_status_ube;
	input io_in_bits_cmd_status_spie;
	input io_in_bits_cmd_status_upie;
	input io_in_bits_cmd_status_mie;
	input io_in_bits_cmd_status_hie;
	input io_in_bits_cmd_status_sie;
	input io_in_bits_cmd_status_uie;
	input io_in_bits_from_matmul_fsm;
	input io_in_bits_from_conv_fsm;
	input io_out_ready;
	output wire io_out_valid;
	output wire [6:0] io_out_bits_cmd_inst_funct;
	output wire [4:0] io_out_bits_cmd_inst_rs2;
	output wire [4:0] io_out_bits_cmd_inst_rs1;
	output wire io_out_bits_cmd_inst_xd;
	output wire io_out_bits_cmd_inst_xs1;
	output wire io_out_bits_cmd_inst_xs2;
	output wire [4:0] io_out_bits_cmd_inst_rd;
	output wire [6:0] io_out_bits_cmd_inst_opcode;
	output wire [63:0] io_out_bits_cmd_rs1;
	output wire [63:0] io_out_bits_cmd_rs2;
	output wire io_out_bits_cmd_status_debug;
	output wire io_out_bits_cmd_status_cease;
	output wire io_out_bits_cmd_status_wfi;
	output wire [31:0] io_out_bits_cmd_status_isa;
	output wire [1:0] io_out_bits_cmd_status_dprv;
	output wire io_out_bits_cmd_status_dv;
	output wire [1:0] io_out_bits_cmd_status_prv;
	output wire io_out_bits_cmd_status_v;
	output wire io_out_bits_cmd_status_sd;
	output wire [22:0] io_out_bits_cmd_status_zero2;
	output wire io_out_bits_cmd_status_mpv;
	output wire io_out_bits_cmd_status_gva;
	output wire io_out_bits_cmd_status_mbe;
	output wire io_out_bits_cmd_status_sbe;
	output wire [1:0] io_out_bits_cmd_status_sxl;
	output wire [1:0] io_out_bits_cmd_status_uxl;
	output wire io_out_bits_cmd_status_sd_rv32;
	output wire [7:0] io_out_bits_cmd_status_zero1;
	output wire io_out_bits_cmd_status_tsr;
	output wire io_out_bits_cmd_status_tw;
	output wire io_out_bits_cmd_status_tvm;
	output wire io_out_bits_cmd_status_mxr;
	output wire io_out_bits_cmd_status_sum;
	output wire io_out_bits_cmd_status_mprv;
	output wire [1:0] io_out_bits_cmd_status_xs;
	output wire [1:0] io_out_bits_cmd_status_fs;
	output wire [1:0] io_out_bits_cmd_status_mpp;
	output wire [1:0] io_out_bits_cmd_status_vs;
	output wire io_out_bits_cmd_status_spp;
	output wire io_out_bits_cmd_status_mpie;
	output wire io_out_bits_cmd_status_ube;
	output wire io_out_bits_cmd_status_spie;
	output wire io_out_bits_cmd_status_upie;
	output wire io_out_bits_cmd_status_mie;
	output wire io_out_bits_cmd_status_hie;
	output wire io_out_bits_cmd_status_sie;
	output wire io_out_bits_cmd_status_uie;
	output wire io_out_bits_from_matmul_fsm;
	output wire io_out_bits_from_conv_fsm;
	input [5:0] io_ld_completed;
	input [5:0] io_st_completed;
	input [5:0] io_ex_completed;
	output wire io_busy;
	reg hr_phase;
	wire hr_en = hr_phase | reset;
	reg [5:0] hr_ld_acc;
	reg [5:0] hr_st_acc;
	reg [5:0] hr_ex_acc;
	wire [5:0] hr_ld_completed = hr_ld_acc + io_ld_completed;
	wire [5:0] hr_st_completed = hr_st_acc + io_st_completed;
	wire [5:0] hr_ex_completed = hr_ex_acc + io_ex_completed;
	wire _hr_cmd_q_io_enq_ready;
	always @(posedge clock)
		if (reset) begin
			hr_phase <= 1'h0;
			hr_ld_acc <= 6'h00;
			hr_st_acc <= 6'h00;
			hr_ex_acc <= 6'h00;
		end
		else begin
			hr_phase <= ~hr_phase;
			hr_ld_acc <= (hr_phase ? 6'h00 : hr_ld_completed);
			hr_st_acc <= (hr_phase ? 6'h00 : hr_st_completed);
			hr_ex_acc <= (hr_phase ? 6'h00 : hr_ex_completed);
		end
	wire _arb_io_in_0_ready;
	wire _arb_io_in_1_ready;
	wire _arb_io_in_2_ready;
	wire _arb_io_in_3_ready;
	wire _arb_io_in_4_ready;
	wire _arb_io_out_valid;
	wire [6:0] _arb_io_out_bits_inst_funct;
	wire [63:0] _arb_io_out_bits_rs1;
	wire [63:0] _arb_io_out_bits_rs2;
	wire _ldab_arb_io_inA_ready;
	wire _ldab_arb_io_inB_ready;
	wire _ldab_arb_io_out_valid;
	wire [6:0] _ldab_arb_io_out_bits_inst_funct;
	wire [63:0] _ldab_arb_io_out_bits_rs1;
	wire [63:0] _ldab_arb_io_out_bits_rs2;
	wire _cmd_q_io_deq_valid;
	wire [6:0] _cmd_q_io_deq_bits_cmd_inst_funct;
	wire [4:0] _cmd_q_io_deq_bits_cmd_inst_rs2;
	wire [4:0] _cmd_q_io_deq_bits_cmd_inst_rs1;
	wire _cmd_q_io_deq_bits_cmd_inst_xd;
	wire _cmd_q_io_deq_bits_cmd_inst_xs1;
	wire _cmd_q_io_deq_bits_cmd_inst_xs2;
	wire [4:0] _cmd_q_io_deq_bits_cmd_inst_rd;
	wire [6:0] _cmd_q_io_deq_bits_cmd_inst_opcode;
	wire [63:0] _cmd_q_io_deq_bits_cmd_rs1;
	wire [63:0] _cmd_q_io_deq_bits_cmd_rs2;
	wire _cmd_q_io_deq_bits_from_matmul_fsm;
	wire _cmd_q_io_deq_bits_from_conv_fsm;
	wire _stC_spad_io_req_ready;
	wire _stC_spad_io_cmd_valid;
	wire [63:0] _stC_spad_io_cmd_bits_rs1;
	wire [63:0] _stC_spad_io_cmd_bits_rs2;
	wire _stC_spad_io_idle;
	wire _stC_spad_io_loop_id;
	wire _stC_io_req_ready;
	wire _stC_io_cmd_valid;
	wire [6:0] _stC_io_cmd_bits_inst_funct;
	wire [63:0] _stC_io_cmd_bits_rs1;
	wire [63:0] _stC_io_cmd_bits_rs2;
	wire _stC_io_idle;
	wire _stC_io_loop_id;
	wire _ex_io_req_ready;
	wire _ex_io_cmd_valid;
	wire [6:0] _ex_io_cmd_bits_inst_funct;
	wire [63:0] _ex_io_cmd_bits_rs1;
	wire [63:0] _ex_io_cmd_bits_rs2;
	wire [15:0] _ex_io_k;
	wire [15:0] _ex_io_j;
	wire [15:0] _ex_io_i;
	wire _ex_io_idle;
	wire _ex_io_loop_id;
	wire _ldD_io_req_ready;
	wire _ldD_io_cmd_valid;
	wire [63:0] _ldD_io_cmd_bits_rs1;
	wire [63:0] _ldD_io_cmd_bits_rs2;
	wire _ldD_io_idle;
	wire _ldD_io_loop_id;
	wire _ldB_io_req_ready;
	wire _ldB_io_cmd_valid;
	wire [63:0] _ldB_io_cmd_bits_rs1;
	wire [63:0] _ldB_io_cmd_bits_rs2;
	wire [15:0] _ldB_io_k;
	wire [15:0] _ldB_io_j;
	wire _ldB_io_idle;
	wire _ldB_io_loop_id;
	wire _ldA_io_req_ready;
	wire _ldA_io_cmd_valid;
	wire [63:0] _ldA_io_cmd_bits_rs1;
	wire [63:0] _ldA_io_cmd_bits_rs2;
	wire [15:0] _ldA_io_i;
	wire [15:0] _ldA_io_k;
	wire _ldA_io_idle;
	wire _ldA_io_loop_id;
	reg [15:0] loops_0_max_k;
	reg [15:0] loops_0_max_j;
	reg [15:0] loops_0_max_i;
	reg [15:0] loops_0_pad_k;
	reg [15:0] loops_0_pad_j;
	reg [15:0] loops_0_pad_i;
	reg [39:0] loops_0_a_dram_addr;
	reg [39:0] loops_0_b_dram_addr;
	reg [39:0] loops_0_d_dram_addr;
	reg [39:0] loops_0_c_dram_addr;
	reg [39:0] loops_0_a_dram_stride;
	reg [39:0] loops_0_b_dram_stride;
	reg [39:0] loops_0_d_dram_stride;
	reg [39:0] loops_0_c_dram_stride;
	reg [511:0] loops_0_c_spad_addr;
	reg loops_0_inc_acc_addr;
	reg loops_0_spad_only;
	reg loops_0_a_transpose;
	reg loops_0_b_transpose;
	reg [2:0] loops_0_act;
	reg loops_0_low_d;
	reg loops_0_full_c;
	reg loops_0_ex_accumulate;
	reg [1:0] loops_0_a_ex_spad_id;
	reg [1:0] loops_0_b_ex_spad_id;
	reg loops_0_configured;
	reg loops_0_running;
	reg loops_0_lda_started;
	reg loops_0_ldb_started;
	reg loops_0_ex_started;
	reg loops_0_ldd_started;
	reg loops_0_st_started;
	reg loops_0_lda_completed;
	reg loops_0_ldb_completed;
	reg loops_0_ex_completed;
	reg loops_0_ldd_completed;
	reg loops_0_st_completed;
	reg [12:0] loops_0_a_addr_start;
	reg [13:0] loops_0_b_addr_end;
	reg [15:0] loops_1_max_k;
	reg [15:0] loops_1_max_j;
	reg [15:0] loops_1_max_i;
	reg [15:0] loops_1_pad_k;
	reg [15:0] loops_1_pad_j;
	reg [15:0] loops_1_pad_i;
	reg [39:0] loops_1_a_dram_addr;
	reg [39:0] loops_1_b_dram_addr;
	reg [39:0] loops_1_d_dram_addr;
	reg [39:0] loops_1_c_dram_addr;
	reg [39:0] loops_1_a_dram_stride;
	reg [39:0] loops_1_b_dram_stride;
	reg [39:0] loops_1_d_dram_stride;
	reg [39:0] loops_1_c_dram_stride;
	reg [511:0] loops_1_c_spad_addr;
	reg loops_1_inc_acc_addr;
	reg loops_1_spad_only;
	reg loops_1_a_transpose;
	reg loops_1_b_transpose;
	reg [2:0] loops_1_act;
	reg loops_1_low_d;
	reg loops_1_full_c;
	reg loops_1_ex_accumulate;
	reg [1:0] loops_1_a_ex_spad_id;
	reg [1:0] loops_1_b_ex_spad_id;
	reg loops_1_configured;
	reg loops_1_running;
	reg loops_1_lda_started;
	reg loops_1_ldb_started;
	reg loops_1_ex_started;
	reg loops_1_ldd_started;
	reg loops_1_st_started;
	reg loops_1_lda_completed;
	reg loops_1_ldb_completed;
	reg loops_1_ex_completed;
	reg loops_1_ldd_completed;
	reg loops_1_st_completed;
	reg [12:0] loops_1_a_addr_start;
	reg [13:0] loops_1_b_addr_end;
	reg head_loop_id;
	wire loop_configured = loops_0_configured | loops_1_configured;
	wire loop_being_configured_id = (head_loop_id ? loops_1_configured : loops_0_configured) ^ head_loop_id;
	reg is_resadd;
	wire _forceB_T = _ldA_io_loop_id != _ldB_io_loop_id;
	reg [3:0] ld_utilization;
	reg [2:0] st_utilization;
	reg [4:0] ex_utilization;
	wire is_loop_run_cmd = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h08;
	wire is_loop_config_cmd = ((_cmd_q_io_deq_bits_cmd_inst_funct > 7'h08) & (_cmd_q_io_deq_bits_cmd_inst_funct < 7'h0e)) | ((_cmd_q_io_deq_bits_cmd_inst_funct > 7'h17) & (_cmd_q_io_deq_bits_cmd_inst_funct < 7'h1a));
	wire is_loop_cmd = is_loop_run_cmd | is_loop_config_cmd;
	wire _GEN = (loop_being_configured_id ? loops_1_configured : loops_0_configured);
	reg [15:0] loops_configured;
	reg [8:0] ld_d_addr_start;
	reg [8:0] ex_c_addr_start;
	reg [8:0] st_c_addr_start;
	wire loop_requesting_ldA_id = (head_loop_id ? loops_1_lda_started : loops_0_lda_started) ^ head_loop_id;
	wire [1:0] _GEN_0 = (loop_requesting_ldA_id ? loops_1_a_ex_spad_id : loops_0_a_ex_spad_id);
	wire ldA_io_req_valid = ~(loop_requesting_ldA_id ? loops_1_lda_started : loops_0_lda_started) & (loop_requesting_ldA_id ? loops_1_configured : loops_0_configured);
	wire loop_requesting_ldB_id = (head_loop_id ? loops_1_ldb_started : loops_0_ldb_started) ^ head_loop_id;
	wire [1:0] _GEN_1 = (loop_requesting_ldB_id ? loops_1_b_ex_spad_id : loops_0_b_ex_spad_id);
	wire ldB_io_req_valid = ~(loop_requesting_ldB_id ? loops_1_ldb_started : loops_0_ldb_started) & (loop_requesting_ldB_id ? loops_1_configured : loops_0_configured);
	wire loop_requesting_ex_id = (head_loop_id ? loops_1_ex_started : loops_0_ex_started) ^ head_loop_id;
	wire _GEN_2 = (loop_requesting_ex_id ? loops_1_spad_only : loops_0_spad_only);
	wire [1:0] _GEN_3 = (loop_requesting_ex_id ? loops_1_a_ex_spad_id : loops_0_a_ex_spad_id);
	wire [1:0] _GEN_4 = (loop_requesting_ex_id ? loops_1_b_ex_spad_id : loops_0_b_ex_spad_id);
	wire ex_io_req_valid = (((~(loop_requesting_ex_id ? loops_1_ex_started : loops_0_ex_started) & (loop_requesting_ex_id ? loops_1_lda_started : loops_0_lda_started)) & (loop_requesting_ex_id ? loops_1_ldb_started : loops_0_ldb_started)) & (loop_requesting_ex_id ? loops_1_ldd_started : loops_0_ldd_started)) & (loop_requesting_ex_id ? loops_1_configured : loops_0_configured);
	wire loop_requesting_ldD_id = (head_loop_id ? loops_1_ldd_started : loops_0_ldd_started) ^ head_loop_id;
	wire ldD_io_req_valid = ~(loop_requesting_ldD_id ? loops_1_ldd_started : loops_0_ldd_started) & (loop_requesting_ldD_id ? loops_1_configured : loops_0_configured);
	wire loop_requesting_st_id = (head_loop_id ? loops_1_st_started : loops_0_st_started) ^ head_loop_id;
	wire [15:0] stC_io_req_bits_max_j = (loop_requesting_st_id ? loops_1_max_j : loops_0_max_j);
	wire [15:0] stC_io_req_bits_max_i = (loop_requesting_st_id ? loops_1_max_i : loops_0_max_i);
	wire [6:0] stC_io_req_bits_pad_j = (loop_requesting_st_id ? loops_1_pad_j[6:0] : loops_0_pad_j[6:0]);
	wire [6:0] stC_io_req_bits_pad_i = (loop_requesting_st_id ? loops_1_pad_i[6:0] : loops_0_pad_i[6:0]);
	wire [39:0] stC_io_req_bits_dram_addr = (loop_requesting_st_id ? loops_1_c_dram_addr : loops_0_c_dram_addr);
	wire _GEN_5 = (loop_requesting_st_id ? loops_1_spad_only : loops_0_spad_only);
	wire [2:0] stC_io_req_bits_act = (loop_requesting_st_id ? loops_1_act : loops_0_act);
	wire stC_io_req_bits_full_c = (loop_requesting_st_id ? loops_1_full_c : loops_0_full_c);
	wire _GEN_6 = (loop_requesting_st_id ? loops_1_configured : loops_0_configured);
	wire _GEN_7 = (loop_requesting_st_id ? loops_1_ex_started : loops_0_ex_started);
	wire _GEN_8 = (loop_requesting_st_id ? loops_1_st_started : loops_0_st_started);
	wire [15:0] stC_io_req_bits_max_k = (is_resadd ? 16'h0001 : (loop_requesting_st_id ? loops_1_max_k : loops_0_max_k));
	wire stC_spad_io_req_valid = ((~_GEN_8 & _GEN_7) & _GEN_6) & _GEN_5;
	wire stC_io_req_valid = (is_resadd ? ~_GEN_8 & _GEN_6 : ((~_GEN_8 & _GEN_7) & _GEN_6) & ~_GEN_5);
	wire [9:0] _ld_d_addr_start_T_3 = {1'h0, ld_d_addr_start} + 10'h100;
	wire [9:0] _ex_c_addr_start_T_3 = {1'h0, ex_c_addr_start} + 10'h100;
	wire [9:0] _st_c_addr_start_T_3 = {1'h0, st_c_addr_start} + 10'h100;
	wire _GEN_9 = (_cmd_q_io_deq_valid & is_loop_cmd) & ~_GEN;
	wire _GEN_10 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h09;
	wire _GEN_11 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h0a;
	wire _GEN_12 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h0b;
	wire _GEN_13 = _GEN_10 | _GEN_11;
	wire _GEN_14 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h0c;
	wire _GEN_15 = (_GEN_10 | _GEN_11) | _GEN_12;
	wire _GEN_16 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h0d;
	wire _GEN_17 = ((_GEN_10 | _GEN_11) | _GEN_12) | _GEN_14;
	wire _GEN_18 = _cmd_q_io_deq_bits_cmd_inst_funct == 7'h18;
	wire _GEN_19 = is_loop_run_cmd & ~loop_being_configured_id;
	wire _GEN_20 = (_GEN_14 | _GEN_16) | _GEN_18;
	wire _GEN_21 = ((_GEN_10 | _GEN_11) | _GEN_12) | _GEN_20;
	wire _GEN_22 = (~_GEN_9 | _GEN_21) | ~_GEN_19;
	wire _GEN_23 = is_loop_run_cmd & loop_being_configured_id;
	wire _GEN_24 = (~_GEN_9 | _GEN_21) | ~_GEN_23;
	wire _GEN_25 = (_GEN_22 ? loops_0_st_completed : _cmd_q_io_deq_bits_cmd_rs2[7]);
	wire _GEN_26 = (_GEN_24 ? loops_1_st_completed : _cmd_q_io_deq_bits_cmd_rs2[7]);
	wire _GEN_27 = _GEN_11 | _GEN_12;
	wire _GEN_28 = ~_GEN_9 | _GEN_10;
	wire [511:0] _GEN_29 = {480'h0, _cmd_q_io_deq_bits_cmd_rs2[63:32]};
	wire _GEN_30 = _ldA_io_req_ready & ldA_io_req_valid;
	wire _GEN_31 = _GEN_30 & ~loop_requesting_ldA_id;
	wire _GEN_32 = _GEN_30 & loop_requesting_ldA_id;
	wire _GEN_33 = _ldB_io_req_ready & ldB_io_req_valid;
	wire _GEN_34 = (_GEN_33 ? (~loop_requesting_ldB_id | _GEN_31) | loops_0_running : _GEN_31 | loops_0_running);
	wire _GEN_35 = (_GEN_33 ? (loop_requesting_ldB_id | _GEN_32) | loops_1_running : _GEN_32 | loops_1_running);
	wire _GEN_36 = _ex_io_req_ready & ex_io_req_valid;
	wire _GEN_37 = _GEN_36 & ~loop_requesting_ex_id;
	wire _GEN_38 = _GEN_36 & loop_requesting_ex_id;
	wire _GEN_39 = _ldD_io_req_ready & ldD_io_req_valid;
	wire _GEN_40 = (_stC_io_req_ready & stC_io_req_valid) | (_stC_spad_io_req_ready & stC_spad_io_req_valid);
	wire _GEN_41 = _GEN_40 & ~loop_requesting_st_id;
	wire _GEN_42 = _GEN_40 & loop_requesting_st_id;
	wire _GEN_43 = (_ldA_io_idle & (_ldA_io_loop_id ? loops_1_running : loops_0_running)) & (_ldA_io_loop_id ? loops_1_lda_started : loops_0_lda_started);
	wire _GEN_44 = (_ldB_io_idle & (_ldB_io_loop_id ? loops_1_running : loops_0_running)) & (_ldB_io_loop_id ? loops_1_ldb_started : loops_0_ldb_started);
	wire _GEN_45 = (_ex_io_idle & (_ex_io_loop_id ? loops_1_running : loops_0_running)) & (_ex_io_loop_id ? loops_1_ex_started : loops_0_ex_started);
	wire _GEN_46 = (_ldD_io_idle & (_ldD_io_loop_id ? loops_1_running : loops_0_running)) & (_ldD_io_loop_id ? loops_1_ldd_started : loops_0_ldd_started);
	wire _GEN_47 = ((_stC_io_idle & (_stC_io_loop_id ? loops_1_running : loops_0_running)) & (_stC_io_loop_id ? loops_1_st_started : loops_0_st_started)) & ~(_stC_io_loop_id ? loops_1_spad_only : loops_0_spad_only);
	wire _GEN_48 = _GEN_47 & ~_stC_io_loop_id;
	wire _GEN_49 = _GEN_47 & _stC_io_loop_id;
	wire _GEN_50 = ((_stC_spad_io_idle & (_stC_spad_io_loop_id ? loops_1_running : loops_0_running)) & (_stC_spad_io_loop_id ? loops_1_st_started : loops_0_st_started)) & (_stC_spad_io_loop_id ? loops_1_spad_only : loops_0_spad_only);
	wire _GEN_51 = (((((head_loop_id ? loops_1_running : loops_0_running) & (head_loop_id ? loops_1_lda_completed : loops_0_lda_completed)) & (head_loop_id ? loops_1_ldb_completed : loops_0_ldb_completed)) & (head_loop_id ? loops_1_ldd_completed : loops_0_ldd_completed)) & (head_loop_id ? loops_1_ex_completed : loops_0_ex_completed)) & (head_loop_id ? loops_1_st_completed : loops_0_st_completed);
	wire _GEN_52 = reset | (_GEN_51 & ~head_loop_id);
	wire _GEN_53 = reset | (_GEN_51 & head_loop_id);
	wire _GEN_54 = (((_GEN_10 | _GEN_11) | _GEN_12) | _GEN_14) | _GEN_16;
	wire _GEN_55 = (~_GEN_9 | _GEN_21) | ~is_loop_run_cmd;
	always @(posedge clock)
		if (hr_en) begin
			if ((_GEN_9 & _GEN_10) & ~loop_being_configured_id) begin
				loops_0_max_k <= _cmd_q_io_deq_bits_cmd_rs2[47:32];
				loops_0_max_j <= _cmd_q_io_deq_bits_cmd_rs2[31:16];
				loops_0_max_i <= _cmd_q_io_deq_bits_cmd_rs2[15:0];
				loops_0_pad_k <= _cmd_q_io_deq_bits_cmd_rs1[47:32];
				loops_0_pad_j <= _cmd_q_io_deq_bits_cmd_rs1[31:16];
				loops_0_pad_i <= _cmd_q_io_deq_bits_cmd_rs1[15:0];
			end
			if ((~_GEN_9 | _GEN_10) | ~(_GEN_11 & ~loop_being_configured_id))
				;
			else begin
				loops_0_a_dram_addr <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_0_b_dram_addr <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_13) | ~(_GEN_12 & ~loop_being_configured_id))
				;
			else begin
				loops_0_d_dram_addr <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_0_c_dram_addr <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_15) | ~(_GEN_14 & ~loop_being_configured_id))
				;
			else begin
				loops_0_a_dram_stride <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_0_b_dram_stride <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_17) | ~(_GEN_16 & ~loop_being_configured_id))
				;
			else begin
				loops_0_d_dram_stride <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_0_c_dram_stride <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if (_GEN_22)
				;
			else begin
				loops_0_c_spad_addr <= _GEN_29;
				loops_0_inc_acc_addr <= _cmd_q_io_deq_bits_cmd_rs2[8];
			end
			loops_0_spad_only <= ~_GEN_52 & (_GEN_28 ? loops_0_spad_only : (_GEN_27 ? loop_being_configured_id & loops_0_spad_only : (_GEN_20 | ~_GEN_19 ? loops_0_spad_only : _cmd_q_io_deq_bits_cmd_rs2[9])));
			if (_GEN_22)
				;
			else begin
				loops_0_a_transpose <= _cmd_q_io_deq_bits_cmd_rs2[0];
				loops_0_b_transpose <= _cmd_q_io_deq_bits_cmd_rs2[1];
				loops_0_act <= _cmd_q_io_deq_bits_cmd_rs1[10:8];
				loops_0_low_d <= _cmd_q_io_deq_bits_cmd_rs1[2];
				loops_0_full_c <= _cmd_q_io_deq_bits_cmd_rs1[1];
				loops_0_ex_accumulate <= _cmd_q_io_deq_bits_cmd_rs1[0];
				loops_0_a_ex_spad_id <= _cmd_q_io_deq_bits_cmd_rs1[19:18];
				loops_0_b_ex_spad_id <= _cmd_q_io_deq_bits_cmd_rs1[17:16];
			end
			loops_0_configured <= ~_GEN_52 & (((_GEN_9 & ~_GEN_21) & _GEN_19) | loops_0_configured);
			loops_0_running <= ~_GEN_52 & (_GEN_41 | (_GEN_39 ? (~loop_requesting_ldD_id | _GEN_37) | _GEN_34 : _GEN_37 | _GEN_34));
			loops_0_lda_started <= ~_GEN_52 & (_GEN_31 | (_GEN_22 ? loops_0_lda_started : _cmd_q_io_deq_bits_cmd_rs2[3]));
			loops_0_ldb_started <= ~_GEN_52 & ((_GEN_33 & ~loop_requesting_ldB_id) | (_GEN_22 ? loops_0_ldb_started : _cmd_q_io_deq_bits_cmd_rs2[4]));
			loops_0_ex_started <= ~_GEN_52 & (_GEN_37 | (_GEN_22 ? loops_0_ex_started : _cmd_q_io_deq_bits_cmd_rs2[6]));
			loops_0_ldd_started <= ~_GEN_52 & ((_GEN_39 & ~loop_requesting_ldD_id) | (_GEN_22 ? loops_0_ldd_started : _cmd_q_io_deq_bits_cmd_rs2[5]));
			loops_0_st_started <= ~_GEN_52 & (_GEN_41 | (_GEN_22 ? loops_0_st_started : _cmd_q_io_deq_bits_cmd_rs2[7]));
			loops_0_lda_completed <= ~_GEN_52 & ((_GEN_43 & ~_ldA_io_loop_id) | (_GEN_22 ? loops_0_lda_completed : _cmd_q_io_deq_bits_cmd_rs2[3]));
			loops_0_ldb_completed <= ~_GEN_52 & ((_GEN_44 & ~_ldB_io_loop_id) | (_GEN_22 ? loops_0_ldb_completed : _cmd_q_io_deq_bits_cmd_rs2[4]));
			loops_0_ex_completed <= ~_GEN_52 & ((_GEN_45 & ~_ex_io_loop_id) | (_GEN_22 ? loops_0_ex_completed : _cmd_q_io_deq_bits_cmd_rs2[6]));
			loops_0_ldd_completed <= ~_GEN_52 & ((_GEN_46 & ~_ldD_io_loop_id) | (_GEN_22 ? loops_0_ldd_completed : _cmd_q_io_deq_bits_cmd_rs2[5]));
			loops_0_st_completed <= ~_GEN_52 & (_GEN_50 ? (~_stC_spad_io_loop_id | _GEN_48) | _GEN_25 : _GEN_48 | _GEN_25);
			if ((_GEN_9 & _GEN_10) & loop_being_configured_id) begin
				loops_1_max_k <= _cmd_q_io_deq_bits_cmd_rs2[47:32];
				loops_1_max_j <= _cmd_q_io_deq_bits_cmd_rs2[31:16];
				loops_1_max_i <= _cmd_q_io_deq_bits_cmd_rs2[15:0];
				loops_1_pad_k <= _cmd_q_io_deq_bits_cmd_rs1[47:32];
				loops_1_pad_j <= _cmd_q_io_deq_bits_cmd_rs1[31:16];
				loops_1_pad_i <= _cmd_q_io_deq_bits_cmd_rs1[15:0];
			end
			if ((~_GEN_9 | _GEN_10) | ~(_GEN_11 & loop_being_configured_id))
				;
			else begin
				loops_1_a_dram_addr <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_1_b_dram_addr <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_13) | ~(_GEN_12 & loop_being_configured_id))
				;
			else begin
				loops_1_d_dram_addr <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_1_c_dram_addr <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_15) | ~(_GEN_14 & loop_being_configured_id))
				;
			else begin
				loops_1_a_dram_stride <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_1_b_dram_stride <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if ((~_GEN_9 | _GEN_17) | ~(_GEN_16 & loop_being_configured_id))
				;
			else begin
				loops_1_d_dram_stride <= _cmd_q_io_deq_bits_cmd_rs1[39:0];
				loops_1_c_dram_stride <= _cmd_q_io_deq_bits_cmd_rs2[39:0];
			end
			if (_GEN_24)
				;
			else begin
				loops_1_c_spad_addr <= _GEN_29;
				loops_1_inc_acc_addr <= _cmd_q_io_deq_bits_cmd_rs2[8];
			end
			loops_1_spad_only <= ~_GEN_53 & (_GEN_28 ? loops_1_spad_only : (_GEN_27 ? ~loop_being_configured_id & loops_1_spad_only : (_GEN_20 | ~_GEN_23 ? loops_1_spad_only : _cmd_q_io_deq_bits_cmd_rs2[9])));
			if (_GEN_24)
				;
			else begin
				loops_1_a_transpose <= _cmd_q_io_deq_bits_cmd_rs2[0];
				loops_1_b_transpose <= _cmd_q_io_deq_bits_cmd_rs2[1];
				loops_1_act <= _cmd_q_io_deq_bits_cmd_rs1[10:8];
				loops_1_low_d <= _cmd_q_io_deq_bits_cmd_rs1[2];
				loops_1_full_c <= _cmd_q_io_deq_bits_cmd_rs1[1];
				loops_1_ex_accumulate <= _cmd_q_io_deq_bits_cmd_rs1[0];
				loops_1_a_ex_spad_id <= _cmd_q_io_deq_bits_cmd_rs1[19:18];
				loops_1_b_ex_spad_id <= _cmd_q_io_deq_bits_cmd_rs1[17:16];
			end
			loops_1_configured <= ~_GEN_53 & (((_GEN_9 & ~_GEN_21) & _GEN_23) | loops_1_configured);
			loops_1_running <= ~_GEN_53 & (_GEN_42 | (_GEN_39 ? (loop_requesting_ldD_id | _GEN_38) | _GEN_35 : _GEN_38 | _GEN_35));
			loops_1_lda_started <= ~_GEN_53 & (_GEN_32 | (_GEN_24 ? loops_1_lda_started : _cmd_q_io_deq_bits_cmd_rs2[3]));
			loops_1_ldb_started <= ~_GEN_53 & ((_GEN_33 & loop_requesting_ldB_id) | (_GEN_24 ? loops_1_ldb_started : _cmd_q_io_deq_bits_cmd_rs2[4]));
			loops_1_ex_started <= ~_GEN_53 & (_GEN_38 | (_GEN_24 ? loops_1_ex_started : _cmd_q_io_deq_bits_cmd_rs2[6]));
			loops_1_ldd_started <= ~_GEN_53 & ((_GEN_39 & loop_requesting_ldD_id) | (_GEN_24 ? loops_1_ldd_started : _cmd_q_io_deq_bits_cmd_rs2[5]));
			loops_1_st_started <= ~_GEN_53 & (_GEN_42 | (_GEN_24 ? loops_1_st_started : _cmd_q_io_deq_bits_cmd_rs2[7]));
			loops_1_lda_completed <= ~_GEN_53 & ((_GEN_43 & _ldA_io_loop_id) | (_GEN_24 ? loops_1_lda_completed : _cmd_q_io_deq_bits_cmd_rs2[3]));
			loops_1_ldb_completed <= ~_GEN_53 & ((_GEN_44 & _ldB_io_loop_id) | (_GEN_24 ? loops_1_ldb_completed : _cmd_q_io_deq_bits_cmd_rs2[4]));
			loops_1_ex_completed <= ~_GEN_53 & ((_GEN_45 & _ex_io_loop_id) | (_GEN_24 ? loops_1_ex_completed : _cmd_q_io_deq_bits_cmd_rs2[6]));
			loops_1_ldd_completed <= ~_GEN_53 & ((_GEN_46 & _ldD_io_loop_id) | (_GEN_24 ? loops_1_ldd_completed : _cmd_q_io_deq_bits_cmd_rs2[5]));
			loops_1_st_completed <= ~_GEN_53 & (_GEN_50 ? (_stC_spad_io_loop_id | _GEN_49) | _GEN_26 : _GEN_49 | _GEN_26);
			head_loop_id <= _GEN_51 ^ head_loop_id;
			if (reset) begin
				loops_0_a_addr_start <= 13'h0000;
				loops_0_b_addr_end <= 14'h1000;
				loops_1_a_addr_start <= 13'h1000;
				loops_1_b_addr_end <= 14'h2000;
				is_resadd <= 1'h0;
				ld_utilization <= 4'h0;
				st_utilization <= 3'h0;
				ex_utilization <= 5'h00;
				loops_configured <= 16'h0000;
				ld_d_addr_start <= 9'h000;
				ex_c_addr_start <= 9'h000;
				st_c_addr_start <= 9'h000;
			end
			else begin
				if ((~_GEN_9 | _GEN_54) | ~(_GEN_18 & ~loop_being_configured_id))
					;
				else begin
					loops_0_a_addr_start <= _cmd_q_io_deq_bits_cmd_rs1[12:0];
					loops_0_b_addr_end <= _cmd_q_io_deq_bits_cmd_rs2[13:0];
				end
				if ((~_GEN_9 | _GEN_54) | ~(_GEN_18 & loop_being_configured_id))
					;
				else begin
					loops_1_a_addr_start <= _cmd_q_io_deq_bits_cmd_rs1[12:0];
					loops_1_b_addr_end <= _cmd_q_io_deq_bits_cmd_rs2[13:0];
				end
				if (_GEN_55)
					;
				else
					is_resadd <= _cmd_q_io_deq_bits_cmd_rs2[2];
				ld_utilization <= (ld_utilization + {3'h0, ((_ldab_arb_io_inA_ready & _ldA_io_cmd_valid) | (_ldab_arb_io_inB_ready & _ldB_io_cmd_valid)) | (_arb_io_in_2_ready & _ldD_io_cmd_valid)}) - hr_ld_completed[3:0];
				st_utilization <= (st_utilization + {2'h0, (_arb_io_in_0_ready & _stC_io_cmd_valid) | (_arb_io_in_4_ready & _stC_spad_io_cmd_valid)}) - hr_st_completed[2:0];
				ex_utilization <= (ex_utilization + {4'h0, _arb_io_in_1_ready & _ex_io_cmd_valid}) - hr_ex_completed[4:0];
				if (_GEN_55)
					;
				else
					loops_configured <= loops_configured + 16'h0001;
				if (_GEN_39 & |(loop_requesting_ldD_id ? loops_1_c_dram_addr : loops_0_c_dram_addr))
					ld_d_addr_start <= (_ld_d_addr_start_T_3[9] ? 9'h000 : _ld_d_addr_start_T_3[8:0]);
				if (_GEN_36 & (_GEN_2 ? (loop_requesting_ex_id ? loops_1_inc_acc_addr : loops_0_inc_acc_addr) : |(loop_requesting_ex_id ? loops_1_c_dram_addr : loops_0_c_dram_addr)))
					ex_c_addr_start <= (_ex_c_addr_start_T_3[9] ? 9'h000 : _ex_c_addr_start_T_3[8:0]);
				if (_GEN_40 & (_GEN_5 ? (loop_requesting_st_id ? loops_1_inc_acc_addr : loops_0_inc_acc_addr) : |stC_io_req_bits_dram_addr))
					st_c_addr_start <= (_st_c_addr_start_T_3[9] ? 9'h000 : _st_c_addr_start_T_3[8:0]);
			end
		end
	LoopMatmulLdA ldA(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_ldA_io_req_ready),
		.io_req_valid(ldA_io_req_valid),
		.io_req_bits_max_i((loop_requesting_ldA_id ? loops_1_max_i : loops_0_max_i)),
		.io_req_bits_max_k((is_resadd ? (loop_requesting_ldA_id ? loops_1_max_j : loops_0_max_j) : (loop_requesting_ldA_id ? loops_1_max_k : loops_0_max_k))),
		.io_req_bits_pad_i((loop_requesting_ldA_id ? loops_1_pad_i[6:0] : loops_0_pad_i[6:0])),
		.io_req_bits_pad_k((is_resadd ? (loop_requesting_ldA_id ? loops_1_pad_j[6:0] : loops_0_pad_j[6:0]) : (loop_requesting_ldA_id ? loops_1_pad_k[6:0] : loops_0_pad_k[6:0]))),
		.io_req_bits_dram_addr((loop_requesting_ldA_id ? loops_1_a_dram_addr : loops_0_a_dram_addr)),
		.io_req_bits_dram_stride((loop_requesting_ldA_id ? loops_1_a_dram_stride : loops_0_a_dram_stride)),
		.io_req_bits_transpose((loop_requesting_ldA_id ? loops_1_a_transpose : loops_0_a_transpose)),
		.io_req_bits_addr_start((is_resadd ? {4'h0, loop_requesting_ldA_id, 8'h00} : (_GEN_0 == 2'h0 ? (loop_requesting_ldA_id ? loops_1_a_addr_start : loops_0_a_addr_start) : {_GEN_0[0] - 1'h1, 12'h000}))),
		.io_req_bits_loop_id(loop_requesting_ldA_id),
		.io_req_bits_is_resadd(is_resadd),
		.io_cmd_ready(_ldab_arb_io_inA_ready),
		.io_cmd_valid(_ldA_io_cmd_valid),
		.io_cmd_bits_rs1(_ldA_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_ldA_io_cmd_bits_rs2),
		.io_i(_ldA_io_i),
		.io_k(_ldA_io_k),
		.io_idle(_ldA_io_idle),
		.io_rob_overloaded(ld_utilization[3]),
		.io_loop_id(_ldA_io_loop_id)
	);
	LoopMatmulLdB ldB(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_ldB_io_req_ready),
		.io_req_valid(ldB_io_req_valid),
		.io_req_bits_max_k((is_resadd ? (loop_requesting_ldB_id ? loops_1_max_i : loops_0_max_i) : (loop_requesting_ldB_id ? loops_1_max_k : loops_0_max_k))),
		.io_req_bits_max_j((loop_requesting_ldB_id ? loops_1_max_j : loops_0_max_j)),
		.io_req_bits_pad_k((is_resadd ? (loop_requesting_ldB_id ? loops_1_pad_i[6:0] : loops_0_pad_i[6:0]) : (loop_requesting_ldB_id ? loops_1_pad_k[6:0] : loops_0_pad_k[6:0]))),
		.io_req_bits_pad_j((loop_requesting_ldB_id ? loops_1_pad_j[6:0] : loops_0_pad_j[6:0])),
		.io_req_bits_dram_addr((loop_requesting_ldB_id ? loops_1_b_dram_addr : loops_0_b_dram_addr)),
		.io_req_bits_dram_stride((loop_requesting_ldB_id ? loops_1_b_dram_stride : loops_0_b_dram_stride)),
		.io_req_bits_transpose((loop_requesting_ldB_id ? loops_1_b_transpose : loops_0_b_transpose)),
		.io_req_bits_addr_end((is_resadd ? {5'h00, loop_requesting_ldB_id, 8'h00} : (_GEN_1 == 2'h0 ? (loop_requesting_ldB_id ? loops_1_b_addr_end : loops_0_b_addr_end) : {_GEN_1, 12'h000}))),
		.io_req_bits_loop_id(loop_requesting_ldB_id),
		.io_req_bits_is_resadd(is_resadd),
		.io_cmd_ready(_ldab_arb_io_inB_ready),
		.io_cmd_valid(_ldB_io_cmd_valid),
		.io_cmd_bits_rs1(_ldB_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_ldB_io_cmd_bits_rs2),
		.io_k(_ldB_io_k),
		.io_j(_ldB_io_j),
		.io_idle(_ldB_io_idle),
		.io_rob_overloaded(ld_utilization[3]),
		.io_loop_id(_ldB_io_loop_id)
	);
	LoopMatmulLdD ldD(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_ldD_io_req_ready),
		.io_req_valid(ldD_io_req_valid),
		.io_req_bits_max_j((loop_requesting_ldD_id ? loops_1_max_j : loops_0_max_j)),
		.io_req_bits_max_i((loop_requesting_ldD_id ? loops_1_max_i : loops_0_max_i)),
		.io_req_bits_pad_j((loop_requesting_ldD_id ? loops_1_pad_j[6:0] : loops_0_pad_j[6:0])),
		.io_req_bits_pad_i((loop_requesting_ldD_id ? loops_1_pad_i[6:0] : loops_0_pad_i[6:0])),
		.io_req_bits_dram_addr((loop_requesting_ldD_id ? loops_1_d_dram_addr : loops_0_d_dram_addr)),
		.io_req_bits_dram_stride((loop_requesting_ldD_id ? loops_1_d_dram_stride : loops_0_d_dram_stride)),
		.io_req_bits_low_d((loop_requesting_ldD_id ? loops_1_low_d : loops_0_low_d)),
		.io_req_bits_addr_start(ld_d_addr_start),
		.io_req_bits_loop_id(loop_requesting_ldD_id),
		.io_cmd_ready(_arb_io_in_2_ready),
		.io_cmd_valid(_ldD_io_cmd_valid),
		.io_cmd_bits_rs1(_ldD_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_ldD_io_cmd_bits_rs2),
		.io_idle(_ldD_io_idle),
		.io_rob_overloaded(ld_utilization[3]),
		.io_loop_id(_ldD_io_loop_id)
	);
	LoopMatmulExecute ex(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_ex_io_req_ready),
		.io_req_valid(ex_io_req_valid),
		.io_req_bits_max_j((loop_requesting_ex_id ? loops_1_max_j : loops_0_max_j)),
		.io_req_bits_max_k((loop_requesting_ex_id ? loops_1_max_k : loops_0_max_k)),
		.io_req_bits_max_i((loop_requesting_ex_id ? loops_1_max_i : loops_0_max_i)),
		.io_req_bits_pad_j((loop_requesting_ex_id ? loops_1_pad_j[6:0] : loops_0_pad_j[6:0])),
		.io_req_bits_pad_k((loop_requesting_ex_id ? loops_1_pad_k[6:0] : loops_0_pad_k[6:0])),
		.io_req_bits_pad_i((loop_requesting_ex_id ? loops_1_pad_i[6:0] : loops_0_pad_i[6:0])),
		.io_req_bits_a_tranpose((loop_requesting_ex_id ? loops_1_a_transpose : loops_0_a_transpose)),
		.io_req_bits_b_tranpose((loop_requesting_ex_id ? loops_1_b_transpose : loops_0_b_transpose)),
		.io_req_bits_accumulate((loop_requesting_ex_id ? loops_1_ex_accumulate : loops_0_ex_accumulate)),
		.io_req_bits_a_addr_start((_GEN_2 | (_GEN_3 == 2'h0) ? (loop_requesting_ex_id ? loops_1_a_addr_start : loops_0_a_addr_start) : {_GEN_3[0] - 1'h1, 12'h000})),
		.io_req_bits_b_addr_end((_GEN_2 | (_GEN_4 == 2'h0) ? (loop_requesting_ex_id ? loops_1_b_addr_end : loops_0_b_addr_end) : {_GEN_4, 12'h000})),
		.io_req_bits_c_addr_start(ex_c_addr_start),
		.io_req_bits_loop_id(loop_requesting_ex_id),
		.io_req_bits_skip(is_resadd),
		.io_cmd_ready(_arb_io_in_1_ready),
		.io_cmd_valid(_ex_io_cmd_valid),
		.io_cmd_bits_inst_funct(_ex_io_cmd_bits_inst_funct),
		.io_cmd_bits_rs1(_ex_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_ex_io_cmd_bits_rs2),
		.io_k(_ex_io_k),
		.io_j(_ex_io_j),
		.io_i(_ex_io_i),
		.io_ld_ka(_ldA_io_k),
		.io_ld_kb(_ldB_io_k),
		.io_ld_j(_ldB_io_j),
		.io_ld_i(_ldA_io_i),
		.io_lda_completed((_ldA_io_loop_id != _ex_io_loop_id) | _ldA_io_idle),
		.io_ldb_completed((_ldB_io_loop_id != _ex_io_loop_id) | _ldB_io_idle),
		.io_ldd_completed((_ldD_io_loop_id != _ex_io_loop_id) | _ldD_io_idle),
		.io_idle(_ex_io_idle),
		.io_rob_overloaded(ex_utilization[4]),
		.io_loop_id(_ex_io_loop_id)
	);
	LoopMatmulStC stC(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_stC_io_req_ready),
		.io_req_valid(stC_io_req_valid),
		.io_req_bits_max_k(stC_io_req_bits_max_k),
		.io_req_bits_max_j(stC_io_req_bits_max_j),
		.io_req_bits_max_i(stC_io_req_bits_max_i),
		.io_req_bits_pad_j(stC_io_req_bits_pad_j),
		.io_req_bits_pad_i(stC_io_req_bits_pad_i),
		.io_req_bits_dram_addr(stC_io_req_bits_dram_addr),
		.io_req_bits_dram_stride((loop_requesting_st_id ? loops_1_c_dram_stride : loops_0_c_dram_stride)),
		.io_req_bits_full_c(stC_io_req_bits_full_c),
		.io_req_bits_act(stC_io_req_bits_act),
		.io_req_bits_addr_start((is_resadd ? {loop_requesting_st_id, 8'h00} : st_c_addr_start)),
		.io_req_bits_loop_id(loop_requesting_st_id),
		.io_req_bits_is_resadd(is_resadd),
		.io_cmd_ready(_arb_io_in_0_ready),
		.io_cmd_valid(_stC_io_cmd_valid),
		.io_cmd_bits_inst_funct(_stC_io_cmd_bits_inst_funct),
		.io_cmd_bits_rs1(_stC_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_stC_io_cmd_bits_rs2),
		.io_ex_k((is_resadd ? 16'h0000 : _ex_io_k)),
		.io_ex_j((is_resadd ? _ldB_io_j : _ex_io_j)),
		.io_ex_i((is_resadd ? _ldB_io_k : _ex_io_i)),
		.io_ex_completed((is_resadd ? ((_ldA_io_loop_id != _stC_io_loop_id) | _ldA_io_idle) & ((_ldB_io_loop_id != _stC_io_loop_id) | _ldB_io_idle) : (_ex_io_loop_id != _stC_io_loop_id) | _ex_io_idle)),
		.io_idle(_stC_io_idle),
		.io_rob_overloaded(st_utilization[2]),
		.io_loop_id(_stC_io_loop_id)
	);
	LoopMatmulStCSpad stC_spad(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_req_ready(_stC_spad_io_req_ready),
		.io_req_valid(stC_spad_io_req_valid),
		.io_req_bits_max_k(stC_io_req_bits_max_k),
		.io_req_bits_max_j(stC_io_req_bits_max_j),
		.io_req_bits_max_i(stC_io_req_bits_max_i),
		.io_req_bits_pad_j(stC_io_req_bits_pad_j),
		.io_req_bits_pad_i(stC_io_req_bits_pad_i),
		.io_req_bits_dst_addr((loop_requesting_st_id ? loops_1_c_spad_addr[12:0] : loops_0_c_spad_addr[12:0])),
		.io_req_bits_src_addr(st_c_addr_start),
		.io_req_bits_full_c(stC_io_req_bits_full_c),
		.io_req_bits_act(stC_io_req_bits_act),
		.io_req_bits_loop_id(loop_requesting_st_id),
		.io_req_bits_is_resadd(is_resadd),
		.io_cmd_ready(_arb_io_in_4_ready),
		.io_cmd_valid(_stC_spad_io_cmd_valid),
		.io_cmd_bits_rs1(_stC_spad_io_cmd_bits_rs1),
		.io_cmd_bits_rs2(_stC_spad_io_cmd_bits_rs2),
		.io_ex_k(_ex_io_k),
		.io_ex_j(_ex_io_j),
		.io_ex_i(_ex_io_i),
		.io_ex_completed((_ex_io_loop_id != _stC_spad_io_loop_id) | _ex_io_idle),
		.io_idle(_stC_spad_io_idle),
		.io_rob_overloaded(st_utilization[2]),
		.io_loop_id(_stC_spad_io_loop_id)
	);
	Queue2_GemminiCmd_hr cmd_q(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_enq_ready(_hr_cmd_q_io_enq_ready),
		.io_enq_valid(io_in_valid & hr_phase),
		.io_enq_bits_cmd_inst_funct(io_in_bits_cmd_inst_funct),
		.io_enq_bits_cmd_inst_rs2(io_in_bits_cmd_inst_rs2),
		.io_enq_bits_cmd_inst_rs1(io_in_bits_cmd_inst_rs1),
		.io_enq_bits_cmd_inst_xd(io_in_bits_cmd_inst_xd),
		.io_enq_bits_cmd_inst_xs1(io_in_bits_cmd_inst_xs1),
		.io_enq_bits_cmd_inst_xs2(io_in_bits_cmd_inst_xs2),
		.io_enq_bits_cmd_inst_rd(io_in_bits_cmd_inst_rd),
		.io_enq_bits_cmd_inst_opcode(io_in_bits_cmd_inst_opcode),
		.io_enq_bits_cmd_rs1(io_in_bits_cmd_rs1),
		.io_enq_bits_cmd_rs2(io_in_bits_cmd_rs2),
		.io_enq_bits_cmd_status_debug(io_in_bits_cmd_status_debug),
		.io_enq_bits_cmd_status_cease(io_in_bits_cmd_status_cease),
		.io_enq_bits_cmd_status_wfi(io_in_bits_cmd_status_wfi),
		.io_enq_bits_cmd_status_isa(io_in_bits_cmd_status_isa),
		.io_enq_bits_cmd_status_dprv(io_in_bits_cmd_status_dprv),
		.io_enq_bits_cmd_status_dv(io_in_bits_cmd_status_dv),
		.io_enq_bits_cmd_status_prv(io_in_bits_cmd_status_prv),
		.io_enq_bits_cmd_status_v(io_in_bits_cmd_status_v),
		.io_enq_bits_cmd_status_sd(io_in_bits_cmd_status_sd),
		.io_enq_bits_cmd_status_zero2(io_in_bits_cmd_status_zero2),
		.io_enq_bits_cmd_status_mpv(io_in_bits_cmd_status_mpv),
		.io_enq_bits_cmd_status_gva(io_in_bits_cmd_status_gva),
		.io_enq_bits_cmd_status_mbe(io_in_bits_cmd_status_mbe),
		.io_enq_bits_cmd_status_sbe(io_in_bits_cmd_status_sbe),
		.io_enq_bits_cmd_status_sxl(io_in_bits_cmd_status_sxl),
		.io_enq_bits_cmd_status_uxl(io_in_bits_cmd_status_uxl),
		.io_enq_bits_cmd_status_sd_rv32(io_in_bits_cmd_status_sd_rv32),
		.io_enq_bits_cmd_status_zero1(io_in_bits_cmd_status_zero1),
		.io_enq_bits_cmd_status_tsr(io_in_bits_cmd_status_tsr),
		.io_enq_bits_cmd_status_tw(io_in_bits_cmd_status_tw),
		.io_enq_bits_cmd_status_tvm(io_in_bits_cmd_status_tvm),
		.io_enq_bits_cmd_status_mxr(io_in_bits_cmd_status_mxr),
		.io_enq_bits_cmd_status_sum(io_in_bits_cmd_status_sum),
		.io_enq_bits_cmd_status_mprv(io_in_bits_cmd_status_mprv),
		.io_enq_bits_cmd_status_xs(io_in_bits_cmd_status_xs),
		.io_enq_bits_cmd_status_fs(io_in_bits_cmd_status_fs),
		.io_enq_bits_cmd_status_mpp(io_in_bits_cmd_status_mpp),
		.io_enq_bits_cmd_status_vs(io_in_bits_cmd_status_vs),
		.io_enq_bits_cmd_status_spp(io_in_bits_cmd_status_spp),
		.io_enq_bits_cmd_status_mpie(io_in_bits_cmd_status_mpie),
		.io_enq_bits_cmd_status_ube(io_in_bits_cmd_status_ube),
		.io_enq_bits_cmd_status_spie(io_in_bits_cmd_status_spie),
		.io_enq_bits_cmd_status_upie(io_in_bits_cmd_status_upie),
		.io_enq_bits_cmd_status_mie(io_in_bits_cmd_status_mie),
		.io_enq_bits_cmd_status_hie(io_in_bits_cmd_status_hie),
		.io_enq_bits_cmd_status_sie(io_in_bits_cmd_status_sie),
		.io_enq_bits_cmd_status_uie(io_in_bits_cmd_status_uie),
		.io_enq_bits_rob_id_valid(1'h0),
		.io_enq_bits_rob_id_bits(6'h00),
		.io_enq_bits_from_matmul_fsm(io_in_bits_from_matmul_fsm),
		.io_enq_bits_from_conv_fsm(io_in_bits_from_conv_fsm),
		.io_deq_ready((is_loop_cmd ? ~_GEN : ~loop_configured & io_out_ready)),
		.io_deq_valid(_cmd_q_io_deq_valid),
		.io_deq_bits_cmd_inst_funct(_cmd_q_io_deq_bits_cmd_inst_funct),
		.io_deq_bits_cmd_inst_rs2(_cmd_q_io_deq_bits_cmd_inst_rs2),
		.io_deq_bits_cmd_inst_rs1(_cmd_q_io_deq_bits_cmd_inst_rs1),
		.io_deq_bits_cmd_inst_xd(_cmd_q_io_deq_bits_cmd_inst_xd),
		.io_deq_bits_cmd_inst_xs1(_cmd_q_io_deq_bits_cmd_inst_xs1),
		.io_deq_bits_cmd_inst_xs2(_cmd_q_io_deq_bits_cmd_inst_xs2),
		.io_deq_bits_cmd_inst_rd(_cmd_q_io_deq_bits_cmd_inst_rd),
		.io_deq_bits_cmd_inst_opcode(_cmd_q_io_deq_bits_cmd_inst_opcode),
		.io_deq_bits_cmd_rs1(_cmd_q_io_deq_bits_cmd_rs1),
		.io_deq_bits_cmd_rs2(_cmd_q_io_deq_bits_cmd_rs2),
		.io_deq_bits_cmd_status_debug(io_out_bits_cmd_status_debug),
		.io_deq_bits_cmd_status_cease(io_out_bits_cmd_status_cease),
		.io_deq_bits_cmd_status_wfi(io_out_bits_cmd_status_wfi),
		.io_deq_bits_cmd_status_isa(io_out_bits_cmd_status_isa),
		.io_deq_bits_cmd_status_dprv(io_out_bits_cmd_status_dprv),
		.io_deq_bits_cmd_status_dv(io_out_bits_cmd_status_dv),
		.io_deq_bits_cmd_status_prv(io_out_bits_cmd_status_prv),
		.io_deq_bits_cmd_status_v(io_out_bits_cmd_status_v),
		.io_deq_bits_cmd_status_sd(io_out_bits_cmd_status_sd),
		.io_deq_bits_cmd_status_zero2(io_out_bits_cmd_status_zero2),
		.io_deq_bits_cmd_status_mpv(io_out_bits_cmd_status_mpv),
		.io_deq_bits_cmd_status_gva(io_out_bits_cmd_status_gva),
		.io_deq_bits_cmd_status_mbe(io_out_bits_cmd_status_mbe),
		.io_deq_bits_cmd_status_sbe(io_out_bits_cmd_status_sbe),
		.io_deq_bits_cmd_status_sxl(io_out_bits_cmd_status_sxl),
		.io_deq_bits_cmd_status_uxl(io_out_bits_cmd_status_uxl),
		.io_deq_bits_cmd_status_sd_rv32(io_out_bits_cmd_status_sd_rv32),
		.io_deq_bits_cmd_status_zero1(io_out_bits_cmd_status_zero1),
		.io_deq_bits_cmd_status_tsr(io_out_bits_cmd_status_tsr),
		.io_deq_bits_cmd_status_tw(io_out_bits_cmd_status_tw),
		.io_deq_bits_cmd_status_tvm(io_out_bits_cmd_status_tvm),
		.io_deq_bits_cmd_status_mxr(io_out_bits_cmd_status_mxr),
		.io_deq_bits_cmd_status_sum(io_out_bits_cmd_status_sum),
		.io_deq_bits_cmd_status_mprv(io_out_bits_cmd_status_mprv),
		.io_deq_bits_cmd_status_xs(io_out_bits_cmd_status_xs),
		.io_deq_bits_cmd_status_fs(io_out_bits_cmd_status_fs),
		.io_deq_bits_cmd_status_mpp(io_out_bits_cmd_status_mpp),
		.io_deq_bits_cmd_status_vs(io_out_bits_cmd_status_vs),
		.io_deq_bits_cmd_status_spp(io_out_bits_cmd_status_spp),
		.io_deq_bits_cmd_status_mpie(io_out_bits_cmd_status_mpie),
		.io_deq_bits_cmd_status_ube(io_out_bits_cmd_status_ube),
		.io_deq_bits_cmd_status_spie(io_out_bits_cmd_status_spie),
		.io_deq_bits_cmd_status_upie(io_out_bits_cmd_status_upie),
		.io_deq_bits_cmd_status_mie(io_out_bits_cmd_status_mie),
		.io_deq_bits_cmd_status_hie(io_out_bits_cmd_status_hie),
		.io_deq_bits_cmd_status_sie(io_out_bits_cmd_status_sie),
		.io_deq_bits_cmd_status_uie(io_out_bits_cmd_status_uie),
		.io_deq_bits_rob_id_valid(),
		.io_deq_bits_rob_id_bits(),
		.io_deq_bits_from_matmul_fsm(_cmd_q_io_deq_bits_from_matmul_fsm),
		.io_deq_bits_from_conv_fsm(_cmd_q_io_deq_bits_from_conv_fsm)
	);
	WeightedArbiter ldab_arb(
		.clock(clock),
		.ce(hr_en),
		.reset(reset),
		.io_inA_ready(_ldab_arb_io_inA_ready),
		.io_inA_valid(_ldA_io_cmd_valid),
		.io_inA_bits_rs1(_ldA_io_cmd_bits_rs1),
		.io_inA_bits_rs2(_ldA_io_cmd_bits_rs2),
		.io_inB_ready(_ldab_arb_io_inB_ready),
		.io_inB_valid(_ldB_io_cmd_valid),
		.io_inB_bits_rs1(_ldB_io_cmd_bits_rs1),
		.io_inB_bits_rs2(_ldB_io_cmd_bits_rs2),
		.io_forceA((is_resadd ? (_ldA_io_loop_id == _ldB_io_loop_id) & ~_ldA_io_idle : _forceB_T & (_ldA_io_loop_id == head_loop_id))),
		.io_forceB((is_resadd & _ldA_io_idle) | (_forceB_T & (_ldB_io_loop_id == head_loop_id))),
		.io_out_ready(_arb_io_in_3_ready),
		.io_out_valid(_ldab_arb_io_out_valid),
		.io_out_bits_inst_funct(_ldab_arb_io_out_bits_inst_funct),
		.io_out_bits_rs1(_ldab_arb_io_out_bits_rs1),
		.io_out_bits_rs2(_ldab_arb_io_out_bits_rs2),
		.io_inA_idle(_ldA_io_idle),
		.io_inB_idle(_ldB_io_idle),
		.io_inA_k(_ldA_io_k),
		.io_inB_k(_ldB_io_k),
		.io_inB_j(_ldB_io_j)
	);
	Arbiter5_RoCCCommand arb(
		.io_in_0_ready(_arb_io_in_0_ready),
		.io_in_0_valid(_stC_io_cmd_valid),
		.io_in_0_bits_inst_funct(_stC_io_cmd_bits_inst_funct),
		.io_in_0_bits_rs1(_stC_io_cmd_bits_rs1),
		.io_in_0_bits_rs2(_stC_io_cmd_bits_rs2),
		.io_in_1_ready(_arb_io_in_1_ready),
		.io_in_1_valid(_ex_io_cmd_valid),
		.io_in_1_bits_inst_funct(_ex_io_cmd_bits_inst_funct),
		.io_in_1_bits_rs1(_ex_io_cmd_bits_rs1),
		.io_in_1_bits_rs2(_ex_io_cmd_bits_rs2),
		.io_in_2_ready(_arb_io_in_2_ready),
		.io_in_2_valid(_ldD_io_cmd_valid),
		.io_in_2_bits_inst_funct(7'h0e),
		.io_in_2_bits_rs1(_ldD_io_cmd_bits_rs1),
		.io_in_2_bits_rs2(_ldD_io_cmd_bits_rs2),
		.io_in_3_ready(_arb_io_in_3_ready),
		.io_in_3_valid(_ldab_arb_io_out_valid),
		.io_in_3_bits_inst_funct(_ldab_arb_io_out_bits_inst_funct),
		.io_in_3_bits_rs1(_ldab_arb_io_out_bits_rs1),
		.io_in_3_bits_rs2(_ldab_arb_io_out_bits_rs2),
		.io_in_4_ready(_arb_io_in_4_ready),
		.io_in_4_valid(_stC_spad_io_cmd_valid),
		.io_in_4_bits_inst_funct(7'h17),
		.io_in_4_bits_rs1(_stC_spad_io_cmd_bits_rs1),
		.io_in_4_bits_rs2(_stC_spad_io_cmd_bits_rs2),
		.io_out_ready(io_out_ready),
		.io_out_valid(_arb_io_out_valid),
		.io_out_bits_inst_funct(_arb_io_out_bits_inst_funct),
		.io_out_bits_rs1(_arb_io_out_bits_rs1),
		.io_out_bits_rs2(_arb_io_out_bits_rs2)
	);
	assign io_out_valid = hr_phase & (loop_configured ? _arb_io_out_valid : (_cmd_q_io_deq_valid & ~is_loop_config_cmd) & (_cmd_q_io_deq_bits_cmd_inst_funct != 7'h08));
	assign io_out_bits_cmd_inst_funct = (loop_configured ? _arb_io_out_bits_inst_funct : _cmd_q_io_deq_bits_cmd_inst_funct);
	assign io_out_bits_cmd_inst_rs2 = (loop_configured ? 5'h00 : _cmd_q_io_deq_bits_cmd_inst_rs2);
	assign io_out_bits_cmd_inst_rs1 = (loop_configured ? 5'h00 : _cmd_q_io_deq_bits_cmd_inst_rs1);
	assign io_out_bits_cmd_inst_xd = ~loop_configured & _cmd_q_io_deq_bits_cmd_inst_xd;
	assign io_out_bits_cmd_inst_xs1 = ~loop_configured & _cmd_q_io_deq_bits_cmd_inst_xs1;
	assign io_out_bits_cmd_inst_xs2 = ~loop_configured & _cmd_q_io_deq_bits_cmd_inst_xs2;
	assign io_out_bits_cmd_inst_rd = (loop_configured ? 5'h00 : _cmd_q_io_deq_bits_cmd_inst_rd);
	assign io_out_bits_cmd_inst_opcode = (loop_configured ? 7'h00 : _cmd_q_io_deq_bits_cmd_inst_opcode);
	assign io_out_bits_cmd_rs1 = (loop_configured ? _arb_io_out_bits_rs1 : _cmd_q_io_deq_bits_cmd_rs1);
	assign io_out_bits_cmd_rs2 = (loop_configured ? _arb_io_out_bits_rs2 : _cmd_q_io_deq_bits_cmd_rs2);
	assign io_out_bits_from_matmul_fsm = loop_configured | _cmd_q_io_deq_bits_from_matmul_fsm;
	assign io_out_bits_from_conv_fsm = ~loop_configured & _cmd_q_io_deq_bits_from_conv_fsm;
	assign io_in_ready = _hr_cmd_q_io_enq_ready & hr_phase;
	assign io_busy = _cmd_q_io_deq_valid | loop_configured;
endmodule
module LoopMatmulExecute (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_j,
	io_req_bits_max_k,
	io_req_bits_max_i,
	io_req_bits_pad_j,
	io_req_bits_pad_k,
	io_req_bits_pad_i,
	io_req_bits_a_tranpose,
	io_req_bits_b_tranpose,
	io_req_bits_accumulate,
	io_req_bits_a_addr_start,
	io_req_bits_b_addr_end,
	io_req_bits_c_addr_start,
	io_req_bits_loop_id,
	io_req_bits_skip,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_inst_funct,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_k,
	io_j,
	io_i,
	io_ld_ka,
	io_ld_kb,
	io_ld_j,
	io_ld_i,
	io_lda_completed,
	io_ldb_completed,
	io_ldd_completed,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_j;
	input [15:0] io_req_bits_max_k;
	input [15:0] io_req_bits_max_i;
	input [6:0] io_req_bits_pad_j;
	input [6:0] io_req_bits_pad_k;
	input [6:0] io_req_bits_pad_i;
	input io_req_bits_a_tranpose;
	input io_req_bits_b_tranpose;
	input io_req_bits_accumulate;
	input [12:0] io_req_bits_a_addr_start;
	input [13:0] io_req_bits_b_addr_end;
	input [8:0] io_req_bits_c_addr_start;
	input io_req_bits_loop_id;
	input io_req_bits_skip;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [6:0] io_cmd_bits_inst_funct;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	output wire [15:0] io_k;
	output wire [15:0] io_j;
	output wire [15:0] io_i;
	input [15:0] io_ld_ka;
	input [15:0] io_ld_kb;
	input [15:0] io_ld_j;
	input [15:0] io_ld_i;
	input io_lda_completed;
	input io_ldb_completed;
	input io_ldd_completed;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	reg [1:0] state;
	reg [15:0] req_max_j;
	reg [15:0] req_max_k;
	reg [15:0] req_max_i;
	reg [6:0] req_pad_j;
	reg [6:0] req_pad_k;
	reg [6:0] req_pad_i;
	reg req_a_tranpose;
	reg req_b_tranpose;
	reg req_accumulate;
	reg [12:0] req_a_addr_start;
	reg [13:0] req_b_addr_end;
	reg [8:0] req_c_addr_start;
	reg req_loop_id;
	reg req_skip;
	wire [21:0] _GEN = {6'h00, req_max_j};
	reg [15:0] k;
	reg [15:0] j;
	reg [15:0] i;
	wire [28:0] _a_addr_T_4 = {16'h0000, req_a_addr_start} + {({6'h00, (req_a_tranpose ? k : i)} * {6'h00, (req_a_tranpose ? req_max_i : req_max_k)}) + {6'h00, (req_a_tranpose ? i : k)}, 7'h00};
	wire [28:0] _b_addr_T_4 = ({15'h0000, req_b_addr_end} - {{6'h00, req_max_k} * _GEN, 7'h00}) + {({6'h00, (req_b_tranpose ? j : k)} * {6'h00, (req_b_tranpose ? req_max_k : req_max_j)}) + {6'h00, (req_b_tranpose ? k : j)}, 7'h00};
	wire [28:0] _c_addr_T_4 = {20'h00000, req_c_addr_start} + {({6'h00, i} * _GEN) + {6'h00, j}, 7'h00};
	wire [15:0] _next_k_max_T = req_max_k - 16'h0001;
	wire [15:0] _next_i_max_T = req_max_i - 16'h0001;
	wire [15:0] _next_j_max_T = req_max_j - 16'h0001;
	wire io_idle_0 = state == 2'h0;
	wire _ldb_ahead_T_2 = io_ld_ka == k;
	wire io_cmd_valid_0 = ((((|state & ~io_rob_overloaded) & ((io_lda_completed | (io_ld_ka > k)) | (_ldb_ahead_T_2 & (io_ld_i > i)))) & ((io_ldb_completed | (io_ld_kb > k)) | (_ldb_ahead_T_2 & (io_ld_j > j)))) & io_ldd_completed) & ~req_skip;
	wire _io_cmd_bits_T = state == 2'h1;
	wire _GEN_0 = io_cmd_ready & io_cmd_valid_0;
	wire [16:0] _next_i_T_3 = {1'h0, i} + 17'h00001;
	wire [15:0] next_i = (_next_i_T_3 > {1'h0, _next_i_max_T} ? 16'h0000 : _next_i_T_3[15:0]);
	wire [16:0] _next_j_T_4 = {1'h0, j} + 17'h00001;
	wire [15:0] _next_j_T_6 = (_next_j_T_4 > {1'h0, _next_j_max_T} ? 16'h0000 : _next_j_T_4[15:0]);
	wire _state_T_1 = (|next_i ? j : _next_j_T_6) == 16'h0000;
	wire _next_k_T_2 = _state_T_1 & ~(|next_i);
	wire [16:0] _next_k_T_6 = {1'h0, k} + 17'h00001;
	wire [15:0] _next_k_T_8 = (_next_k_T_6 > {1'h0, _next_k_max_T} ? 16'h0000 : _next_k_T_6[15:0]);
	wire _GEN_1 = io_idle_0 & io_req_valid;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 2'h0;
			else if (_GEN_1)
				state <= 2'h1;
			else if (req_skip)
				state <= 2'h0;
			else if (_GEN_0)
				state <= (_io_cmd_bits_T ? 2'h2 : {1'h0, ~((((_next_k_T_2 ? _next_k_T_8 : k) == 16'h0000) & _state_T_1) & ~(|next_i))});
			if (_GEN_1) begin
				req_max_j <= io_req_bits_max_j;
				req_max_k <= io_req_bits_max_k;
				req_max_i <= io_req_bits_max_i;
				req_pad_j <= io_req_bits_pad_j;
				req_pad_k <= io_req_bits_pad_k;
				req_pad_i <= io_req_bits_pad_i;
				req_a_tranpose <= io_req_bits_a_tranpose;
				req_b_tranpose <= io_req_bits_b_tranpose;
				req_accumulate <= io_req_bits_accumulate;
				req_a_addr_start <= io_req_bits_a_addr_start;
				req_b_addr_end <= io_req_bits_b_addr_end;
				req_c_addr_start <= io_req_bits_c_addr_start;
				req_loop_id <= io_req_bits_loop_id;
				req_skip <= io_req_bits_skip;
				k <= 16'h0000;
				j <= 16'h0000;
				i <= 16'h0000;
			end
			else begin
				if (((req_skip | ~_GEN_0) | _io_cmd_bits_T) | ~_next_k_T_2)
					;
				else
					k <= _next_k_T_8;
				if ((req_skip | ~_GEN_0) | (|{_io_cmd_bits_T, next_i}))
					;
				else
					j <= _next_j_T_6;
				if ((req_skip | ~_GEN_0) | _io_cmd_bits_T)
					;
				else
					i <= next_i;
			end
		end
	assign io_req_ready = io_idle_0;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_inst_funct = (_io_cmd_bits_T ? 7'h06 : {6'h02, |i});
	assign io_cmd_bits_rs1 = {8'h00, (_io_cmd_bits_T ? {8'h80 - {1'h0, (k == _next_k_max_T ? req_pad_k : 7'h00)}, 8'h00, 8'h80 - {1'h0, (j == _next_j_max_T ? req_pad_j : 7'h00)}, {3 {|i}}, (|i ? 3'h0 : _b_addr_T_4[28:26]), 12'h000, |i | _b_addr_T_4[13], (|i ? 13'h1fff : _b_addr_T_4[12:0])} : {8'h80 - {1'h0, (i == _next_i_max_T ? req_pad_i : 7'h00)}, 8'h00, 8'h80 - {1'h0, (k == _next_k_max_T ? req_pad_k : 7'h00)}, 3'h0, _a_addr_T_4[28:26], 12'h000, _a_addr_T_4[13:0]})};
	assign io_cmd_bits_rs2 = (_io_cmd_bits_T ? {8'h00, 8'h80 - {1'h0, (i == _next_i_max_T ? req_pad_i : 7'h00)}, 8'h00, 8'h80 - {1'h0, (j == _next_j_max_T ? req_pad_j : 7'h00)}, 1'h1, |{req_accumulate, k}, 1'h0, _c_addr_T_4[28:26], 12'h000, _c_addr_T_4[13:0]} : 64'h00800080e0003fff);
	assign io_k = k;
	assign io_j = j;
	assign io_i = i;
	assign io_idle = io_idle_0;
	assign io_loop_id = req_loop_id;
endmodule
module LoopMatmulLdA (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_i,
	io_req_bits_max_k,
	io_req_bits_pad_i,
	io_req_bits_pad_k,
	io_req_bits_dram_addr,
	io_req_bits_dram_stride,
	io_req_bits_transpose,
	io_req_bits_addr_start,
	io_req_bits_loop_id,
	io_req_bits_is_resadd,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_i,
	io_k,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_i;
	input [15:0] io_req_bits_max_k;
	input [6:0] io_req_bits_pad_i;
	input [6:0] io_req_bits_pad_k;
	input [39:0] io_req_bits_dram_addr;
	input [39:0] io_req_bits_dram_stride;
	input io_req_bits_transpose;
	input [12:0] io_req_bits_addr_start;
	input io_req_bits_loop_id;
	input io_req_bits_is_resadd;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	output wire [15:0] io_i;
	output wire [15:0] io_k;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	wire [12:0] mvin_cmd_rs2_local_addr_data;
	wire mvin_cmd_rs2_local_addr_garbage_bit;
	wire [2:0] mvin_cmd_rs2_local_addr_norm_cmd;
	reg state;
	reg [15:0] req_max_i;
	reg [15:0] req_max_k;
	reg [6:0] req_pad_i;
	reg [6:0] req_pad_k;
	reg [39:0] req_dram_addr;
	reg [39:0] req_dram_stride;
	reg req_transpose;
	reg [12:0] req_addr_start;
	reg req_loop_id;
	reg req_is_resadd;
	reg [15:0] i;
	reg [15:0] k;
	wire [15:0] row_iterator = (req_transpose ? k : i);
	wire [15:0] col_iterator = (req_transpose ? i : k);
	wire [15:0] max_col_dim = (req_transpose ? req_max_i : req_max_k);
	wire _max_blocks_T = max_col_dim < 16'h0002;
	wire [15:0] max_blocks = (_max_blocks_T ? max_col_dim : 16'h0001);
	wire [28:0] _sp_addr_T_4 = {16'h0000, req_addr_start} + {({6'h00, row_iterator} * {6'h00, max_col_dim}) + {6'h00, col_iterator}, 7'h00};
	wire [15:0] blocks = ((col_iterator + max_blocks) <= max_col_dim ? max_blocks : max_col_dim - col_iterator);
	assign mvin_cmd_rs2_local_addr_norm_cmd = (req_is_resadd ? _sp_addr_T_4[28:26] : _sp_addr_T_4[28:26]);
	assign mvin_cmd_rs2_local_addr_garbage_bit = (req_is_resadd ? _sp_addr_T_4[13] : _sp_addr_T_4[13]);
	assign mvin_cmd_rs2_local_addr_data = (req_is_resadd ? _sp_addr_T_4[12:0] : _sp_addr_T_4[12:0]);
	wire io_cmd_valid_0 = (state & ~io_rob_overloaded) & |req_dram_addr;
	wire _GEN = req_dram_addr == 40'h0000000000;
	wire _GEN_0 = io_cmd_ready & io_cmd_valid_0;
	wire [16:0] _next_i_T_3 = {1'h0, i} + {1'h0, (req_transpose & _max_blocks_T ? req_max_i : 16'h0001)};
	wire [15:0] next_i = (_next_i_T_3 > {1'h0, req_max_i - 16'h0001} ? 16'h0000 : _next_i_T_3[15:0]);
	wire [16:0] _next_k_T_4 = {1'h0, k} + {1'h0, (req_transpose | ~_max_blocks_T ? 16'h0001 : req_max_k)};
	wire [15:0] _next_k_T_6 = (_next_k_T_4 > {1'h0, req_max_k - 16'h0001} ? 16'h0000 : _next_k_T_4[15:0]);
	wire _GEN_1 = ~state & io_req_valid;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 1'h0;
			else
				state <= _GEN_1 | (~(_GEN | ((_GEN_0 & ~(|next_i)) & ((|next_i ? k : _next_k_T_6) == 16'h0000))) & state);
			if (_GEN_1) begin
				req_max_i <= io_req_bits_max_i;
				req_max_k <= io_req_bits_max_k;
				req_pad_i <= io_req_bits_pad_i;
				req_pad_k <= io_req_bits_pad_k;
				req_dram_addr <= io_req_bits_dram_addr;
				req_dram_stride <= io_req_bits_dram_stride;
				req_transpose <= io_req_bits_transpose;
				req_addr_start <= io_req_bits_addr_start;
				req_loop_id <= io_req_bits_loop_id;
				req_is_resadd <= io_req_bits_is_resadd;
				i <= 16'h0000;
				k <= 16'h0000;
			end
			else begin
				if (_GEN | ~_GEN_0)
					;
				else
					i <= next_i;
				if ((_GEN | ~_GEN_0) | (|next_i))
					;
				else
					k <= _next_k_T_6;
			end
		end
	assign io_req_ready = ~state;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_rs1 = {23'h000000, {9'h000, ({9'h000, row_iterator} * req_dram_stride[24:0]) + {9'h000, col_iterator}, 7'h00} + {1'h0, req_dram_addr}};
	assign io_cmd_bits_rs2 = {8'h00, 8'h80 - {1'h0, (row_iterator == ((req_transpose ? req_max_k : req_max_i) - 16'h0001) ? (req_transpose ? req_pad_k : req_pad_i) : 7'h00)}, 8'h00, {blocks[0], 7'h00} - {1'h0, ((col_iterator + blocks) >= max_col_dim ? (req_transpose ? req_pad_i : req_pad_k) : 7'h00)}, req_is_resadd, 2'h0, mvin_cmd_rs2_local_addr_norm_cmd, 12'h000, mvin_cmd_rs2_local_addr_garbage_bit, mvin_cmd_rs2_local_addr_data};
	assign io_i = i;
	assign io_k = k;
	assign io_idle = ~state;
	assign io_loop_id = req_loop_id;
endmodule
module LoopMatmulLdB (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_k,
	io_req_bits_max_j,
	io_req_bits_pad_k,
	io_req_bits_pad_j,
	io_req_bits_dram_addr,
	io_req_bits_dram_stride,
	io_req_bits_transpose,
	io_req_bits_addr_end,
	io_req_bits_loop_id,
	io_req_bits_is_resadd,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_k,
	io_j,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_k;
	input [15:0] io_req_bits_max_j;
	input [6:0] io_req_bits_pad_k;
	input [6:0] io_req_bits_pad_j;
	input [39:0] io_req_bits_dram_addr;
	input [39:0] io_req_bits_dram_stride;
	input io_req_bits_transpose;
	input [13:0] io_req_bits_addr_end;
	input io_req_bits_loop_id;
	input io_req_bits_is_resadd;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	output wire [15:0] io_k;
	output wire [15:0] io_j;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	wire [12:0] mvin_cmd_rs2_local_addr_data;
	wire mvin_cmd_rs2_local_addr_garbage_bit;
	wire [2:0] mvin_cmd_rs2_local_addr_norm_cmd;
	reg state;
	reg [15:0] req_max_k;
	reg [15:0] req_max_j;
	reg [6:0] req_pad_k;
	reg [6:0] req_pad_j;
	reg [39:0] req_dram_addr;
	reg [39:0] req_dram_stride;
	reg req_transpose;
	reg [13:0] req_addr_end;
	reg req_loop_id;
	reg req_is_resadd;
	reg [15:0] k;
	reg [15:0] j;
	wire [15:0] row_iterator = (req_transpose ? j : k);
	wire [15:0] col_iterator = (req_transpose ? k : j);
	wire [15:0] max_row_iterator = (req_transpose ? req_max_j : req_max_k);
	wire [15:0] max_col_dim = (req_transpose ? req_max_k : req_max_j);
	wire _max_blocks_T = max_col_dim < 16'h0002;
	wire [15:0] max_blocks = (_max_blocks_T ? max_col_dim : 16'h0001);
	wire [28:0] _GEN = {15'h0000, req_addr_end};
	wire [28:0] _sp_addr_T_4 = (req_is_resadd ? _GEN : _GEN - {{6'h00, req_max_k} * {6'h00, req_max_j}, 7'h00}) + {({6'h00, row_iterator} * {6'h00, max_col_dim}) + {6'h00, col_iterator}, 7'h00};
	wire [15:0] blocks = ((col_iterator + max_blocks) <= max_col_dim ? max_blocks : max_col_dim - col_iterator);
	assign mvin_cmd_rs2_local_addr_norm_cmd = (req_is_resadd ? _sp_addr_T_4[28:26] : _sp_addr_T_4[28:26]);
	assign mvin_cmd_rs2_local_addr_garbage_bit = (req_is_resadd ? _sp_addr_T_4[13] : _sp_addr_T_4[13]);
	assign mvin_cmd_rs2_local_addr_data = (req_is_resadd ? _sp_addr_T_4[12:0] : _sp_addr_T_4[12:0]);
	wire io_cmd_valid_0 = (state & ~io_rob_overloaded) & |req_dram_addr;
	wire _GEN_0 = req_dram_addr == 40'h0000000000;
	wire _GEN_1 = io_cmd_ready & io_cmd_valid_0;
	wire [16:0] _next_j_T_3 = {1'h0, j} + {1'h0, (req_transpose | ~_max_blocks_T ? 16'h0001 : req_max_j)};
	wire [15:0] next_j = (_next_j_T_3 > {1'h0, req_max_j - 16'h0001} ? 16'h0000 : _next_j_T_3[15:0]);
	wire [16:0] _next_k_T_4 = {1'h0, k} + {1'h0, (req_transpose & _max_blocks_T ? req_max_k : 16'h0001)};
	wire [15:0] _next_k_T_6 = (_next_k_T_4 > {1'h0, req_max_k - 16'h0001} ? 16'h0000 : _next_k_T_4[15:0]);
	wire _GEN_2 = ~state & io_req_valid;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 1'h0;
			else
				state <= _GEN_2 | (~(_GEN_0 | ((_GEN_1 & ~(|next_j)) & ((|next_j ? k : _next_k_T_6) == 16'h0000))) & state);
			if (_GEN_2) begin
				req_max_k <= io_req_bits_max_k;
				req_max_j <= io_req_bits_max_j;
				req_pad_k <= io_req_bits_pad_k;
				req_pad_j <= io_req_bits_pad_j;
				req_dram_addr <= io_req_bits_dram_addr;
				req_dram_stride <= io_req_bits_dram_stride;
				req_transpose <= io_req_bits_transpose;
				req_addr_end <= io_req_bits_addr_end;
				req_loop_id <= io_req_bits_loop_id;
				req_is_resadd <= io_req_bits_is_resadd;
				k <= 16'h0000;
				j <= 16'h0000;
			end
			else begin
				if ((_GEN_0 | ~_GEN_1) | (|next_j))
					;
				else
					k <= _next_k_T_6;
				if (_GEN_0 | ~_GEN_1)
					;
				else
					j <= next_j;
			end
		end
	assign io_req_ready = ~state;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_rs1 = {23'h000000, {9'h000, ({9'h000, row_iterator} * req_dram_stride[24:0]) + {9'h000, col_iterator}, 7'h00} + {1'h0, req_dram_addr}};
	assign io_cmd_bits_rs2 = {8'h00, 8'h80 - {1'h0, (max_row_iterator == (max_row_iterator - 16'h0001) ? (req_transpose ? req_pad_j : req_pad_k) : 7'h00)}, 8'h00, {blocks[0], 7'h00} - {1'h0, ((col_iterator + blocks) >= max_col_dim ? (req_transpose ? req_pad_k : req_pad_j) : 7'h00)}, {2 {req_is_resadd}}, 1'h0, mvin_cmd_rs2_local_addr_norm_cmd, 12'h000, mvin_cmd_rs2_local_addr_garbage_bit, mvin_cmd_rs2_local_addr_data};
	assign io_k = k;
	assign io_j = j;
	assign io_idle = ~state;
	assign io_loop_id = req_loop_id;
endmodule
module LoopMatmulLdD (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_j,
	io_req_bits_max_i,
	io_req_bits_pad_j,
	io_req_bits_pad_i,
	io_req_bits_dram_addr,
	io_req_bits_dram_stride,
	io_req_bits_low_d,
	io_req_bits_addr_start,
	io_req_bits_loop_id,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_j;
	input [15:0] io_req_bits_max_i;
	input [6:0] io_req_bits_pad_j;
	input [6:0] io_req_bits_pad_i;
	input [39:0] io_req_bits_dram_addr;
	input [39:0] io_req_bits_dram_stride;
	input io_req_bits_low_d;
	input [8:0] io_req_bits_addr_start;
	input io_req_bits_loop_id;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	reg state;
	reg [15:0] req_max_j;
	reg [15:0] req_max_i;
	reg [6:0] req_pad_j;
	reg [6:0] req_pad_i;
	reg [39:0] req_dram_addr;
	reg [39:0] req_dram_stride;
	reg req_low_d;
	reg [8:0] req_addr_start;
	reg req_loop_id;
	wire [15:0] max_blocks = (req_max_j < 16'h0002 ? req_max_j : 16'h0001);
	reg [15:0] j;
	reg [15:0] i;
	wire [24:0] _dram_offset_T_5 = {9'h000, i} * req_dram_stride[24:0];
	wire [28:0] _sp_addr_T_4 = {20'h00000, req_addr_start} + {({6'h00, i} * {6'h00, req_max_j}) + {6'h00, j}, 7'h00};
	wire [16:0] _next_j_T_4 = {1'h0, j} + {1'h0, max_blocks};
	wire [15:0] blocks = (_next_j_T_4[15:0] <= req_max_j ? max_blocks : req_max_j - j);
	wire [15:0] _next_i_max_T = req_max_i - 16'h0001;
	wire io_cmd_valid_0 = (state & ~io_rob_overloaded) & |req_dram_addr;
	wire _GEN = req_dram_addr == 40'h0000000000;
	wire _GEN_0 = io_cmd_ready & io_cmd_valid_0;
	wire [16:0] _next_i_T_3 = {1'h0, i} + 17'h00001;
	wire [15:0] next_i = (_next_i_T_3 > {1'h0, _next_i_max_T} ? 16'h0000 : _next_i_T_3[15:0]);
	wire [15:0] _next_j_T_6 = (_next_j_T_4 > {1'h0, req_max_j - 16'h0001} ? 16'h0000 : _next_j_T_4[15:0]);
	wire _GEN_1 = ~state & io_req_valid;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 1'h0;
			else
				state <= _GEN_1 | (~(_GEN | ((_GEN_0 & ~(|next_i)) & ((|next_i ? j : _next_j_T_6) == 16'h0000))) & state);
			if (_GEN_1) begin
				req_max_j <= io_req_bits_max_j;
				req_max_i <= io_req_bits_max_i;
				req_pad_j <= io_req_bits_pad_j;
				req_pad_i <= io_req_bits_pad_i;
				req_dram_addr <= io_req_bits_dram_addr;
				req_dram_stride <= io_req_bits_dram_stride;
				req_low_d <= io_req_bits_low_d;
				req_addr_start <= io_req_bits_addr_start;
				req_loop_id <= io_req_bits_loop_id;
				j <= 16'h0000;
				i <= 16'h0000;
			end
			else begin
				if ((_GEN | ~_GEN_0) | (|next_i))
					;
				else
					j <= _next_j_T_6;
				if (_GEN | ~_GEN_0)
					;
				else
					i <= next_i;
			end
		end
	assign io_req_ready = ~state;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_rs1 = {23'h000000, {9'h000, (req_low_d ? {_dram_offset_T_5 + {9'h000, j}, 7'h00} : {_dram_offset_T_5[23:0] + {8'h00, j}, 8'h00})} + {1'h0, req_dram_addr}};
	assign io_cmd_bits_rs2 = {8'h00, 8'h80 - {1'h0, (i == _next_i_max_T ? req_pad_i : 7'h00)}, 8'h00, {blocks[0], 7'h00} - {1'h0, ((j + blocks) >= req_max_j ? req_pad_j : 7'h00)}, 3'h4, _sp_addr_T_4[28:26], 12'h000, _sp_addr_T_4[13:0]};
	assign io_idle = ~state;
	assign io_loop_id = req_loop_id;
endmodule
module LoopMatmulStC (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_k,
	io_req_bits_max_j,
	io_req_bits_max_i,
	io_req_bits_pad_j,
	io_req_bits_pad_i,
	io_req_bits_dram_addr,
	io_req_bits_dram_stride,
	io_req_bits_full_c,
	io_req_bits_act,
	io_req_bits_addr_start,
	io_req_bits_loop_id,
	io_req_bits_is_resadd,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_inst_funct,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_ex_k,
	io_ex_j,
	io_ex_i,
	io_ex_completed,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_k;
	input [15:0] io_req_bits_max_j;
	input [15:0] io_req_bits_max_i;
	input [6:0] io_req_bits_pad_j;
	input [6:0] io_req_bits_pad_i;
	input [39:0] io_req_bits_dram_addr;
	input [39:0] io_req_bits_dram_stride;
	input io_req_bits_full_c;
	input [2:0] io_req_bits_act;
	input [8:0] io_req_bits_addr_start;
	input io_req_bits_loop_id;
	input io_req_bits_is_resadd;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [6:0] io_cmd_bits_inst_funct;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	input [15:0] io_ex_k;
	input [15:0] io_ex_j;
	input [15:0] io_ex_i;
	input io_ex_completed;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	wire [11:0] _GEN = 12'ha35;
	wire [11:0] _GEN_0 = 12'h219;
	wire [11:0] _GEN_1 = 12'ha3d;
	wire [11:0] _GEN_2 = 12'h422;
	reg [1:0] state;
	reg [15:0] req_max_k;
	reg [15:0] req_max_j;
	reg [15:0] req_max_i;
	reg [6:0] req_pad_j;
	reg [6:0] req_pad_i;
	reg [39:0] req_dram_addr;
	reg [39:0] req_dram_stride;
	reg req_full_c;
	reg [2:0] req_act;
	reg [8:0] req_addr_start;
	reg req_loop_id;
	reg req_is_resadd;
	wire [15:0] max_blocks = (req_full_c | (|req_max_j[15:1]) ? 16'h0001 : req_max_j);
	reg [15:0] j;
	reg [15:0] i;
	wire [24:0] _ln_dram_offset_T = {9'h000, i} * req_dram_stride[24:0];
	wire [24:0] _GEN_3 = {9'h000, j};
	wire [40:0] _GEN_4 = {1'h0, req_dram_addr};
	wire [21:0] _ln_sp_addr_T = {6'h00, i} * {6'h00, req_max_j};
	wire [28:0] _sp_addr_T_4 = {20'h00000, req_addr_start} + {_ln_sp_addr_T + {6'h00, j}, 7'h00};
	wire [16:0] _next_j_T_10 = {1'h0, j} + {1'h0, max_blocks};
	wire [15:0] blocks = (_next_j_T_10[15:0] <= req_max_j ? max_blocks : req_max_j - j);
	wire [15:0] _ex_ahead_T_22 = j + blocks;
	wire [7:0] ln_mvout_cmd_rs2_num_cols = {blocks[0], 7'h00} - {1'h0, (_ex_ahead_T_22 >= req_max_j ? req_pad_j : 7'h00)};
	wire [15:0] _next_i_max_T_1 = req_max_i - 16'h0001;
	wire [7:0] mvout_cmd_rs2_num_rows = 8'h80 - {1'h0, (i == _next_i_max_T_1 ? req_pad_i : 7'h00)};
	reg [15:0] ln_row;
	reg [15:0] ln_cmd;
	reg [15:0] ln_stat_id;
	wire [16:0] _GEN_5 = {1'h0, ln_row};
	wire [16:0] _GEN_6 = {1'h0, ln_stat_id};
	wire [16:0] ln_r = _GEN_5 + _GEN_6;
	wire _ln_norm_cmd_T_6 = req_act == 3'h2;
	wire io_idle_0 = state == 2'h0;
	wire _ex_ahead_T_20 = io_ex_i > i;
	wire io_cmd_valid_0 = ((|state & ~io_rob_overloaded) & (req_is_resadd ? (io_ex_completed | _ex_ahead_T_20) | ((io_ex_i == i) & (io_ex_j >= _ex_ahead_T_22)) : io_ex_completed | ((((req_act != 3'h2) & (req_act != 3'h4)) & (io_ex_k == (req_max_k - 16'h0001))) & ((io_ex_j >= _ex_ahead_T_22) | ((io_ex_j == (_ex_ahead_T_22 - 16'h0001)) & _ex_ahead_T_20))))) & |req_dram_addr;
	wire _io_cmd_bits_T = state == 2'h2;
	wire [16:0] _ln_stat_ids_T_4 = {9'h000, mvout_cmd_rs2_num_rows} - _GEN_5;
	wire _GEN_7 = req_dram_addr == 40'h0000000000;
	wire _GEN_8 = io_cmd_ready & io_cmd_valid_0;
	wire _GEN_9 = _GEN_8 & (state == 2'h1);
	wire [16:0] _GEN_10 = {1'h0, i};
	wire [16:0] _next_i_T_3 = _GEN_10 + 17'h00001;
	wire [16:0] _GEN_11 = {1'h0, _next_i_max_T_1};
	wire [15:0] next_i = (_next_i_T_3 > _GEN_11 ? 16'h0000 : _next_i_T_3[15:0]);
	wire [15:0] _next_j_T_6 = (_next_j_T_10 > {1'h0, req_max_j - 16'h0001} ? 16'h0000 : _next_j_T_10[15:0]);
	wire _GEN_12 = _GEN_8 & _io_cmd_bits_T;
	wire _GEN_13 = _GEN_8 & (&state);
	wire [15:0] next_j_1 = (_next_j_T_10 > {1'h0, req_max_j - 16'h0001} ? 16'h0000 : _next_j_T_10[15:0]);
	wire [16:0] _next_stat_id_T_4 = _GEN_6 + 17'h00001;
	wire [15:0] _next_stat_id_T_6 = (_next_stat_id_T_4 > ((_ln_stat_ids_T_4 > 17'h00002 ? 17'h00002 : _ln_stat_ids_T_4) - 17'h00001) ? 16'h0000 : _next_stat_id_T_4[15:0]);
	wire _next_i_T_7 = (|next_j_1 ? ln_stat_id : _next_stat_id_T_6) == 16'h0000;
	wire _next_cmd_T_2 = ~(|next_j_1) & _next_i_T_7;
	wire [16:0] _next_cmd_T_6 = {1'h0, ln_cmd} + 17'h00001;
	wire [15:0] _next_cmd_T_8 = (_next_cmd_T_6 > 17'h00002 ? 16'h0000 : _next_cmd_T_6[15:0]);
	wire _next_i_T_9 = (_next_cmd_T_2 ? _next_cmd_T_8 : ln_cmd) == 16'h0000;
	wire _next_row_T_4 = (~(|next_j_1) & _next_i_T_7) & _next_i_T_9;
	wire [16:0] _next_row_T_8 = _GEN_5 + 17'h00002;
	wire [15:0] _next_row_T_10 = (_next_row_T_8 > {9'h000, mvout_cmd_rs2_num_rows - 8'h01} ? 16'h0000 : _next_row_T_8[15:0]);
	wire _next_i_T_11 = (_next_row_T_4 ? _next_row_T_10 : ln_row) == 16'h0000;
	wire _next_i_T_12 = ((~(|next_j_1) & _next_i_T_7) & _next_i_T_9) & _next_i_T_11;
	wire [16:0] _next_i_T_16 = _GEN_10 + 17'h00001;
	wire [15:0] _next_i_T_18 = (_next_i_T_16 > _GEN_11 ? 16'h0000 : _next_i_T_16[15:0]);
	wire _GEN_14 = io_idle_0 & io_req_valid;
	wire _GEN_15 = (_GEN_7 | _GEN_9) | _GEN_12;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 2'h0;
			else if (_GEN_14)
				state <= ((io_req_bits_act == 3'h2) | (io_req_bits_act == 3'h4) ? 2'h2 : 2'h1);
			else if (_GEN_7)
				state <= 2'h0;
			else if (_GEN_9) begin
				if (~(|next_i) & ((|next_i ? j : _next_j_T_6) == 16'h0000))
					state <= 2'h0;
			end
			else if (_GEN_12)
				state <= 2'h3;
			else if (_GEN_13) begin
				if ((((((_next_i_T_12 ? _next_i_T_18 : i) == 16'h0000) & _next_i_T_11) & _next_i_T_9) & _next_i_T_7) & ~(|next_j_1))
					state <= 2'h0;
				else if (~(|next_j_1))
					state <= 2'h2;
			end
			if (_GEN_14) begin
				req_max_k <= io_req_bits_max_k;
				req_max_j <= io_req_bits_max_j;
				req_max_i <= io_req_bits_max_i;
				req_pad_j <= io_req_bits_pad_j;
				req_pad_i <= io_req_bits_pad_i;
				req_dram_addr <= io_req_bits_dram_addr;
				req_dram_stride <= io_req_bits_dram_stride;
				req_full_c <= io_req_bits_full_c;
				req_act <= io_req_bits_act;
				req_addr_start <= io_req_bits_addr_start;
				req_loop_id <= io_req_bits_loop_id;
				req_is_resadd <= io_req_bits_is_resadd;
				j <= 16'h0000;
				i <= 16'h0000;
				ln_row <= 16'h0000;
				ln_cmd <= 16'h0000;
				ln_stat_id <= 16'h0000;
			end
			else begin
				if (~_GEN_7) begin
					if (_GEN_9) begin
						if (~(|next_i))
							j <= _next_j_T_6;
						i <= next_i;
					end
					else begin
						if (_GEN_12 | ~_GEN_13)
							;
						else
							j <= next_j_1;
						if (_GEN_12 | ~(_GEN_13 & _next_i_T_12))
							;
						else
							i <= _next_i_T_18;
					end
				end
				if (_GEN_15 | ~(_GEN_13 & _next_row_T_4))
					;
				else
					ln_row <= _next_row_T_10;
				if (_GEN_15 | ~(_GEN_13 & _next_cmd_T_2))
					;
				else
					ln_cmd <= _next_cmd_T_8;
				if ((_GEN_15 | ~_GEN_13) | (|next_j_1))
					;
				else
					ln_stat_id <= _next_stat_id_T_6;
			end
		end
	assign io_req_ready = io_idle_0;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_inst_funct = (_io_cmd_bits_T ? 7'h00 : 7'h03);
	assign io_cmd_bits_rs1 = (_io_cmd_bits_T ? {48'h000000000002, ln_stat_id[7:0], 8'h03} : {23'h000000, (&state ? {9'h000, {_ln_dram_offset_T + _GEN_3, 7'h00} + ({15'h0000, ln_r} * req_dram_stride[31:0])} + _GEN_4 : {9'h000, (req_full_c ? {_ln_dram_offset_T[23:0] + {8'h00, j}, 8'h00} : {_ln_dram_offset_T + _GEN_3, 7'h00})} + _GEN_4)});
	assign io_cmd_bits_rs2 = (_io_cmd_bits_T ? 64'h0000000000000000 : (&state ? {24'h000100, ln_mvout_cmd_rs2_num_cols, 2'h2, req_full_c, (_next_j_T_10 >= {1'h0, req_max_j} ? (_ln_norm_cmd_T_6 ? _GEN_2[ln_cmd[1:0] * 3+:3] : _GEN_1[ln_cmd[1:0] * 3+:3]) : (_ln_norm_cmd_T_6 ? _GEN_0[ln_cmd[1:0] * 3+:3] : _GEN[ln_cmd[1:0] * 3+:3])), 12'h000, ({5'h00, req_addr_start} + {_ln_sp_addr_T[6:0] + j[6:0], 7'h00}) + ln_r[13:0]} : {8'h00, mvout_cmd_rs2_num_rows, 8'h00, ln_mvout_cmd_rs2_num_cols, 2'h2, req_full_c, _sp_addr_T_4[28:26], 12'h000, _sp_addr_T_4[13:0]}));
	assign io_idle = io_idle_0;
	assign io_loop_id = req_loop_id;
endmodule
module LoopMatmulStCSpad (
	clock,
	ce,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_max_k,
	io_req_bits_max_j,
	io_req_bits_max_i,
	io_req_bits_pad_j,
	io_req_bits_pad_i,
	io_req_bits_dst_addr,
	io_req_bits_src_addr,
	io_req_bits_full_c,
	io_req_bits_act,
	io_req_bits_loop_id,
	io_req_bits_is_resadd,
	io_cmd_ready,
	io_cmd_valid,
	io_cmd_bits_rs1,
	io_cmd_bits_rs2,
	io_ex_k,
	io_ex_j,
	io_ex_i,
	io_ex_completed,
	io_idle,
	io_rob_overloaded,
	io_loop_id
);
	input clock;
	input ce;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [15:0] io_req_bits_max_k;
	input [15:0] io_req_bits_max_j;
	input [15:0] io_req_bits_max_i;
	input [6:0] io_req_bits_pad_j;
	input [6:0] io_req_bits_pad_i;
	input [12:0] io_req_bits_dst_addr;
	input [8:0] io_req_bits_src_addr;
	input io_req_bits_full_c;
	input [2:0] io_req_bits_act;
	input io_req_bits_loop_id;
	input io_req_bits_is_resadd;
	input io_cmd_ready;
	output wire io_cmd_valid;
	output wire [63:0] io_cmd_bits_rs1;
	output wire [63:0] io_cmd_bits_rs2;
	input [15:0] io_ex_k;
	input [15:0] io_ex_j;
	input [15:0] io_ex_i;
	input io_ex_completed;
	output wire io_idle;
	input io_rob_overloaded;
	output wire io_loop_id;
	reg state;
	reg [15:0] req_max_k;
	reg [15:0] req_max_j;
	reg [15:0] req_max_i;
	reg [6:0] req_pad_j;
	reg [6:0] req_pad_i;
	reg [12:0] req_dst_addr;
	reg [8:0] req_src_addr;
	reg req_full_c;
	reg [2:0] req_act;
	reg req_loop_id;
	reg req_is_resadd;
	wire [15:0] max_blocks = (req_full_c | (|req_max_j[15:1]) ? 16'h0001 : req_max_j);
	reg [15:0] j;
	reg [15:0] i;
	wire [21:0] _src_addr_T = {6'h00, i} * {6'h00, req_max_j};
	wire [21:0] _GEN = {6'h00, j};
	wire [28:0] _dst_addr_T = {16'h0000, req_dst_addr} + {(req_full_c ? _src_addr_T + _GEN : _src_addr_T + _GEN), 7'h00};
	wire [28:0] _src_addr_T_4 = {20'h00000, req_src_addr} + {_src_addr_T + _GEN, 7'h00};
	wire [16:0] _next_j_T_4 = {1'h0, j} + {1'h0, max_blocks};
	wire [15:0] blocks = (_next_j_T_4[15:0] <= req_max_j ? max_blocks : req_max_j - j);
	wire [15:0] _ex_ahead_T_22 = j + blocks;
	wire [15:0] _next_i_max_T = req_max_i - 16'h0001;
	wire _ex_ahead_T_20 = io_ex_i > i;
	wire io_cmd_valid_0 = (state & ~io_rob_overloaded) & (req_is_resadd ? (io_ex_completed | _ex_ahead_T_20) | ((io_ex_i == i) & (io_ex_j >= _ex_ahead_T_22)) : io_ex_completed | ((((req_act != 3'h2) & (req_act != 3'h4)) & (io_ex_k == (req_max_k - 16'h0001))) & ((io_ex_j >= _ex_ahead_T_22) | ((io_ex_j == (_ex_ahead_T_22 - 16'h0001)) & _ex_ahead_T_20))));
	wire _GEN_0 = io_cmd_ready & io_cmd_valid_0;
	wire [16:0] _next_i_T_3 = {1'h0, i} + 17'h00001;
	wire [15:0] next_i = (_next_i_T_3 > {1'h0, _next_i_max_T} ? 16'h0000 : _next_i_T_3[15:0]);
	wire [15:0] _next_j_T_6 = (_next_j_T_4 > {1'h0, req_max_j - 16'h0001} ? 16'h0000 : _next_j_T_4[15:0]);
	wire _GEN_1 = ~state & io_req_valid;
	always @(posedge clock)
		if (ce) begin
			if (reset)
				state <= 1'h0;
			else
				state <= _GEN_1 | (~((_GEN_0 & ~(|next_i)) & ((|next_i ? j : _next_j_T_6) == 16'h0000)) & state);
			if (_GEN_1) begin
				req_max_k <= io_req_bits_max_k;
				req_max_j <= io_req_bits_max_j;
				req_max_i <= io_req_bits_max_i;
				req_pad_j <= io_req_bits_pad_j;
				req_pad_i <= io_req_bits_pad_i;
				req_dst_addr <= io_req_bits_dst_addr;
				req_src_addr <= io_req_bits_src_addr;
				req_full_c <= io_req_bits_full_c;
				req_act <= io_req_bits_act;
				req_loop_id <= io_req_bits_loop_id;
				req_is_resadd <= io_req_bits_is_resadd;
				j <= 16'h0000;
				i <= 16'h0000;
			end
			else begin
				if (~_GEN_0 | (|next_i))
					;
				else
					j <= _next_j_T_6;
				if (_GEN_0)
					i <= next_i;
			end
		end
	assign io_req_ready = ~state;
	assign io_cmd_valid = io_cmd_valid_0;
	assign io_cmd_bits_rs1 = {35'h000000008, _dst_addr_T[28:26], 12'h000, _dst_addr_T[13:0]};
	assign io_cmd_bits_rs2 = {8'h00, 8'h80 - {1'h0, (i == _next_i_max_T ? req_pad_i : 7'h00)}, 8'h00, {blocks[0], 7'h00} - {1'h0, (_ex_ahead_T_22 >= req_max_j ? req_pad_j : 7'h00)}, 2'h2, req_full_c, _src_addr_T_4[28:26], 12'h000, _src_addr_T_4[13:0]};
	assign io_idle = ~state;
	assign io_loop_id = req_loop_id;
endmodule
module WeightedArbiter (
	clock,
	ce,
	reset,
	io_inA_ready,
	io_inA_valid,
	io_inA_bits_rs1,
	io_inA_bits_rs2,
	io_inB_ready,
	io_inB_valid,
	io_inB_bits_rs1,
	io_inB_bits_rs2,
	io_forceA,
	io_forceB,
	io_out_ready,
	io_out_valid,
	io_out_bits_inst_funct,
	io_out_bits_rs1,
	io_out_bits_rs2,
	io_inA_idle,
	io_inB_idle,
	io_inA_k,
	io_inB_k,
	io_inB_j
);
	input clock;
	input ce;
	input reset;
	output wire io_inA_ready;
	input io_inA_valid;
	input [63:0] io_inA_bits_rs1;
	input [63:0] io_inA_bits_rs2;
	output wire io_inB_ready;
	input io_inB_valid;
	input [63:0] io_inB_bits_rs1;
	input [63:0] io_inB_bits_rs2;
	input io_forceA;
	input io_forceB;
	input io_out_ready;
	output wire io_out_valid;
	output wire [6:0] io_out_bits_inst_funct;
	output wire [63:0] io_out_bits_rs1;
	output wire [63:0] io_out_bits_rs2;
	input io_inA_idle;
	input io_inB_idle;
	input [15:0] io_inA_k;
	input [15:0] io_inB_k;
	input [15:0] io_inB_j;
	wire _GEN = (io_inA_k > io_inB_k) | ((io_inB_k == 16'h0000) & (io_inB_j == 16'h0000));
	wire _GEN_0 = io_forceB | io_inA_idle;
	wire _GEN_1 = io_inB_idle | ~_GEN;
	wire _GEN_2 = io_forceA | ~(_GEN_0 | ~_GEN_1);
	assign io_inA_ready = (io_forceA | (~_GEN_0 & _GEN_1)) & io_out_ready;
	assign io_inB_ready = (~io_forceA & (_GEN_0 | (~io_inB_idle & _GEN))) & io_out_ready;
	assign io_out_valid = (_GEN_2 ? io_inA_valid : io_inB_valid);
	assign io_out_bits_inst_funct = (_GEN_2 ? 7'h02 : 7'h01);
	assign io_out_bits_rs1 = (_GEN_2 ? io_inA_bits_rs1 : io_inB_bits_rs1);
	assign io_out_bits_rs2 = (_GEN_2 ? io_inA_bits_rs2 : io_inB_bits_rs2);
endmodule
