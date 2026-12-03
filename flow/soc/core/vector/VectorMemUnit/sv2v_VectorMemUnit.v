module AddrGen (
	clock,
	reset,
	io_pre_fast_segmented,
	io_pre_eidx0,
	io_pre_start_addr,
	io_pre_max_eidx,
	io_valid,
	io_lsiq_id,
	io_done,
	io_tag_ready,
	io_tag_valid,
	io_tag_bits,
	io_op_base_offset,
	io_op_page,
	io_op_stride,
	io_op_segstart,
	io_op_segend,
	io_op_vstart,
	io_op_mop,
	io_op_vm,
	io_op_nf,
	io_op_idx_size,
	io_op_elem_size,
	io_op_whole_reg,
	io_maskindex_index,
	io_maskindex_mask,
	io_maskindex_eew,
	io_maskindex_needs_mask,
	io_maskindex_needs_index,
	io_maskindex_valid,
	io_maskindex_ready,
	io_req_ready,
	io_req_valid,
	io_req_bits_addr,
	io_req_bits_tag,
	io_out_ready,
	io_out_valid,
	io_out_bits_head,
	io_out_bits_tail,
	io_out_bits_masked,
	io_out_bits_last,
	io_out_bits_lsiq_id,
	io_out_bits_page_offset
);
	input clock;
	input reset;
	input io_pre_fast_segmented;
	input [11:0] io_pre_eidx0;
	input [11:0] io_pre_start_addr;
	input [12:0] io_pre_max_eidx;
	input io_valid;
	input [1:0] io_lsiq_id;
	output wire io_done;
	output wire io_tag_ready;
	input io_tag_valid;
	input [3:0] io_tag_bits;
	input [11:0] io_op_base_offset;
	input [19:0] io_op_page;
	input [11:0] io_op_stride;
	input [2:0] io_op_segstart;
	input [2:0] io_op_segend;
	input [7:0] io_op_vstart;
	input [1:0] io_op_mop;
	input io_op_vm;
	input [2:0] io_op_nf;
	input [1:0] io_op_idx_size;
	input [1:0] io_op_elem_size;
	input io_op_whole_reg;
	input [63:0] io_maskindex_index;
	input io_maskindex_mask;
	output wire [1:0] io_maskindex_eew;
	output wire io_maskindex_needs_mask;
	output wire io_maskindex_needs_index;
	input io_maskindex_valid;
	output wire io_maskindex_ready;
	input io_req_ready;
	output wire io_req_valid;
	output wire [39:0] io_req_bits_addr;
	output wire [3:0] io_req_bits_tag;
	input io_out_ready;
	output wire io_out_valid;
	output wire [3:0] io_out_bits_head;
	output wire [3:0] io_out_bits_tail;
	output wire io_out_bits_masked;
	output wire io_out_bits_last;
	output wire [1:0] io_out_bits_lsiq_id;
	output wire [11:0] io_out_bits_page_offset;
	reg [31:0] r_eaddr;
	reg [31:0] r_saddr;
	reg [11:0] r_eidx;
	reg [2:0] r_sidx;
	reg r_head;
	wire [2:0] sidx = (r_head ? io_op_segstart : r_sidx);
	wire [3:0] _index_offset_T_11 = ({2'h0, {1'h0, io_op_idx_size == 2'h0} | {2 {io_op_idx_size == 2'h1}}} | {4 {io_op_idx_size == 2'h2}}) | {4 {&io_op_idx_size}};
	wire _next_eaddr_T = io_op_mop == 2'h0;
	wire _next_eaddr_T_1 = io_op_mop == 2'h2;
	wire [31:0] eaddr = (_next_eaddr_T | _next_eaddr_T_1 ? (r_head ? {20'h00000, io_pre_start_addr} : r_eaddr) : ({20'h00000, io_op_base_offset} + (io_maskindex_index[31:0] & {{8 {_index_offset_T_11[3]}}, {8 {_index_offset_T_11[2]}}, {8 {_index_offset_T_11[1]}}, {8 {_index_offset_T_11[0]}}})) + {26'h0000000, (r_head ? {3'h0, io_op_segstart} << io_op_elem_size : 6'h00)});
	wire [2:0] _may_clear_T = (io_op_whole_reg ? 3'h0 : io_op_nf);
	wire [31:0] saddr = (~(|_may_clear_T & ~io_pre_fast_segmented) | r_head ? eaddr : r_saddr);
	wire [4:0] next_max_elems = (5'h10 - {1'h0, saddr[3:0]}) >> io_op_elem_size;
	wire [12:0] _GEN = {1'h0, (r_head ? io_pre_eidx0 : r_eidx)};
	wire [12:0] next_contig_elems = (io_pre_fast_segmented ? io_pre_max_eidx - _GEN : {9'h000, ({1'h0, _may_clear_T} + 4'h1) - {1'h0, sidx}});
	wire [4:0] _next_act_elems_T_1 = (next_contig_elems > {8'h00, next_max_elems} ? next_max_elems : next_contig_elems[4:0]);
	wire [7:0] next_act_bytes = {3'h0, _next_act_elems_T_1} << io_op_elem_size;
	wire [5:0] next_sidx = {3'h0, sidx} + {1'h0, _next_act_elems_T_1};
	wire [12:0] next_eidx = _GEN + {8'h00, (io_pre_fast_segmented ? _next_act_elems_T_1 : 5'h01)};
	wire [31:0] _io_out_bits_tail_T = saddr + {24'h000000, next_act_bytes};
	wire needs_mask = ~io_op_vm & |io_op_mop;
	wire _io_maskindex_ready_T = needs_mask | io_op_mop[0];
	wire block_maskindex = _io_maskindex_ready_T & ~io_maskindex_valid;
	wire masked = (needs_mask & ~io_maskindex_mask) | (|_may_clear_T & (sidx > io_op_segend));
	wire [5:0] _GEN_0 = {3'h0, _may_clear_T};
	wire may_clear = (io_pre_fast_segmented | (next_sidx > _GEN_0)) & (next_eidx >= io_pre_max_eidx);
	wire _io_tag_ready_T = masked | io_req_ready;
	wire io_out_valid_0 = ((io_valid & ~block_maskindex) & _io_tag_ready_T) & io_tag_valid;
	wire _GEN_1 = io_out_ready & io_out_valid_0;
	wire _GEN_2 = (next_sidx > _GEN_0) | io_pre_fast_segmented;
	wire [31:0] _next_eaddr_T_4 = eaddr + {20'h00000, (_next_eaddr_T ? {4'h0, next_act_bytes} : (_next_eaddr_T_1 ? io_op_stride : 12'h000))};
	always @(posedge clock) begin
		if (_GEN_1) begin
			if (_GEN_2)
				r_eaddr <= _next_eaddr_T_4;
			else
				r_eaddr <= eaddr;
			r_saddr <= (_GEN_2 ? _next_eaddr_T_4 : _io_out_bits_tail_T);
			r_eidx <= (_GEN_2 ? next_eidx[11:0] : {4'h0, io_op_vstart});
			r_sidx <= (_GEN_2 ? 3'h0 : next_sidx[2:0]);
		end
		if (reset)
			r_head <= 1'h1;
		else if (_GEN_1)
			r_head <= may_clear;
	end
	assign io_done = _GEN_1 & may_clear;
	assign io_tag_ready = ((io_valid & _io_tag_ready_T) & io_out_ready) & ~block_maskindex;
	assign io_maskindex_eew = io_op_idx_size;
	assign io_maskindex_needs_mask = needs_mask;
	assign io_maskindex_needs_index = io_op_mop[0];
	assign io_maskindex_ready = (_GEN_1 & _GEN_2) & _io_maskindex_ready_T;
	assign io_req_valid = (((io_valid & io_out_ready) & ~block_maskindex) & ~masked) & io_tag_valid;
	assign io_req_bits_addr = {8'h00, io_op_page, saddr[11:0]};
	assign io_req_bits_tag = io_tag_bits;
	assign io_out_valid = io_out_valid_0;
	assign io_out_bits_head = saddr[3:0];
	assign io_out_bits_tail = _io_out_bits_tail_T[3:0];
	assign io_out_bits_masked = masked;
	assign io_out_bits_last = may_clear;
	assign io_out_bits_lsiq_id = io_lsiq_id;
	assign io_out_bits_page_offset = saddr[11:0];
endmodule
module Arbiter2_MemRequest (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_addr,
	io_in_0_bits_tag,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_addr,
	io_in_1_bits_tag,
	io_out_ready,
	io_out_valid,
	io_out_bits_addr,
	io_out_bits_tag
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [39:0] io_in_0_bits_addr;
	input [3:0] io_in_0_bits_tag;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [39:0] io_in_1_bits_addr;
	input [3:0] io_in_1_bits_tag;
	input io_out_ready;
	output wire io_out_valid;
	output wire [39:0] io_out_bits_addr;
	output wire [3:0] io_out_bits_tag;
	assign io_in_0_ready = io_out_ready;
	assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
	assign io_out_valid = io_in_0_valid | io_in_1_valid;
	assign io_out_bits_addr = (io_in_0_valid ? io_in_0_bits_addr : io_in_1_bits_addr);
	assign io_out_bits_tag = (io_in_0_valid ? io_in_0_bits_tag : io_in_1_bits_tag);
endmodule
module Compactor_3 (
	clock,
	reset,
	io_push_ready,
	io_push_valid,
	io_push_bits_head,
	io_push_bits_tail,
	io_push_data_0,
	io_push_data_1,
	io_push_data_2,
	io_push_data_3,
	io_push_data_4,
	io_push_data_5,
	io_push_data_6,
	io_push_data_7,
	io_push_data_8,
	io_push_data_9,
	io_push_data_10,
	io_push_data_11,
	io_push_data_12,
	io_push_data_13,
	io_push_data_14,
	io_push_data_15,
	io_pop_ready,
	io_pop_valid,
	io_pop_bits_head,
	io_pop_bits_tail,
	io_pop_data_0,
	io_pop_data_1,
	io_pop_data_2,
	io_pop_data_3,
	io_pop_data_4,
	io_pop_data_5,
	io_pop_data_6,
	io_pop_data_7,
	io_pop_data_8,
	io_pop_data_9,
	io_pop_data_10,
	io_pop_data_11,
	io_pop_data_12,
	io_pop_data_13,
	io_pop_data_14,
	io_pop_data_15
);
	input clock;
	input reset;
	output wire io_push_ready;
	input io_push_valid;
	input [3:0] io_push_bits_head;
	input [3:0] io_push_bits_tail;
	input [7:0] io_push_data_0;
	input [7:0] io_push_data_1;
	input [7:0] io_push_data_2;
	input [7:0] io_push_data_3;
	input [7:0] io_push_data_4;
	input [7:0] io_push_data_5;
	input [7:0] io_push_data_6;
	input [7:0] io_push_data_7;
	input [7:0] io_push_data_8;
	input [7:0] io_push_data_9;
	input [7:0] io_push_data_10;
	input [7:0] io_push_data_11;
	input [7:0] io_push_data_12;
	input [7:0] io_push_data_13;
	input [7:0] io_push_data_14;
	input [7:0] io_push_data_15;
	output wire io_pop_ready;
	input io_pop_valid;
	input [3:0] io_pop_bits_head;
	input [3:0] io_pop_bits_tail;
	output wire [7:0] io_pop_data_0;
	output wire [7:0] io_pop_data_1;
	output wire [7:0] io_pop_data_2;
	output wire [7:0] io_pop_data_3;
	output wire [7:0] io_pop_data_4;
	output wire [7:0] io_pop_data_5;
	output wire [7:0] io_pop_data_6;
	output wire [7:0] io_pop_data_7;
	output wire [7:0] io_pop_data_8;
	output wire [7:0] io_pop_data_9;
	output wire [7:0] io_pop_data_10;
	output wire [7:0] io_pop_data_11;
	output wire [7:0] io_pop_data_12;
	output wire [7:0] io_pop_data_13;
	output wire [7:0] io_pop_data_14;
	output wire [7:0] io_pop_data_15;
	wire [119:0] _GEN = 120'h000000000000000000000000000000;
	wire [111:0] _GEN_0 = 112'h0000000000000000000000000000;
	wire [103:0] _GEN_1 = 104'h00000000000000000000000000;
	wire [95:0] _GEN_2 = 96'h000000000000000000000000;
	wire [87:0] _GEN_3 = 88'h0000000000000000000000;
	wire [79:0] _GEN_4 = 80'h00000000000000000000;
	wire [71:0] _GEN_5 = 72'h000000000000000000;
	wire [63:0] _GEN_6 = 64'h0000000000000000;
	wire [55:0] _GEN_7 = 56'h00000000000000;
	wire [47:0] _GEN_8 = 48'h000000000000;
	wire [39:0] _GEN_9 = 40'h0000000000;
	wire [31:0] _GEN_10 = 32'h00000000;
	wire [23:0] _GEN_11 = 24'h000000;
	wire [15:0] _GEN_12 = 16'h0000;
	wire [7:0] _GEN_13 = 8'h00;
	reg [4:0] count;
	reg [7:0] regs_0;
	reg [7:0] regs_1;
	reg [7:0] regs_2;
	reg [7:0] regs_3;
	reg [7:0] regs_4;
	reg [7:0] regs_5;
	reg [7:0] regs_6;
	reg [7:0] regs_7;
	reg [7:0] regs_8;
	reg [7:0] regs_9;
	reg [7:0] regs_10;
	reg [7:0] regs_11;
	reg [7:0] regs_12;
	reg [7:0] regs_13;
	reg [7:0] regs_14;
	reg [7:0] regs_15;
	wire [31:0] _valid_T_1 = (32'h00000001 << count) - 32'h00000001;
	wire [4:0] _GEN_14 = {1'h0, io_push_bits_head};
	wire _push_shr_pop_T_1 = io_pop_bits_tail == 4'h0;
	wire [4:0] _GEN_15 = {1'h0, io_pop_bits_tail};
	wire [4:0] _GEN_16 = {1'h0, io_pop_bits_head};
	wire [4:0] _pop_count_T_2 = (_push_shr_pop_T_1 ? 5'h10 : _GEN_15) - _GEN_16;
	wire [5:0] _GEN_17 = {1'h0, _pop_count_T_2};
	wire [5:0] count_push = {1'h0, count} + {1'h0, (io_push_bits_tail == 4'h0 ? 5'h10 : {1'h0, io_push_bits_tail}) - _GEN_14};
	wire io_push_ready_0 = (io_pop_valid ? (_GEN_17 + 6'h10) >= count_push : count_push < 6'h11);
	wire io_pop_ready_0 = (io_push_valid ? count_push >= _GEN_17 : count >= _pop_count_T_2);
	wire [4:0] _push_shr_pop_T = _GEN_14 - 5'h10;
	wire [4:0] _push_shr_T_1 = _push_shr_pop_T - count;
	wire [255:0] _GEN_18 = {io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 128'h00000000000000000000000000000000};
	wire [255:0] _GEN_19 = {_GEN_13, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 120'h000000000000000000000000000000};
	wire [255:0] _GEN_20 = {_GEN_12, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 112'h0000000000000000000000000000};
	wire [255:0] _GEN_21 = {_GEN_11, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 104'h00000000000000000000000000};
	wire [255:0] _GEN_22 = {_GEN_10, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 96'h000000000000000000000000};
	wire [255:0] _GEN_23 = {_GEN_9, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 88'h0000000000000000000000};
	wire [255:0] _GEN_24 = {_GEN_8, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 80'h00000000000000000000};
	wire [255:0] _GEN_25 = {_GEN_7, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 72'h000000000000000000};
	wire [255:0] _GEN_26 = {_GEN_6, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 64'h0000000000000000};
	wire [255:0] _GEN_27 = {_GEN_5, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 56'h00000000000000};
	wire [255:0] _GEN_28 = {_GEN_4, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 48'h000000000000};
	wire [255:0] _GEN_29 = {_GEN_3, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 40'h0000000000};
	wire [255:0] _GEN_30 = {_GEN_2, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 32'h00000000};
	wire [255:0] _GEN_31 = {_GEN_1, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 24'h000000};
	wire [255:0] _GEN_32 = {_GEN_0, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 16'h0000};
	wire [255:0] _GEN_33 = {_GEN, io_push_data_15, io_push_data_14, io_push_data_13, io_push_data_12, io_push_data_11, io_push_data_10, io_push_data_9, io_push_data_8, io_push_data_7, io_push_data_6, io_push_data_5, io_push_data_4, io_push_data_3, io_push_data_2, io_push_data_1, io_push_data_0, 8'h00};
	wire [7:0] out_data_0 = (_valid_T_1[0] ? regs_0 : _GEN_18[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_1 = (_valid_T_1[1] ? regs_1 : _GEN_19[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_2 = (_valid_T_1[2] ? regs_2 : _GEN_20[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_3 = (_valid_T_1[3] ? regs_3 : _GEN_21[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_4 = (_valid_T_1[4] ? regs_4 : _GEN_22[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_5 = (_valid_T_1[5] ? regs_5 : _GEN_23[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_6 = (_valid_T_1[6] ? regs_6 : _GEN_24[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_7 = (_valid_T_1[7] ? regs_7 : _GEN_25[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_8 = (_valid_T_1[8] ? regs_8 : _GEN_26[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_9 = (_valid_T_1[9] ? regs_9 : _GEN_27[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_10 = (_valid_T_1[10] ? regs_10 : _GEN_28[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_11 = (_valid_T_1[11] ? regs_11 : _GEN_29[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_12 = (_valid_T_1[12] ? regs_12 : _GEN_30[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_13 = (_valid_T_1[13] ? regs_13 : _GEN_31[_push_shr_T_1 * 8+:8]);
	wire [7:0] out_data_14 = (_valid_T_1[14] ? regs_14 : _GEN_32[_push_shr_T_1 * 8+:8]);
	wire [31:0] _GEN_34 = {out_data_2, out_data_0, out_data_1, out_data_2};
	wire [31:0] _GEN_35 = {out_data_0, out_data_1, out_data_2, out_data_3};
	wire [63:0] _GEN_36 = {out_data_4, out_data_4, out_data_4, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4};
	wire [63:0] _GEN_37 = {out_data_5, out_data_5, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5};
	wire [63:0] _GEN_38 = {out_data_6, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6};
	wire [63:0] _GEN_39 = {out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7};
	wire [127:0] _GEN_40 = {out_data_8, out_data_8, out_data_8, out_data_8, out_data_8, out_data_8, out_data_8, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8};
	wire [127:0] _GEN_41 = {out_data_9, out_data_9, out_data_9, out_data_9, out_data_9, out_data_9, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9};
	wire [127:0] _GEN_42 = {out_data_10, out_data_10, out_data_10, out_data_10, out_data_10, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10};
	wire [127:0] _GEN_43 = {out_data_11, out_data_11, out_data_11, out_data_11, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10, out_data_11};
	wire [127:0] _GEN_44 = {out_data_12, out_data_12, out_data_12, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10, out_data_11, out_data_12};
	wire [127:0] _GEN_45 = {out_data_13, out_data_13, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10, out_data_11, out_data_12, out_data_13};
	wire [127:0] _GEN_46 = {out_data_14, out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10, out_data_11, out_data_12, out_data_13, out_data_14};
	wire [127:0] _GEN_47 = {out_data_0, out_data_1, out_data_2, out_data_3, out_data_4, out_data_5, out_data_6, out_data_7, out_data_8, out_data_9, out_data_10, out_data_11, out_data_12, out_data_13, out_data_14, (_valid_T_1[15] ? regs_15 : _GEN_33[_push_shr_T_1 * 8+:8])};
	wire [127:0] _GEN_48 = {regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5, regs_4, regs_3, regs_2, regs_1, regs_0};
	wire [127:0] _GEN_49 = {regs_1, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5, regs_4, regs_3, regs_2, regs_1};
	wire [127:0] _GEN_50 = {regs_2, regs_2, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5, regs_4, regs_3, regs_2};
	wire [127:0] _GEN_51 = {regs_3, regs_3, regs_3, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5, regs_4, regs_3};
	wire [127:0] _GEN_52 = {regs_4, regs_4, regs_4, regs_4, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5, regs_4};
	wire [127:0] _GEN_53 = {regs_5, regs_5, regs_5, regs_5, regs_5, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6, regs_5};
	wire [127:0] _GEN_54 = {regs_6, regs_6, regs_6, regs_6, regs_6, regs_6, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7, regs_6};
	wire [127:0] _GEN_55 = {regs_7, regs_7, regs_7, regs_7, regs_7, regs_7, regs_7, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8, regs_7};
	wire [63:0] _GEN_56 = {regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9, regs_8};
	wire [63:0] _GEN_57 = {regs_9, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10, regs_9};
	wire [63:0] _GEN_58 = {regs_10, regs_10, regs_15, regs_14, regs_13, regs_12, regs_11, regs_10};
	wire [63:0] _GEN_59 = {regs_11, regs_11, regs_11, regs_15, regs_14, regs_13, regs_12, regs_11};
	wire [31:0] _GEN_60 = {regs_15, regs_14, regs_13, regs_12};
	wire [31:0] _GEN_61 = {regs_13, regs_15, regs_14, regs_13};
	wire [3:0] _regs_shr_T_2 = (_push_shr_pop_T_1 ? 4'h0 : io_pop_bits_tail) - io_pop_bits_head;
	wire [31:0] valid_shr = _valid_T_1 >> ((_push_shr_pop_T_1 ? 5'h10 : _GEN_15) - _GEN_16);
	wire [4:0] _push_shr_pop_T_6 = ((_push_shr_pop_T + (_push_shr_pop_T_1 ? 5'h10 : _GEN_15)) - _GEN_16) - count;
	wire _count_T_1 = io_push_ready_0 & io_push_valid;
	wire _count_T = io_pop_ready_0 & io_pop_valid;
	always @(posedge clock) begin
		if (reset)
			count <= 5'h00;
		else if (_count_T_1 | _count_T)
			count <= (_count_T ? (_count_T_1 ? count_push[4:0] - _pop_count_T_2 : count - _pop_count_T_2) : count_push[4:0]);
		if (_count_T) begin
			if (valid_shr[0])
				regs_0 <= _GEN_48[_regs_shr_T_2 * 8+:8];
			else
				regs_0 <= _GEN_18[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[1])
				regs_1 <= _GEN_49[_regs_shr_T_2 * 8+:8];
			else
				regs_1 <= _GEN_19[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[2])
				regs_2 <= _GEN_50[_regs_shr_T_2 * 8+:8];
			else
				regs_2 <= _GEN_20[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[3])
				regs_3 <= _GEN_51[_regs_shr_T_2 * 8+:8];
			else
				regs_3 <= _GEN_21[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[4])
				regs_4 <= _GEN_52[_regs_shr_T_2 * 8+:8];
			else
				regs_4 <= _GEN_22[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[5])
				regs_5 <= _GEN_53[_regs_shr_T_2 * 8+:8];
			else
				regs_5 <= _GEN_23[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[6])
				regs_6 <= _GEN_54[_regs_shr_T_2 * 8+:8];
			else
				regs_6 <= _GEN_24[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[7])
				regs_7 <= _GEN_55[_regs_shr_T_2 * 8+:8];
			else
				regs_7 <= _GEN_25[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[8])
				regs_8 <= _GEN_56[_regs_shr_T_2[2:0] * 8+:8];
			else
				regs_8 <= _GEN_26[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[9])
				regs_9 <= _GEN_57[_regs_shr_T_2[2:0] * 8+:8];
			else
				regs_9 <= _GEN_27[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[10])
				regs_10 <= _GEN_58[_regs_shr_T_2[2:0] * 8+:8];
			else
				regs_10 <= _GEN_28[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[11])
				regs_11 <= _GEN_59[_regs_shr_T_2[2:0] * 8+:8];
			else
				regs_11 <= _GEN_29[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[12])
				regs_12 <= _GEN_60[_regs_shr_T_2[1:0] * 8+:8];
			else
				regs_12 <= _GEN_30[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[13])
				regs_13 <= _GEN_61[_regs_shr_T_2[1:0] * 8+:8];
			else
				regs_13 <= _GEN_31[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[14]) begin
				if (_regs_shr_T_2[0])
					regs_14 <= regs_15;
			end
			else
				regs_14 <= _GEN_32[_push_shr_pop_T_6 * 8+:8];
			if (valid_shr[15])
				;
			else
				regs_15 <= _GEN_33[_push_shr_pop_T_6 * 8+:8];
		end
		else begin
			if (_count_T_1 & ~_valid_T_1[0])
				regs_0 <= _GEN_18[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[1])
				regs_1 <= _GEN_19[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[2])
				regs_2 <= _GEN_20[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[3])
				regs_3 <= _GEN_21[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[4])
				regs_4 <= _GEN_22[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[5])
				regs_5 <= _GEN_23[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[6])
				regs_6 <= _GEN_24[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[7])
				regs_7 <= _GEN_25[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[8])
				regs_8 <= _GEN_26[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[9])
				regs_9 <= _GEN_27[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[10])
				regs_10 <= _GEN_28[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[11])
				regs_11 <= _GEN_29[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[12])
				regs_12 <= _GEN_30[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[13])
				regs_13 <= _GEN_31[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[14])
				regs_14 <= _GEN_32[_push_shr_T_1 * 8+:8];
			if (_count_T_1 & ~_valid_T_1[15])
				regs_15 <= _GEN_33[_push_shr_T_1 * 8+:8];
		end
	end
	assign io_push_ready = io_push_ready_0;
	assign io_pop_ready = io_pop_ready_0;
	assign io_pop_data_0 = out_data_0;
	assign io_pop_data_1 = (io_pop_bits_head[0] ? out_data_0 : out_data_1);
	assign io_pop_data_2 = _GEN_34[io_pop_bits_head[1:0] * 8+:8];
	assign io_pop_data_3 = _GEN_35[io_pop_bits_head[1:0] * 8+:8];
	assign io_pop_data_4 = _GEN_36[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_5 = _GEN_37[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_6 = _GEN_38[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_7 = _GEN_39[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_8 = _GEN_40[io_pop_bits_head * 8+:8];
	assign io_pop_data_9 = _GEN_41[io_pop_bits_head * 8+:8];
	assign io_pop_data_10 = _GEN_42[io_pop_bits_head * 8+:8];
	assign io_pop_data_11 = _GEN_43[io_pop_bits_head * 8+:8];
	assign io_pop_data_12 = _GEN_44[io_pop_bits_head * 8+:8];
	assign io_pop_data_13 = _GEN_45[io_pop_bits_head * 8+:8];
	assign io_pop_data_14 = _GEN_46[io_pop_bits_head * 8+:8];
	assign io_pop_data_15 = _GEN_47[io_pop_bits_head * 8+:8];
endmodule
module Compactor_4 (
	clock,
	reset,
	io_push_ready,
	io_push_valid,
	io_push_bits_head,
	io_push_bits_tail,
	io_push_data_0_debug_id,
	io_push_data_0_data,
	io_push_data_0_mask,
	io_push_data_1_debug_id,
	io_push_data_1_data,
	io_push_data_1_mask,
	io_push_data_2_debug_id,
	io_push_data_2_data,
	io_push_data_2_mask,
	io_push_data_3_debug_id,
	io_push_data_3_data,
	io_push_data_3_mask,
	io_push_data_4_debug_id,
	io_push_data_4_data,
	io_push_data_4_mask,
	io_push_data_5_debug_id,
	io_push_data_5_data,
	io_push_data_5_mask,
	io_push_data_6_debug_id,
	io_push_data_6_data,
	io_push_data_6_mask,
	io_push_data_7_debug_id,
	io_push_data_7_data,
	io_push_data_7_mask,
	io_push_data_8_debug_id,
	io_push_data_8_data,
	io_push_data_8_mask,
	io_push_data_9_debug_id,
	io_push_data_9_data,
	io_push_data_9_mask,
	io_push_data_10_debug_id,
	io_push_data_10_data,
	io_push_data_10_mask,
	io_push_data_11_debug_id,
	io_push_data_11_data,
	io_push_data_11_mask,
	io_push_data_12_debug_id,
	io_push_data_12_data,
	io_push_data_12_mask,
	io_push_data_13_debug_id,
	io_push_data_13_data,
	io_push_data_13_mask,
	io_push_data_14_debug_id,
	io_push_data_14_data,
	io_push_data_14_mask,
	io_push_data_15_debug_id,
	io_push_data_15_data,
	io_push_data_15_mask,
	io_pop_ready,
	io_pop_valid,
	io_pop_bits_head,
	io_pop_bits_tail,
	io_pop_data_0_debug_id,
	io_pop_data_0_data,
	io_pop_data_0_mask,
	io_pop_data_1_debug_id,
	io_pop_data_1_data,
	io_pop_data_1_mask,
	io_pop_data_2_debug_id,
	io_pop_data_2_data,
	io_pop_data_2_mask,
	io_pop_data_3_debug_id,
	io_pop_data_3_data,
	io_pop_data_3_mask,
	io_pop_data_4_debug_id,
	io_pop_data_4_data,
	io_pop_data_4_mask,
	io_pop_data_5_debug_id,
	io_pop_data_5_data,
	io_pop_data_5_mask,
	io_pop_data_6_debug_id,
	io_pop_data_6_data,
	io_pop_data_6_mask,
	io_pop_data_7_debug_id,
	io_pop_data_7_data,
	io_pop_data_7_mask,
	io_pop_data_8_debug_id,
	io_pop_data_8_data,
	io_pop_data_8_mask,
	io_pop_data_9_debug_id,
	io_pop_data_9_data,
	io_pop_data_9_mask,
	io_pop_data_10_debug_id,
	io_pop_data_10_data,
	io_pop_data_10_mask,
	io_pop_data_11_debug_id,
	io_pop_data_11_data,
	io_pop_data_11_mask,
	io_pop_data_12_debug_id,
	io_pop_data_12_data,
	io_pop_data_12_mask,
	io_pop_data_13_debug_id,
	io_pop_data_13_data,
	io_pop_data_13_mask,
	io_pop_data_14_debug_id,
	io_pop_data_14_data,
	io_pop_data_14_mask,
	io_pop_data_15_debug_id,
	io_pop_data_15_data,
	io_pop_data_15_mask
);
	input clock;
	input reset;
	output wire io_push_ready;
	input io_push_valid;
	input [3:0] io_push_bits_head;
	input [3:0] io_push_bits_tail;
	input [15:0] io_push_data_0_debug_id;
	input [7:0] io_push_data_0_data;
	input io_push_data_0_mask;
	input [15:0] io_push_data_1_debug_id;
	input [7:0] io_push_data_1_data;
	input io_push_data_1_mask;
	input [15:0] io_push_data_2_debug_id;
	input [7:0] io_push_data_2_data;
	input io_push_data_2_mask;
	input [15:0] io_push_data_3_debug_id;
	input [7:0] io_push_data_3_data;
	input io_push_data_3_mask;
	input [15:0] io_push_data_4_debug_id;
	input [7:0] io_push_data_4_data;
	input io_push_data_4_mask;
	input [15:0] io_push_data_5_debug_id;
	input [7:0] io_push_data_5_data;
	input io_push_data_5_mask;
	input [15:0] io_push_data_6_debug_id;
	input [7:0] io_push_data_6_data;
	input io_push_data_6_mask;
	input [15:0] io_push_data_7_debug_id;
	input [7:0] io_push_data_7_data;
	input io_push_data_7_mask;
	input [15:0] io_push_data_8_debug_id;
	input [7:0] io_push_data_8_data;
	input io_push_data_8_mask;
	input [15:0] io_push_data_9_debug_id;
	input [7:0] io_push_data_9_data;
	input io_push_data_9_mask;
	input [15:0] io_push_data_10_debug_id;
	input [7:0] io_push_data_10_data;
	input io_push_data_10_mask;
	input [15:0] io_push_data_11_debug_id;
	input [7:0] io_push_data_11_data;
	input io_push_data_11_mask;
	input [15:0] io_push_data_12_debug_id;
	input [7:0] io_push_data_12_data;
	input io_push_data_12_mask;
	input [15:0] io_push_data_13_debug_id;
	input [7:0] io_push_data_13_data;
	input io_push_data_13_mask;
	input [15:0] io_push_data_14_debug_id;
	input [7:0] io_push_data_14_data;
	input io_push_data_14_mask;
	input [15:0] io_push_data_15_debug_id;
	input [7:0] io_push_data_15_data;
	input io_push_data_15_mask;
	output wire io_pop_ready;
	input io_pop_valid;
	input [3:0] io_pop_bits_head;
	input [3:0] io_pop_bits_tail;
	output wire [15:0] io_pop_data_0_debug_id;
	output wire [7:0] io_pop_data_0_data;
	output wire io_pop_data_0_mask;
	output wire [15:0] io_pop_data_1_debug_id;
	output wire [7:0] io_pop_data_1_data;
	output wire io_pop_data_1_mask;
	output wire [15:0] io_pop_data_2_debug_id;
	output wire [7:0] io_pop_data_2_data;
	output wire io_pop_data_2_mask;
	output wire [15:0] io_pop_data_3_debug_id;
	output wire [7:0] io_pop_data_3_data;
	output wire io_pop_data_3_mask;
	output wire [15:0] io_pop_data_4_debug_id;
	output wire [7:0] io_pop_data_4_data;
	output wire io_pop_data_4_mask;
	output wire [15:0] io_pop_data_5_debug_id;
	output wire [7:0] io_pop_data_5_data;
	output wire io_pop_data_5_mask;
	output wire [15:0] io_pop_data_6_debug_id;
	output wire [7:0] io_pop_data_6_data;
	output wire io_pop_data_6_mask;
	output wire [15:0] io_pop_data_7_debug_id;
	output wire [7:0] io_pop_data_7_data;
	output wire io_pop_data_7_mask;
	output wire [15:0] io_pop_data_8_debug_id;
	output wire [7:0] io_pop_data_8_data;
	output wire io_pop_data_8_mask;
	output wire [15:0] io_pop_data_9_debug_id;
	output wire [7:0] io_pop_data_9_data;
	output wire io_pop_data_9_mask;
	output wire [15:0] io_pop_data_10_debug_id;
	output wire [7:0] io_pop_data_10_data;
	output wire io_pop_data_10_mask;
	output wire [15:0] io_pop_data_11_debug_id;
	output wire [7:0] io_pop_data_11_data;
	output wire io_pop_data_11_mask;
	output wire [15:0] io_pop_data_12_debug_id;
	output wire [7:0] io_pop_data_12_data;
	output wire io_pop_data_12_mask;
	output wire [15:0] io_pop_data_13_debug_id;
	output wire [7:0] io_pop_data_13_data;
	output wire io_pop_data_13_mask;
	output wire [15:0] io_pop_data_14_debug_id;
	output wire [7:0] io_pop_data_14_data;
	output wire io_pop_data_14_mask;
	output wire [15:0] io_pop_data_15_debug_id;
	output wire [7:0] io_pop_data_15_data;
	output wire io_pop_data_15_mask;
	wire _push_q_io_deq_valid;
	wire [3:0] _push_q_io_deq_bits_head;
	wire [3:0] _push_q_io_deq_bits_tail;
	wire [15:0] _push_q_io_deq_bits_data_0_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_0_data;
	wire _push_q_io_deq_bits_data_0_mask;
	wire [15:0] _push_q_io_deq_bits_data_1_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_1_data;
	wire _push_q_io_deq_bits_data_1_mask;
	wire [15:0] _push_q_io_deq_bits_data_2_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_2_data;
	wire _push_q_io_deq_bits_data_2_mask;
	wire [15:0] _push_q_io_deq_bits_data_3_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_3_data;
	wire _push_q_io_deq_bits_data_3_mask;
	wire [15:0] _push_q_io_deq_bits_data_4_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_4_data;
	wire _push_q_io_deq_bits_data_4_mask;
	wire [15:0] _push_q_io_deq_bits_data_5_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_5_data;
	wire _push_q_io_deq_bits_data_5_mask;
	wire [15:0] _push_q_io_deq_bits_data_6_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_6_data;
	wire _push_q_io_deq_bits_data_6_mask;
	wire [15:0] _push_q_io_deq_bits_data_7_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_7_data;
	wire _push_q_io_deq_bits_data_7_mask;
	wire [15:0] _push_q_io_deq_bits_data_8_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_8_data;
	wire _push_q_io_deq_bits_data_8_mask;
	wire [15:0] _push_q_io_deq_bits_data_9_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_9_data;
	wire _push_q_io_deq_bits_data_9_mask;
	wire [15:0] _push_q_io_deq_bits_data_10_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_10_data;
	wire _push_q_io_deq_bits_data_10_mask;
	wire [15:0] _push_q_io_deq_bits_data_11_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_11_data;
	wire _push_q_io_deq_bits_data_11_mask;
	wire [15:0] _push_q_io_deq_bits_data_12_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_12_data;
	wire _push_q_io_deq_bits_data_12_mask;
	wire [15:0] _push_q_io_deq_bits_data_13_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_13_data;
	wire _push_q_io_deq_bits_data_13_mask;
	wire [15:0] _push_q_io_deq_bits_data_14_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_14_data;
	wire _push_q_io_deq_bits_data_14_mask;
	wire [15:0] _push_q_io_deq_bits_data_15_debug_id;
	wire [7:0] _push_q_io_deq_bits_data_15_data;
	wire _push_q_io_deq_bits_data_15_mask;
	wire [14:0] _GEN = 15'h0000;
	wire [119:0] _GEN_0 = 120'h000000000000000000000000000000;
	wire [239:0] _GEN_1 = 240'h000000000000000000000000000000000000000000000000000000000000;
	wire [13:0] _GEN_2 = 14'h0000;
	wire [111:0] _GEN_3 = 112'h0000000000000000000000000000;
	wire [223:0] _GEN_4 = 224'h00000000000000000000000000000000000000000000000000000000;
	wire [12:0] _GEN_5 = 13'h0000;
	wire [103:0] _GEN_6 = 104'h00000000000000000000000000;
	wire [207:0] _GEN_7 = 208'h0000000000000000000000000000000000000000000000000000;
	wire [11:0] _GEN_8 = 12'h000;
	wire [95:0] _GEN_9 = 96'h000000000000000000000000;
	wire [191:0] _GEN_10 = 192'h000000000000000000000000000000000000000000000000;
	wire [10:0] _GEN_11 = 11'h000;
	wire [87:0] _GEN_12 = 88'h0000000000000000000000;
	wire [175:0] _GEN_13 = 176'h00000000000000000000000000000000000000000000;
	wire [9:0] _GEN_14 = 10'h000;
	wire [79:0] _GEN_15 = 80'h00000000000000000000;
	wire [159:0] _GEN_16 = 160'h0000000000000000000000000000000000000000;
	wire [8:0] _GEN_17 = 9'h000;
	wire [71:0] _GEN_18 = 72'h000000000000000000;
	wire [143:0] _GEN_19 = 144'h000000000000000000000000000000000000;
	wire [7:0] _GEN_20 = 8'h00;
	wire [63:0] _GEN_21 = 64'h0000000000000000;
	wire [127:0] _GEN_22 = 128'h00000000000000000000000000000000;
	wire [6:0] _GEN_23 = 7'h00;
	wire [55:0] _GEN_24 = 56'h00000000000000;
	wire [111:0] _GEN_25 = 112'h0000000000000000000000000000;
	wire [5:0] _GEN_26 = 6'h00;
	wire [47:0] _GEN_27 = 48'h000000000000;
	wire [95:0] _GEN_28 = 96'h000000000000000000000000;
	wire [4:0] _GEN_29 = 5'h00;
	wire [39:0] _GEN_30 = 40'h0000000000;
	wire [79:0] _GEN_31 = 80'h00000000000000000000;
	wire [3:0] _GEN_32 = 4'h0;
	wire [31:0] _GEN_33 = 32'h00000000;
	wire [63:0] _GEN_34 = 64'h0000000000000000;
	wire [2:0] _GEN_35 = 3'h0;
	wire [23:0] _GEN_36 = 24'h000000;
	wire [47:0] _GEN_37 = 48'h000000000000;
	wire [1:0] _GEN_38 = 2'h0;
	wire [15:0] _GEN_39 = 16'h0000;
	wire [31:0] _GEN_40 = 32'h00000000;
	wire [0:0] _GEN_41 = 1'h0;
	wire [7:0] _GEN_42 = 8'h00;
	wire [15:0] _GEN_43 = 16'h0000;
	reg [4:0] count;
	reg [15:0] regs_0_debug_id;
	reg [7:0] regs_0_data;
	reg regs_0_mask;
	reg [15:0] regs_1_debug_id;
	reg [7:0] regs_1_data;
	reg regs_1_mask;
	reg [15:0] regs_2_debug_id;
	reg [7:0] regs_2_data;
	reg regs_2_mask;
	reg [15:0] regs_3_debug_id;
	reg [7:0] regs_3_data;
	reg regs_3_mask;
	reg [15:0] regs_4_debug_id;
	reg [7:0] regs_4_data;
	reg regs_4_mask;
	reg [15:0] regs_5_debug_id;
	reg [7:0] regs_5_data;
	reg regs_5_mask;
	reg [15:0] regs_6_debug_id;
	reg [7:0] regs_6_data;
	reg regs_6_mask;
	reg [15:0] regs_7_debug_id;
	reg [7:0] regs_7_data;
	reg regs_7_mask;
	reg [15:0] regs_8_debug_id;
	reg [7:0] regs_8_data;
	reg regs_8_mask;
	reg [15:0] regs_9_debug_id;
	reg [7:0] regs_9_data;
	reg regs_9_mask;
	reg [15:0] regs_10_debug_id;
	reg [7:0] regs_10_data;
	reg regs_10_mask;
	reg [15:0] regs_11_debug_id;
	reg [7:0] regs_11_data;
	reg regs_11_mask;
	reg [15:0] regs_12_debug_id;
	reg [7:0] regs_12_data;
	reg regs_12_mask;
	reg [15:0] regs_13_debug_id;
	reg [7:0] regs_13_data;
	reg regs_13_mask;
	reg [15:0] regs_14_debug_id;
	reg [7:0] regs_14_data;
	reg regs_14_mask;
	reg [15:0] regs_15_debug_id;
	reg [7:0] regs_15_data;
	reg regs_15_mask;
	wire [31:0] _valid_T_1 = (32'h00000001 << count) - 32'h00000001;
	wire [4:0] _GEN_44 = {1'h0, _push_q_io_deq_bits_head};
	wire _push_shr_pop_T_1 = io_pop_bits_tail == 4'h0;
	wire [4:0] _GEN_45 = {1'h0, io_pop_bits_tail};
	wire [4:0] _GEN_46 = {1'h0, io_pop_bits_head};
	wire [4:0] _pop_count_T_2 = (_push_shr_pop_T_1 ? 5'h10 : _GEN_45) - _GEN_46;
	wire [5:0] _GEN_47 = {1'h0, _pop_count_T_2};
	wire [5:0] count_push = {1'h0, count} + {1'h0, (_push_q_io_deq_bits_tail == 4'h0 ? 5'h10 : {1'h0, _push_q_io_deq_bits_tail}) - _GEN_44};
	wire push_q_io_deq_ready = (io_pop_valid ? (_GEN_47 + 6'h10) >= count_push : count_push < 6'h11);
	wire io_pop_ready_0 = (_push_q_io_deq_valid ? count_push >= _GEN_47 : count >= _pop_count_T_2);
	wire [4:0] _push_shr_pop_T = _GEN_44 - 5'h10;
	wire [4:0] _push_shr_T_1 = _push_shr_pop_T - count;
	wire [511:0] _GEN_48 = {_push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 256'h0000000000000000000000000000000000000000000000000000000000000000};
	wire [255:0] _GEN_49 = {_push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 128'h00000000000000000000000000000000};
	wire [31:0] _GEN_50 = {_push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 16'h0000};
	wire [511:0] _GEN_51 = {_GEN_43, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 240'h000000000000000000000000000000000000000000000000000000000000};
	wire [255:0] _GEN_52 = {_GEN_42, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 120'h000000000000000000000000000000};
	wire [31:0] _GEN_53 = {_GEN_41, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 15'h0000};
	wire [511:0] _GEN_54 = {_GEN_40, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 224'h00000000000000000000000000000000000000000000000000000000};
	wire [255:0] _GEN_55 = {_GEN_39, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 112'h0000000000000000000000000000};
	wire [31:0] _GEN_56 = {_GEN_38, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 14'h0000};
	wire [511:0] _GEN_57 = {_GEN_37, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 208'h0000000000000000000000000000000000000000000000000000};
	wire [255:0] _GEN_58 = {_GEN_36, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 104'h00000000000000000000000000};
	wire [31:0] _GEN_59 = {_GEN_35, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 13'h0000};
	wire [511:0] _GEN_60 = {_GEN_34, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 192'h000000000000000000000000000000000000000000000000};
	wire [255:0] _GEN_61 = {_GEN_33, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 96'h000000000000000000000000};
	wire [31:0] _GEN_62 = {_GEN_32, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 12'h000};
	wire [511:0] _GEN_63 = {_GEN_31, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 176'h00000000000000000000000000000000000000000000};
	wire [255:0] _GEN_64 = {_GEN_30, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 88'h0000000000000000000000};
	wire [31:0] _GEN_65 = {_GEN_29, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 11'h000};
	wire [511:0] _GEN_66 = {_GEN_28, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 160'h0000000000000000000000000000000000000000};
	wire [255:0] _GEN_67 = {_GEN_27, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 80'h00000000000000000000};
	wire [31:0] _GEN_68 = {_GEN_26, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 10'h000};
	wire [511:0] _GEN_69 = {_GEN_25, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 144'h000000000000000000000000000000000000};
	wire [255:0] _GEN_70 = {_GEN_24, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 72'h000000000000000000};
	wire [31:0] _GEN_71 = {_GEN_23, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 9'h000};
	wire [511:0] _GEN_72 = {_GEN_22, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 128'h00000000000000000000000000000000};
	wire [255:0] _GEN_73 = {_GEN_21, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 64'h0000000000000000};
	wire [31:0] _GEN_74 = {_GEN_20, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 8'h00};
	wire [511:0] _GEN_75 = {_GEN_19, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 112'h0000000000000000000000000000};
	wire [255:0] _GEN_76 = {_GEN_18, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 56'h00000000000000};
	wire [31:0] _GEN_77 = {_GEN_17, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 7'h00};
	wire [511:0] _GEN_78 = {_GEN_16, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 96'h000000000000000000000000};
	wire [255:0] _GEN_79 = {_GEN_15, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 48'h000000000000};
	wire [31:0] _GEN_80 = {_GEN_14, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 6'h00};
	wire [511:0] _GEN_81 = {_GEN_13, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 80'h00000000000000000000};
	wire [255:0] _GEN_82 = {_GEN_12, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 40'h0000000000};
	wire [31:0] _GEN_83 = {_GEN_11, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 5'h00};
	wire [511:0] _GEN_84 = {_GEN_10, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 64'h0000000000000000};
	wire [255:0] _GEN_85 = {_GEN_9, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 32'h00000000};
	wire [31:0] _GEN_86 = {_GEN_8, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 4'h0};
	wire [511:0] _GEN_87 = {_GEN_7, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 48'h000000000000};
	wire [255:0] _GEN_88 = {_GEN_6, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 24'h000000};
	wire [31:0] _GEN_89 = {_GEN_5, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 3'h0};
	wire [511:0] _GEN_90 = {_GEN_4, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 32'h00000000};
	wire [255:0] _GEN_91 = {_GEN_3, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 16'h0000};
	wire [31:0] _GEN_92 = {_GEN_2, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 2'h0};
	wire [511:0] _GEN_93 = {_GEN_1, _push_q_io_deq_bits_data_15_debug_id, _push_q_io_deq_bits_data_14_debug_id, _push_q_io_deq_bits_data_13_debug_id, _push_q_io_deq_bits_data_12_debug_id, _push_q_io_deq_bits_data_11_debug_id, _push_q_io_deq_bits_data_10_debug_id, _push_q_io_deq_bits_data_9_debug_id, _push_q_io_deq_bits_data_8_debug_id, _push_q_io_deq_bits_data_7_debug_id, _push_q_io_deq_bits_data_6_debug_id, _push_q_io_deq_bits_data_5_debug_id, _push_q_io_deq_bits_data_4_debug_id, _push_q_io_deq_bits_data_3_debug_id, _push_q_io_deq_bits_data_2_debug_id, _push_q_io_deq_bits_data_1_debug_id, _push_q_io_deq_bits_data_0_debug_id, 16'h0000};
	wire [255:0] _GEN_94 = {_GEN_0, _push_q_io_deq_bits_data_15_data, _push_q_io_deq_bits_data_14_data, _push_q_io_deq_bits_data_13_data, _push_q_io_deq_bits_data_12_data, _push_q_io_deq_bits_data_11_data, _push_q_io_deq_bits_data_10_data, _push_q_io_deq_bits_data_9_data, _push_q_io_deq_bits_data_8_data, _push_q_io_deq_bits_data_7_data, _push_q_io_deq_bits_data_6_data, _push_q_io_deq_bits_data_5_data, _push_q_io_deq_bits_data_4_data, _push_q_io_deq_bits_data_3_data, _push_q_io_deq_bits_data_2_data, _push_q_io_deq_bits_data_1_data, _push_q_io_deq_bits_data_0_data, 8'h00};
	wire [31:0] _GEN_95 = {_GEN, _push_q_io_deq_bits_data_15_mask, _push_q_io_deq_bits_data_14_mask, _push_q_io_deq_bits_data_13_mask, _push_q_io_deq_bits_data_12_mask, _push_q_io_deq_bits_data_11_mask, _push_q_io_deq_bits_data_10_mask, _push_q_io_deq_bits_data_9_mask, _push_q_io_deq_bits_data_8_mask, _push_q_io_deq_bits_data_7_mask, _push_q_io_deq_bits_data_6_mask, _push_q_io_deq_bits_data_5_mask, _push_q_io_deq_bits_data_4_mask, _push_q_io_deq_bits_data_3_mask, _push_q_io_deq_bits_data_2_mask, _push_q_io_deq_bits_data_1_mask, _push_q_io_deq_bits_data_0_mask, 1'h0};
	wire [15:0] out_data_0_debug_id = (_valid_T_1[0] ? regs_0_debug_id : _GEN_48[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_0_data = (_valid_T_1[0] ? regs_0_data : _GEN_49[_push_shr_T_1 * 8+:8]);
	wire out_data_0_mask = (_valid_T_1[0] ? regs_0_mask : _GEN_50[_push_shr_T_1]);
	wire [15:0] out_data_1_debug_id = (_valid_T_1[1] ? regs_1_debug_id : _GEN_51[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_1_data = (_valid_T_1[1] ? regs_1_data : _GEN_52[_push_shr_T_1 * 8+:8]);
	wire out_data_1_mask = (_valid_T_1[1] ? regs_1_mask : _GEN_53[_push_shr_T_1]);
	wire [15:0] out_data_2_debug_id = (_valid_T_1[2] ? regs_2_debug_id : _GEN_54[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_2_data = (_valid_T_1[2] ? regs_2_data : _GEN_55[_push_shr_T_1 * 8+:8]);
	wire out_data_2_mask = (_valid_T_1[2] ? regs_2_mask : _GEN_56[_push_shr_T_1]);
	wire [15:0] out_data_3_debug_id = (_valid_T_1[3] ? regs_3_debug_id : _GEN_57[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_3_data = (_valid_T_1[3] ? regs_3_data : _GEN_58[_push_shr_T_1 * 8+:8]);
	wire out_data_3_mask = (_valid_T_1[3] ? regs_3_mask : _GEN_59[_push_shr_T_1]);
	wire [15:0] out_data_4_debug_id = (_valid_T_1[4] ? regs_4_debug_id : _GEN_60[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_4_data = (_valid_T_1[4] ? regs_4_data : _GEN_61[_push_shr_T_1 * 8+:8]);
	wire out_data_4_mask = (_valid_T_1[4] ? regs_4_mask : _GEN_62[_push_shr_T_1]);
	wire [15:0] out_data_5_debug_id = (_valid_T_1[5] ? regs_5_debug_id : _GEN_63[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_5_data = (_valid_T_1[5] ? regs_5_data : _GEN_64[_push_shr_T_1 * 8+:8]);
	wire out_data_5_mask = (_valid_T_1[5] ? regs_5_mask : _GEN_65[_push_shr_T_1]);
	wire [15:0] out_data_6_debug_id = (_valid_T_1[6] ? regs_6_debug_id : _GEN_66[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_6_data = (_valid_T_1[6] ? regs_6_data : _GEN_67[_push_shr_T_1 * 8+:8]);
	wire out_data_6_mask = (_valid_T_1[6] ? regs_6_mask : _GEN_68[_push_shr_T_1]);
	wire [15:0] out_data_7_debug_id = (_valid_T_1[7] ? regs_7_debug_id : _GEN_69[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_7_data = (_valid_T_1[7] ? regs_7_data : _GEN_70[_push_shr_T_1 * 8+:8]);
	wire out_data_7_mask = (_valid_T_1[7] ? regs_7_mask : _GEN_71[_push_shr_T_1]);
	wire [15:0] out_data_8_debug_id = (_valid_T_1[8] ? regs_8_debug_id : _GEN_72[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_8_data = (_valid_T_1[8] ? regs_8_data : _GEN_73[_push_shr_T_1 * 8+:8]);
	wire out_data_8_mask = (_valid_T_1[8] ? regs_8_mask : _GEN_74[_push_shr_T_1]);
	wire [15:0] out_data_9_debug_id = (_valid_T_1[9] ? regs_9_debug_id : _GEN_75[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_9_data = (_valid_T_1[9] ? regs_9_data : _GEN_76[_push_shr_T_1 * 8+:8]);
	wire out_data_9_mask = (_valid_T_1[9] ? regs_9_mask : _GEN_77[_push_shr_T_1]);
	wire [15:0] out_data_10_debug_id = (_valid_T_1[10] ? regs_10_debug_id : _GEN_78[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_10_data = (_valid_T_1[10] ? regs_10_data : _GEN_79[_push_shr_T_1 * 8+:8]);
	wire out_data_10_mask = (_valid_T_1[10] ? regs_10_mask : _GEN_80[_push_shr_T_1]);
	wire [15:0] out_data_11_debug_id = (_valid_T_1[11] ? regs_11_debug_id : _GEN_81[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_11_data = (_valid_T_1[11] ? regs_11_data : _GEN_82[_push_shr_T_1 * 8+:8]);
	wire out_data_11_mask = (_valid_T_1[11] ? regs_11_mask : _GEN_83[_push_shr_T_1]);
	wire [15:0] out_data_12_debug_id = (_valid_T_1[12] ? regs_12_debug_id : _GEN_84[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_12_data = (_valid_T_1[12] ? regs_12_data : _GEN_85[_push_shr_T_1 * 8+:8]);
	wire out_data_12_mask = (_valid_T_1[12] ? regs_12_mask : _GEN_86[_push_shr_T_1]);
	wire [15:0] out_data_13_debug_id = (_valid_T_1[13] ? regs_13_debug_id : _GEN_87[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_13_data = (_valid_T_1[13] ? regs_13_data : _GEN_88[_push_shr_T_1 * 8+:8]);
	wire out_data_13_mask = (_valid_T_1[13] ? regs_13_mask : _GEN_89[_push_shr_T_1]);
	wire [15:0] out_data_14_debug_id = (_valid_T_1[14] ? regs_14_debug_id : _GEN_90[_push_shr_T_1 * 16+:16]);
	wire [7:0] out_data_14_data = (_valid_T_1[14] ? regs_14_data : _GEN_91[_push_shr_T_1 * 8+:8]);
	wire out_data_14_mask = (_valid_T_1[14] ? regs_14_mask : _GEN_92[_push_shr_T_1]);
	wire [63:0] _GEN_96 = {out_data_2_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id};
	wire [31:0] _GEN_97 = {out_data_2_data, out_data_0_data, out_data_1_data, out_data_2_data};
	wire [3:0] _GEN_98 = {out_data_2_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask};
	wire [63:0] _GEN_99 = {out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id};
	wire [31:0] _GEN_100 = {out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data};
	wire [3:0] _GEN_101 = {out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask};
	wire [127:0] _GEN_102 = {out_data_4_debug_id, out_data_4_debug_id, out_data_4_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id};
	wire [63:0] _GEN_103 = {out_data_4_data, out_data_4_data, out_data_4_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data};
	wire [7:0] _GEN_104 = {out_data_4_mask, out_data_4_mask, out_data_4_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask};
	wire [127:0] _GEN_105 = {out_data_5_debug_id, out_data_5_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id};
	wire [63:0] _GEN_106 = {out_data_5_data, out_data_5_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data};
	wire [7:0] _GEN_107 = {out_data_5_mask, out_data_5_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask};
	wire [127:0] _GEN_108 = {out_data_6_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id};
	wire [63:0] _GEN_109 = {out_data_6_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data};
	wire [7:0] _GEN_110 = {out_data_6_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask};
	wire [127:0] _GEN_111 = {out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id};
	wire [63:0] _GEN_112 = {out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data};
	wire [7:0] _GEN_113 = {out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask};
	wire [255:0] _GEN_114 = {out_data_8_debug_id, out_data_8_debug_id, out_data_8_debug_id, out_data_8_debug_id, out_data_8_debug_id, out_data_8_debug_id, out_data_8_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id};
	wire [127:0] _GEN_115 = {out_data_8_data, out_data_8_data, out_data_8_data, out_data_8_data, out_data_8_data, out_data_8_data, out_data_8_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data};
	wire [15:0] _GEN_116 = {out_data_8_mask, out_data_8_mask, out_data_8_mask, out_data_8_mask, out_data_8_mask, out_data_8_mask, out_data_8_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask};
	wire [255:0] _GEN_117 = {out_data_9_debug_id, out_data_9_debug_id, out_data_9_debug_id, out_data_9_debug_id, out_data_9_debug_id, out_data_9_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id};
	wire [127:0] _GEN_118 = {out_data_9_data, out_data_9_data, out_data_9_data, out_data_9_data, out_data_9_data, out_data_9_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data};
	wire [15:0] _GEN_119 = {out_data_9_mask, out_data_9_mask, out_data_9_mask, out_data_9_mask, out_data_9_mask, out_data_9_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask};
	wire [255:0] _GEN_120 = {out_data_10_debug_id, out_data_10_debug_id, out_data_10_debug_id, out_data_10_debug_id, out_data_10_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id};
	wire [127:0] _GEN_121 = {out_data_10_data, out_data_10_data, out_data_10_data, out_data_10_data, out_data_10_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data};
	wire [15:0] _GEN_122 = {out_data_10_mask, out_data_10_mask, out_data_10_mask, out_data_10_mask, out_data_10_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask};
	wire [255:0] _GEN_123 = {out_data_11_debug_id, out_data_11_debug_id, out_data_11_debug_id, out_data_11_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id, out_data_11_debug_id};
	wire [127:0] _GEN_124 = {out_data_11_data, out_data_11_data, out_data_11_data, out_data_11_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data, out_data_11_data};
	wire [15:0] _GEN_125 = {out_data_11_mask, out_data_11_mask, out_data_11_mask, out_data_11_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask, out_data_11_mask};
	wire [255:0] _GEN_126 = {out_data_12_debug_id, out_data_12_debug_id, out_data_12_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id, out_data_11_debug_id, out_data_12_debug_id};
	wire [127:0] _GEN_127 = {out_data_12_data, out_data_12_data, out_data_12_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data, out_data_11_data, out_data_12_data};
	wire [15:0] _GEN_128 = {out_data_12_mask, out_data_12_mask, out_data_12_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask, out_data_11_mask, out_data_12_mask};
	wire [255:0] _GEN_129 = {out_data_13_debug_id, out_data_13_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id, out_data_11_debug_id, out_data_12_debug_id, out_data_13_debug_id};
	wire [127:0] _GEN_130 = {out_data_13_data, out_data_13_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data, out_data_11_data, out_data_12_data, out_data_13_data};
	wire [15:0] _GEN_131 = {out_data_13_mask, out_data_13_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask, out_data_11_mask, out_data_12_mask, out_data_13_mask};
	wire [255:0] _GEN_132 = {out_data_14_debug_id, out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id, out_data_11_debug_id, out_data_12_debug_id, out_data_13_debug_id, out_data_14_debug_id};
	wire [127:0] _GEN_133 = {out_data_14_data, out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data, out_data_11_data, out_data_12_data, out_data_13_data, out_data_14_data};
	wire [15:0] _GEN_134 = {out_data_14_mask, out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask, out_data_11_mask, out_data_12_mask, out_data_13_mask, out_data_14_mask};
	wire [255:0] _GEN_135 = {out_data_0_debug_id, out_data_1_debug_id, out_data_2_debug_id, out_data_3_debug_id, out_data_4_debug_id, out_data_5_debug_id, out_data_6_debug_id, out_data_7_debug_id, out_data_8_debug_id, out_data_9_debug_id, out_data_10_debug_id, out_data_11_debug_id, out_data_12_debug_id, out_data_13_debug_id, out_data_14_debug_id, (_valid_T_1[15] ? regs_15_debug_id : _GEN_93[_push_shr_T_1 * 16+:16])};
	wire [127:0] _GEN_136 = {out_data_0_data, out_data_1_data, out_data_2_data, out_data_3_data, out_data_4_data, out_data_5_data, out_data_6_data, out_data_7_data, out_data_8_data, out_data_9_data, out_data_10_data, out_data_11_data, out_data_12_data, out_data_13_data, out_data_14_data, (_valid_T_1[15] ? regs_15_data : _GEN_94[_push_shr_T_1 * 8+:8])};
	wire [15:0] _GEN_137 = {out_data_0_mask, out_data_1_mask, out_data_2_mask, out_data_3_mask, out_data_4_mask, out_data_5_mask, out_data_6_mask, out_data_7_mask, out_data_8_mask, out_data_9_mask, out_data_10_mask, out_data_11_mask, out_data_12_mask, out_data_13_mask, out_data_14_mask, (_valid_T_1[15] ? regs_15_mask : _GEN_95[_push_shr_T_1])};
	wire [255:0] _GEN_138 = {regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id, regs_4_debug_id, regs_3_debug_id, regs_2_debug_id, regs_1_debug_id, regs_0_debug_id};
	wire [127:0] _GEN_139 = {regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data, regs_4_data, regs_3_data, regs_2_data, regs_1_data, regs_0_data};
	wire [15:0] _GEN_140 = {regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask, regs_4_mask, regs_3_mask, regs_2_mask, regs_1_mask, regs_0_mask};
	wire [255:0] _GEN_141 = {regs_1_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id, regs_4_debug_id, regs_3_debug_id, regs_2_debug_id, regs_1_debug_id};
	wire [127:0] _GEN_142 = {regs_1_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data, regs_4_data, regs_3_data, regs_2_data, regs_1_data};
	wire [15:0] _GEN_143 = {regs_1_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask, regs_4_mask, regs_3_mask, regs_2_mask, regs_1_mask};
	wire [255:0] _GEN_144 = {regs_2_debug_id, regs_2_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id, regs_4_debug_id, regs_3_debug_id, regs_2_debug_id};
	wire [127:0] _GEN_145 = {regs_2_data, regs_2_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data, regs_4_data, regs_3_data, regs_2_data};
	wire [15:0] _GEN_146 = {regs_2_mask, regs_2_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask, regs_4_mask, regs_3_mask, regs_2_mask};
	wire [255:0] _GEN_147 = {regs_3_debug_id, regs_3_debug_id, regs_3_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id, regs_4_debug_id, regs_3_debug_id};
	wire [127:0] _GEN_148 = {regs_3_data, regs_3_data, regs_3_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data, regs_4_data, regs_3_data};
	wire [15:0] _GEN_149 = {regs_3_mask, regs_3_mask, regs_3_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask, regs_4_mask, regs_3_mask};
	wire [255:0] _GEN_150 = {regs_4_debug_id, regs_4_debug_id, regs_4_debug_id, regs_4_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id, regs_4_debug_id};
	wire [127:0] _GEN_151 = {regs_4_data, regs_4_data, regs_4_data, regs_4_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data, regs_4_data};
	wire [15:0] _GEN_152 = {regs_4_mask, regs_4_mask, regs_4_mask, regs_4_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask, regs_4_mask};
	wire [255:0] _GEN_153 = {regs_5_debug_id, regs_5_debug_id, regs_5_debug_id, regs_5_debug_id, regs_5_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id, regs_5_debug_id};
	wire [127:0] _GEN_154 = {regs_5_data, regs_5_data, regs_5_data, regs_5_data, regs_5_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data, regs_5_data};
	wire [15:0] _GEN_155 = {regs_5_mask, regs_5_mask, regs_5_mask, regs_5_mask, regs_5_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask, regs_5_mask};
	wire [255:0] _GEN_156 = {regs_6_debug_id, regs_6_debug_id, regs_6_debug_id, regs_6_debug_id, regs_6_debug_id, regs_6_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id, regs_6_debug_id};
	wire [127:0] _GEN_157 = {regs_6_data, regs_6_data, regs_6_data, regs_6_data, regs_6_data, regs_6_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data, regs_6_data};
	wire [15:0] _GEN_158 = {regs_6_mask, regs_6_mask, regs_6_mask, regs_6_mask, regs_6_mask, regs_6_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask, regs_6_mask};
	wire [255:0] _GEN_159 = {regs_7_debug_id, regs_7_debug_id, regs_7_debug_id, regs_7_debug_id, regs_7_debug_id, regs_7_debug_id, regs_7_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id, regs_7_debug_id};
	wire [127:0] _GEN_160 = {regs_7_data, regs_7_data, regs_7_data, regs_7_data, regs_7_data, regs_7_data, regs_7_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data, regs_7_data};
	wire [15:0] _GEN_161 = {regs_7_mask, regs_7_mask, regs_7_mask, regs_7_mask, regs_7_mask, regs_7_mask, regs_7_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask, regs_7_mask};
	wire [127:0] _GEN_162 = {regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id, regs_8_debug_id};
	wire [63:0] _GEN_163 = {regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data, regs_8_data};
	wire [7:0] _GEN_164 = {regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask, regs_8_mask};
	wire [127:0] _GEN_165 = {regs_9_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id, regs_9_debug_id};
	wire [63:0] _GEN_166 = {regs_9_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data, regs_9_data};
	wire [7:0] _GEN_167 = {regs_9_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask, regs_9_mask};
	wire [127:0] _GEN_168 = {regs_10_debug_id, regs_10_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id, regs_10_debug_id};
	wire [63:0] _GEN_169 = {regs_10_data, regs_10_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data, regs_10_data};
	wire [7:0] _GEN_170 = {regs_10_mask, regs_10_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask, regs_10_mask};
	wire [127:0] _GEN_171 = {regs_11_debug_id, regs_11_debug_id, regs_11_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id, regs_11_debug_id};
	wire [63:0] _GEN_172 = {regs_11_data, regs_11_data, regs_11_data, regs_15_data, regs_14_data, regs_13_data, regs_12_data, regs_11_data};
	wire [7:0] _GEN_173 = {regs_11_mask, regs_11_mask, regs_11_mask, regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask, regs_11_mask};
	wire [63:0] _GEN_174 = {regs_15_debug_id, regs_14_debug_id, regs_13_debug_id, regs_12_debug_id};
	wire [31:0] _GEN_175 = {regs_15_data, regs_14_data, regs_13_data, regs_12_data};
	wire [3:0] _GEN_176 = {regs_15_mask, regs_14_mask, regs_13_mask, regs_12_mask};
	wire [63:0] _GEN_177 = {regs_13_debug_id, regs_15_debug_id, regs_14_debug_id, regs_13_debug_id};
	wire [31:0] _GEN_178 = {regs_13_data, regs_15_data, regs_14_data, regs_13_data};
	wire [3:0] _GEN_179 = {regs_13_mask, regs_15_mask, regs_14_mask, regs_13_mask};
	wire [3:0] _regs_shr_T_2 = (_push_shr_pop_T_1 ? 4'h0 : io_pop_bits_tail) - io_pop_bits_head;
	wire [31:0] valid_shr = _valid_T_1 >> ((_push_shr_pop_T_1 ? 5'h10 : _GEN_45) - _GEN_46);
	wire [4:0] _push_shr_pop_T_6 = ((_push_shr_pop_T + (_push_shr_pop_T_1 ? 5'h10 : _GEN_45)) - _GEN_46) - count;
	wire _count_T_1 = push_q_io_deq_ready & _push_q_io_deq_valid;
	wire _count_T = io_pop_ready_0 & io_pop_valid;
	always @(posedge clock) begin
		if (reset)
			count <= 5'h00;
		else if (_count_T_1 | _count_T)
			count <= (_count_T ? (_count_T_1 ? count_push[4:0] - _pop_count_T_2 : count - _pop_count_T_2) : count_push[4:0]);
		if (_count_T) begin
			if (valid_shr[0]) begin
				regs_0_debug_id <= _GEN_138[_regs_shr_T_2 * 16+:16];
				regs_0_data <= _GEN_139[_regs_shr_T_2 * 8+:8];
				regs_0_mask <= _GEN_140[_regs_shr_T_2];
			end
			else begin
				regs_0_debug_id <= _GEN_48[_push_shr_pop_T_6 * 16+:16];
				regs_0_data <= _GEN_49[_push_shr_pop_T_6 * 8+:8];
				regs_0_mask <= _GEN_50[_push_shr_pop_T_6];
			end
			if (valid_shr[1]) begin
				regs_1_debug_id <= _GEN_141[_regs_shr_T_2 * 16+:16];
				regs_1_data <= _GEN_142[_regs_shr_T_2 * 8+:8];
				regs_1_mask <= _GEN_143[_regs_shr_T_2];
			end
			else begin
				regs_1_debug_id <= _GEN_51[_push_shr_pop_T_6 * 16+:16];
				regs_1_data <= _GEN_52[_push_shr_pop_T_6 * 8+:8];
				regs_1_mask <= _GEN_53[_push_shr_pop_T_6];
			end
			if (valid_shr[2]) begin
				regs_2_debug_id <= _GEN_144[_regs_shr_T_2 * 16+:16];
				regs_2_data <= _GEN_145[_regs_shr_T_2 * 8+:8];
				regs_2_mask <= _GEN_146[_regs_shr_T_2];
			end
			else begin
				regs_2_debug_id <= _GEN_54[_push_shr_pop_T_6 * 16+:16];
				regs_2_data <= _GEN_55[_push_shr_pop_T_6 * 8+:8];
				regs_2_mask <= _GEN_56[_push_shr_pop_T_6];
			end
			if (valid_shr[3]) begin
				regs_3_debug_id <= _GEN_147[_regs_shr_T_2 * 16+:16];
				regs_3_data <= _GEN_148[_regs_shr_T_2 * 8+:8];
				regs_3_mask <= _GEN_149[_regs_shr_T_2];
			end
			else begin
				regs_3_debug_id <= _GEN_57[_push_shr_pop_T_6 * 16+:16];
				regs_3_data <= _GEN_58[_push_shr_pop_T_6 * 8+:8];
				regs_3_mask <= _GEN_59[_push_shr_pop_T_6];
			end
			if (valid_shr[4]) begin
				regs_4_debug_id <= _GEN_150[_regs_shr_T_2 * 16+:16];
				regs_4_data <= _GEN_151[_regs_shr_T_2 * 8+:8];
				regs_4_mask <= _GEN_152[_regs_shr_T_2];
			end
			else begin
				regs_4_debug_id <= _GEN_60[_push_shr_pop_T_6 * 16+:16];
				regs_4_data <= _GEN_61[_push_shr_pop_T_6 * 8+:8];
				regs_4_mask <= _GEN_62[_push_shr_pop_T_6];
			end
			if (valid_shr[5]) begin
				regs_5_debug_id <= _GEN_153[_regs_shr_T_2 * 16+:16];
				regs_5_data <= _GEN_154[_regs_shr_T_2 * 8+:8];
				regs_5_mask <= _GEN_155[_regs_shr_T_2];
			end
			else begin
				regs_5_debug_id <= _GEN_63[_push_shr_pop_T_6 * 16+:16];
				regs_5_data <= _GEN_64[_push_shr_pop_T_6 * 8+:8];
				regs_5_mask <= _GEN_65[_push_shr_pop_T_6];
			end
			if (valid_shr[6]) begin
				regs_6_debug_id <= _GEN_156[_regs_shr_T_2 * 16+:16];
				regs_6_data <= _GEN_157[_regs_shr_T_2 * 8+:8];
				regs_6_mask <= _GEN_158[_regs_shr_T_2];
			end
			else begin
				regs_6_debug_id <= _GEN_66[_push_shr_pop_T_6 * 16+:16];
				regs_6_data <= _GEN_67[_push_shr_pop_T_6 * 8+:8];
				regs_6_mask <= _GEN_68[_push_shr_pop_T_6];
			end
			if (valid_shr[7]) begin
				regs_7_debug_id <= _GEN_159[_regs_shr_T_2 * 16+:16];
				regs_7_data <= _GEN_160[_regs_shr_T_2 * 8+:8];
				regs_7_mask <= _GEN_161[_regs_shr_T_2];
			end
			else begin
				regs_7_debug_id <= _GEN_69[_push_shr_pop_T_6 * 16+:16];
				regs_7_data <= _GEN_70[_push_shr_pop_T_6 * 8+:8];
				regs_7_mask <= _GEN_71[_push_shr_pop_T_6];
			end
			if (valid_shr[8]) begin
				regs_8_debug_id <= _GEN_162[_regs_shr_T_2[2:0] * 16+:16];
				regs_8_data <= _GEN_163[_regs_shr_T_2[2:0] * 8+:8];
				regs_8_mask <= _GEN_164[_regs_shr_T_2[2:0]];
			end
			else begin
				regs_8_debug_id <= _GEN_72[_push_shr_pop_T_6 * 16+:16];
				regs_8_data <= _GEN_73[_push_shr_pop_T_6 * 8+:8];
				regs_8_mask <= _GEN_74[_push_shr_pop_T_6];
			end
			if (valid_shr[9]) begin
				regs_9_debug_id <= _GEN_165[_regs_shr_T_2[2:0] * 16+:16];
				regs_9_data <= _GEN_166[_regs_shr_T_2[2:0] * 8+:8];
				regs_9_mask <= _GEN_167[_regs_shr_T_2[2:0]];
			end
			else begin
				regs_9_debug_id <= _GEN_75[_push_shr_pop_T_6 * 16+:16];
				regs_9_data <= _GEN_76[_push_shr_pop_T_6 * 8+:8];
				regs_9_mask <= _GEN_77[_push_shr_pop_T_6];
			end
			if (valid_shr[10]) begin
				regs_10_debug_id <= _GEN_168[_regs_shr_T_2[2:0] * 16+:16];
				regs_10_data <= _GEN_169[_regs_shr_T_2[2:0] * 8+:8];
				regs_10_mask <= _GEN_170[_regs_shr_T_2[2:0]];
			end
			else begin
				regs_10_debug_id <= _GEN_78[_push_shr_pop_T_6 * 16+:16];
				regs_10_data <= _GEN_79[_push_shr_pop_T_6 * 8+:8];
				regs_10_mask <= _GEN_80[_push_shr_pop_T_6];
			end
			if (valid_shr[11]) begin
				regs_11_debug_id <= _GEN_171[_regs_shr_T_2[2:0] * 16+:16];
				regs_11_data <= _GEN_172[_regs_shr_T_2[2:0] * 8+:8];
				regs_11_mask <= _GEN_173[_regs_shr_T_2[2:0]];
			end
			else begin
				regs_11_debug_id <= _GEN_81[_push_shr_pop_T_6 * 16+:16];
				regs_11_data <= _GEN_82[_push_shr_pop_T_6 * 8+:8];
				regs_11_mask <= _GEN_83[_push_shr_pop_T_6];
			end
			if (valid_shr[12]) begin
				regs_12_debug_id <= _GEN_174[_regs_shr_T_2[1:0] * 16+:16];
				regs_12_data <= _GEN_175[_regs_shr_T_2[1:0] * 8+:8];
				regs_12_mask <= _GEN_176[_regs_shr_T_2[1:0]];
			end
			else begin
				regs_12_debug_id <= _GEN_84[_push_shr_pop_T_6 * 16+:16];
				regs_12_data <= _GEN_85[_push_shr_pop_T_6 * 8+:8];
				regs_12_mask <= _GEN_86[_push_shr_pop_T_6];
			end
			if (valid_shr[13]) begin
				regs_13_debug_id <= _GEN_177[_regs_shr_T_2[1:0] * 16+:16];
				regs_13_data <= _GEN_178[_regs_shr_T_2[1:0] * 8+:8];
				regs_13_mask <= _GEN_179[_regs_shr_T_2[1:0]];
			end
			else begin
				regs_13_debug_id <= _GEN_87[_push_shr_pop_T_6 * 16+:16];
				regs_13_data <= _GEN_88[_push_shr_pop_T_6 * 8+:8];
				regs_13_mask <= _GEN_89[_push_shr_pop_T_6];
			end
			if (valid_shr[14]) begin
				if (_regs_shr_T_2[0]) begin
					regs_14_debug_id <= regs_15_debug_id;
					regs_14_data <= regs_15_data;
					regs_14_mask <= regs_15_mask;
				end
			end
			else begin
				regs_14_debug_id <= _GEN_90[_push_shr_pop_T_6 * 16+:16];
				regs_14_data <= _GEN_91[_push_shr_pop_T_6 * 8+:8];
				regs_14_mask <= _GEN_92[_push_shr_pop_T_6];
			end
			if (valid_shr[15])
				;
			else begin
				regs_15_debug_id <= _GEN_93[_push_shr_pop_T_6 * 16+:16];
				regs_15_data <= _GEN_94[_push_shr_pop_T_6 * 8+:8];
				regs_15_mask <= _GEN_95[_push_shr_pop_T_6];
			end
		end
		else begin
			if (_count_T_1 & ~_valid_T_1[0]) begin
				regs_0_debug_id <= _GEN_48[_push_shr_T_1 * 16+:16];
				regs_0_data <= _GEN_49[_push_shr_T_1 * 8+:8];
				regs_0_mask <= _GEN_50[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[1]) begin
				regs_1_debug_id <= _GEN_51[_push_shr_T_1 * 16+:16];
				regs_1_data <= _GEN_52[_push_shr_T_1 * 8+:8];
				regs_1_mask <= _GEN_53[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[2]) begin
				regs_2_debug_id <= _GEN_54[_push_shr_T_1 * 16+:16];
				regs_2_data <= _GEN_55[_push_shr_T_1 * 8+:8];
				regs_2_mask <= _GEN_56[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[3]) begin
				regs_3_debug_id <= _GEN_57[_push_shr_T_1 * 16+:16];
				regs_3_data <= _GEN_58[_push_shr_T_1 * 8+:8];
				regs_3_mask <= _GEN_59[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[4]) begin
				regs_4_debug_id <= _GEN_60[_push_shr_T_1 * 16+:16];
				regs_4_data <= _GEN_61[_push_shr_T_1 * 8+:8];
				regs_4_mask <= _GEN_62[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[5]) begin
				regs_5_debug_id <= _GEN_63[_push_shr_T_1 * 16+:16];
				regs_5_data <= _GEN_64[_push_shr_T_1 * 8+:8];
				regs_5_mask <= _GEN_65[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[6]) begin
				regs_6_debug_id <= _GEN_66[_push_shr_T_1 * 16+:16];
				regs_6_data <= _GEN_67[_push_shr_T_1 * 8+:8];
				regs_6_mask <= _GEN_68[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[7]) begin
				regs_7_debug_id <= _GEN_69[_push_shr_T_1 * 16+:16];
				regs_7_data <= _GEN_70[_push_shr_T_1 * 8+:8];
				regs_7_mask <= _GEN_71[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[8]) begin
				regs_8_debug_id <= _GEN_72[_push_shr_T_1 * 16+:16];
				regs_8_data <= _GEN_73[_push_shr_T_1 * 8+:8];
				regs_8_mask <= _GEN_74[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[9]) begin
				regs_9_debug_id <= _GEN_75[_push_shr_T_1 * 16+:16];
				regs_9_data <= _GEN_76[_push_shr_T_1 * 8+:8];
				regs_9_mask <= _GEN_77[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[10]) begin
				regs_10_debug_id <= _GEN_78[_push_shr_T_1 * 16+:16];
				regs_10_data <= _GEN_79[_push_shr_T_1 * 8+:8];
				regs_10_mask <= _GEN_80[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[11]) begin
				regs_11_debug_id <= _GEN_81[_push_shr_T_1 * 16+:16];
				regs_11_data <= _GEN_82[_push_shr_T_1 * 8+:8];
				regs_11_mask <= _GEN_83[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[12]) begin
				regs_12_debug_id <= _GEN_84[_push_shr_T_1 * 16+:16];
				regs_12_data <= _GEN_85[_push_shr_T_1 * 8+:8];
				regs_12_mask <= _GEN_86[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[13]) begin
				regs_13_debug_id <= _GEN_87[_push_shr_T_1 * 16+:16];
				regs_13_data <= _GEN_88[_push_shr_T_1 * 8+:8];
				regs_13_mask <= _GEN_89[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[14]) begin
				regs_14_debug_id <= _GEN_90[_push_shr_T_1 * 16+:16];
				regs_14_data <= _GEN_91[_push_shr_T_1 * 8+:8];
				regs_14_mask <= _GEN_92[_push_shr_T_1];
			end
			if (_count_T_1 & ~_valid_T_1[15]) begin
				regs_15_debug_id <= _GEN_93[_push_shr_T_1 * 16+:16];
				regs_15_data <= _GEN_94[_push_shr_T_1 * 8+:8];
				regs_15_mask <= _GEN_95[_push_shr_T_1];
			end
		end
	end
	DCEQueue_5 push_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_push_ready),
		.io_enq_valid(io_push_valid),
		.io_enq_bits_head(io_push_bits_head),
		.io_enq_bits_tail(io_push_bits_tail),
		.io_enq_bits_data_0_debug_id(io_push_data_0_debug_id),
		.io_enq_bits_data_0_data(io_push_data_0_data),
		.io_enq_bits_data_0_mask(io_push_data_0_mask),
		.io_enq_bits_data_1_debug_id(io_push_data_1_debug_id),
		.io_enq_bits_data_1_data(io_push_data_1_data),
		.io_enq_bits_data_1_mask(io_push_data_1_mask),
		.io_enq_bits_data_2_debug_id(io_push_data_2_debug_id),
		.io_enq_bits_data_2_data(io_push_data_2_data),
		.io_enq_bits_data_2_mask(io_push_data_2_mask),
		.io_enq_bits_data_3_debug_id(io_push_data_3_debug_id),
		.io_enq_bits_data_3_data(io_push_data_3_data),
		.io_enq_bits_data_3_mask(io_push_data_3_mask),
		.io_enq_bits_data_4_debug_id(io_push_data_4_debug_id),
		.io_enq_bits_data_4_data(io_push_data_4_data),
		.io_enq_bits_data_4_mask(io_push_data_4_mask),
		.io_enq_bits_data_5_debug_id(io_push_data_5_debug_id),
		.io_enq_bits_data_5_data(io_push_data_5_data),
		.io_enq_bits_data_5_mask(io_push_data_5_mask),
		.io_enq_bits_data_6_debug_id(io_push_data_6_debug_id),
		.io_enq_bits_data_6_data(io_push_data_6_data),
		.io_enq_bits_data_6_mask(io_push_data_6_mask),
		.io_enq_bits_data_7_debug_id(io_push_data_7_debug_id),
		.io_enq_bits_data_7_data(io_push_data_7_data),
		.io_enq_bits_data_7_mask(io_push_data_7_mask),
		.io_enq_bits_data_8_debug_id(io_push_data_8_debug_id),
		.io_enq_bits_data_8_data(io_push_data_8_data),
		.io_enq_bits_data_8_mask(io_push_data_8_mask),
		.io_enq_bits_data_9_debug_id(io_push_data_9_debug_id),
		.io_enq_bits_data_9_data(io_push_data_9_data),
		.io_enq_bits_data_9_mask(io_push_data_9_mask),
		.io_enq_bits_data_10_debug_id(io_push_data_10_debug_id),
		.io_enq_bits_data_10_data(io_push_data_10_data),
		.io_enq_bits_data_10_mask(io_push_data_10_mask),
		.io_enq_bits_data_11_debug_id(io_push_data_11_debug_id),
		.io_enq_bits_data_11_data(io_push_data_11_data),
		.io_enq_bits_data_11_mask(io_push_data_11_mask),
		.io_enq_bits_data_12_debug_id(io_push_data_12_debug_id),
		.io_enq_bits_data_12_data(io_push_data_12_data),
		.io_enq_bits_data_12_mask(io_push_data_12_mask),
		.io_enq_bits_data_13_debug_id(io_push_data_13_debug_id),
		.io_enq_bits_data_13_data(io_push_data_13_data),
		.io_enq_bits_data_13_mask(io_push_data_13_mask),
		.io_enq_bits_data_14_debug_id(io_push_data_14_debug_id),
		.io_enq_bits_data_14_data(io_push_data_14_data),
		.io_enq_bits_data_14_mask(io_push_data_14_mask),
		.io_enq_bits_data_15_debug_id(io_push_data_15_debug_id),
		.io_enq_bits_data_15_data(io_push_data_15_data),
		.io_enq_bits_data_15_mask(io_push_data_15_mask),
		.io_deq_ready(push_q_io_deq_ready),
		.io_deq_valid(_push_q_io_deq_valid),
		.io_deq_bits_head(_push_q_io_deq_bits_head),
		.io_deq_bits_tail(_push_q_io_deq_bits_tail),
		.io_deq_bits_data_0_debug_id(_push_q_io_deq_bits_data_0_debug_id),
		.io_deq_bits_data_0_data(_push_q_io_deq_bits_data_0_data),
		.io_deq_bits_data_0_mask(_push_q_io_deq_bits_data_0_mask),
		.io_deq_bits_data_1_debug_id(_push_q_io_deq_bits_data_1_debug_id),
		.io_deq_bits_data_1_data(_push_q_io_deq_bits_data_1_data),
		.io_deq_bits_data_1_mask(_push_q_io_deq_bits_data_1_mask),
		.io_deq_bits_data_2_debug_id(_push_q_io_deq_bits_data_2_debug_id),
		.io_deq_bits_data_2_data(_push_q_io_deq_bits_data_2_data),
		.io_deq_bits_data_2_mask(_push_q_io_deq_bits_data_2_mask),
		.io_deq_bits_data_3_debug_id(_push_q_io_deq_bits_data_3_debug_id),
		.io_deq_bits_data_3_data(_push_q_io_deq_bits_data_3_data),
		.io_deq_bits_data_3_mask(_push_q_io_deq_bits_data_3_mask),
		.io_deq_bits_data_4_debug_id(_push_q_io_deq_bits_data_4_debug_id),
		.io_deq_bits_data_4_data(_push_q_io_deq_bits_data_4_data),
		.io_deq_bits_data_4_mask(_push_q_io_deq_bits_data_4_mask),
		.io_deq_bits_data_5_debug_id(_push_q_io_deq_bits_data_5_debug_id),
		.io_deq_bits_data_5_data(_push_q_io_deq_bits_data_5_data),
		.io_deq_bits_data_5_mask(_push_q_io_deq_bits_data_5_mask),
		.io_deq_bits_data_6_debug_id(_push_q_io_deq_bits_data_6_debug_id),
		.io_deq_bits_data_6_data(_push_q_io_deq_bits_data_6_data),
		.io_deq_bits_data_6_mask(_push_q_io_deq_bits_data_6_mask),
		.io_deq_bits_data_7_debug_id(_push_q_io_deq_bits_data_7_debug_id),
		.io_deq_bits_data_7_data(_push_q_io_deq_bits_data_7_data),
		.io_deq_bits_data_7_mask(_push_q_io_deq_bits_data_7_mask),
		.io_deq_bits_data_8_debug_id(_push_q_io_deq_bits_data_8_debug_id),
		.io_deq_bits_data_8_data(_push_q_io_deq_bits_data_8_data),
		.io_deq_bits_data_8_mask(_push_q_io_deq_bits_data_8_mask),
		.io_deq_bits_data_9_debug_id(_push_q_io_deq_bits_data_9_debug_id),
		.io_deq_bits_data_9_data(_push_q_io_deq_bits_data_9_data),
		.io_deq_bits_data_9_mask(_push_q_io_deq_bits_data_9_mask),
		.io_deq_bits_data_10_debug_id(_push_q_io_deq_bits_data_10_debug_id),
		.io_deq_bits_data_10_data(_push_q_io_deq_bits_data_10_data),
		.io_deq_bits_data_10_mask(_push_q_io_deq_bits_data_10_mask),
		.io_deq_bits_data_11_debug_id(_push_q_io_deq_bits_data_11_debug_id),
		.io_deq_bits_data_11_data(_push_q_io_deq_bits_data_11_data),
		.io_deq_bits_data_11_mask(_push_q_io_deq_bits_data_11_mask),
		.io_deq_bits_data_12_debug_id(_push_q_io_deq_bits_data_12_debug_id),
		.io_deq_bits_data_12_data(_push_q_io_deq_bits_data_12_data),
		.io_deq_bits_data_12_mask(_push_q_io_deq_bits_data_12_mask),
		.io_deq_bits_data_13_debug_id(_push_q_io_deq_bits_data_13_debug_id),
		.io_deq_bits_data_13_data(_push_q_io_deq_bits_data_13_data),
		.io_deq_bits_data_13_mask(_push_q_io_deq_bits_data_13_mask),
		.io_deq_bits_data_14_debug_id(_push_q_io_deq_bits_data_14_debug_id),
		.io_deq_bits_data_14_data(_push_q_io_deq_bits_data_14_data),
		.io_deq_bits_data_14_mask(_push_q_io_deq_bits_data_14_mask),
		.io_deq_bits_data_15_debug_id(_push_q_io_deq_bits_data_15_debug_id),
		.io_deq_bits_data_15_data(_push_q_io_deq_bits_data_15_data),
		.io_deq_bits_data_15_mask(_push_q_io_deq_bits_data_15_mask)
	);
	assign io_pop_ready = io_pop_ready_0;
	assign io_pop_data_0_debug_id = out_data_0_debug_id;
	assign io_pop_data_0_data = out_data_0_data;
	assign io_pop_data_0_mask = out_data_0_mask;
	assign io_pop_data_1_debug_id = (io_pop_bits_head[0] ? out_data_0_debug_id : out_data_1_debug_id);
	assign io_pop_data_1_data = (io_pop_bits_head[0] ? out_data_0_data : out_data_1_data);
	assign io_pop_data_1_mask = (io_pop_bits_head[0] ? out_data_0_mask : out_data_1_mask);
	assign io_pop_data_2_debug_id = _GEN_96[io_pop_bits_head[1:0] * 16+:16];
	assign io_pop_data_2_data = _GEN_97[io_pop_bits_head[1:0] * 8+:8];
	assign io_pop_data_2_mask = _GEN_98[io_pop_bits_head[1:0]];
	assign io_pop_data_3_debug_id = _GEN_99[io_pop_bits_head[1:0] * 16+:16];
	assign io_pop_data_3_data = _GEN_100[io_pop_bits_head[1:0] * 8+:8];
	assign io_pop_data_3_mask = _GEN_101[io_pop_bits_head[1:0]];
	assign io_pop_data_4_debug_id = _GEN_102[io_pop_bits_head[2:0] * 16+:16];
	assign io_pop_data_4_data = _GEN_103[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_4_mask = _GEN_104[io_pop_bits_head[2:0]];
	assign io_pop_data_5_debug_id = _GEN_105[io_pop_bits_head[2:0] * 16+:16];
	assign io_pop_data_5_data = _GEN_106[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_5_mask = _GEN_107[io_pop_bits_head[2:0]];
	assign io_pop_data_6_debug_id = _GEN_108[io_pop_bits_head[2:0] * 16+:16];
	assign io_pop_data_6_data = _GEN_109[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_6_mask = _GEN_110[io_pop_bits_head[2:0]];
	assign io_pop_data_7_debug_id = _GEN_111[io_pop_bits_head[2:0] * 16+:16];
	assign io_pop_data_7_data = _GEN_112[io_pop_bits_head[2:0] * 8+:8];
	assign io_pop_data_7_mask = _GEN_113[io_pop_bits_head[2:0]];
	assign io_pop_data_8_debug_id = _GEN_114[io_pop_bits_head * 16+:16];
	assign io_pop_data_8_data = _GEN_115[io_pop_bits_head * 8+:8];
	assign io_pop_data_8_mask = _GEN_116[io_pop_bits_head];
	assign io_pop_data_9_debug_id = _GEN_117[io_pop_bits_head * 16+:16];
	assign io_pop_data_9_data = _GEN_118[io_pop_bits_head * 8+:8];
	assign io_pop_data_9_mask = _GEN_119[io_pop_bits_head];
	assign io_pop_data_10_debug_id = _GEN_120[io_pop_bits_head * 16+:16];
	assign io_pop_data_10_data = _GEN_121[io_pop_bits_head * 8+:8];
	assign io_pop_data_10_mask = _GEN_122[io_pop_bits_head];
	assign io_pop_data_11_debug_id = _GEN_123[io_pop_bits_head * 16+:16];
	assign io_pop_data_11_data = _GEN_124[io_pop_bits_head * 8+:8];
	assign io_pop_data_11_mask = _GEN_125[io_pop_bits_head];
	assign io_pop_data_12_debug_id = _GEN_126[io_pop_bits_head * 16+:16];
	assign io_pop_data_12_data = _GEN_127[io_pop_bits_head * 8+:8];
	assign io_pop_data_12_mask = _GEN_128[io_pop_bits_head];
	assign io_pop_data_13_debug_id = _GEN_129[io_pop_bits_head * 16+:16];
	assign io_pop_data_13_data = _GEN_130[io_pop_bits_head * 8+:8];
	assign io_pop_data_13_mask = _GEN_131[io_pop_bits_head];
	assign io_pop_data_14_debug_id = _GEN_132[io_pop_bits_head * 16+:16];
	assign io_pop_data_14_data = _GEN_133[io_pop_bits_head * 8+:8];
	assign io_pop_data_14_mask = _GEN_134[io_pop_bits_head];
	assign io_pop_data_15_debug_id = _GEN_135[io_pop_bits_head * 16+:16];
	assign io_pop_data_15_data = _GEN_136[io_pop_bits_head * 8+:8];
	assign io_pop_data_15_mask = _GEN_137[io_pop_bits_head];
endmodule
module DCEQueue_5 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_head,
	io_enq_bits_tail,
	io_enq_bits_data_0_debug_id,
	io_enq_bits_data_0_data,
	io_enq_bits_data_0_mask,
	io_enq_bits_data_1_debug_id,
	io_enq_bits_data_1_data,
	io_enq_bits_data_1_mask,
	io_enq_bits_data_2_debug_id,
	io_enq_bits_data_2_data,
	io_enq_bits_data_2_mask,
	io_enq_bits_data_3_debug_id,
	io_enq_bits_data_3_data,
	io_enq_bits_data_3_mask,
	io_enq_bits_data_4_debug_id,
	io_enq_bits_data_4_data,
	io_enq_bits_data_4_mask,
	io_enq_bits_data_5_debug_id,
	io_enq_bits_data_5_data,
	io_enq_bits_data_5_mask,
	io_enq_bits_data_6_debug_id,
	io_enq_bits_data_6_data,
	io_enq_bits_data_6_mask,
	io_enq_bits_data_7_debug_id,
	io_enq_bits_data_7_data,
	io_enq_bits_data_7_mask,
	io_enq_bits_data_8_debug_id,
	io_enq_bits_data_8_data,
	io_enq_bits_data_8_mask,
	io_enq_bits_data_9_debug_id,
	io_enq_bits_data_9_data,
	io_enq_bits_data_9_mask,
	io_enq_bits_data_10_debug_id,
	io_enq_bits_data_10_data,
	io_enq_bits_data_10_mask,
	io_enq_bits_data_11_debug_id,
	io_enq_bits_data_11_data,
	io_enq_bits_data_11_mask,
	io_enq_bits_data_12_debug_id,
	io_enq_bits_data_12_data,
	io_enq_bits_data_12_mask,
	io_enq_bits_data_13_debug_id,
	io_enq_bits_data_13_data,
	io_enq_bits_data_13_mask,
	io_enq_bits_data_14_debug_id,
	io_enq_bits_data_14_data,
	io_enq_bits_data_14_mask,
	io_enq_bits_data_15_debug_id,
	io_enq_bits_data_15_data,
	io_enq_bits_data_15_mask,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_head,
	io_deq_bits_tail,
	io_deq_bits_data_0_debug_id,
	io_deq_bits_data_0_data,
	io_deq_bits_data_0_mask,
	io_deq_bits_data_1_debug_id,
	io_deq_bits_data_1_data,
	io_deq_bits_data_1_mask,
	io_deq_bits_data_2_debug_id,
	io_deq_bits_data_2_data,
	io_deq_bits_data_2_mask,
	io_deq_bits_data_3_debug_id,
	io_deq_bits_data_3_data,
	io_deq_bits_data_3_mask,
	io_deq_bits_data_4_debug_id,
	io_deq_bits_data_4_data,
	io_deq_bits_data_4_mask,
	io_deq_bits_data_5_debug_id,
	io_deq_bits_data_5_data,
	io_deq_bits_data_5_mask,
	io_deq_bits_data_6_debug_id,
	io_deq_bits_data_6_data,
	io_deq_bits_data_6_mask,
	io_deq_bits_data_7_debug_id,
	io_deq_bits_data_7_data,
	io_deq_bits_data_7_mask,
	io_deq_bits_data_8_debug_id,
	io_deq_bits_data_8_data,
	io_deq_bits_data_8_mask,
	io_deq_bits_data_9_debug_id,
	io_deq_bits_data_9_data,
	io_deq_bits_data_9_mask,
	io_deq_bits_data_10_debug_id,
	io_deq_bits_data_10_data,
	io_deq_bits_data_10_mask,
	io_deq_bits_data_11_debug_id,
	io_deq_bits_data_11_data,
	io_deq_bits_data_11_mask,
	io_deq_bits_data_12_debug_id,
	io_deq_bits_data_12_data,
	io_deq_bits_data_12_mask,
	io_deq_bits_data_13_debug_id,
	io_deq_bits_data_13_data,
	io_deq_bits_data_13_mask,
	io_deq_bits_data_14_debug_id,
	io_deq_bits_data_14_data,
	io_deq_bits_data_14_mask,
	io_deq_bits_data_15_debug_id,
	io_deq_bits_data_15_data,
	io_deq_bits_data_15_mask
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [3:0] io_enq_bits_head;
	input [3:0] io_enq_bits_tail;
	input [15:0] io_enq_bits_data_0_debug_id;
	input [7:0] io_enq_bits_data_0_data;
	input io_enq_bits_data_0_mask;
	input [15:0] io_enq_bits_data_1_debug_id;
	input [7:0] io_enq_bits_data_1_data;
	input io_enq_bits_data_1_mask;
	input [15:0] io_enq_bits_data_2_debug_id;
	input [7:0] io_enq_bits_data_2_data;
	input io_enq_bits_data_2_mask;
	input [15:0] io_enq_bits_data_3_debug_id;
	input [7:0] io_enq_bits_data_3_data;
	input io_enq_bits_data_3_mask;
	input [15:0] io_enq_bits_data_4_debug_id;
	input [7:0] io_enq_bits_data_4_data;
	input io_enq_bits_data_4_mask;
	input [15:0] io_enq_bits_data_5_debug_id;
	input [7:0] io_enq_bits_data_5_data;
	input io_enq_bits_data_5_mask;
	input [15:0] io_enq_bits_data_6_debug_id;
	input [7:0] io_enq_bits_data_6_data;
	input io_enq_bits_data_6_mask;
	input [15:0] io_enq_bits_data_7_debug_id;
	input [7:0] io_enq_bits_data_7_data;
	input io_enq_bits_data_7_mask;
	input [15:0] io_enq_bits_data_8_debug_id;
	input [7:0] io_enq_bits_data_8_data;
	input io_enq_bits_data_8_mask;
	input [15:0] io_enq_bits_data_9_debug_id;
	input [7:0] io_enq_bits_data_9_data;
	input io_enq_bits_data_9_mask;
	input [15:0] io_enq_bits_data_10_debug_id;
	input [7:0] io_enq_bits_data_10_data;
	input io_enq_bits_data_10_mask;
	input [15:0] io_enq_bits_data_11_debug_id;
	input [7:0] io_enq_bits_data_11_data;
	input io_enq_bits_data_11_mask;
	input [15:0] io_enq_bits_data_12_debug_id;
	input [7:0] io_enq_bits_data_12_data;
	input io_enq_bits_data_12_mask;
	input [15:0] io_enq_bits_data_13_debug_id;
	input [7:0] io_enq_bits_data_13_data;
	input io_enq_bits_data_13_mask;
	input [15:0] io_enq_bits_data_14_debug_id;
	input [7:0] io_enq_bits_data_14_data;
	input io_enq_bits_data_14_mask;
	input [15:0] io_enq_bits_data_15_debug_id;
	input [7:0] io_enq_bits_data_15_data;
	input io_enq_bits_data_15_mask;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [3:0] io_deq_bits_head;
	output wire [3:0] io_deq_bits_tail;
	output wire [15:0] io_deq_bits_data_0_debug_id;
	output wire [7:0] io_deq_bits_data_0_data;
	output wire io_deq_bits_data_0_mask;
	output wire [15:0] io_deq_bits_data_1_debug_id;
	output wire [7:0] io_deq_bits_data_1_data;
	output wire io_deq_bits_data_1_mask;
	output wire [15:0] io_deq_bits_data_2_debug_id;
	output wire [7:0] io_deq_bits_data_2_data;
	output wire io_deq_bits_data_2_mask;
	output wire [15:0] io_deq_bits_data_3_debug_id;
	output wire [7:0] io_deq_bits_data_3_data;
	output wire io_deq_bits_data_3_mask;
	output wire [15:0] io_deq_bits_data_4_debug_id;
	output wire [7:0] io_deq_bits_data_4_data;
	output wire io_deq_bits_data_4_mask;
	output wire [15:0] io_deq_bits_data_5_debug_id;
	output wire [7:0] io_deq_bits_data_5_data;
	output wire io_deq_bits_data_5_mask;
	output wire [15:0] io_deq_bits_data_6_debug_id;
	output wire [7:0] io_deq_bits_data_6_data;
	output wire io_deq_bits_data_6_mask;
	output wire [15:0] io_deq_bits_data_7_debug_id;
	output wire [7:0] io_deq_bits_data_7_data;
	output wire io_deq_bits_data_7_mask;
	output wire [15:0] io_deq_bits_data_8_debug_id;
	output wire [7:0] io_deq_bits_data_8_data;
	output wire io_deq_bits_data_8_mask;
	output wire [15:0] io_deq_bits_data_9_debug_id;
	output wire [7:0] io_deq_bits_data_9_data;
	output wire io_deq_bits_data_9_mask;
	output wire [15:0] io_deq_bits_data_10_debug_id;
	output wire [7:0] io_deq_bits_data_10_data;
	output wire io_deq_bits_data_10_mask;
	output wire [15:0] io_deq_bits_data_11_debug_id;
	output wire [7:0] io_deq_bits_data_11_data;
	output wire io_deq_bits_data_11_mask;
	output wire [15:0] io_deq_bits_data_12_debug_id;
	output wire [7:0] io_deq_bits_data_12_data;
	output wire io_deq_bits_data_12_mask;
	output wire [15:0] io_deq_bits_data_13_debug_id;
	output wire [7:0] io_deq_bits_data_13_data;
	output wire io_deq_bits_data_13_mask;
	output wire [15:0] io_deq_bits_data_14_debug_id;
	output wire [7:0] io_deq_bits_data_14_data;
	output wire io_deq_bits_data_14_mask;
	output wire [15:0] io_deq_bits_data_15_debug_id;
	output wire [7:0] io_deq_bits_data_15_data;
	output wire io_deq_bits_data_15_mask;
	reg [3:0] ram_0_head;
	reg [3:0] ram_0_tail;
	reg [15:0] ram_0_data_0_debug_id;
	reg [7:0] ram_0_data_0_data;
	reg ram_0_data_0_mask;
	reg [15:0] ram_0_data_1_debug_id;
	reg [7:0] ram_0_data_1_data;
	reg ram_0_data_1_mask;
	reg [15:0] ram_0_data_2_debug_id;
	reg [7:0] ram_0_data_2_data;
	reg ram_0_data_2_mask;
	reg [15:0] ram_0_data_3_debug_id;
	reg [7:0] ram_0_data_3_data;
	reg ram_0_data_3_mask;
	reg [15:0] ram_0_data_4_debug_id;
	reg [7:0] ram_0_data_4_data;
	reg ram_0_data_4_mask;
	reg [15:0] ram_0_data_5_debug_id;
	reg [7:0] ram_0_data_5_data;
	reg ram_0_data_5_mask;
	reg [15:0] ram_0_data_6_debug_id;
	reg [7:0] ram_0_data_6_data;
	reg ram_0_data_6_mask;
	reg [15:0] ram_0_data_7_debug_id;
	reg [7:0] ram_0_data_7_data;
	reg ram_0_data_7_mask;
	reg [15:0] ram_0_data_8_debug_id;
	reg [7:0] ram_0_data_8_data;
	reg ram_0_data_8_mask;
	reg [15:0] ram_0_data_9_debug_id;
	reg [7:0] ram_0_data_9_data;
	reg ram_0_data_9_mask;
	reg [15:0] ram_0_data_10_debug_id;
	reg [7:0] ram_0_data_10_data;
	reg ram_0_data_10_mask;
	reg [15:0] ram_0_data_11_debug_id;
	reg [7:0] ram_0_data_11_data;
	reg ram_0_data_11_mask;
	reg [15:0] ram_0_data_12_debug_id;
	reg [7:0] ram_0_data_12_data;
	reg ram_0_data_12_mask;
	reg [15:0] ram_0_data_13_debug_id;
	reg [7:0] ram_0_data_13_data;
	reg ram_0_data_13_mask;
	reg [15:0] ram_0_data_14_debug_id;
	reg [7:0] ram_0_data_14_data;
	reg ram_0_data_14_mask;
	reg [15:0] ram_0_data_15_debug_id;
	reg [7:0] ram_0_data_15_data;
	reg ram_0_data_15_mask;
	reg [3:0] ram_1_head;
	reg [3:0] ram_1_tail;
	reg [15:0] ram_1_data_0_debug_id;
	reg [7:0] ram_1_data_0_data;
	reg ram_1_data_0_mask;
	reg [15:0] ram_1_data_1_debug_id;
	reg [7:0] ram_1_data_1_data;
	reg ram_1_data_1_mask;
	reg [15:0] ram_1_data_2_debug_id;
	reg [7:0] ram_1_data_2_data;
	reg ram_1_data_2_mask;
	reg [15:0] ram_1_data_3_debug_id;
	reg [7:0] ram_1_data_3_data;
	reg ram_1_data_3_mask;
	reg [15:0] ram_1_data_4_debug_id;
	reg [7:0] ram_1_data_4_data;
	reg ram_1_data_4_mask;
	reg [15:0] ram_1_data_5_debug_id;
	reg [7:0] ram_1_data_5_data;
	reg ram_1_data_5_mask;
	reg [15:0] ram_1_data_6_debug_id;
	reg [7:0] ram_1_data_6_data;
	reg ram_1_data_6_mask;
	reg [15:0] ram_1_data_7_debug_id;
	reg [7:0] ram_1_data_7_data;
	reg ram_1_data_7_mask;
	reg [15:0] ram_1_data_8_debug_id;
	reg [7:0] ram_1_data_8_data;
	reg ram_1_data_8_mask;
	reg [15:0] ram_1_data_9_debug_id;
	reg [7:0] ram_1_data_9_data;
	reg ram_1_data_9_mask;
	reg [15:0] ram_1_data_10_debug_id;
	reg [7:0] ram_1_data_10_data;
	reg ram_1_data_10_mask;
	reg [15:0] ram_1_data_11_debug_id;
	reg [7:0] ram_1_data_11_data;
	reg ram_1_data_11_mask;
	reg [15:0] ram_1_data_12_debug_id;
	reg [7:0] ram_1_data_12_data;
	reg ram_1_data_12_mask;
	reg [15:0] ram_1_data_13_debug_id;
	reg [7:0] ram_1_data_13_data;
	reg ram_1_data_13_mask;
	reg [15:0] ram_1_data_14_debug_id;
	reg [7:0] ram_1_data_14_data;
	reg ram_1_data_14_mask;
	reg [15:0] ram_1_data_15_debug_id;
	reg [7:0] ram_1_data_15_data;
	reg ram_1_data_15_mask;
	reg wrap_1;
	reg wrap;
	reg maybe_full;
	wire ptr_match = wrap_1 == wrap;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire do_deq = io_deq_ready & ~empty;
	wire do_enq = ~full & io_enq_valid;
	always @(posedge clock) begin
		if (do_enq & ~wrap_1) begin
			ram_0_head <= io_enq_bits_head;
			ram_0_tail <= io_enq_bits_tail;
			ram_0_data_0_debug_id <= io_enq_bits_data_0_debug_id;
			ram_0_data_0_data <= io_enq_bits_data_0_data;
			ram_0_data_0_mask <= io_enq_bits_data_0_mask;
			ram_0_data_1_debug_id <= io_enq_bits_data_1_debug_id;
			ram_0_data_1_data <= io_enq_bits_data_1_data;
			ram_0_data_1_mask <= io_enq_bits_data_1_mask;
			ram_0_data_2_debug_id <= io_enq_bits_data_2_debug_id;
			ram_0_data_2_data <= io_enq_bits_data_2_data;
			ram_0_data_2_mask <= io_enq_bits_data_2_mask;
			ram_0_data_3_debug_id <= io_enq_bits_data_3_debug_id;
			ram_0_data_3_data <= io_enq_bits_data_3_data;
			ram_0_data_3_mask <= io_enq_bits_data_3_mask;
			ram_0_data_4_debug_id <= io_enq_bits_data_4_debug_id;
			ram_0_data_4_data <= io_enq_bits_data_4_data;
			ram_0_data_4_mask <= io_enq_bits_data_4_mask;
			ram_0_data_5_debug_id <= io_enq_bits_data_5_debug_id;
			ram_0_data_5_data <= io_enq_bits_data_5_data;
			ram_0_data_5_mask <= io_enq_bits_data_5_mask;
			ram_0_data_6_debug_id <= io_enq_bits_data_6_debug_id;
			ram_0_data_6_data <= io_enq_bits_data_6_data;
			ram_0_data_6_mask <= io_enq_bits_data_6_mask;
			ram_0_data_7_debug_id <= io_enq_bits_data_7_debug_id;
			ram_0_data_7_data <= io_enq_bits_data_7_data;
			ram_0_data_7_mask <= io_enq_bits_data_7_mask;
			ram_0_data_8_debug_id <= io_enq_bits_data_8_debug_id;
			ram_0_data_8_data <= io_enq_bits_data_8_data;
			ram_0_data_8_mask <= io_enq_bits_data_8_mask;
			ram_0_data_9_debug_id <= io_enq_bits_data_9_debug_id;
			ram_0_data_9_data <= io_enq_bits_data_9_data;
			ram_0_data_9_mask <= io_enq_bits_data_9_mask;
			ram_0_data_10_debug_id <= io_enq_bits_data_10_debug_id;
			ram_0_data_10_data <= io_enq_bits_data_10_data;
			ram_0_data_10_mask <= io_enq_bits_data_10_mask;
			ram_0_data_11_debug_id <= io_enq_bits_data_11_debug_id;
			ram_0_data_11_data <= io_enq_bits_data_11_data;
			ram_0_data_11_mask <= io_enq_bits_data_11_mask;
			ram_0_data_12_debug_id <= io_enq_bits_data_12_debug_id;
			ram_0_data_12_data <= io_enq_bits_data_12_data;
			ram_0_data_12_mask <= io_enq_bits_data_12_mask;
			ram_0_data_13_debug_id <= io_enq_bits_data_13_debug_id;
			ram_0_data_13_data <= io_enq_bits_data_13_data;
			ram_0_data_13_mask <= io_enq_bits_data_13_mask;
			ram_0_data_14_debug_id <= io_enq_bits_data_14_debug_id;
			ram_0_data_14_data <= io_enq_bits_data_14_data;
			ram_0_data_14_mask <= io_enq_bits_data_14_mask;
			ram_0_data_15_debug_id <= io_enq_bits_data_15_debug_id;
			ram_0_data_15_data <= io_enq_bits_data_15_data;
			ram_0_data_15_mask <= io_enq_bits_data_15_mask;
		end
		if (do_enq & wrap_1) begin
			ram_1_head <= io_enq_bits_head;
			ram_1_tail <= io_enq_bits_tail;
			ram_1_data_0_debug_id <= io_enq_bits_data_0_debug_id;
			ram_1_data_0_data <= io_enq_bits_data_0_data;
			ram_1_data_0_mask <= io_enq_bits_data_0_mask;
			ram_1_data_1_debug_id <= io_enq_bits_data_1_debug_id;
			ram_1_data_1_data <= io_enq_bits_data_1_data;
			ram_1_data_1_mask <= io_enq_bits_data_1_mask;
			ram_1_data_2_debug_id <= io_enq_bits_data_2_debug_id;
			ram_1_data_2_data <= io_enq_bits_data_2_data;
			ram_1_data_2_mask <= io_enq_bits_data_2_mask;
			ram_1_data_3_debug_id <= io_enq_bits_data_3_debug_id;
			ram_1_data_3_data <= io_enq_bits_data_3_data;
			ram_1_data_3_mask <= io_enq_bits_data_3_mask;
			ram_1_data_4_debug_id <= io_enq_bits_data_4_debug_id;
			ram_1_data_4_data <= io_enq_bits_data_4_data;
			ram_1_data_4_mask <= io_enq_bits_data_4_mask;
			ram_1_data_5_debug_id <= io_enq_bits_data_5_debug_id;
			ram_1_data_5_data <= io_enq_bits_data_5_data;
			ram_1_data_5_mask <= io_enq_bits_data_5_mask;
			ram_1_data_6_debug_id <= io_enq_bits_data_6_debug_id;
			ram_1_data_6_data <= io_enq_bits_data_6_data;
			ram_1_data_6_mask <= io_enq_bits_data_6_mask;
			ram_1_data_7_debug_id <= io_enq_bits_data_7_debug_id;
			ram_1_data_7_data <= io_enq_bits_data_7_data;
			ram_1_data_7_mask <= io_enq_bits_data_7_mask;
			ram_1_data_8_debug_id <= io_enq_bits_data_8_debug_id;
			ram_1_data_8_data <= io_enq_bits_data_8_data;
			ram_1_data_8_mask <= io_enq_bits_data_8_mask;
			ram_1_data_9_debug_id <= io_enq_bits_data_9_debug_id;
			ram_1_data_9_data <= io_enq_bits_data_9_data;
			ram_1_data_9_mask <= io_enq_bits_data_9_mask;
			ram_1_data_10_debug_id <= io_enq_bits_data_10_debug_id;
			ram_1_data_10_data <= io_enq_bits_data_10_data;
			ram_1_data_10_mask <= io_enq_bits_data_10_mask;
			ram_1_data_11_debug_id <= io_enq_bits_data_11_debug_id;
			ram_1_data_11_data <= io_enq_bits_data_11_data;
			ram_1_data_11_mask <= io_enq_bits_data_11_mask;
			ram_1_data_12_debug_id <= io_enq_bits_data_12_debug_id;
			ram_1_data_12_data <= io_enq_bits_data_12_data;
			ram_1_data_12_mask <= io_enq_bits_data_12_mask;
			ram_1_data_13_debug_id <= io_enq_bits_data_13_debug_id;
			ram_1_data_13_data <= io_enq_bits_data_13_data;
			ram_1_data_13_mask <= io_enq_bits_data_13_mask;
			ram_1_data_14_debug_id <= io_enq_bits_data_14_debug_id;
			ram_1_data_14_data <= io_enq_bits_data_14_data;
			ram_1_data_14_mask <= io_enq_bits_data_14_mask;
			ram_1_data_15_debug_id <= io_enq_bits_data_15_debug_id;
			ram_1_data_15_data <= io_enq_bits_data_15_data;
			ram_1_data_15_mask <= io_enq_bits_data_15_mask;
		end
		if (reset) begin
			wrap_1 <= 1'h0;
			wrap <= 1'h0;
			maybe_full <= 1'h0;
		end
		else begin
			if (do_enq)
				wrap_1 <= wrap_1 - 1'h1;
			if (do_deq)
				wrap <= wrap - 1'h1;
			if (~(do_enq == do_deq))
				maybe_full <= do_enq;
		end
	end
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_head = (wrap ? ram_1_head : ram_0_head);
	assign io_deq_bits_tail = (wrap ? ram_1_tail : ram_0_tail);
	assign io_deq_bits_data_0_debug_id = (wrap ? ram_1_data_0_debug_id : ram_0_data_0_debug_id);
	assign io_deq_bits_data_0_data = (wrap ? ram_1_data_0_data : ram_0_data_0_data);
	assign io_deq_bits_data_0_mask = (wrap ? ram_1_data_0_mask : ram_0_data_0_mask);
	assign io_deq_bits_data_1_debug_id = (wrap ? ram_1_data_1_debug_id : ram_0_data_1_debug_id);
	assign io_deq_bits_data_1_data = (wrap ? ram_1_data_1_data : ram_0_data_1_data);
	assign io_deq_bits_data_1_mask = (wrap ? ram_1_data_1_mask : ram_0_data_1_mask);
	assign io_deq_bits_data_2_debug_id = (wrap ? ram_1_data_2_debug_id : ram_0_data_2_debug_id);
	assign io_deq_bits_data_2_data = (wrap ? ram_1_data_2_data : ram_0_data_2_data);
	assign io_deq_bits_data_2_mask = (wrap ? ram_1_data_2_mask : ram_0_data_2_mask);
	assign io_deq_bits_data_3_debug_id = (wrap ? ram_1_data_3_debug_id : ram_0_data_3_debug_id);
	assign io_deq_bits_data_3_data = (wrap ? ram_1_data_3_data : ram_0_data_3_data);
	assign io_deq_bits_data_3_mask = (wrap ? ram_1_data_3_mask : ram_0_data_3_mask);
	assign io_deq_bits_data_4_debug_id = (wrap ? ram_1_data_4_debug_id : ram_0_data_4_debug_id);
	assign io_deq_bits_data_4_data = (wrap ? ram_1_data_4_data : ram_0_data_4_data);
	assign io_deq_bits_data_4_mask = (wrap ? ram_1_data_4_mask : ram_0_data_4_mask);
	assign io_deq_bits_data_5_debug_id = (wrap ? ram_1_data_5_debug_id : ram_0_data_5_debug_id);
	assign io_deq_bits_data_5_data = (wrap ? ram_1_data_5_data : ram_0_data_5_data);
	assign io_deq_bits_data_5_mask = (wrap ? ram_1_data_5_mask : ram_0_data_5_mask);
	assign io_deq_bits_data_6_debug_id = (wrap ? ram_1_data_6_debug_id : ram_0_data_6_debug_id);
	assign io_deq_bits_data_6_data = (wrap ? ram_1_data_6_data : ram_0_data_6_data);
	assign io_deq_bits_data_6_mask = (wrap ? ram_1_data_6_mask : ram_0_data_6_mask);
	assign io_deq_bits_data_7_debug_id = (wrap ? ram_1_data_7_debug_id : ram_0_data_7_debug_id);
	assign io_deq_bits_data_7_data = (wrap ? ram_1_data_7_data : ram_0_data_7_data);
	assign io_deq_bits_data_7_mask = (wrap ? ram_1_data_7_mask : ram_0_data_7_mask);
	assign io_deq_bits_data_8_debug_id = (wrap ? ram_1_data_8_debug_id : ram_0_data_8_debug_id);
	assign io_deq_bits_data_8_data = (wrap ? ram_1_data_8_data : ram_0_data_8_data);
	assign io_deq_bits_data_8_mask = (wrap ? ram_1_data_8_mask : ram_0_data_8_mask);
	assign io_deq_bits_data_9_debug_id = (wrap ? ram_1_data_9_debug_id : ram_0_data_9_debug_id);
	assign io_deq_bits_data_9_data = (wrap ? ram_1_data_9_data : ram_0_data_9_data);
	assign io_deq_bits_data_9_mask = (wrap ? ram_1_data_9_mask : ram_0_data_9_mask);
	assign io_deq_bits_data_10_debug_id = (wrap ? ram_1_data_10_debug_id : ram_0_data_10_debug_id);
	assign io_deq_bits_data_10_data = (wrap ? ram_1_data_10_data : ram_0_data_10_data);
	assign io_deq_bits_data_10_mask = (wrap ? ram_1_data_10_mask : ram_0_data_10_mask);
	assign io_deq_bits_data_11_debug_id = (wrap ? ram_1_data_11_debug_id : ram_0_data_11_debug_id);
	assign io_deq_bits_data_11_data = (wrap ? ram_1_data_11_data : ram_0_data_11_data);
	assign io_deq_bits_data_11_mask = (wrap ? ram_1_data_11_mask : ram_0_data_11_mask);
	assign io_deq_bits_data_12_debug_id = (wrap ? ram_1_data_12_debug_id : ram_0_data_12_debug_id);
	assign io_deq_bits_data_12_data = (wrap ? ram_1_data_12_data : ram_0_data_12_data);
	assign io_deq_bits_data_12_mask = (wrap ? ram_1_data_12_mask : ram_0_data_12_mask);
	assign io_deq_bits_data_13_debug_id = (wrap ? ram_1_data_13_debug_id : ram_0_data_13_debug_id);
	assign io_deq_bits_data_13_data = (wrap ? ram_1_data_13_data : ram_0_data_13_data);
	assign io_deq_bits_data_13_mask = (wrap ? ram_1_data_13_mask : ram_0_data_13_mask);
	assign io_deq_bits_data_14_debug_id = (wrap ? ram_1_data_14_debug_id : ram_0_data_14_debug_id);
	assign io_deq_bits_data_14_data = (wrap ? ram_1_data_14_data : ram_0_data_14_data);
	assign io_deq_bits_data_14_mask = (wrap ? ram_1_data_14_mask : ram_0_data_14_mask);
	assign io_deq_bits_data_15_debug_id = (wrap ? ram_1_data_15_debug_id : ram_0_data_15_debug_id);
	assign io_deq_bits_data_15_data = (wrap ? ram_1_data_15_data : ram_0_data_15_data);
	assign io_deq_bits_data_15_mask = (wrap ? ram_1_data_15_mask : ram_0_data_15_mask);
endmodule
module DCEQueue_6 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_masked,
	io_enq_bits_last,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_masked,
	io_deq_bits_last
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input io_enq_bits_masked;
	input io_enq_bits_last;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire io_deq_bits_masked;
	output wire io_deq_bits_last;
	reg ram_0_masked;
	reg ram_0_last;
	reg ram_1_masked;
	reg ram_1_last;
	reg ram_2_masked;
	reg ram_2_last;
	reg ram_3_masked;
	reg ram_3_last;
	reg ram_4_masked;
	reg ram_4_last;
	reg ram_5_masked;
	reg ram_5_last;
	reg ram_6_masked;
	reg ram_6_last;
	reg ram_7_masked;
	reg ram_7_last;
	reg ram_8_masked;
	reg ram_8_last;
	reg ram_9_masked;
	reg ram_9_last;
	reg ram_10_masked;
	reg ram_10_last;
	reg ram_11_masked;
	reg ram_11_last;
	reg ram_12_masked;
	reg ram_12_last;
	reg ram_13_masked;
	reg ram_13_last;
	reg ram_14_masked;
	reg ram_14_last;
	reg ram_15_masked;
	reg ram_15_last;
	reg [3:0] enq_ptr_value;
	reg [3:0] deq_ptr_value;
	reg maybe_full;
	wire ptr_match = enq_ptr_value == deq_ptr_value;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire [15:0] _GEN = {ram_15_masked, ram_14_masked, ram_13_masked, ram_12_masked, ram_11_masked, ram_10_masked, ram_9_masked, ram_8_masked, ram_7_masked, ram_6_masked, ram_5_masked, ram_4_masked, ram_3_masked, ram_2_masked, ram_1_masked, ram_0_masked};
	wire [15:0] _GEN_0 = {ram_15_last, ram_14_last, ram_13_last, ram_12_last, ram_11_last, ram_10_last, ram_9_last, ram_8_last, ram_7_last, ram_6_last, ram_5_last, ram_4_last, ram_3_last, ram_2_last, ram_1_last, ram_0_last};
	wire do_deq = io_deq_ready & ~empty;
	wire do_enq = ~full & io_enq_valid;
	always @(posedge clock) begin
		if (do_enq & (enq_ptr_value == 4'h0)) begin
			ram_0_masked <= io_enq_bits_masked;
			ram_0_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h1)) begin
			ram_1_masked <= io_enq_bits_masked;
			ram_1_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h2)) begin
			ram_2_masked <= io_enq_bits_masked;
			ram_2_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h3)) begin
			ram_3_masked <= io_enq_bits_masked;
			ram_3_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h4)) begin
			ram_4_masked <= io_enq_bits_masked;
			ram_4_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h5)) begin
			ram_5_masked <= io_enq_bits_masked;
			ram_5_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h6)) begin
			ram_6_masked <= io_enq_bits_masked;
			ram_6_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h7)) begin
			ram_7_masked <= io_enq_bits_masked;
			ram_7_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h8)) begin
			ram_8_masked <= io_enq_bits_masked;
			ram_8_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'h9)) begin
			ram_9_masked <= io_enq_bits_masked;
			ram_9_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'ha)) begin
			ram_10_masked <= io_enq_bits_masked;
			ram_10_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'hb)) begin
			ram_11_masked <= io_enq_bits_masked;
			ram_11_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'hc)) begin
			ram_12_masked <= io_enq_bits_masked;
			ram_12_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'hd)) begin
			ram_13_masked <= io_enq_bits_masked;
			ram_13_last <= io_enq_bits_last;
		end
		if (do_enq & (enq_ptr_value == 4'he)) begin
			ram_14_masked <= io_enq_bits_masked;
			ram_14_last <= io_enq_bits_last;
		end
		if (do_enq & (&enq_ptr_value)) begin
			ram_15_masked <= io_enq_bits_masked;
			ram_15_last <= io_enq_bits_last;
		end
		if (reset) begin
			enq_ptr_value <= 4'h0;
			deq_ptr_value <= 4'h0;
			maybe_full <= 1'h0;
		end
		else begin
			if (do_enq)
				enq_ptr_value <= enq_ptr_value + 4'h1;
			if (do_deq)
				deq_ptr_value <= deq_ptr_value + 4'h1;
			if (~(do_enq == do_deq))
				maybe_full <= do_enq;
		end
	end
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_masked = _GEN[deq_ptr_value];
	assign io_deq_bits_last = _GEN_0[deq_ptr_value];
endmodule
module DCEQueue_7 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_sifq_head,
	io_enq_bits_sifq_tail,
	io_enq_bits_sifq_masked,
	io_enq_bits_sifq_last,
	io_enq_bits_sifq_lsiq_id,
	io_enq_bits_request_addr,
	io_enq_bits_request_tag,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_sifq_head,
	io_deq_bits_sifq_tail,
	io_deq_bits_sifq_masked,
	io_deq_bits_sifq_last,
	io_deq_bits_sifq_lsiq_id,
	io_deq_bits_request_addr,
	io_deq_bits_request_tag
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [3:0] io_enq_bits_sifq_head;
	input [3:0] io_enq_bits_sifq_tail;
	input io_enq_bits_sifq_masked;
	input io_enq_bits_sifq_last;
	input [1:0] io_enq_bits_sifq_lsiq_id;
	input [39:0] io_enq_bits_request_addr;
	input [3:0] io_enq_bits_request_tag;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [3:0] io_deq_bits_sifq_head;
	output wire [3:0] io_deq_bits_sifq_tail;
	output wire io_deq_bits_sifq_masked;
	output wire io_deq_bits_sifq_last;
	output wire [1:0] io_deq_bits_sifq_lsiq_id;
	output wire [39:0] io_deq_bits_request_addr;
	output wire [3:0] io_deq_bits_request_tag;
	reg [3:0] ram_0_sifq_head;
	reg [3:0] ram_0_sifq_tail;
	reg ram_0_sifq_masked;
	reg ram_0_sifq_last;
	reg [1:0] ram_0_sifq_lsiq_id;
	reg [39:0] ram_0_request_addr;
	reg [3:0] ram_0_request_tag;
	reg [3:0] ram_1_sifq_head;
	reg [3:0] ram_1_sifq_tail;
	reg ram_1_sifq_masked;
	reg ram_1_sifq_last;
	reg [1:0] ram_1_sifq_lsiq_id;
	reg [39:0] ram_1_request_addr;
	reg [3:0] ram_1_request_tag;
	reg wrap_1;
	reg wrap;
	reg maybe_full;
	wire ptr_match = wrap_1 == wrap;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire do_deq = io_deq_ready & ~empty;
	wire do_enq = ~full & io_enq_valid;
	always @(posedge clock) begin
		if (do_enq & ~wrap_1) begin
			ram_0_sifq_head <= io_enq_bits_sifq_head;
			ram_0_sifq_tail <= io_enq_bits_sifq_tail;
			ram_0_sifq_masked <= io_enq_bits_sifq_masked;
			ram_0_sifq_last <= io_enq_bits_sifq_last;
			ram_0_sifq_lsiq_id <= io_enq_bits_sifq_lsiq_id;
			ram_0_request_addr <= io_enq_bits_request_addr;
			ram_0_request_tag <= io_enq_bits_request_tag;
		end
		if (do_enq & wrap_1) begin
			ram_1_sifq_head <= io_enq_bits_sifq_head;
			ram_1_sifq_tail <= io_enq_bits_sifq_tail;
			ram_1_sifq_masked <= io_enq_bits_sifq_masked;
			ram_1_sifq_last <= io_enq_bits_sifq_last;
			ram_1_sifq_lsiq_id <= io_enq_bits_sifq_lsiq_id;
			ram_1_request_addr <= io_enq_bits_request_addr;
			ram_1_request_tag <= io_enq_bits_request_tag;
		end
		if (reset) begin
			wrap_1 <= 1'h0;
			wrap <= 1'h0;
			maybe_full <= 1'h0;
		end
		else begin
			if (do_enq)
				wrap_1 <= wrap_1 - 1'h1;
			if (do_deq)
				wrap <= wrap - 1'h1;
			if (~(do_enq == do_deq))
				maybe_full <= do_enq;
		end
	end
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_sifq_head = (wrap ? ram_1_sifq_head : ram_0_sifq_head);
	assign io_deq_bits_sifq_tail = (wrap ? ram_1_sifq_tail : ram_0_sifq_tail);
	assign io_deq_bits_sifq_masked = (wrap ? ram_1_sifq_masked : ram_0_sifq_masked);
	assign io_deq_bits_sifq_last = (wrap ? ram_1_sifq_last : ram_0_sifq_last);
	assign io_deq_bits_sifq_lsiq_id = (wrap ? ram_1_sifq_lsiq_id : ram_0_sifq_lsiq_id);
	assign io_deq_bits_request_addr = (wrap ? ram_1_request_addr : ram_0_request_addr);
	assign io_deq_bits_request_tag = (wrap ? ram_1_request_tag : ram_0_request_tag);
endmodule
module LoadOrderBuffer (
	clock,
	reset,
	io_reserve_ready,
	io_reserve_valid,
	io_reserve_bits,
	io_entry_head,
	io_entry_tail,
	io_entry_masked,
	io_entry_lsiq_id,
	io_entry_page_offset,
	io_push_valid,
	io_push_bits_data,
	io_push_bits_tag,
	io_replay_liq_id,
	io_replay_ready,
	io_replay_valid,
	io_replay_bits_addr,
	io_replay_bits_tag,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_head,
	io_deq_bits_tail,
	io_deq_data
);
	input clock;
	input reset;
	input io_reserve_ready;
	output wire io_reserve_valid;
	output wire [2:0] io_reserve_bits;
	input [3:0] io_entry_head;
	input [3:0] io_entry_tail;
	input io_entry_masked;
	input [1:0] io_entry_lsiq_id;
	input [11:0] io_entry_page_offset;
	input io_push_valid;
	input [127:0] io_push_bits_data;
	input [2:0] io_push_bits_tag;
	output wire [1:0] io_replay_liq_id;
	input io_replay_ready;
	output wire io_replay_valid;
	output wire [39:0] io_replay_bits_addr;
	output wire [3:0] io_replay_bits_tag;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [3:0] io_deq_bits_head;
	output wire [3:0] io_deq_bits_tail;
	output wire [127:0] io_deq_data;
	reg valids_0;
	reg valids_1;
	reg valids_2;
	reg valids_3;
	reg valids_4;
	reg valids_5;
	reg valids_6;
	reg valids_7;
	reg must_replay_0;
	reg must_replay_1;
	reg must_replay_2;
	reg must_replay_3;
	reg must_replay_4;
	reg must_replay_5;
	reg must_replay_6;
	reg must_replay_7;
	reg [3:0] entries_0_head;
	reg [3:0] entries_0_tail;
	reg entries_0_masked;
	reg [1:0] entries_0_lsiq_id;
	reg [11:0] entries_0_page_offset;
	reg [3:0] entries_1_head;
	reg [3:0] entries_1_tail;
	reg entries_1_masked;
	reg [1:0] entries_1_lsiq_id;
	reg [11:0] entries_1_page_offset;
	reg [3:0] entries_2_head;
	reg [3:0] entries_2_tail;
	reg entries_2_masked;
	reg [1:0] entries_2_lsiq_id;
	reg [11:0] entries_2_page_offset;
	reg [3:0] entries_3_head;
	reg [3:0] entries_3_tail;
	reg entries_3_masked;
	reg [1:0] entries_3_lsiq_id;
	reg [11:0] entries_3_page_offset;
	reg [3:0] entries_4_head;
	reg [3:0] entries_4_tail;
	reg entries_4_masked;
	reg [1:0] entries_4_lsiq_id;
	reg [11:0] entries_4_page_offset;
	reg [3:0] entries_5_head;
	reg [3:0] entries_5_tail;
	reg entries_5_masked;
	reg [1:0] entries_5_lsiq_id;
	reg [11:0] entries_5_page_offset;
	reg [3:0] entries_6_head;
	reg [3:0] entries_6_tail;
	reg entries_6_masked;
	reg [1:0] entries_6_lsiq_id;
	reg [11:0] entries_6_page_offset;
	reg [3:0] entries_7_head;
	reg [3:0] entries_7_tail;
	reg entries_7_masked;
	reg [1:0] entries_7_lsiq_id;
	reg [11:0] entries_7_page_offset;
	reg rob_idxs_0;
	reg rob_idxs_1;
	reg rob_idxs_2;
	reg rob_idxs_3;
	reg rob_idxs_4;
	reg rob_idxs_5;
	reg rob_idxs_6;
	reg rob_idxs_7;
	reg [127:0] rob_0;
	reg [127:0] rob_1;
	reg rob_next;
	reg rob_valids_1;
	reg [2:0] enq_ptr_value;
	reg [2:0] deq_ptr_value;
	reg maybe_full;
	wire _replay_valid_T = must_replay_0 | must_replay_1;
	wire ptr_match = enq_ptr_value == deq_ptr_value;
	wire io_reserve_valid_0 = ~(ptr_match & maybe_full) & ~((((((_replay_valid_T | must_replay_2) | must_replay_3) | must_replay_4) | must_replay_5) | must_replay_6) | must_replay_7);
	wire _io_deq_valid_T_1 = io_push_bits_tag == deq_ptr_value;
	wire [7:0] _GEN = {valids_7, valids_6, valids_5, valids_4, valids_3, valids_2, valids_1, valids_0};
	wire _GEN_0 = _GEN[deq_ptr_value];
	wire io_deq_valid_0 = ~(ptr_match & ~maybe_full) & (_GEN_0 | (io_push_valid & _io_deq_valid_T_1));
	wire [31:0] _GEN_1 = {entries_7_head, entries_6_head, entries_5_head, entries_4_head, entries_3_head, entries_2_head, entries_1_head, entries_0_head};
	wire [31:0] _GEN_2 = {entries_7_tail, entries_6_tail, entries_5_tail, entries_4_tail, entries_3_tail, entries_2_tail, entries_1_tail, entries_0_tail};
	wire [7:0] _GEN_3 = {rob_idxs_7, rob_idxs_6, rob_idxs_5, rob_idxs_4, rob_idxs_3, rob_idxs_2, rob_idxs_1, rob_idxs_0};
	wire _GEN_4 = _GEN_3[deq_ptr_value];
	wire replay_valid = (((((_replay_valid_T | must_replay_2) | must_replay_3) | must_replay_4) | must_replay_5) | must_replay_6) | must_replay_7;
	wire [2:0] next_replay_idx = (must_replay_0 & (deq_ptr_value == 3'h0) ? 3'h0 : (must_replay_1 & (deq_ptr_value < 3'h2) ? 3'h1 : (must_replay_2 & (deq_ptr_value < 3'h3) ? 3'h2 : (must_replay_3 & ~deq_ptr_value[2] ? 3'h3 : (must_replay_4 & (deq_ptr_value < 3'h5) ? 3'h4 : (must_replay_5 & (deq_ptr_value[2:1] != 2'h3) ? 3'h5 : (must_replay_6 & (deq_ptr_value != 3'h7) ? 3'h6 : (must_replay_7 ? 3'h7 : (must_replay_0 ? 3'h0 : (must_replay_1 ? 3'h1 : (must_replay_2 ? 3'h2 : (must_replay_3 ? 3'h3 : (must_replay_4 ? 3'h4 : (must_replay_5 ? 3'h5 : {2'h3, ~must_replay_6}))))))))))))));
	wire [15:0] _GEN_5 = {entries_7_lsiq_id, entries_6_lsiq_id, entries_5_lsiq_id, entries_4_lsiq_id, entries_3_lsiq_id, entries_2_lsiq_id, entries_1_lsiq_id, entries_0_lsiq_id};
	wire [95:0] _GEN_6 = {entries_7_page_offset, entries_6_page_offset, entries_5_page_offset, entries_4_page_offset, entries_3_page_offset, entries_2_page_offset, entries_1_page_offset, entries_0_page_offset};
	wire _GEN_7 = io_deq_ready & io_deq_valid_0;
	wire [7:0] _GEN_8 = {entries_7_masked, entries_6_masked, entries_5_masked, entries_4_masked, entries_3_masked, entries_2_masked, entries_1_masked, entries_0_masked};
	wire _GEN_9 = _GEN_0 & ~_GEN_8[deq_ptr_value];
	wire _GEN_10 = io_replay_ready & replay_valid;
	wire rob_full = rob_next & rob_valids_1;
	wire _maybe_full_T = io_reserve_ready & io_reserve_valid_0;
	wire _GEN_11 = _maybe_full_T & (enq_ptr_value == 3'h0);
	wire _GEN_12 = _maybe_full_T & (enq_ptr_value == 3'h1);
	wire _GEN_13 = _maybe_full_T & (enq_ptr_value == 3'h2);
	wire _GEN_14 = _maybe_full_T & (enq_ptr_value == 3'h3);
	wire _GEN_15 = _maybe_full_T & (enq_ptr_value == 3'h4);
	wire _GEN_16 = _maybe_full_T & (enq_ptr_value == 3'h5);
	wire _GEN_17 = _maybe_full_T & (enq_ptr_value == 3'h6);
	wire _GEN_18 = _maybe_full_T & (&enq_ptr_value);
	wire _GEN_19 = io_push_valid & ~(_io_deq_valid_T_1 & io_deq_ready);
	wire _GEN_20 = io_push_bits_tag == 3'h0;
	wire _GEN_21 = io_push_bits_tag == 3'h1;
	wire _GEN_22 = io_push_bits_tag == 3'h2;
	wire _GEN_23 = io_push_bits_tag == 3'h3;
	wire _GEN_24 = io_push_bits_tag == 3'h4;
	wire _GEN_25 = io_push_bits_tag == 3'h5;
	wire _GEN_26 = io_push_bits_tag == 3'h6;
	always @(posedge clock) begin
		if (reset) begin
			valids_0 <= 1'h0;
			valids_1 <= 1'h0;
			valids_2 <= 1'h0;
			valids_3 <= 1'h0;
			valids_4 <= 1'h0;
			valids_5 <= 1'h0;
			valids_6 <= 1'h0;
			valids_7 <= 1'h0;
			must_replay_0 <= 1'h0;
			must_replay_1 <= 1'h0;
			must_replay_2 <= 1'h0;
			must_replay_3 <= 1'h0;
			must_replay_4 <= 1'h0;
			must_replay_5 <= 1'h0;
			must_replay_6 <= 1'h0;
			must_replay_7 <= 1'h0;
			rob_next <= 1'h0;
			rob_valids_1 <= 1'h0;
			enq_ptr_value <= 3'h0;
			deq_ptr_value <= 3'h0;
			maybe_full <= 1'h0;
		end
		else begin
			valids_0 <= ~(_GEN_7 & (deq_ptr_value == 3'h0)) & (((_GEN_19 & ~rob_full) & _GEN_20) | (_GEN_11 ? io_entry_masked : valids_0));
			valids_1 <= ~(_GEN_7 & (deq_ptr_value == 3'h1)) & (((_GEN_19 & ~rob_full) & _GEN_21) | (_GEN_12 ? io_entry_masked : valids_1));
			valids_2 <= ~(_GEN_7 & (deq_ptr_value == 3'h2)) & (((_GEN_19 & ~rob_full) & _GEN_22) | (_GEN_13 ? io_entry_masked : valids_2));
			valids_3 <= ~(_GEN_7 & (deq_ptr_value == 3'h3)) & (((_GEN_19 & ~rob_full) & _GEN_23) | (_GEN_14 ? io_entry_masked : valids_3));
			valids_4 <= ~(_GEN_7 & (deq_ptr_value == 3'h4)) & (((_GEN_19 & ~rob_full) & _GEN_24) | (_GEN_15 ? io_entry_masked : valids_4));
			valids_5 <= ~(_GEN_7 & (deq_ptr_value == 3'h5)) & (((_GEN_19 & ~rob_full) & _GEN_25) | (_GEN_16 ? io_entry_masked : valids_5));
			valids_6 <= ~(_GEN_7 & (deq_ptr_value == 3'h6)) & (((_GEN_19 & ~rob_full) & _GEN_26) | (_GEN_17 ? io_entry_masked : valids_6));
			valids_7 <= ~(_GEN_7 & (&deq_ptr_value)) & (((_GEN_19 & ~rob_full) & (&io_push_bits_tag)) | (_GEN_18 ? io_entry_masked : valids_7));
			must_replay_0 <= ~(_GEN_10 & (next_replay_idx == 3'h0)) & (((_GEN_19 & rob_full) & _GEN_20) | must_replay_0);
			must_replay_1 <= ~(_GEN_10 & (next_replay_idx == 3'h1)) & (((_GEN_19 & rob_full) & _GEN_21) | must_replay_1);
			must_replay_2 <= ~(_GEN_10 & (next_replay_idx == 3'h2)) & (((_GEN_19 & rob_full) & _GEN_22) | must_replay_2);
			must_replay_3 <= ~(_GEN_10 & (next_replay_idx == 3'h3)) & (((_GEN_19 & rob_full) & _GEN_23) | must_replay_3);
			must_replay_4 <= ~(_GEN_10 & (next_replay_idx == 3'h4)) & (((_GEN_19 & rob_full) & _GEN_24) | must_replay_4);
			must_replay_5 <= ~(_GEN_10 & (next_replay_idx == 3'h5)) & (((_GEN_19 & rob_full) & _GEN_25) | must_replay_5);
			must_replay_6 <= ~(_GEN_10 & (next_replay_idx == 3'h6)) & (((_GEN_19 & rob_full) & _GEN_26) | must_replay_6);
			must_replay_7 <= ~(_GEN_10 & (&next_replay_idx)) & (((_GEN_19 & rob_full) & (&io_push_bits_tag)) | must_replay_7);
			rob_next <= ~((_GEN_7 & _GEN_9) & ~_GEN_4) & ((_GEN_19 & ~rob_full) | rob_next);
			rob_valids_1 <= ~((_GEN_7 & _GEN_9) & _GEN_4) & (((_GEN_19 & ~rob_full) & rob_next) | rob_valids_1);
			if (_maybe_full_T)
				enq_ptr_value <= enq_ptr_value + 3'h1;
			if (_GEN_7)
				deq_ptr_value <= deq_ptr_value + 3'h1;
			if (~(_maybe_full_T == _GEN_7))
				maybe_full <= _maybe_full_T;
		end
		if (_GEN_11) begin
			entries_0_head <= io_entry_head;
			entries_0_tail <= io_entry_tail;
			entries_0_masked <= io_entry_masked;
			entries_0_lsiq_id <= io_entry_lsiq_id;
			entries_0_page_offset <= io_entry_page_offset;
		end
		if (_GEN_12) begin
			entries_1_head <= io_entry_head;
			entries_1_tail <= io_entry_tail;
			entries_1_masked <= io_entry_masked;
			entries_1_lsiq_id <= io_entry_lsiq_id;
			entries_1_page_offset <= io_entry_page_offset;
		end
		if (_GEN_13) begin
			entries_2_head <= io_entry_head;
			entries_2_tail <= io_entry_tail;
			entries_2_masked <= io_entry_masked;
			entries_2_lsiq_id <= io_entry_lsiq_id;
			entries_2_page_offset <= io_entry_page_offset;
		end
		if (_GEN_14) begin
			entries_3_head <= io_entry_head;
			entries_3_tail <= io_entry_tail;
			entries_3_masked <= io_entry_masked;
			entries_3_lsiq_id <= io_entry_lsiq_id;
			entries_3_page_offset <= io_entry_page_offset;
		end
		if (_GEN_15) begin
			entries_4_head <= io_entry_head;
			entries_4_tail <= io_entry_tail;
			entries_4_masked <= io_entry_masked;
			entries_4_lsiq_id <= io_entry_lsiq_id;
			entries_4_page_offset <= io_entry_page_offset;
		end
		if (_GEN_16) begin
			entries_5_head <= io_entry_head;
			entries_5_tail <= io_entry_tail;
			entries_5_masked <= io_entry_masked;
			entries_5_lsiq_id <= io_entry_lsiq_id;
			entries_5_page_offset <= io_entry_page_offset;
		end
		if (_GEN_17) begin
			entries_6_head <= io_entry_head;
			entries_6_tail <= io_entry_tail;
			entries_6_masked <= io_entry_masked;
			entries_6_lsiq_id <= io_entry_lsiq_id;
			entries_6_page_offset <= io_entry_page_offset;
		end
		if (_GEN_18) begin
			entries_7_head <= io_entry_head;
			entries_7_tail <= io_entry_tail;
			entries_7_masked <= io_entry_masked;
			entries_7_lsiq_id <= io_entry_lsiq_id;
			entries_7_page_offset <= io_entry_page_offset;
		end
		if ((~_GEN_19 | rob_full) | ~_GEN_20)
			;
		else
			rob_idxs_0 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_21)
			;
		else
			rob_idxs_1 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_22)
			;
		else
			rob_idxs_2 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_23)
			;
		else
			rob_idxs_3 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_24)
			;
		else
			rob_idxs_4 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_25)
			;
		else
			rob_idxs_5 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~_GEN_26)
			;
		else
			rob_idxs_6 <= rob_next;
		if ((~_GEN_19 | rob_full) | ~(&io_push_bits_tag))
			;
		else
			rob_idxs_7 <= rob_next;
		if ((~_GEN_19 | rob_full) | rob_next)
			;
		else
			rob_0 <= io_push_bits_data;
		if ((~_GEN_19 | rob_full) | ~rob_next)
			;
		else
			rob_1 <= io_push_bits_data;
	end
	assign io_reserve_valid = io_reserve_valid_0;
	assign io_reserve_bits = enq_ptr_value;
	assign io_replay_liq_id = _GEN_5[next_replay_idx * 2+:2];
	assign io_replay_valid = replay_valid;
	assign io_replay_bits_addr = {28'h0000000, _GEN_6[next_replay_idx * 12+:12]};
	assign io_replay_bits_tag = {1'h0, next_replay_idx};
	assign io_deq_valid = io_deq_valid_0;
	assign io_deq_bits_head = _GEN_1[deq_ptr_value * 4+:4];
	assign io_deq_bits_tail = _GEN_2[deq_ptr_value * 4+:4];
	assign io_deq_data = (_GEN_0 ? (_GEN_4 ? rob_1 : rob_0) : io_push_bits_data);
endmodule
module LoadSegmentBuffer (
	clock,
	reset,
	io_in_ready,
	io_in_valid,
	io_in_bits_data,
	io_in_bits_eew,
	io_in_bits_nf,
	io_in_bits_eidx,
	io_in_bits_segstart,
	io_in_bits_sidx,
	io_in_bits_sidx_tail,
	io_in_bits_tail,
	io_in_bits_debug_id,
	io_out_ready,
	io_out_valid,
	io_out_bits_data,
	io_out_bits_debug_id,
	io_busy
);
	input clock;
	input reset;
	output wire io_in_ready;
	input io_in_valid;
	input [127:0] io_in_bits_data;
	input [1:0] io_in_bits_eew;
	input [2:0] io_in_bits_nf;
	input [7:0] io_in_bits_eidx;
	input [2:0] io_in_bits_segstart;
	input [2:0] io_in_bits_sidx;
	input io_in_bits_sidx_tail;
	input io_in_bits_tail;
	input [15:0] io_in_bits_debug_id;
	input io_out_ready;
	output wire io_out_valid;
	output wire [127:0] io_out_bits_data;
	output wire [15:0] io_out_bits_debug_id;
	output wire io_busy;
	reg [7:0] array_0_0_0;
	reg [7:0] array_0_1_0;
	reg [7:0] array_0_2_0;
	reg [7:0] array_0_3_0;
	reg [7:0] array_0_4_0;
	reg [7:0] array_0_5_0;
	reg [7:0] array_0_6_0;
	reg [7:0] array_0_7_0;
	reg [7:0] array_0_8_0;
	reg [7:0] array_0_9_0;
	reg [7:0] array_0_10_0;
	reg [7:0] array_0_11_0;
	reg [7:0] array_0_12_0;
	reg [7:0] array_0_13_0;
	reg [7:0] array_0_14_0;
	reg [7:0] array_0_15_0;
	reg [7:0] array_1_0_0;
	reg [7:0] array_1_1_0;
	reg [7:0] array_1_2_0;
	reg [7:0] array_1_3_0;
	reg [7:0] array_1_4_0;
	reg [7:0] array_1_5_0;
	reg [7:0] array_1_6_0;
	reg [7:0] array_1_7_0;
	reg [7:0] array_1_8_0;
	reg [7:0] array_1_9_0;
	reg [7:0] array_1_10_0;
	reg [7:0] array_1_11_0;
	reg [7:0] array_1_12_0;
	reg [7:0] array_1_13_0;
	reg [7:0] array_1_14_0;
	reg [7:0] array_1_15_0;
	reg [7:0] array_2_0_0;
	reg [7:0] array_2_1_0;
	reg [7:0] array_2_2_0;
	reg [7:0] array_2_3_0;
	reg [7:0] array_2_4_0;
	reg [7:0] array_2_5_0;
	reg [7:0] array_2_6_0;
	reg [7:0] array_2_7_0;
	reg [7:0] array_2_8_0;
	reg [7:0] array_2_9_0;
	reg [7:0] array_2_10_0;
	reg [7:0] array_2_11_0;
	reg [7:0] array_2_12_0;
	reg [7:0] array_2_13_0;
	reg [7:0] array_2_14_0;
	reg [7:0] array_2_15_0;
	reg [7:0] array_3_0_0;
	reg [7:0] array_3_1_0;
	reg [7:0] array_3_2_0;
	reg [7:0] array_3_3_0;
	reg [7:0] array_3_4_0;
	reg [7:0] array_3_5_0;
	reg [7:0] array_3_6_0;
	reg [7:0] array_3_7_0;
	reg [7:0] array_3_8_0;
	reg [7:0] array_3_9_0;
	reg [7:0] array_3_10_0;
	reg [7:0] array_3_11_0;
	reg [7:0] array_3_12_0;
	reg [7:0] array_3_13_0;
	reg [7:0] array_3_14_0;
	reg [7:0] array_3_15_0;
	reg [7:0] array_4_0_0;
	reg [7:0] array_4_1_0;
	reg [7:0] array_4_2_0;
	reg [7:0] array_4_3_0;
	reg [7:0] array_4_4_0;
	reg [7:0] array_4_5_0;
	reg [7:0] array_4_6_0;
	reg [7:0] array_4_7_0;
	reg [7:0] array_4_8_0;
	reg [7:0] array_4_9_0;
	reg [7:0] array_4_10_0;
	reg [7:0] array_4_11_0;
	reg [7:0] array_4_12_0;
	reg [7:0] array_4_13_0;
	reg [7:0] array_4_14_0;
	reg [7:0] array_4_15_0;
	reg [7:0] array_5_0_0;
	reg [7:0] array_5_1_0;
	reg [7:0] array_5_2_0;
	reg [7:0] array_5_3_0;
	reg [7:0] array_5_4_0;
	reg [7:0] array_5_5_0;
	reg [7:0] array_5_6_0;
	reg [7:0] array_5_7_0;
	reg [7:0] array_5_8_0;
	reg [7:0] array_5_9_0;
	reg [7:0] array_5_10_0;
	reg [7:0] array_5_11_0;
	reg [7:0] array_5_12_0;
	reg [7:0] array_5_13_0;
	reg [7:0] array_5_14_0;
	reg [7:0] array_5_15_0;
	reg [7:0] array_6_0_0;
	reg [7:0] array_6_1_0;
	reg [7:0] array_6_2_0;
	reg [7:0] array_6_3_0;
	reg [7:0] array_6_4_0;
	reg [7:0] array_6_5_0;
	reg [7:0] array_6_6_0;
	reg [7:0] array_6_7_0;
	reg [7:0] array_6_8_0;
	reg [7:0] array_6_9_0;
	reg [7:0] array_6_10_0;
	reg [7:0] array_6_11_0;
	reg [7:0] array_6_12_0;
	reg [7:0] array_6_13_0;
	reg [7:0] array_6_14_0;
	reg [7:0] array_6_15_0;
	reg [7:0] array_7_0_0;
	reg [7:0] array_7_1_0;
	reg [7:0] array_7_2_0;
	reg [7:0] array_7_3_0;
	reg [7:0] array_7_4_0;
	reg [7:0] array_7_5_0;
	reg [7:0] array_7_6_0;
	reg [7:0] array_7_7_0;
	reg [7:0] array_7_8_0;
	reg [7:0] array_7_9_0;
	reg [7:0] array_7_10_0;
	reg [7:0] array_7_11_0;
	reg [7:0] array_7_12_0;
	reg [7:0] array_7_13_0;
	reg [7:0] array_7_14_0;
	reg [7:0] array_7_15_0;
	reg modes_0;
	reg [2:0] out_nf_0;
	reg [2:0] out_row_0;
	reg [15:0] out_id_0;
	wire _GEN = ~modes_0 & io_in_valid;
	wire [31:0] _wrow_T_1 = 32'h00000001 << (5'h10 >> io_in_bits_eew);
	wire [14:0] _wrow_T_5 = {7'h00, _wrow_T_1[7:0] - 8'h01} << io_in_bits_sidx;
	wire [7:0] wrow = (_GEN ? _wrow_T_5[7:0] : 8'h00);
	wire [15:0] _wcol_T_1 = 16'h0001 << (4'h1 << io_in_bits_eew);
	wire [6:0] _wcol_T_6 = {3'h0, io_in_bits_eidx[3:0]} << io_in_bits_eew;
	wire [22:0] _wcol_T_8 = {15'h0000, _wcol_T_1[7:0] - 8'h01} << _wcol_T_6[3:0];
	wire [63:0] _wdata_2_T = {2 {io_in_bits_data[31:0]}};
	wire [63:0] _wdata_2_T_1 = {2 {io_in_bits_data[63:32]}};
	wire [63:0] _wdata_2_T_2 = {2 {io_in_bits_data[95:64]}};
	wire [63:0] _wdata_2_T_3 = {2 {io_in_bits_data[127:96]}};
	wire [2047:0] _GEN_0 = {{2 {{2 {io_in_bits_data}}}}, _wdata_2_T_3, _wdata_2_T_2, _wdata_2_T_1, _wdata_2_T, _wdata_2_T_3, _wdata_2_T_2, _wdata_2_T_1, _wdata_2_T, {4 {io_in_bits_data[127:112]}}, {4 {io_in_bits_data[111:96]}}, {4 {io_in_bits_data[95:80]}}, {4 {io_in_bits_data[79:64]}}, {4 {io_in_bits_data[63:48]}}, {4 {io_in_bits_data[47:32]}}, {4 {io_in_bits_data[31:16]}}, {4 {io_in_bits_data[15:0]}}, {8 {io_in_bits_data[63:56]}}, {8 {io_in_bits_data[55:48]}}, {8 {io_in_bits_data[47:40]}}, {8 {io_in_bits_data[39:32]}}, {8 {io_in_bits_data[31:24]}}, {8 {io_in_bits_data[23:16]}}, {8 {io_in_bits_data[15:8]}}, {8 {io_in_bits_data[7:0]}}};
	wire _GEN_1 = (_GEN & io_in_bits_sidx_tail) & (_wcol_T_8[15] | io_in_bits_tail);
	wire _GEN_2 = io_out_ready & modes_0;
	wire _GEN_3 = out_row_0 == out_nf_0;
	always @(posedge clock) begin
		if (wrow[0] & _wcol_T_8[0])
			array_0_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 7-:8];
		if (wrow[0] & _wcol_T_8[1])
			array_0_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 15-:8];
		if (wrow[0] & _wcol_T_8[2])
			array_0_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 23-:8];
		if (wrow[0] & _wcol_T_8[3])
			array_0_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 31-:8];
		if (wrow[0] & _wcol_T_8[4])
			array_0_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 39-:8];
		if (wrow[0] & _wcol_T_8[5])
			array_0_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 47-:8];
		if (wrow[0] & _wcol_T_8[6])
			array_0_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 55-:8];
		if (wrow[0] & _wcol_T_8[7])
			array_0_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 63-:8];
		if (wrow[0] & _wcol_T_8[8])
			array_0_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 7-:8];
		if (wrow[0] & _wcol_T_8[9])
			array_0_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 15-:8];
		if (wrow[0] & _wcol_T_8[10])
			array_0_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 23-:8];
		if (wrow[0] & _wcol_T_8[11])
			array_0_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 31-:8];
		if (wrow[0] & _wcol_T_8[12])
			array_0_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 39-:8];
		if (wrow[0] & _wcol_T_8[13])
			array_0_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 47-:8];
		if (wrow[0] & _wcol_T_8[14])
			array_0_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 55-:8];
		if (wrow[0] & _wcol_T_8[15])
			array_0_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 63-:8];
		if (wrow[1] & _wcol_T_8[0])
			array_1_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 71-:8];
		if (wrow[1] & _wcol_T_8[1])
			array_1_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 79-:8];
		if (wrow[1] & _wcol_T_8[2])
			array_1_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 87-:8];
		if (wrow[1] & _wcol_T_8[3])
			array_1_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 95-:8];
		if (wrow[1] & _wcol_T_8[4])
			array_1_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 103-:8];
		if (wrow[1] & _wcol_T_8[5])
			array_1_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 111-:8];
		if (wrow[1] & _wcol_T_8[6])
			array_1_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 119-:8];
		if (wrow[1] & _wcol_T_8[7])
			array_1_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 127-:8];
		if (wrow[1] & _wcol_T_8[8])
			array_1_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 71-:8];
		if (wrow[1] & _wcol_T_8[9])
			array_1_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 79-:8];
		if (wrow[1] & _wcol_T_8[10])
			array_1_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 87-:8];
		if (wrow[1] & _wcol_T_8[11])
			array_1_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 95-:8];
		if (wrow[1] & _wcol_T_8[12])
			array_1_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 103-:8];
		if (wrow[1] & _wcol_T_8[13])
			array_1_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 111-:8];
		if (wrow[1] & _wcol_T_8[14])
			array_1_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 119-:8];
		if (wrow[1] & _wcol_T_8[15])
			array_1_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 127-:8];
		if (wrow[2] & _wcol_T_8[0])
			array_2_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 135-:8];
		if (wrow[2] & _wcol_T_8[1])
			array_2_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 143-:8];
		if (wrow[2] & _wcol_T_8[2])
			array_2_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 151-:8];
		if (wrow[2] & _wcol_T_8[3])
			array_2_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 159-:8];
		if (wrow[2] & _wcol_T_8[4])
			array_2_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 167-:8];
		if (wrow[2] & _wcol_T_8[5])
			array_2_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 175-:8];
		if (wrow[2] & _wcol_T_8[6])
			array_2_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 183-:8];
		if (wrow[2] & _wcol_T_8[7])
			array_2_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 191-:8];
		if (wrow[2] & _wcol_T_8[8])
			array_2_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 135-:8];
		if (wrow[2] & _wcol_T_8[9])
			array_2_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 143-:8];
		if (wrow[2] & _wcol_T_8[10])
			array_2_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 151-:8];
		if (wrow[2] & _wcol_T_8[11])
			array_2_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 159-:8];
		if (wrow[2] & _wcol_T_8[12])
			array_2_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 167-:8];
		if (wrow[2] & _wcol_T_8[13])
			array_2_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 175-:8];
		if (wrow[2] & _wcol_T_8[14])
			array_2_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 183-:8];
		if (wrow[2] & _wcol_T_8[15])
			array_2_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 191-:8];
		if (wrow[3] & _wcol_T_8[0])
			array_3_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 199-:8];
		if (wrow[3] & _wcol_T_8[1])
			array_3_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 207-:8];
		if (wrow[3] & _wcol_T_8[2])
			array_3_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 215-:8];
		if (wrow[3] & _wcol_T_8[3])
			array_3_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 223-:8];
		if (wrow[3] & _wcol_T_8[4])
			array_3_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 231-:8];
		if (wrow[3] & _wcol_T_8[5])
			array_3_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 239-:8];
		if (wrow[3] & _wcol_T_8[6])
			array_3_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 247-:8];
		if (wrow[3] & _wcol_T_8[7])
			array_3_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 255-:8];
		if (wrow[3] & _wcol_T_8[8])
			array_3_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 199-:8];
		if (wrow[3] & _wcol_T_8[9])
			array_3_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 207-:8];
		if (wrow[3] & _wcol_T_8[10])
			array_3_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 215-:8];
		if (wrow[3] & _wcol_T_8[11])
			array_3_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 223-:8];
		if (wrow[3] & _wcol_T_8[12])
			array_3_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 231-:8];
		if (wrow[3] & _wcol_T_8[13])
			array_3_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 239-:8];
		if (wrow[3] & _wcol_T_8[14])
			array_3_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 247-:8];
		if (wrow[3] & _wcol_T_8[15])
			array_3_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 255-:8];
		if (wrow[4] & _wcol_T_8[0])
			array_4_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 263-:8];
		if (wrow[4] & _wcol_T_8[1])
			array_4_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 271-:8];
		if (wrow[4] & _wcol_T_8[2])
			array_4_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 279-:8];
		if (wrow[4] & _wcol_T_8[3])
			array_4_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 287-:8];
		if (wrow[4] & _wcol_T_8[4])
			array_4_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 295-:8];
		if (wrow[4] & _wcol_T_8[5])
			array_4_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 303-:8];
		if (wrow[4] & _wcol_T_8[6])
			array_4_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 311-:8];
		if (wrow[4] & _wcol_T_8[7])
			array_4_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 319-:8];
		if (wrow[4] & _wcol_T_8[8])
			array_4_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 263-:8];
		if (wrow[4] & _wcol_T_8[9])
			array_4_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 271-:8];
		if (wrow[4] & _wcol_T_8[10])
			array_4_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 279-:8];
		if (wrow[4] & _wcol_T_8[11])
			array_4_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 287-:8];
		if (wrow[4] & _wcol_T_8[12])
			array_4_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 295-:8];
		if (wrow[4] & _wcol_T_8[13])
			array_4_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 303-:8];
		if (wrow[4] & _wcol_T_8[14])
			array_4_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 311-:8];
		if (wrow[4] & _wcol_T_8[15])
			array_4_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 319-:8];
		if (wrow[5] & _wcol_T_8[0])
			array_5_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 327-:8];
		if (wrow[5] & _wcol_T_8[1])
			array_5_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 335-:8];
		if (wrow[5] & _wcol_T_8[2])
			array_5_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 343-:8];
		if (wrow[5] & _wcol_T_8[3])
			array_5_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 351-:8];
		if (wrow[5] & _wcol_T_8[4])
			array_5_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 359-:8];
		if (wrow[5] & _wcol_T_8[5])
			array_5_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 367-:8];
		if (wrow[5] & _wcol_T_8[6])
			array_5_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 375-:8];
		if (wrow[5] & _wcol_T_8[7])
			array_5_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 383-:8];
		if (wrow[5] & _wcol_T_8[8])
			array_5_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 327-:8];
		if (wrow[5] & _wcol_T_8[9])
			array_5_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 335-:8];
		if (wrow[5] & _wcol_T_8[10])
			array_5_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 343-:8];
		if (wrow[5] & _wcol_T_8[11])
			array_5_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 351-:8];
		if (wrow[5] & _wcol_T_8[12])
			array_5_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 359-:8];
		if (wrow[5] & _wcol_T_8[13])
			array_5_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 367-:8];
		if (wrow[5] & _wcol_T_8[14])
			array_5_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 375-:8];
		if (wrow[5] & _wcol_T_8[15])
			array_5_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 383-:8];
		if (wrow[6] & _wcol_T_8[0])
			array_6_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 391-:8];
		if (wrow[6] & _wcol_T_8[1])
			array_6_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 399-:8];
		if (wrow[6] & _wcol_T_8[2])
			array_6_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 407-:8];
		if (wrow[6] & _wcol_T_8[3])
			array_6_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 415-:8];
		if (wrow[6] & _wcol_T_8[4])
			array_6_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 423-:8];
		if (wrow[6] & _wcol_T_8[5])
			array_6_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 431-:8];
		if (wrow[6] & _wcol_T_8[6])
			array_6_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 439-:8];
		if (wrow[6] & _wcol_T_8[7])
			array_6_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 447-:8];
		if (wrow[6] & _wcol_T_8[8])
			array_6_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 391-:8];
		if (wrow[6] & _wcol_T_8[9])
			array_6_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 399-:8];
		if (wrow[6] & _wcol_T_8[10])
			array_6_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 407-:8];
		if (wrow[6] & _wcol_T_8[11])
			array_6_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 415-:8];
		if (wrow[6] & _wcol_T_8[12])
			array_6_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 423-:8];
		if (wrow[6] & _wcol_T_8[13])
			array_6_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 431-:8];
		if (wrow[6] & _wcol_T_8[14])
			array_6_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 439-:8];
		if (wrow[6] & _wcol_T_8[15])
			array_6_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 447-:8];
		if (wrow[7] & _wcol_T_8[0])
			array_7_0_0 <= _GEN_0[(io_in_bits_eew * 512) + 455-:8];
		if (wrow[7] & _wcol_T_8[1])
			array_7_1_0 <= _GEN_0[(io_in_bits_eew * 512) + 463-:8];
		if (wrow[7] & _wcol_T_8[2])
			array_7_2_0 <= _GEN_0[(io_in_bits_eew * 512) + 471-:8];
		if (wrow[7] & _wcol_T_8[3])
			array_7_3_0 <= _GEN_0[(io_in_bits_eew * 512) + 479-:8];
		if (wrow[7] & _wcol_T_8[4])
			array_7_4_0 <= _GEN_0[(io_in_bits_eew * 512) + 487-:8];
		if (wrow[7] & _wcol_T_8[5])
			array_7_5_0 <= _GEN_0[(io_in_bits_eew * 512) + 495-:8];
		if (wrow[7] & _wcol_T_8[6])
			array_7_6_0 <= _GEN_0[(io_in_bits_eew * 512) + 503-:8];
		if (wrow[7] & _wcol_T_8[7])
			array_7_7_0 <= _GEN_0[(io_in_bits_eew * 512) + 511-:8];
		if (wrow[7] & _wcol_T_8[8])
			array_7_8_0 <= _GEN_0[(io_in_bits_eew * 512) + 455-:8];
		if (wrow[7] & _wcol_T_8[9])
			array_7_9_0 <= _GEN_0[(io_in_bits_eew * 512) + 463-:8];
		if (wrow[7] & _wcol_T_8[10])
			array_7_10_0 <= _GEN_0[(io_in_bits_eew * 512) + 471-:8];
		if (wrow[7] & _wcol_T_8[11])
			array_7_11_0 <= _GEN_0[(io_in_bits_eew * 512) + 479-:8];
		if (wrow[7] & _wcol_T_8[12])
			array_7_12_0 <= _GEN_0[(io_in_bits_eew * 512) + 487-:8];
		if (wrow[7] & _wcol_T_8[13])
			array_7_13_0 <= _GEN_0[(io_in_bits_eew * 512) + 495-:8];
		if (wrow[7] & _wcol_T_8[14])
			array_7_14_0 <= _GEN_0[(io_in_bits_eew * 512) + 503-:8];
		if (wrow[7] & _wcol_T_8[15])
			array_7_15_0 <= _GEN_0[(io_in_bits_eew * 512) + 511-:8];
		if (_GEN_1) begin
			out_nf_0 <= io_in_bits_nf;
			out_id_0 <= io_in_bits_debug_id;
		end
		if (~_GEN_2 | _GEN_3) begin
			if (_GEN_1)
				out_row_0 <= io_in_bits_segstart;
		end
		else
			out_row_0 <= out_row_0 + 3'h1;
		if (reset)
			modes_0 <= 1'h0;
		else
			modes_0 <= ~(_GEN_2 & _GEN_3) & (_GEN_1 | modes_0);
	end
	assign io_in_ready = ~modes_0;
	assign io_out_valid = modes_0;
	assign io_out_bits_data = (((((((out_row_0 == 3'h0 ? {array_0_15_0, array_0_14_0, array_0_13_0, array_0_12_0, array_0_11_0, array_0_10_0, array_0_9_0, array_0_8_0, array_0_7_0, array_0_6_0, array_0_5_0, array_0_4_0, array_0_3_0, array_0_2_0, array_0_1_0, array_0_0_0} : 128'h00000000000000000000000000000000) | (out_row_0 == 3'h1 ? {array_1_15_0, array_1_14_0, array_1_13_0, array_1_12_0, array_1_11_0, array_1_10_0, array_1_9_0, array_1_8_0, array_1_7_0, array_1_6_0, array_1_5_0, array_1_4_0, array_1_3_0, array_1_2_0, array_1_1_0, array_1_0_0} : 128'h00000000000000000000000000000000)) | (out_row_0 == 3'h2 ? {array_2_15_0, array_2_14_0, array_2_13_0, array_2_12_0, array_2_11_0, array_2_10_0, array_2_9_0, array_2_8_0, array_2_7_0, array_2_6_0, array_2_5_0, array_2_4_0, array_2_3_0, array_2_2_0, array_2_1_0, array_2_0_0} : 128'h00000000000000000000000000000000)) | (out_row_0 == 3'h3 ? {array_3_15_0, array_3_14_0, array_3_13_0, array_3_12_0, array_3_11_0, array_3_10_0, array_3_9_0, array_3_8_0, array_3_7_0, array_3_6_0, array_3_5_0, array_3_4_0, array_3_3_0, array_3_2_0, array_3_1_0, array_3_0_0} : 128'h00000000000000000000000000000000)) | (out_row_0 == 3'h4 ? {array_4_15_0, array_4_14_0, array_4_13_0, array_4_12_0, array_4_11_0, array_4_10_0, array_4_9_0, array_4_8_0, array_4_7_0, array_4_6_0, array_4_5_0, array_4_4_0, array_4_3_0, array_4_2_0, array_4_1_0, array_4_0_0} : 128'h00000000000000000000000000000000)) | (out_row_0 == 3'h5 ? {array_5_15_0, array_5_14_0, array_5_13_0, array_5_12_0, array_5_11_0, array_5_10_0, array_5_9_0, array_5_8_0, array_5_7_0, array_5_6_0, array_5_5_0, array_5_4_0, array_5_3_0, array_5_2_0, array_5_1_0, array_5_0_0} : 128'h00000000000000000000000000000000)) | (out_row_0 == 3'h6 ? {array_6_15_0, array_6_14_0, array_6_13_0, array_6_12_0, array_6_11_0, array_6_10_0, array_6_9_0, array_6_8_0, array_6_7_0, array_6_6_0, array_6_5_0, array_6_4_0, array_6_3_0, array_6_2_0, array_6_1_0, array_6_0_0} : 128'h00000000000000000000000000000000)) | (&out_row_0 ? {array_7_15_0, array_7_14_0, array_7_13_0, array_7_12_0, array_7_11_0, array_7_10_0, array_7_9_0, array_7_8_0, array_7_7_0, array_7_6_0, array_7_5_0, array_7_4_0, array_7_3_0, array_7_2_0, array_7_1_0, array_7_0_0} : 128'h00000000000000000000000000000000);
	assign io_out_bits_debug_id = out_id_0;
	assign io_busy = modes_0;
endmodule
module LoadSegmenter (
	clock,
	reset,
	io_valid,
	io_done,
	io_op_debug_id,
	io_op_segstart,
	io_op_vstart,
	io_op_vl,
	io_op_nf,
	io_op_elem_size,
	io_op_whole_reg,
	io_compactor_ready,
	io_compactor_valid,
	io_compactor_bits_head,
	io_compactor_bits_tail,
	io_compactor_data,
	io_resp_ready,
	io_resp_valid,
	io_resp_bits_data,
	io_resp_bits_debug_id
);
	input clock;
	input reset;
	input io_valid;
	output wire io_done;
	input [15:0] io_op_debug_id;
	input [2:0] io_op_segstart;
	input [7:0] io_op_vstart;
	input [8:0] io_op_vl;
	input [2:0] io_op_nf;
	input [1:0] io_op_elem_size;
	input io_op_whole_reg;
	input io_compactor_ready;
	output wire io_compactor_valid;
	output wire [3:0] io_compactor_bits_head;
	output wire [3:0] io_compactor_bits_tail;
	input [127:0] io_compactor_data;
	input io_resp_ready;
	output wire io_resp_valid;
	output wire [127:0] io_resp_bits_data;
	output wire [15:0] io_resp_bits_debug_id;
	wire _segbuf_io_in_ready;
	wire _segbuf_io_out_valid;
	wire [127:0] _segbuf_io_out_bits_data;
	wire [15:0] _segbuf_io_out_bits_debug_id;
	wire _segbuf_io_busy;
	reg [7:0] r_eidx;
	reg r_head;
	reg [2:0] r_sidx;
	wire [7:0] eidx = (r_head ? io_op_vstart : r_eidx);
	wire [2:0] sidx = (r_head ? io_op_segstart : r_sidx);
	wire [2:0] _seg_ready_T = (io_op_whole_reg ? 3'h0 : io_op_nf);
	wire [10:0] _GEN = {9'h000, io_op_elem_size};
	wire [10:0] _incr_T_3 = {3'h0, (|_seg_ready_T ? {5'h00, sidx} : eidx)} << _GEN;
	wire [4:0] incr = (5'h10 - {1'h0, _incr_T_3[3:0]}) >> io_op_elem_size;
	wire [8:0] next_eidx = {1'h0, eidx} + {4'h0, (|_seg_ready_T ? 5'h01 : incr)};
	wire [5:0] _GEN_0 = {3'h0, sidx};
	wire [5:0] next_sidx = _GEN_0 + {1'h0, incr};
	wire sidx_tail = next_sidx > {3'h0, _seg_ready_T};
	wire eidx_tail = next_eidx >= io_op_vl;
	wire [10:0] _io_compactor_bits_head_T = {3'h0, eidx} << _GEN;
	wire [11:0] _io_compactor_bits_tail_T = {3'h0, io_op_vl} << io_op_elem_size;
	wire [5:0] _io_compactor_bits_head_T_1 = _GEN_0 << io_op_elem_size;
	wire [6:0] _io_compactor_bits_tail_T_3 = {3'h0, {1'h0, io_op_nf} + 4'h1} << io_op_elem_size;
	wire segbuf_io_in_valid = (io_valid & |_seg_ready_T) & io_compactor_ready;
	wire _GEN_1 = (|_seg_ready_T ? (_segbuf_io_in_ready & io_compactor_ready) & sidx_tail : (~_segbuf_io_busy & io_compactor_ready) & io_resp_ready) & io_valid;
	wire _GEN_2 = _segbuf_io_in_ready & segbuf_io_in_valid;
	always @(posedge clock) begin
		if (_GEN_1)
			r_eidx <= next_eidx[7:0];
		else if (_GEN_2 & r_head)
			r_eidx <= io_op_vstart;
		if (_GEN_2)
			r_sidx <= (next_sidx > {3'h0, io_op_nf} ? 3'h0 : next_sidx[2:0]);
		if (reset)
			r_head <= 1'h1;
		else
			r_head <= (_GEN_1 ? eidx_tail : ~_GEN_2 & r_head);
	end
	LoadSegmentBuffer segbuf(
		.clock(clock),
		.reset(reset),
		.io_in_ready(_segbuf_io_in_ready),
		.io_in_valid(segbuf_io_in_valid),
		.io_in_bits_data(io_compactor_data),
		.io_in_bits_eew(io_op_elem_size),
		.io_in_bits_nf(io_op_nf),
		.io_in_bits_eidx(eidx),
		.io_in_bits_segstart(io_op_segstart),
		.io_in_bits_sidx(sidx),
		.io_in_bits_sidx_tail(sidx_tail),
		.io_in_bits_tail(eidx_tail),
		.io_in_bits_debug_id(io_op_debug_id),
		.io_out_ready(io_resp_ready),
		.io_out_valid(_segbuf_io_out_valid),
		.io_out_bits_data(_segbuf_io_out_bits_data),
		.io_out_bits_debug_id(_segbuf_io_out_bits_debug_id),
		.io_busy(_segbuf_io_busy)
	);
	assign io_done = _GEN_1 & eidx_tail;
	assign io_compactor_valid = (|_seg_ready_T ? io_valid & _segbuf_io_in_ready : (io_valid & ~_segbuf_io_busy) & io_resp_ready);
	assign io_compactor_bits_head = (|_seg_ready_T ? _io_compactor_bits_head_T_1[3:0] : _io_compactor_bits_head_T[3:0]);
	assign io_compactor_bits_tail = (|_seg_ready_T ? (sidx_tail ? _io_compactor_bits_tail_T_3[3:0] : 4'h0) : (eidx_tail ? _io_compactor_bits_tail_T[3:0] : 4'h0));
	assign io_resp_valid = (_segbuf_io_busy ? _segbuf_io_out_valid : (io_compactor_ready & io_valid) & ~(|_seg_ready_T));
	assign io_resp_bits_data = (_segbuf_io_busy ? _segbuf_io_out_bits_data : io_compactor_data);
	assign io_resp_bits_debug_id = (_segbuf_io_busy ? _segbuf_io_out_bits_debug_id : io_op_debug_id);
endmodule
module Queue2_1_Anon (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_data,
	io_enq_bits_debug_id,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_data,
	io_deq_bits_debug_id
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [127:0] io_enq_bits_data;
	input [15:0] io_enq_bits_debug_id;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [127:0] io_deq_bits_data;
	output wire [15:0] io_deq_bits_debug_id;
	wire [143:0] _ram_ext_R0_data;
	reg wrap;
	reg wrap_1;
	reg maybe_full;
	wire ptr_match = wrap == wrap_1;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire do_enq = ~full & io_enq_valid;
	wire do_deq = io_deq_ready & ~empty;
	always @(posedge clock)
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
	ram_2x144 ram_ext(
		.R0_addr(wrap_1),
		.R0_en(1'h1),
		.R0_clk(clock),
		.R0_data(_ram_ext_R0_data),
		.W0_addr(wrap),
		.W0_en(do_enq),
		.W0_clk(clock),
		.W0_data({io_enq_bits_debug_id, io_enq_bits_data})
	);
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_data = _ram_ext_R0_data[127:0];
	assign io_deq_bits_debug_id = _ram_ext_R0_data[143:128];
endmodule
module ReorderBuffer (
	clock,
	reset,
	io_reserve_ready,
	io_reserve_valid,
	io_reserve_bits,
	io_push_valid,
	io_push_bits_tag,
	io_deq_ready,
	io_deq_valid
);
	input clock;
	input reset;
	input io_reserve_ready;
	output wire io_reserve_valid;
	output wire [3:0] io_reserve_bits;
	input io_push_valid;
	input [3:0] io_push_bits_tag;
	input io_deq_ready;
	output wire io_deq_valid;
	reg valids_0;
	reg valids_1;
	reg valids_2;
	reg valids_3;
	reg valids_4;
	reg valids_5;
	reg valids_6;
	reg valids_7;
	reg valids_8;
	reg valids_9;
	reg valids_10;
	reg valids_11;
	reg valids_12;
	reg valids_13;
	reg valids_14;
	reg valids_15;
	reg [3:0] enq_ptr_value;
	reg [3:0] deq_ptr_value;
	reg maybe_full;
	wire ptr_match = enq_ptr_value == deq_ptr_value;
	wire full = ptr_match & maybe_full;
	wire [15:0] _GEN = {valids_15, valids_14, valids_13, valids_12, valids_11, valids_10, valids_9, valids_8, valids_7, valids_6, valids_5, valids_4, valids_3, valids_2, valids_1, valids_0};
	wire io_deq_valid_0 = ~(ptr_match & ~maybe_full) & (_GEN[deq_ptr_value] | (io_push_valid & (io_push_bits_tag == deq_ptr_value)));
	wire _maybe_full_T = io_reserve_ready & ~full;
	wire _valids_T_1 = io_deq_ready & (deq_ptr_value == io_push_bits_tag);
	wire _GEN_0 = io_deq_ready & io_deq_valid_0;
	always @(posedge clock)
		if (reset) begin
			valids_0 <= 1'h0;
			valids_1 <= 1'h0;
			valids_2 <= 1'h0;
			valids_3 <= 1'h0;
			valids_4 <= 1'h0;
			valids_5 <= 1'h0;
			valids_6 <= 1'h0;
			valids_7 <= 1'h0;
			valids_8 <= 1'h0;
			valids_9 <= 1'h0;
			valids_10 <= 1'h0;
			valids_11 <= 1'h0;
			valids_12 <= 1'h0;
			valids_13 <= 1'h0;
			valids_14 <= 1'h0;
			valids_15 <= 1'h0;
			enq_ptr_value <= 4'h0;
			deq_ptr_value <= 4'h0;
			maybe_full <= 1'h0;
		end
		else begin
			valids_0 <= ~(_GEN_0 & (deq_ptr_value == 4'h0)) & (io_push_valid & (io_push_bits_tag == 4'h0) ? ~_valids_T_1 : valids_0);
			valids_1 <= ~(_GEN_0 & (deq_ptr_value == 4'h1)) & (io_push_valid & (io_push_bits_tag == 4'h1) ? ~_valids_T_1 : valids_1);
			valids_2 <= ~(_GEN_0 & (deq_ptr_value == 4'h2)) & (io_push_valid & (io_push_bits_tag == 4'h2) ? ~_valids_T_1 : valids_2);
			valids_3 <= ~(_GEN_0 & (deq_ptr_value == 4'h3)) & (io_push_valid & (io_push_bits_tag == 4'h3) ? ~_valids_T_1 : valids_3);
			valids_4 <= ~(_GEN_0 & (deq_ptr_value == 4'h4)) & (io_push_valid & (io_push_bits_tag == 4'h4) ? ~_valids_T_1 : valids_4);
			valids_5 <= ~(_GEN_0 & (deq_ptr_value == 4'h5)) & (io_push_valid & (io_push_bits_tag == 4'h5) ? ~_valids_T_1 : valids_5);
			valids_6 <= ~(_GEN_0 & (deq_ptr_value == 4'h6)) & (io_push_valid & (io_push_bits_tag == 4'h6) ? ~_valids_T_1 : valids_6);
			valids_7 <= ~(_GEN_0 & (deq_ptr_value == 4'h7)) & (io_push_valid & (io_push_bits_tag == 4'h7) ? ~_valids_T_1 : valids_7);
			valids_8 <= ~(_GEN_0 & (deq_ptr_value == 4'h8)) & (io_push_valid & (io_push_bits_tag == 4'h8) ? ~_valids_T_1 : valids_8);
			valids_9 <= ~(_GEN_0 & (deq_ptr_value == 4'h9)) & (io_push_valid & (io_push_bits_tag == 4'h9) ? ~_valids_T_1 : valids_9);
			valids_10 <= ~(_GEN_0 & (deq_ptr_value == 4'ha)) & (io_push_valid & (io_push_bits_tag == 4'ha) ? ~_valids_T_1 : valids_10);
			valids_11 <= ~(_GEN_0 & (deq_ptr_value == 4'hb)) & (io_push_valid & (io_push_bits_tag == 4'hb) ? ~_valids_T_1 : valids_11);
			valids_12 <= ~(_GEN_0 & (deq_ptr_value == 4'hc)) & (io_push_valid & (io_push_bits_tag == 4'hc) ? ~_valids_T_1 : valids_12);
			valids_13 <= ~(_GEN_0 & (deq_ptr_value == 4'hd)) & (io_push_valid & (io_push_bits_tag == 4'hd) ? ~_valids_T_1 : valids_13);
			valids_14 <= ~(_GEN_0 & (deq_ptr_value == 4'he)) & (io_push_valid & (io_push_bits_tag == 4'he) ? ~_valids_T_1 : valids_14);
			valids_15 <= ~(_GEN_0 & (&deq_ptr_value)) & (io_push_valid & (&io_push_bits_tag) ? ~_valids_T_1 : valids_15);
			if (_maybe_full_T)
				enq_ptr_value <= enq_ptr_value + 4'h1;
			if (_GEN_0)
				deq_ptr_value <= deq_ptr_value + 4'h1;
			if (~(_maybe_full_T == _GEN_0))
				maybe_full <= _maybe_full_T;
		end
	assign io_reserve_valid = ~full;
	assign io_reserve_bits = enq_ptr_value;
	assign io_deq_valid = io_deq_valid_0;
endmodule
module StoreSegmentBuffer (
	clock,
	reset,
	io_in_ready,
	io_in_valid,
	io_in_bits_data,
	io_in_bits_mask,
	io_in_bits_debug_id,
	io_in_bits_eew,
	io_in_bits_nf,
	io_in_bits_rows,
	io_in_bits_sidx,
	io_in_bits_segstart,
	io_in_bits_segend,
	io_out_ready,
	io_out_valid,
	io_out_bits_data_stdata,
	io_out_bits_data_stmask,
	io_out_bits_data_debug_id,
	io_out_bits_head,
	io_out_bits_tail,
	io_busy
);
	input clock;
	input reset;
	output wire io_in_ready;
	input io_in_valid;
	input [127:0] io_in_bits_data;
	input [15:0] io_in_bits_mask;
	input [15:0] io_in_bits_debug_id;
	input [1:0] io_in_bits_eew;
	input [2:0] io_in_bits_nf;
	input [3:0] io_in_bits_rows;
	input [2:0] io_in_bits_sidx;
	input [2:0] io_in_bits_segstart;
	input [2:0] io_in_bits_segend;
	input io_out_ready;
	output wire io_out_valid;
	output wire [127:0] io_out_bits_data_stdata;
	output wire [15:0] io_out_bits_data_stmask;
	output wire [15:0] io_out_bits_data_debug_id;
	output wire [3:0] io_out_bits_head;
	output wire [3:0] io_out_bits_tail;
	output wire io_busy;
	reg [7:0] array_0_0_0;
	reg [7:0] array_0_1_0;
	reg [7:0] array_0_2_0;
	reg [7:0] array_0_3_0;
	reg [7:0] array_0_4_0;
	reg [7:0] array_0_5_0;
	reg [7:0] array_0_6_0;
	reg [7:0] array_0_7_0;
	reg [7:0] array_0_8_0;
	reg [7:0] array_0_9_0;
	reg [7:0] array_0_10_0;
	reg [7:0] array_0_11_0;
	reg [7:0] array_0_12_0;
	reg [7:0] array_0_13_0;
	reg [7:0] array_0_14_0;
	reg [7:0] array_0_15_0;
	reg [7:0] array_1_0_0;
	reg [7:0] array_1_1_0;
	reg [7:0] array_1_2_0;
	reg [7:0] array_1_3_0;
	reg [7:0] array_1_4_0;
	reg [7:0] array_1_5_0;
	reg [7:0] array_1_6_0;
	reg [7:0] array_1_7_0;
	reg [7:0] array_1_8_0;
	reg [7:0] array_1_9_0;
	reg [7:0] array_1_10_0;
	reg [7:0] array_1_11_0;
	reg [7:0] array_1_12_0;
	reg [7:0] array_1_13_0;
	reg [7:0] array_1_14_0;
	reg [7:0] array_1_15_0;
	reg [7:0] array_2_0_0;
	reg [7:0] array_2_1_0;
	reg [7:0] array_2_2_0;
	reg [7:0] array_2_3_0;
	reg [7:0] array_2_4_0;
	reg [7:0] array_2_5_0;
	reg [7:0] array_2_6_0;
	reg [7:0] array_2_7_0;
	reg [7:0] array_2_8_0;
	reg [7:0] array_2_9_0;
	reg [7:0] array_2_10_0;
	reg [7:0] array_2_11_0;
	reg [7:0] array_2_12_0;
	reg [7:0] array_2_13_0;
	reg [7:0] array_2_14_0;
	reg [7:0] array_2_15_0;
	reg [7:0] array_3_0_0;
	reg [7:0] array_3_1_0;
	reg [7:0] array_3_2_0;
	reg [7:0] array_3_3_0;
	reg [7:0] array_3_4_0;
	reg [7:0] array_3_5_0;
	reg [7:0] array_3_6_0;
	reg [7:0] array_3_7_0;
	reg [7:0] array_3_8_0;
	reg [7:0] array_3_9_0;
	reg [7:0] array_3_10_0;
	reg [7:0] array_3_11_0;
	reg [7:0] array_3_12_0;
	reg [7:0] array_3_13_0;
	reg [7:0] array_3_14_0;
	reg [7:0] array_3_15_0;
	reg [7:0] array_4_0_0;
	reg [7:0] array_4_1_0;
	reg [7:0] array_4_2_0;
	reg [7:0] array_4_3_0;
	reg [7:0] array_4_4_0;
	reg [7:0] array_4_5_0;
	reg [7:0] array_4_6_0;
	reg [7:0] array_4_7_0;
	reg [7:0] array_4_8_0;
	reg [7:0] array_4_9_0;
	reg [7:0] array_4_10_0;
	reg [7:0] array_4_11_0;
	reg [7:0] array_4_12_0;
	reg [7:0] array_4_13_0;
	reg [7:0] array_4_14_0;
	reg [7:0] array_4_15_0;
	reg [7:0] array_5_0_0;
	reg [7:0] array_5_1_0;
	reg [7:0] array_5_2_0;
	reg [7:0] array_5_3_0;
	reg [7:0] array_5_4_0;
	reg [7:0] array_5_5_0;
	reg [7:0] array_5_6_0;
	reg [7:0] array_5_7_0;
	reg [7:0] array_5_8_0;
	reg [7:0] array_5_9_0;
	reg [7:0] array_5_10_0;
	reg [7:0] array_5_11_0;
	reg [7:0] array_5_12_0;
	reg [7:0] array_5_13_0;
	reg [7:0] array_5_14_0;
	reg [7:0] array_5_15_0;
	reg [7:0] array_6_0_0;
	reg [7:0] array_6_1_0;
	reg [7:0] array_6_2_0;
	reg [7:0] array_6_3_0;
	reg [7:0] array_6_4_0;
	reg [7:0] array_6_5_0;
	reg [7:0] array_6_6_0;
	reg [7:0] array_6_7_0;
	reg [7:0] array_6_8_0;
	reg [7:0] array_6_9_0;
	reg [7:0] array_6_10_0;
	reg [7:0] array_6_11_0;
	reg [7:0] array_6_12_0;
	reg [7:0] array_6_13_0;
	reg [7:0] array_6_14_0;
	reg [7:0] array_6_15_0;
	reg [7:0] array_7_0_0;
	reg [7:0] array_7_1_0;
	reg [7:0] array_7_2_0;
	reg [7:0] array_7_3_0;
	reg [7:0] array_7_4_0;
	reg [7:0] array_7_5_0;
	reg [7:0] array_7_6_0;
	reg [7:0] array_7_7_0;
	reg [7:0] array_7_8_0;
	reg [7:0] array_7_9_0;
	reg [7:0] array_7_10_0;
	reg [7:0] array_7_11_0;
	reg [7:0] array_7_12_0;
	reg [7:0] array_7_13_0;
	reg [7:0] array_7_14_0;
	reg [7:0] array_7_15_0;
	reg [15:0] mask_0;
	reg modes_0;
	reg [2:0] out_sidx_0;
	reg [2:0] out_row;
	reg [2:0] out_nf_0;
	reg [1:0] out_eew_0;
	reg [3:0] out_rows_0;
	reg [2:0] out_segstart_0;
	reg [15:0] out_id_0;
	wire [7:0] _row_sel_T_2 = 8'h01 << (3'h4 - {1'h0, out_eew_0});
	wire [3:0] _GEN = {1'h0, out_row};
	wire [3:0] _GEN_0 = {1'h0, ~(_row_sel_T_2[2:0] - 3'h1) & out_sidx_0} + _GEN;
	wire [5:0] _GEN_1 = {4'h0, out_eew_0};
	wire [15:0] _io_out_bits_data_stmask_T_3 = mask_0 >> ({3'h0, out_row} << _GEN_1);
	wire [5:0] _GEN_2 = {3'h0, out_sidx_0};
	wire [5:0] _io_out_bits_head_T = _GEN_2 << _GEN_1;
	wire [7:0] _io_out_bits_tail_T_2 = {1'h0, {3'h0, ({1'h0, out_nf_0} + 4'h1) - {1'h0, out_sidx_0}} << out_eew_0} + {4'h0, _io_out_bits_head_T[3:0]};
	wire _GEN_3 = ~modes_0 & io_in_valid;
	wire [7:0] _GEN_4 = {5'h00, 3'h4 - {1'h0, io_in_bits_eew}};
	wire [255:0] _wrow_T_3 = 256'h0000000000000000000000000000000000000000000000000000000000000001 << (8'h01 << _GEN_4);
	wire [7:0] _wrow_T_9 = 8'h01 << _GEN_4;
	wire [262:0] _wrow_T_14 = {255'h0000000000000000000000000000000000000000000000000000000000000000, _wrow_T_3[7:0] - 8'h01} << (~(_wrow_T_9[2:0] - 3'h1) & io_in_bits_sidx);
	wire [7:0] wrow = (_GEN_3 ? _wrow_T_14[7:0] : 8'h00);
	wire [15:0] _wcol_T_1 = 16'h0001 << (4'h1 << io_in_bits_eew);
	wire [5:0] _wcol_T_5 = {3'h0, io_in_bits_sidx} << io_in_bits_eew;
	wire [22:0] _wcol_T_7 = {15'h0000, _wcol_T_1[7:0] - 8'h01} << _wcol_T_5[3:0];
	wire [63:0] _wdata_2_T = {2 {io_in_bits_data[31:0]}};
	wire [63:0] _wdata_2_T_1 = {2 {io_in_bits_data[63:32]}};
	wire [63:0] _wdata_2_T_2 = {2 {io_in_bits_data[95:64]}};
	wire [63:0] _wdata_2_T_3 = {2 {io_in_bits_data[127:96]}};
	wire [2047:0] _GEN_5 = {{2 {{2 {io_in_bits_data}}}}, _wdata_2_T_3, _wdata_2_T_2, _wdata_2_T_1, _wdata_2_T, _wdata_2_T_3, _wdata_2_T_2, _wdata_2_T_1, _wdata_2_T, {4 {io_in_bits_data[127:112]}}, {4 {io_in_bits_data[111:96]}}, {4 {io_in_bits_data[95:80]}}, {4 {io_in_bits_data[79:64]}}, {4 {io_in_bits_data[63:48]}}, {4 {io_in_bits_data[47:32]}}, {4 {io_in_bits_data[31:16]}}, {4 {io_in_bits_data[15:0]}}, {8 {io_in_bits_data[63:56]}}, {8 {io_in_bits_data[55:48]}}, {8 {io_in_bits_data[47:40]}}, {8 {io_in_bits_data[39:32]}}, {8 {io_in_bits_data[31:24]}}, {8 {io_in_bits_data[23:16]}}, {8 {io_in_bits_data[15:8]}}, {8 {io_in_bits_data[7:0]}}};
	wire _GEN_6 = _GEN_3 & (io_in_bits_sidx == io_in_bits_nf);
	wire _GEN_7 = io_out_ready & modes_0;
	wire [4:0] _GEN_8 = {3'h0, out_eew_0};
	wire sidx_tail = (_GEN_2 + {1'h0, 5'h10 >> _GEN_8}) > {3'h0, out_nf_0};
	wire [3:0] _out_row_T = _GEN + 4'h1;
	wire _GEN_9 = (_out_row_T == out_rows_0) & sidx_tail;
	wire [4:0] _out_sidx_T = 5'h10 >> _GEN_8;
	always @(posedge clock) begin
		if (wrow[0] & _wcol_T_7[0])
			array_0_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 7-:8];
		if (wrow[0] & _wcol_T_7[1])
			array_0_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 15-:8];
		if (wrow[0] & _wcol_T_7[2])
			array_0_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 23-:8];
		if (wrow[0] & _wcol_T_7[3])
			array_0_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 31-:8];
		if (wrow[0] & _wcol_T_7[4])
			array_0_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 39-:8];
		if (wrow[0] & _wcol_T_7[5])
			array_0_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 47-:8];
		if (wrow[0] & _wcol_T_7[6])
			array_0_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 55-:8];
		if (wrow[0] & _wcol_T_7[7])
			array_0_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 63-:8];
		if (wrow[0] & _wcol_T_7[8])
			array_0_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 7-:8];
		if (wrow[0] & _wcol_T_7[9])
			array_0_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 15-:8];
		if (wrow[0] & _wcol_T_7[10])
			array_0_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 23-:8];
		if (wrow[0] & _wcol_T_7[11])
			array_0_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 31-:8];
		if (wrow[0] & _wcol_T_7[12])
			array_0_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 39-:8];
		if (wrow[0] & _wcol_T_7[13])
			array_0_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 47-:8];
		if (wrow[0] & _wcol_T_7[14])
			array_0_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 55-:8];
		if (wrow[0] & _wcol_T_7[15])
			array_0_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 63-:8];
		if (wrow[1] & _wcol_T_7[0])
			array_1_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 71-:8];
		if (wrow[1] & _wcol_T_7[1])
			array_1_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 79-:8];
		if (wrow[1] & _wcol_T_7[2])
			array_1_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 87-:8];
		if (wrow[1] & _wcol_T_7[3])
			array_1_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 95-:8];
		if (wrow[1] & _wcol_T_7[4])
			array_1_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 103-:8];
		if (wrow[1] & _wcol_T_7[5])
			array_1_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 111-:8];
		if (wrow[1] & _wcol_T_7[6])
			array_1_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 119-:8];
		if (wrow[1] & _wcol_T_7[7])
			array_1_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 127-:8];
		if (wrow[1] & _wcol_T_7[8])
			array_1_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 71-:8];
		if (wrow[1] & _wcol_T_7[9])
			array_1_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 79-:8];
		if (wrow[1] & _wcol_T_7[10])
			array_1_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 87-:8];
		if (wrow[1] & _wcol_T_7[11])
			array_1_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 95-:8];
		if (wrow[1] & _wcol_T_7[12])
			array_1_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 103-:8];
		if (wrow[1] & _wcol_T_7[13])
			array_1_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 111-:8];
		if (wrow[1] & _wcol_T_7[14])
			array_1_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 119-:8];
		if (wrow[1] & _wcol_T_7[15])
			array_1_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 127-:8];
		if (wrow[2] & _wcol_T_7[0])
			array_2_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 135-:8];
		if (wrow[2] & _wcol_T_7[1])
			array_2_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 143-:8];
		if (wrow[2] & _wcol_T_7[2])
			array_2_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 151-:8];
		if (wrow[2] & _wcol_T_7[3])
			array_2_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 159-:8];
		if (wrow[2] & _wcol_T_7[4])
			array_2_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 167-:8];
		if (wrow[2] & _wcol_T_7[5])
			array_2_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 175-:8];
		if (wrow[2] & _wcol_T_7[6])
			array_2_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 183-:8];
		if (wrow[2] & _wcol_T_7[7])
			array_2_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 191-:8];
		if (wrow[2] & _wcol_T_7[8])
			array_2_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 135-:8];
		if (wrow[2] & _wcol_T_7[9])
			array_2_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 143-:8];
		if (wrow[2] & _wcol_T_7[10])
			array_2_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 151-:8];
		if (wrow[2] & _wcol_T_7[11])
			array_2_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 159-:8];
		if (wrow[2] & _wcol_T_7[12])
			array_2_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 167-:8];
		if (wrow[2] & _wcol_T_7[13])
			array_2_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 175-:8];
		if (wrow[2] & _wcol_T_7[14])
			array_2_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 183-:8];
		if (wrow[2] & _wcol_T_7[15])
			array_2_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 191-:8];
		if (wrow[3] & _wcol_T_7[0])
			array_3_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 199-:8];
		if (wrow[3] & _wcol_T_7[1])
			array_3_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 207-:8];
		if (wrow[3] & _wcol_T_7[2])
			array_3_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 215-:8];
		if (wrow[3] & _wcol_T_7[3])
			array_3_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 223-:8];
		if (wrow[3] & _wcol_T_7[4])
			array_3_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 231-:8];
		if (wrow[3] & _wcol_T_7[5])
			array_3_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 239-:8];
		if (wrow[3] & _wcol_T_7[6])
			array_3_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 247-:8];
		if (wrow[3] & _wcol_T_7[7])
			array_3_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 255-:8];
		if (wrow[3] & _wcol_T_7[8])
			array_3_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 199-:8];
		if (wrow[3] & _wcol_T_7[9])
			array_3_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 207-:8];
		if (wrow[3] & _wcol_T_7[10])
			array_3_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 215-:8];
		if (wrow[3] & _wcol_T_7[11])
			array_3_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 223-:8];
		if (wrow[3] & _wcol_T_7[12])
			array_3_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 231-:8];
		if (wrow[3] & _wcol_T_7[13])
			array_3_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 239-:8];
		if (wrow[3] & _wcol_T_7[14])
			array_3_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 247-:8];
		if (wrow[3] & _wcol_T_7[15])
			array_3_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 255-:8];
		if (wrow[4] & _wcol_T_7[0])
			array_4_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 263-:8];
		if (wrow[4] & _wcol_T_7[1])
			array_4_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 271-:8];
		if (wrow[4] & _wcol_T_7[2])
			array_4_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 279-:8];
		if (wrow[4] & _wcol_T_7[3])
			array_4_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 287-:8];
		if (wrow[4] & _wcol_T_7[4])
			array_4_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 295-:8];
		if (wrow[4] & _wcol_T_7[5])
			array_4_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 303-:8];
		if (wrow[4] & _wcol_T_7[6])
			array_4_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 311-:8];
		if (wrow[4] & _wcol_T_7[7])
			array_4_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 319-:8];
		if (wrow[4] & _wcol_T_7[8])
			array_4_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 263-:8];
		if (wrow[4] & _wcol_T_7[9])
			array_4_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 271-:8];
		if (wrow[4] & _wcol_T_7[10])
			array_4_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 279-:8];
		if (wrow[4] & _wcol_T_7[11])
			array_4_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 287-:8];
		if (wrow[4] & _wcol_T_7[12])
			array_4_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 295-:8];
		if (wrow[4] & _wcol_T_7[13])
			array_4_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 303-:8];
		if (wrow[4] & _wcol_T_7[14])
			array_4_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 311-:8];
		if (wrow[4] & _wcol_T_7[15])
			array_4_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 319-:8];
		if (wrow[5] & _wcol_T_7[0])
			array_5_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 327-:8];
		if (wrow[5] & _wcol_T_7[1])
			array_5_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 335-:8];
		if (wrow[5] & _wcol_T_7[2])
			array_5_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 343-:8];
		if (wrow[5] & _wcol_T_7[3])
			array_5_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 351-:8];
		if (wrow[5] & _wcol_T_7[4])
			array_5_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 359-:8];
		if (wrow[5] & _wcol_T_7[5])
			array_5_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 367-:8];
		if (wrow[5] & _wcol_T_7[6])
			array_5_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 375-:8];
		if (wrow[5] & _wcol_T_7[7])
			array_5_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 383-:8];
		if (wrow[5] & _wcol_T_7[8])
			array_5_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 327-:8];
		if (wrow[5] & _wcol_T_7[9])
			array_5_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 335-:8];
		if (wrow[5] & _wcol_T_7[10])
			array_5_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 343-:8];
		if (wrow[5] & _wcol_T_7[11])
			array_5_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 351-:8];
		if (wrow[5] & _wcol_T_7[12])
			array_5_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 359-:8];
		if (wrow[5] & _wcol_T_7[13])
			array_5_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 367-:8];
		if (wrow[5] & _wcol_T_7[14])
			array_5_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 375-:8];
		if (wrow[5] & _wcol_T_7[15])
			array_5_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 383-:8];
		if (wrow[6] & _wcol_T_7[0])
			array_6_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 391-:8];
		if (wrow[6] & _wcol_T_7[1])
			array_6_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 399-:8];
		if (wrow[6] & _wcol_T_7[2])
			array_6_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 407-:8];
		if (wrow[6] & _wcol_T_7[3])
			array_6_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 415-:8];
		if (wrow[6] & _wcol_T_7[4])
			array_6_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 423-:8];
		if (wrow[6] & _wcol_T_7[5])
			array_6_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 431-:8];
		if (wrow[6] & _wcol_T_7[6])
			array_6_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 439-:8];
		if (wrow[6] & _wcol_T_7[7])
			array_6_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 447-:8];
		if (wrow[6] & _wcol_T_7[8])
			array_6_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 391-:8];
		if (wrow[6] & _wcol_T_7[9])
			array_6_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 399-:8];
		if (wrow[6] & _wcol_T_7[10])
			array_6_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 407-:8];
		if (wrow[6] & _wcol_T_7[11])
			array_6_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 415-:8];
		if (wrow[6] & _wcol_T_7[12])
			array_6_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 423-:8];
		if (wrow[6] & _wcol_T_7[13])
			array_6_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 431-:8];
		if (wrow[6] & _wcol_T_7[14])
			array_6_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 439-:8];
		if (wrow[6] & _wcol_T_7[15])
			array_6_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 447-:8];
		if (wrow[7] & _wcol_T_7[0])
			array_7_0_0 <= _GEN_5[(io_in_bits_eew * 512) + 455-:8];
		if (wrow[7] & _wcol_T_7[1])
			array_7_1_0 <= _GEN_5[(io_in_bits_eew * 512) + 463-:8];
		if (wrow[7] & _wcol_T_7[2])
			array_7_2_0 <= _GEN_5[(io_in_bits_eew * 512) + 471-:8];
		if (wrow[7] & _wcol_T_7[3])
			array_7_3_0 <= _GEN_5[(io_in_bits_eew * 512) + 479-:8];
		if (wrow[7] & _wcol_T_7[4])
			array_7_4_0 <= _GEN_5[(io_in_bits_eew * 512) + 487-:8];
		if (wrow[7] & _wcol_T_7[5])
			array_7_5_0 <= _GEN_5[(io_in_bits_eew * 512) + 495-:8];
		if (wrow[7] & _wcol_T_7[6])
			array_7_6_0 <= _GEN_5[(io_in_bits_eew * 512) + 503-:8];
		if (wrow[7] & _wcol_T_7[7])
			array_7_7_0 <= _GEN_5[(io_in_bits_eew * 512) + 511-:8];
		if (wrow[7] & _wcol_T_7[8])
			array_7_8_0 <= _GEN_5[(io_in_bits_eew * 512) + 455-:8];
		if (wrow[7] & _wcol_T_7[9])
			array_7_9_0 <= _GEN_5[(io_in_bits_eew * 512) + 463-:8];
		if (wrow[7] & _wcol_T_7[10])
			array_7_10_0 <= _GEN_5[(io_in_bits_eew * 512) + 471-:8];
		if (wrow[7] & _wcol_T_7[11])
			array_7_11_0 <= _GEN_5[(io_in_bits_eew * 512) + 479-:8];
		if (wrow[7] & _wcol_T_7[12])
			array_7_12_0 <= _GEN_5[(io_in_bits_eew * 512) + 487-:8];
		if (wrow[7] & _wcol_T_7[13])
			array_7_13_0 <= _GEN_5[(io_in_bits_eew * 512) + 495-:8];
		if (wrow[7] & _wcol_T_7[14])
			array_7_14_0 <= _GEN_5[(io_in_bits_eew * 512) + 503-:8];
		if (wrow[7] & _wcol_T_7[15])
			array_7_15_0 <= _GEN_5[(io_in_bits_eew * 512) + 511-:8];
		if (_GEN_3 & (io_in_bits_sidx == 3'h0))
			mask_0 <= io_in_bits_mask;
		if (~_GEN_7 | _GEN_9) begin
			if (_GEN_6)
				out_sidx_0 <= io_in_bits_segstart;
		end
		else
			out_sidx_0 <= (sidx_tail ? out_segstart_0 : out_sidx_0 + _out_sidx_T[2:0]);
		if (_GEN_6) begin
			out_nf_0 <= io_in_bits_segend;
			out_eew_0 <= io_in_bits_eew;
			out_rows_0 <= io_in_bits_rows;
			out_segstart_0 <= io_in_bits_segstart;
			out_id_0 <= io_in_bits_debug_id;
		end
		if (reset) begin
			modes_0 <= 1'h0;
			out_row <= 3'h0;
		end
		else begin
			modes_0 <= ~(_GEN_7 & _GEN_9) & (_GEN_6 | modes_0);
			if (_GEN_7) begin
				if (_GEN_9)
					out_row <= 3'h0;
				else if (sidx_tail)
					out_row <= _out_row_T[2:0];
			end
		end
	end
	assign io_in_ready = ~modes_0;
	assign io_out_valid = modes_0;
	assign io_out_bits_data_stdata = (((((((_GEN_0 == 4'h0 ? {array_0_15_0, array_0_14_0, array_0_13_0, array_0_12_0, array_0_11_0, array_0_10_0, array_0_9_0, array_0_8_0, array_0_7_0, array_0_6_0, array_0_5_0, array_0_4_0, array_0_3_0, array_0_2_0, array_0_1_0, array_0_0_0} : 128'h00000000000000000000000000000000) | (_GEN_0 == 4'h1 ? {array_1_15_0, array_1_14_0, array_1_13_0, array_1_12_0, array_1_11_0, array_1_10_0, array_1_9_0, array_1_8_0, array_1_7_0, array_1_6_0, array_1_5_0, array_1_4_0, array_1_3_0, array_1_2_0, array_1_1_0, array_1_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h2 ? {array_2_15_0, array_2_14_0, array_2_13_0, array_2_12_0, array_2_11_0, array_2_10_0, array_2_9_0, array_2_8_0, array_2_7_0, array_2_6_0, array_2_5_0, array_2_4_0, array_2_3_0, array_2_2_0, array_2_1_0, array_2_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h3 ? {array_3_15_0, array_3_14_0, array_3_13_0, array_3_12_0, array_3_11_0, array_3_10_0, array_3_9_0, array_3_8_0, array_3_7_0, array_3_6_0, array_3_5_0, array_3_4_0, array_3_3_0, array_3_2_0, array_3_1_0, array_3_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h4 ? {array_4_15_0, array_4_14_0, array_4_13_0, array_4_12_0, array_4_11_0, array_4_10_0, array_4_9_0, array_4_8_0, array_4_7_0, array_4_6_0, array_4_5_0, array_4_4_0, array_4_3_0, array_4_2_0, array_4_1_0, array_4_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h5 ? {array_5_15_0, array_5_14_0, array_5_13_0, array_5_12_0, array_5_11_0, array_5_10_0, array_5_9_0, array_5_8_0, array_5_7_0, array_5_6_0, array_5_5_0, array_5_4_0, array_5_3_0, array_5_2_0, array_5_1_0, array_5_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h6 ? {array_6_15_0, array_6_14_0, array_6_13_0, array_6_12_0, array_6_11_0, array_6_10_0, array_6_9_0, array_6_8_0, array_6_7_0, array_6_6_0, array_6_5_0, array_6_4_0, array_6_3_0, array_6_2_0, array_6_1_0, array_6_0_0} : 128'h00000000000000000000000000000000)) | (_GEN_0 == 4'h7 ? {array_7_15_0, array_7_14_0, array_7_13_0, array_7_12_0, array_7_11_0, array_7_10_0, array_7_9_0, array_7_8_0, array_7_7_0, array_7_6_0, array_7_5_0, array_7_4_0, array_7_3_0, array_7_2_0, array_7_1_0, array_7_0_0} : 128'h00000000000000000000000000000000);
	assign io_out_bits_data_stmask = {16 {_io_out_bits_data_stmask_T_3[0]}};
	assign io_out_bits_data_debug_id = out_id_0;
	assign io_out_bits_head = _io_out_bits_head_T[3:0];
	assign io_out_bits_tail = (|_io_out_bits_tail_T_2[7:4] ? 4'h0 : _io_out_bits_tail_T_2[3:0]);
	assign io_busy = modes_0;
endmodule
module StoreSegmenter (
	clock,
	reset,
	io_valid,
	io_done,
	io_op_debug_id,
	io_op_segstart,
	io_op_vstart,
	io_op_vl,
	io_op_nf,
	io_op_elem_size,
	io_op_whole_reg,
	io_compactor_ready,
	io_compactor_valid,
	io_compactor_bits_head,
	io_compactor_bits_tail,
	io_compactor_data_0_debug_id,
	io_compactor_data_0_data,
	io_compactor_data_0_mask,
	io_compactor_data_1_debug_id,
	io_compactor_data_1_data,
	io_compactor_data_1_mask,
	io_compactor_data_2_debug_id,
	io_compactor_data_2_data,
	io_compactor_data_2_mask,
	io_compactor_data_3_debug_id,
	io_compactor_data_3_data,
	io_compactor_data_3_mask,
	io_compactor_data_4_debug_id,
	io_compactor_data_4_data,
	io_compactor_data_4_mask,
	io_compactor_data_5_debug_id,
	io_compactor_data_5_data,
	io_compactor_data_5_mask,
	io_compactor_data_6_debug_id,
	io_compactor_data_6_data,
	io_compactor_data_6_mask,
	io_compactor_data_7_debug_id,
	io_compactor_data_7_data,
	io_compactor_data_7_mask,
	io_compactor_data_8_debug_id,
	io_compactor_data_8_data,
	io_compactor_data_8_mask,
	io_compactor_data_9_debug_id,
	io_compactor_data_9_data,
	io_compactor_data_9_mask,
	io_compactor_data_10_debug_id,
	io_compactor_data_10_data,
	io_compactor_data_10_mask,
	io_compactor_data_11_debug_id,
	io_compactor_data_11_data,
	io_compactor_data_11_mask,
	io_compactor_data_12_debug_id,
	io_compactor_data_12_data,
	io_compactor_data_12_mask,
	io_compactor_data_13_debug_id,
	io_compactor_data_13_data,
	io_compactor_data_13_mask,
	io_compactor_data_14_debug_id,
	io_compactor_data_14_data,
	io_compactor_data_14_mask,
	io_compactor_data_15_debug_id,
	io_compactor_data_15_data,
	io_compactor_data_15_mask,
	io_stdata_ready,
	io_stdata_valid,
	io_stdata_bits_stdata,
	io_stdata_bits_stmask,
	io_stdata_bits_debug_id
);
	input clock;
	input reset;
	input io_valid;
	output wire io_done;
	input [15:0] io_op_debug_id;
	input [2:0] io_op_segstart;
	input [7:0] io_op_vstart;
	input [8:0] io_op_vl;
	input [2:0] io_op_nf;
	input [1:0] io_op_elem_size;
	input io_op_whole_reg;
	input io_compactor_ready;
	output wire io_compactor_valid;
	output wire [3:0] io_compactor_bits_head;
	output wire [3:0] io_compactor_bits_tail;
	output wire [15:0] io_compactor_data_0_debug_id;
	output wire [7:0] io_compactor_data_0_data;
	output wire io_compactor_data_0_mask;
	output wire [15:0] io_compactor_data_1_debug_id;
	output wire [7:0] io_compactor_data_1_data;
	output wire io_compactor_data_1_mask;
	output wire [15:0] io_compactor_data_2_debug_id;
	output wire [7:0] io_compactor_data_2_data;
	output wire io_compactor_data_2_mask;
	output wire [15:0] io_compactor_data_3_debug_id;
	output wire [7:0] io_compactor_data_3_data;
	output wire io_compactor_data_3_mask;
	output wire [15:0] io_compactor_data_4_debug_id;
	output wire [7:0] io_compactor_data_4_data;
	output wire io_compactor_data_4_mask;
	output wire [15:0] io_compactor_data_5_debug_id;
	output wire [7:0] io_compactor_data_5_data;
	output wire io_compactor_data_5_mask;
	output wire [15:0] io_compactor_data_6_debug_id;
	output wire [7:0] io_compactor_data_6_data;
	output wire io_compactor_data_6_mask;
	output wire [15:0] io_compactor_data_7_debug_id;
	output wire [7:0] io_compactor_data_7_data;
	output wire io_compactor_data_7_mask;
	output wire [15:0] io_compactor_data_8_debug_id;
	output wire [7:0] io_compactor_data_8_data;
	output wire io_compactor_data_8_mask;
	output wire [15:0] io_compactor_data_9_debug_id;
	output wire [7:0] io_compactor_data_9_data;
	output wire io_compactor_data_9_mask;
	output wire [15:0] io_compactor_data_10_debug_id;
	output wire [7:0] io_compactor_data_10_data;
	output wire io_compactor_data_10_mask;
	output wire [15:0] io_compactor_data_11_debug_id;
	output wire [7:0] io_compactor_data_11_data;
	output wire io_compactor_data_11_mask;
	output wire [15:0] io_compactor_data_12_debug_id;
	output wire [7:0] io_compactor_data_12_data;
	output wire io_compactor_data_12_mask;
	output wire [15:0] io_compactor_data_13_debug_id;
	output wire [7:0] io_compactor_data_13_data;
	output wire io_compactor_data_13_mask;
	output wire [15:0] io_compactor_data_14_debug_id;
	output wire [7:0] io_compactor_data_14_data;
	output wire io_compactor_data_14_mask;
	output wire [15:0] io_compactor_data_15_debug_id;
	output wire [7:0] io_compactor_data_15_data;
	output wire io_compactor_data_15_mask;
	output wire io_stdata_ready;
	input io_stdata_valid;
	input [127:0] io_stdata_bits_stdata;
	input [15:0] io_stdata_bits_stmask;
	input [15:0] io_stdata_bits_debug_id;
	wire _segbuf_io_in_ready;
	wire _segbuf_io_out_valid;
	wire [127:0] _segbuf_io_out_bits_data_stdata;
	wire [15:0] _segbuf_io_out_bits_data_stmask;
	wire [15:0] _segbuf_io_out_bits_data_debug_id;
	wire [3:0] _segbuf_io_out_bits_head;
	wire [3:0] _segbuf_io_out_bits_tail;
	wire _segbuf_io_busy;
	reg [7:0] r_eidx;
	reg r_head;
	reg [2:0] r_sidx;
	wire [7:0] eidx = (r_head ? io_op_vstart : r_eidx);
	wire [2:0] sidx = (r_head ? 3'h0 : r_sidx);
	wire [2:0] segbuf_io_in_bits_segend = (io_op_whole_reg ? 3'h0 : io_op_nf);
	wire [2:0] _GEN = {1'h0, io_op_elem_size};
	wire [2:0] _sub_mlen_T_2 = _GEN + 3'h3;
	wire [3:0] _eidx_incr_T_5 = {2'h0, io_op_elem_size} + {1'h0, (|segbuf_io_in_bits_segend & ~_sub_mlen_T_2[2] ? 3'h1 - _GEN : 3'h0)};
	wire [22:0] _eidx_incr_T_1 = {15'h0000, eidx} << _eidx_incr_T_5;
	wire [4:0] eidx_incr = (5'h10 - {1'h0, _eidx_incr_T_1[3:0]}) >> _eidx_incr_T_5;
	wire [8:0] next_eidx = {1'h0, eidx} + {4'h0, eidx_incr};
	wire [3:0] next_sidx = {1'h0, sidx} + 4'h1;
	wire eidx_tail = next_eidx >= io_op_vl;
	wire _io_compactor_valid_T = io_valid & io_stdata_valid;
	wire io_stdata_ready_0 = io_valid & (|segbuf_io_in_bits_segend ? _segbuf_io_in_ready : ~_segbuf_io_busy & io_compactor_ready);
	wire [10:0] _io_compactor_bits_head_T = {3'h0, eidx} << io_op_elem_size;
	wire [127:0] _GEN_0 = (_segbuf_io_busy ? _segbuf_io_out_bits_data_stdata : io_stdata_bits_stdata);
	wire [15:0] _GEN_1 = (_segbuf_io_busy ? _segbuf_io_out_bits_data_stmask : io_stdata_bits_stmask);
	wire [15:0] bytes_9_debug_id = (_segbuf_io_busy ? _segbuf_io_out_bits_data_debug_id : io_stdata_bits_debug_id);
	wire [11:0] _io_compactor_bits_tail_T = {3'h0, io_op_vl} << io_op_elem_size;
	wire _GEN_2 = io_stdata_ready_0 & io_stdata_valid;
	wire _GEN_3 = |segbuf_io_in_bits_segend & (next_sidx <= {1'h0, segbuf_io_in_bits_segend});
	wire _GEN_4 = ~_GEN_3 & eidx_tail;
	always @(posedge clock) begin
		if (_GEN_2) begin
			if (_GEN_3) begin
				if (r_head)
					r_eidx <= io_op_vstart;
			end
			else
				r_eidx <= next_eidx[7:0];
			r_sidx <= (_GEN_3 ? next_sidx[2:0] : 3'h0);
		end
		if (reset)
			r_head <= 1'h1;
		else if (_GEN_2)
			r_head <= _GEN_4;
	end
	StoreSegmentBuffer segbuf(
		.clock(clock),
		.reset(reset),
		.io_in_ready(_segbuf_io_in_ready),
		.io_in_valid((io_valid & |segbuf_io_in_bits_segend) & io_stdata_valid),
		.io_in_bits_data(io_stdata_bits_stdata >> {121'h0000000000000000000000000000000, _io_compactor_bits_head_T[3:0], 3'h0}),
		.io_in_bits_mask(io_stdata_bits_stmask >> _io_compactor_bits_head_T[3:0]),
		.io_in_bits_debug_id(io_op_debug_id),
		.io_in_bits_eew(io_op_elem_size),
		.io_in_bits_nf(io_op_nf),
		.io_in_bits_rows((eidx_tail ? io_op_vl[3:0] - eidx[3:0] : eidx_incr[3:0])),
		.io_in_bits_sidx(sidx),
		.io_in_bits_segstart(io_op_segstart),
		.io_in_bits_segend(segbuf_io_in_bits_segend),
		.io_out_ready(io_compactor_ready),
		.io_out_valid(_segbuf_io_out_valid),
		.io_out_bits_data_stdata(_segbuf_io_out_bits_data_stdata),
		.io_out_bits_data_stmask(_segbuf_io_out_bits_data_stmask),
		.io_out_bits_data_debug_id(_segbuf_io_out_bits_data_debug_id),
		.io_out_bits_head(_segbuf_io_out_bits_head),
		.io_out_bits_tail(_segbuf_io_out_bits_tail),
		.io_busy(_segbuf_io_busy)
	);
	assign io_done = _GEN_2 & _GEN_4;
	assign io_compactor_valid = (_segbuf_io_busy ? _segbuf_io_out_valid : _io_compactor_valid_T & ~(|segbuf_io_in_bits_segend));
	assign io_compactor_bits_head = (_segbuf_io_busy ? _segbuf_io_out_bits_head : _io_compactor_bits_head_T[3:0]);
	assign io_compactor_bits_tail = (_segbuf_io_busy ? _segbuf_io_out_bits_tail : (eidx_tail ? _io_compactor_bits_tail_T[3:0] : 4'h0));
	assign io_compactor_data_0_debug_id = bytes_9_debug_id;
	assign io_compactor_data_0_data = _GEN_0[7:0];
	assign io_compactor_data_0_mask = _GEN_1[0];
	assign io_compactor_data_1_debug_id = bytes_9_debug_id;
	assign io_compactor_data_1_data = _GEN_0[15:8];
	assign io_compactor_data_1_mask = _GEN_1[1];
	assign io_compactor_data_2_debug_id = bytes_9_debug_id;
	assign io_compactor_data_2_data = _GEN_0[23:16];
	assign io_compactor_data_2_mask = _GEN_1[2];
	assign io_compactor_data_3_debug_id = bytes_9_debug_id;
	assign io_compactor_data_3_data = _GEN_0[31:24];
	assign io_compactor_data_3_mask = _GEN_1[3];
	assign io_compactor_data_4_debug_id = bytes_9_debug_id;
	assign io_compactor_data_4_data = _GEN_0[39:32];
	assign io_compactor_data_4_mask = _GEN_1[4];
	assign io_compactor_data_5_debug_id = bytes_9_debug_id;
	assign io_compactor_data_5_data = _GEN_0[47:40];
	assign io_compactor_data_5_mask = _GEN_1[5];
	assign io_compactor_data_6_debug_id = bytes_9_debug_id;
	assign io_compactor_data_6_data = _GEN_0[55:48];
	assign io_compactor_data_6_mask = _GEN_1[6];
	assign io_compactor_data_7_debug_id = bytes_9_debug_id;
	assign io_compactor_data_7_data = _GEN_0[63:56];
	assign io_compactor_data_7_mask = _GEN_1[7];
	assign io_compactor_data_8_debug_id = bytes_9_debug_id;
	assign io_compactor_data_8_data = _GEN_0[71:64];
	assign io_compactor_data_8_mask = _GEN_1[8];
	assign io_compactor_data_9_debug_id = bytes_9_debug_id;
	assign io_compactor_data_9_data = _GEN_0[79:72];
	assign io_compactor_data_9_mask = _GEN_1[9];
	assign io_compactor_data_10_debug_id = bytes_9_debug_id;
	assign io_compactor_data_10_data = _GEN_0[87:80];
	assign io_compactor_data_10_mask = _GEN_1[10];
	assign io_compactor_data_11_debug_id = bytes_9_debug_id;
	assign io_compactor_data_11_data = _GEN_0[95:88];
	assign io_compactor_data_11_mask = _GEN_1[11];
	assign io_compactor_data_12_debug_id = bytes_9_debug_id;
	assign io_compactor_data_12_data = _GEN_0[103:96];
	assign io_compactor_data_12_mask = _GEN_1[12];
	assign io_compactor_data_13_debug_id = bytes_9_debug_id;
	assign io_compactor_data_13_data = _GEN_0[111:104];
	assign io_compactor_data_13_mask = _GEN_1[13];
	assign io_compactor_data_14_debug_id = bytes_9_debug_id;
	assign io_compactor_data_14_data = _GEN_0[119:112];
	assign io_compactor_data_14_mask = _GEN_1[14];
	assign io_compactor_data_15_debug_id = bytes_9_debug_id;
	assign io_compactor_data_15_data = _GEN_0[127:120];
	assign io_compactor_data_15_mask = _GEN_1[15];
	assign io_stdata_ready = io_stdata_ready_0;
endmodule
module VectorMemUnit (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_debug_id,
	io_enq_bits_base_offset,
	io_enq_bits_page,
	io_enq_bits_stride,
	io_enq_bits_segstart,
	io_enq_bits_segend,
	io_enq_bits_vstart,
	io_enq_bits_vl,
	io_enq_bits_mop,
	io_enq_bits_vm,
	io_enq_bits_nf,
	io_enq_bits_idx_size,
	io_enq_bits_elem_size,
	io_enq_bits_whole_reg,
	io_enq_bits_store,
	io_dmem_load_req_ready,
	io_dmem_load_req_valid,
	io_dmem_load_req_bits_addr,
	io_dmem_load_req_bits_tag,
	io_dmem_load_resp_valid,
	io_dmem_load_resp_bits_data,
	io_dmem_load_resp_bits_tag,
	io_dmem_store_req_ready,
	io_dmem_store_req_valid,
	io_dmem_store_req_bits_addr,
	io_dmem_store_req_bits_data,
	io_dmem_store_req_bits_mask,
	io_dmem_store_req_bits_tag,
	io_dmem_store_ack_valid,
	io_dmem_store_ack_bits_tag,
	io_scalar_check_addr,
	io_scalar_check_store,
	io_scalar_check_conflict,
	io_vu_lresp_ready,
	io_vu_lresp_valid,
	io_vu_lresp_bits_data,
	io_vu_lresp_bits_debug_id,
	io_vu_sdata_ready,
	io_vu_sdata_valid,
	io_vu_sdata_bits_stdata,
	io_vu_sdata_bits_stmask,
	io_vu_sdata_bits_debug_id,
	io_vu_mask_pop_ready,
	io_vu_mask_pop_valid,
	io_vu_mask_data_0,
	io_vu_index_pop_ready,
	io_vu_index_pop_valid,
	io_vu_index_pop_bits_tail,
	io_vu_index_data_0,
	io_vu_index_data_1,
	io_vu_index_data_2,
	io_vu_index_data_3,
	io_vu_index_data_4,
	io_vu_index_data_5,
	io_vu_index_data_6,
	io_vu_index_data_7,
	io_vu_index_data_8,
	io_vu_index_data_9,
	io_vu_index_data_10,
	io_vu_index_data_11,
	io_vu_index_data_12,
	io_vu_index_data_13,
	io_vu_index_data_14,
	io_vu_index_data_15,
	io_busy
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [15:0] io_enq_bits_debug_id;
	input [11:0] io_enq_bits_base_offset;
	input [19:0] io_enq_bits_page;
	input [11:0] io_enq_bits_stride;
	input [2:0] io_enq_bits_segstart;
	input [2:0] io_enq_bits_segend;
	input [7:0] io_enq_bits_vstart;
	input [8:0] io_enq_bits_vl;
	input [1:0] io_enq_bits_mop;
	input io_enq_bits_vm;
	input [2:0] io_enq_bits_nf;
	input [1:0] io_enq_bits_idx_size;
	input [1:0] io_enq_bits_elem_size;
	input io_enq_bits_whole_reg;
	input io_enq_bits_store;
	input io_dmem_load_req_ready;
	output wire io_dmem_load_req_valid;
	output wire [39:0] io_dmem_load_req_bits_addr;
	output wire [3:0] io_dmem_load_req_bits_tag;
	input io_dmem_load_resp_valid;
	input [127:0] io_dmem_load_resp_bits_data;
	input [3:0] io_dmem_load_resp_bits_tag;
	input io_dmem_store_req_ready;
	output wire io_dmem_store_req_valid;
	output wire [39:0] io_dmem_store_req_bits_addr;
	output wire [127:0] io_dmem_store_req_bits_data;
	output wire [15:0] io_dmem_store_req_bits_mask;
	output wire [3:0] io_dmem_store_req_bits_tag;
	input io_dmem_store_ack_valid;
	input [3:0] io_dmem_store_ack_bits_tag;
	input [39:0] io_scalar_check_addr;
	input io_scalar_check_store;
	output wire io_scalar_check_conflict;
	input io_vu_lresp_ready;
	output wire io_vu_lresp_valid;
	output wire [127:0] io_vu_lresp_bits_data;
	output wire [15:0] io_vu_lresp_bits_debug_id;
	output wire io_vu_sdata_ready;
	input io_vu_sdata_valid;
	input [127:0] io_vu_sdata_bits_stdata;
	input [15:0] io_vu_sdata_bits_stmask;
	input [15:0] io_vu_sdata_bits_debug_id;
	input io_vu_mask_pop_ready;
	output wire io_vu_mask_pop_valid;
	input io_vu_mask_data_0;
	input io_vu_index_pop_ready;
	output wire io_vu_index_pop_valid;
	output wire [3:0] io_vu_index_pop_bits_tail;
	input [7:0] io_vu_index_data_0;
	input [7:0] io_vu_index_data_1;
	input [7:0] io_vu_index_data_2;
	input [7:0] io_vu_index_data_3;
	input [7:0] io_vu_index_data_4;
	input [7:0] io_vu_index_data_5;
	input [7:0] io_vu_index_data_6;
	input [7:0] io_vu_index_data_7;
	input [7:0] io_vu_index_data_8;
	input [7:0] io_vu_index_data_9;
	input [7:0] io_vu_index_data_10;
	input [7:0] io_vu_index_data_11;
	input [7:0] io_vu_index_data_12;
	input [7:0] io_vu_index_data_13;
	input [7:0] io_vu_index_data_14;
	input [7:0] io_vu_index_data_15;
	output wire io_busy;
	wire siq_deq_fire;
	wire store_req_valid;
	wire _store_rob_io_reserve_valid;
	wire [3:0] _store_rob_io_reserve_bits;
	wire _store_rob_io_deq_valid;
	wire _store_req_q_io_enq_ready;
	wire _store_req_q_io_deq_valid;
	wire [3:0] _store_req_q_io_deq_bits_sifq_head;
	wire [3:0] _store_req_q_io_deq_bits_sifq_tail;
	wire _store_req_q_io_deq_bits_sifq_masked;
	wire _store_req_q_io_deq_bits_sifq_last;
	wire [1:0] _store_req_q_io_deq_bits_sifq_lsiq_id;
	wire _io_vu_lresp_q_io_enq_ready;
	wire _load_arb_io_in_0_ready;
	wire _load_arb_io_in_1_ready;
	wire _sifq_io_enq_ready;
	wire _sifq_io_deq_valid;
	wire _sifq_io_deq_bits_masked;
	wire _sifq_io_deq_bits_last;
	wire _sas_io_done;
	wire [1:0] _sas_io_maskindex_eew;
	wire _sas_io_maskindex_needs_mask;
	wire _sas_io_maskindex_needs_index;
	wire _sas_io_maskindex_ready;
	wire _sas_io_req_valid;
	wire [39:0] _sas_io_req_bits_addr;
	wire [3:0] _sas_io_req_bits_tag;
	wire _sas_io_out_valid;
	wire [3:0] _sas_io_out_bits_head;
	wire [3:0] _sas_io_out_bits_tail;
	wire _sas_io_out_bits_masked;
	wire _sas_io_out_bits_last;
	wire [1:0] _sas_io_out_bits_lsiq_id;
	wire _sss_io_done;
	wire _sss_io_compactor_valid;
	wire [3:0] _sss_io_compactor_bits_head;
	wire [3:0] _sss_io_compactor_bits_tail;
	wire [15:0] _sss_io_compactor_data_0_debug_id;
	wire [7:0] _sss_io_compactor_data_0_data;
	wire _sss_io_compactor_data_0_mask;
	wire [15:0] _sss_io_compactor_data_1_debug_id;
	wire [7:0] _sss_io_compactor_data_1_data;
	wire _sss_io_compactor_data_1_mask;
	wire [15:0] _sss_io_compactor_data_2_debug_id;
	wire [7:0] _sss_io_compactor_data_2_data;
	wire _sss_io_compactor_data_2_mask;
	wire [15:0] _sss_io_compactor_data_3_debug_id;
	wire [7:0] _sss_io_compactor_data_3_data;
	wire _sss_io_compactor_data_3_mask;
	wire [15:0] _sss_io_compactor_data_4_debug_id;
	wire [7:0] _sss_io_compactor_data_4_data;
	wire _sss_io_compactor_data_4_mask;
	wire [15:0] _sss_io_compactor_data_5_debug_id;
	wire [7:0] _sss_io_compactor_data_5_data;
	wire _sss_io_compactor_data_5_mask;
	wire [15:0] _sss_io_compactor_data_6_debug_id;
	wire [7:0] _sss_io_compactor_data_6_data;
	wire _sss_io_compactor_data_6_mask;
	wire [15:0] _sss_io_compactor_data_7_debug_id;
	wire [7:0] _sss_io_compactor_data_7_data;
	wire _sss_io_compactor_data_7_mask;
	wire [15:0] _sss_io_compactor_data_8_debug_id;
	wire [7:0] _sss_io_compactor_data_8_data;
	wire _sss_io_compactor_data_8_mask;
	wire [15:0] _sss_io_compactor_data_9_debug_id;
	wire [7:0] _sss_io_compactor_data_9_data;
	wire _sss_io_compactor_data_9_mask;
	wire [15:0] _sss_io_compactor_data_10_debug_id;
	wire [7:0] _sss_io_compactor_data_10_data;
	wire _sss_io_compactor_data_10_mask;
	wire [15:0] _sss_io_compactor_data_11_debug_id;
	wire [7:0] _sss_io_compactor_data_11_data;
	wire _sss_io_compactor_data_11_mask;
	wire [15:0] _sss_io_compactor_data_12_debug_id;
	wire [7:0] _sss_io_compactor_data_12_data;
	wire _sss_io_compactor_data_12_mask;
	wire [15:0] _sss_io_compactor_data_13_debug_id;
	wire [7:0] _sss_io_compactor_data_13_data;
	wire _sss_io_compactor_data_13_mask;
	wire [15:0] _sss_io_compactor_data_14_debug_id;
	wire [7:0] _sss_io_compactor_data_14_data;
	wire _sss_io_compactor_data_14_mask;
	wire [15:0] _sss_io_compactor_data_15_debug_id;
	wire [7:0] _sss_io_compactor_data_15_data;
	wire _sss_io_compactor_data_15_mask;
	wire _scu_io_push_ready;
	wire _scu_io_pop_ready;
	wire [15:0] _scu_io_pop_data_0_debug_id;
	wire [7:0] _scu_io_pop_data_0_data;
	wire _scu_io_pop_data_0_mask;
	wire [15:0] _scu_io_pop_data_1_debug_id;
	wire [7:0] _scu_io_pop_data_1_data;
	wire _scu_io_pop_data_1_mask;
	wire [15:0] _scu_io_pop_data_2_debug_id;
	wire [7:0] _scu_io_pop_data_2_data;
	wire _scu_io_pop_data_2_mask;
	wire [15:0] _scu_io_pop_data_3_debug_id;
	wire [7:0] _scu_io_pop_data_3_data;
	wire _scu_io_pop_data_3_mask;
	wire [15:0] _scu_io_pop_data_4_debug_id;
	wire [7:0] _scu_io_pop_data_4_data;
	wire _scu_io_pop_data_4_mask;
	wire [15:0] _scu_io_pop_data_5_debug_id;
	wire [7:0] _scu_io_pop_data_5_data;
	wire _scu_io_pop_data_5_mask;
	wire [15:0] _scu_io_pop_data_6_debug_id;
	wire [7:0] _scu_io_pop_data_6_data;
	wire _scu_io_pop_data_6_mask;
	wire [15:0] _scu_io_pop_data_7_debug_id;
	wire [7:0] _scu_io_pop_data_7_data;
	wire _scu_io_pop_data_7_mask;
	wire [15:0] _scu_io_pop_data_8_debug_id;
	wire [7:0] _scu_io_pop_data_8_data;
	wire _scu_io_pop_data_8_mask;
	wire [15:0] _scu_io_pop_data_9_debug_id;
	wire [7:0] _scu_io_pop_data_9_data;
	wire _scu_io_pop_data_9_mask;
	wire [15:0] _scu_io_pop_data_10_debug_id;
	wire [7:0] _scu_io_pop_data_10_data;
	wire _scu_io_pop_data_10_mask;
	wire [15:0] _scu_io_pop_data_11_debug_id;
	wire [7:0] _scu_io_pop_data_11_data;
	wire _scu_io_pop_data_11_mask;
	wire [15:0] _scu_io_pop_data_12_debug_id;
	wire [7:0] _scu_io_pop_data_12_data;
	wire _scu_io_pop_data_12_mask;
	wire [15:0] _scu_io_pop_data_13_debug_id;
	wire [7:0] _scu_io_pop_data_13_data;
	wire _scu_io_pop_data_13_mask;
	wire [15:0] _scu_io_pop_data_14_debug_id;
	wire [7:0] _scu_io_pop_data_14_data;
	wire _scu_io_pop_data_14_mask;
	wire [15:0] _scu_io_pop_data_15_debug_id;
	wire [7:0] _scu_io_pop_data_15_data;
	wire _scu_io_pop_data_15_mask;
	wire _lss_io_done;
	wire _lss_io_compactor_valid;
	wire [3:0] _lss_io_compactor_bits_head;
	wire [3:0] _lss_io_compactor_bits_tail;
	wire _lss_io_resp_valid;
	wire [127:0] _lss_io_resp_bits_data;
	wire [15:0] _lss_io_resp_bits_debug_id;
	wire _lcu_io_push_ready;
	wire _lcu_io_pop_ready;
	wire [7:0] _lcu_io_pop_data_0;
	wire [7:0] _lcu_io_pop_data_1;
	wire [7:0] _lcu_io_pop_data_2;
	wire [7:0] _lcu_io_pop_data_3;
	wire [7:0] _lcu_io_pop_data_4;
	wire [7:0] _lcu_io_pop_data_5;
	wire [7:0] _lcu_io_pop_data_6;
	wire [7:0] _lcu_io_pop_data_7;
	wire [7:0] _lcu_io_pop_data_8;
	wire [7:0] _lcu_io_pop_data_9;
	wire [7:0] _lcu_io_pop_data_10;
	wire [7:0] _lcu_io_pop_data_11;
	wire [7:0] _lcu_io_pop_data_12;
	wire [7:0] _lcu_io_pop_data_13;
	wire [7:0] _lcu_io_pop_data_14;
	wire [7:0] _lcu_io_pop_data_15;
	wire _lifq_io_reserve_valid;
	wire [2:0] _lifq_io_reserve_bits;
	wire [1:0] _lifq_io_replay_liq_id;
	wire _lifq_io_replay_valid;
	wire [39:0] _lifq_io_replay_bits_addr;
	wire [3:0] _lifq_io_replay_bits_tag;
	wire _lifq_io_deq_valid;
	wire [3:0] _lifq_io_deq_bits_head;
	wire [3:0] _lifq_io_deq_bits_tail;
	wire [127:0] _lifq_io_deq_data;
	wire _las_io_done;
	wire _las_io_tag_ready;
	wire [1:0] _las_io_maskindex_eew;
	wire _las_io_maskindex_needs_mask;
	wire _las_io_maskindex_needs_index;
	wire _las_io_maskindex_ready;
	wire _las_io_req_valid;
	wire [39:0] _las_io_req_bits_addr;
	wire [3:0] _las_io_req_bits_tag;
	wire [3:0] _las_io_out_bits_head;
	wire [3:0] _las_io_out_bits_tail;
	wire _las_io_out_bits_masked;
	wire [1:0] _las_io_out_bits_lsiq_id;
	wire [11:0] _las_io_out_bits_page_offset;
	reg [15:0] liq_0_op_debug_id;
	reg [11:0] liq_0_op_base_offset;
	reg [19:0] liq_0_op_page;
	reg [11:0] liq_0_op_stride;
	reg [2:0] liq_0_op_segstart;
	reg [2:0] liq_0_op_segend;
	reg [7:0] liq_0_op_vstart;
	reg [8:0] liq_0_op_vl;
	reg [1:0] liq_0_op_mop;
	reg liq_0_op_vm;
	reg [2:0] liq_0_op_nf;
	reg [1:0] liq_0_op_idx_size;
	reg [1:0] liq_0_op_elem_size;
	reg liq_0_op_whole_reg;
	reg liq_0_op_fast_sg;
	reg liq_0_pre_fast_segmented;
	reg [11:0] liq_0_pre_eidx0;
	reg [11:0] liq_0_pre_start_addr;
	reg [12:0] liq_0_pre_max_eidx;
	reg [11:0] liq_0_bound_offset;
	reg liq_0_st_dep_mask_0;
	reg liq_0_st_dep_mask_1;
	reg liq_0_st_dep_mask_2;
	reg liq_0_st_dep_mask_3;
	reg [15:0] liq_1_op_debug_id;
	reg [11:0] liq_1_op_base_offset;
	reg [19:0] liq_1_op_page;
	reg [11:0] liq_1_op_stride;
	reg [2:0] liq_1_op_segstart;
	reg [2:0] liq_1_op_segend;
	reg [7:0] liq_1_op_vstart;
	reg [8:0] liq_1_op_vl;
	reg [1:0] liq_1_op_mop;
	reg liq_1_op_vm;
	reg [2:0] liq_1_op_nf;
	reg [1:0] liq_1_op_idx_size;
	reg [1:0] liq_1_op_elem_size;
	reg liq_1_op_whole_reg;
	reg liq_1_op_fast_sg;
	reg liq_1_pre_fast_segmented;
	reg [11:0] liq_1_pre_eidx0;
	reg [11:0] liq_1_pre_start_addr;
	reg [12:0] liq_1_pre_max_eidx;
	reg [11:0] liq_1_bound_offset;
	reg liq_1_st_dep_mask_0;
	reg liq_1_st_dep_mask_1;
	reg liq_1_st_dep_mask_2;
	reg liq_1_st_dep_mask_3;
	reg [15:0] liq_2_op_debug_id;
	reg [11:0] liq_2_op_base_offset;
	reg [19:0] liq_2_op_page;
	reg [11:0] liq_2_op_stride;
	reg [2:0] liq_2_op_segstart;
	reg [2:0] liq_2_op_segend;
	reg [7:0] liq_2_op_vstart;
	reg [8:0] liq_2_op_vl;
	reg [1:0] liq_2_op_mop;
	reg liq_2_op_vm;
	reg [2:0] liq_2_op_nf;
	reg [1:0] liq_2_op_idx_size;
	reg [1:0] liq_2_op_elem_size;
	reg liq_2_op_whole_reg;
	reg liq_2_op_fast_sg;
	reg liq_2_pre_fast_segmented;
	reg [11:0] liq_2_pre_eidx0;
	reg [11:0] liq_2_pre_start_addr;
	reg [12:0] liq_2_pre_max_eidx;
	reg [11:0] liq_2_bound_offset;
	reg liq_2_st_dep_mask_0;
	reg liq_2_st_dep_mask_1;
	reg liq_2_st_dep_mask_2;
	reg liq_2_st_dep_mask_3;
	reg [15:0] liq_3_op_debug_id;
	reg [11:0] liq_3_op_base_offset;
	reg [19:0] liq_3_op_page;
	reg [11:0] liq_3_op_stride;
	reg [2:0] liq_3_op_segstart;
	reg [2:0] liq_3_op_segend;
	reg [7:0] liq_3_op_vstart;
	reg [8:0] liq_3_op_vl;
	reg [1:0] liq_3_op_mop;
	reg liq_3_op_vm;
	reg [2:0] liq_3_op_nf;
	reg [1:0] liq_3_op_idx_size;
	reg [1:0] liq_3_op_elem_size;
	reg liq_3_op_whole_reg;
	reg liq_3_op_fast_sg;
	reg liq_3_pre_fast_segmented;
	reg [11:0] liq_3_pre_eidx0;
	reg [11:0] liq_3_pre_start_addr;
	reg [12:0] liq_3_pre_max_eidx;
	reg [11:0] liq_3_bound_offset;
	reg liq_3_st_dep_mask_0;
	reg liq_3_st_dep_mask_1;
	reg liq_3_st_dep_mask_2;
	reg liq_3_st_dep_mask_3;
	reg liq_valids_0;
	reg liq_valids_1;
	reg liq_valids_2;
	reg liq_valids_3;
	reg liq_las_0;
	reg liq_las_1;
	reg liq_las_2;
	reg liq_las_3;
	reg [1:0] liq_enq_ptr;
	reg [1:0] liq_las_ptr;
	reg [1:0] liq_lss_ptr;
	wire [3:0] _GEN = {liq_valids_3, liq_valids_2, liq_valids_1, liq_valids_0};
	wire _GEN_0 = _GEN[liq_enq_ptr];
	wire [3:0] _GEN_1 = {liq_las_3, liq_las_2, liq_las_1, liq_las_0};
	wire liq_las_valid = ~_GEN_1[liq_las_ptr] & _GEN[liq_las_ptr];
	reg [15:0] siq_0_op_debug_id;
	reg [11:0] siq_0_op_base_offset;
	reg [19:0] siq_0_op_page;
	reg [11:0] siq_0_op_stride;
	reg [2:0] siq_0_op_segstart;
	reg [2:0] siq_0_op_segend;
	reg [7:0] siq_0_op_vstart;
	reg [8:0] siq_0_op_vl;
	reg [1:0] siq_0_op_mop;
	reg siq_0_op_vm;
	reg [2:0] siq_0_op_nf;
	reg [1:0] siq_0_op_idx_size;
	reg [1:0] siq_0_op_elem_size;
	reg siq_0_op_whole_reg;
	reg siq_0_op_fast_sg;
	reg siq_0_pre_fast_segmented;
	reg [11:0] siq_0_pre_eidx0;
	reg [11:0] siq_0_pre_start_addr;
	reg [12:0] siq_0_pre_max_eidx;
	reg [11:0] siq_0_bound_offset;
	reg siq_0_ld_dep_mask_0;
	reg siq_0_ld_dep_mask_1;
	reg siq_0_ld_dep_mask_2;
	reg siq_0_ld_dep_mask_3;
	reg [15:0] siq_1_op_debug_id;
	reg [11:0] siq_1_op_base_offset;
	reg [19:0] siq_1_op_page;
	reg [11:0] siq_1_op_stride;
	reg [2:0] siq_1_op_segstart;
	reg [2:0] siq_1_op_segend;
	reg [7:0] siq_1_op_vstart;
	reg [8:0] siq_1_op_vl;
	reg [1:0] siq_1_op_mop;
	reg siq_1_op_vm;
	reg [2:0] siq_1_op_nf;
	reg [1:0] siq_1_op_idx_size;
	reg [1:0] siq_1_op_elem_size;
	reg siq_1_op_whole_reg;
	reg siq_1_op_fast_sg;
	reg siq_1_pre_fast_segmented;
	reg [11:0] siq_1_pre_eidx0;
	reg [11:0] siq_1_pre_start_addr;
	reg [12:0] siq_1_pre_max_eidx;
	reg [11:0] siq_1_bound_offset;
	reg siq_1_ld_dep_mask_0;
	reg siq_1_ld_dep_mask_1;
	reg siq_1_ld_dep_mask_2;
	reg siq_1_ld_dep_mask_3;
	reg [15:0] siq_2_op_debug_id;
	reg [11:0] siq_2_op_base_offset;
	reg [19:0] siq_2_op_page;
	reg [11:0] siq_2_op_stride;
	reg [2:0] siq_2_op_segstart;
	reg [2:0] siq_2_op_segend;
	reg [7:0] siq_2_op_vstart;
	reg [8:0] siq_2_op_vl;
	reg [1:0] siq_2_op_mop;
	reg siq_2_op_vm;
	reg [2:0] siq_2_op_nf;
	reg [1:0] siq_2_op_idx_size;
	reg [1:0] siq_2_op_elem_size;
	reg siq_2_op_whole_reg;
	reg siq_2_op_fast_sg;
	reg siq_2_pre_fast_segmented;
	reg [11:0] siq_2_pre_eidx0;
	reg [11:0] siq_2_pre_start_addr;
	reg [12:0] siq_2_pre_max_eidx;
	reg [11:0] siq_2_bound_offset;
	reg siq_2_ld_dep_mask_0;
	reg siq_2_ld_dep_mask_1;
	reg siq_2_ld_dep_mask_2;
	reg siq_2_ld_dep_mask_3;
	reg [15:0] siq_3_op_debug_id;
	reg [11:0] siq_3_op_base_offset;
	reg [19:0] siq_3_op_page;
	reg [11:0] siq_3_op_stride;
	reg [2:0] siq_3_op_segstart;
	reg [2:0] siq_3_op_segend;
	reg [7:0] siq_3_op_vstart;
	reg [8:0] siq_3_op_vl;
	reg [1:0] siq_3_op_mop;
	reg siq_3_op_vm;
	reg [2:0] siq_3_op_nf;
	reg [1:0] siq_3_op_idx_size;
	reg [1:0] siq_3_op_elem_size;
	reg siq_3_op_whole_reg;
	reg siq_3_op_fast_sg;
	reg siq_3_pre_fast_segmented;
	reg [11:0] siq_3_pre_eidx0;
	reg [11:0] siq_3_pre_start_addr;
	reg [12:0] siq_3_pre_max_eidx;
	reg [11:0] siq_3_bound_offset;
	reg siq_3_ld_dep_mask_0;
	reg siq_3_ld_dep_mask_1;
	reg siq_3_ld_dep_mask_2;
	reg siq_3_ld_dep_mask_3;
	reg siq_valids_0;
	reg siq_valids_1;
	reg siq_valids_2;
	reg siq_valids_3;
	reg siq_sss_0;
	reg siq_sss_1;
	reg siq_sss_2;
	reg siq_sss_3;
	reg siq_sas_0;
	reg siq_sas_1;
	reg siq_sas_2;
	reg siq_sas_3;
	reg [1:0] siq_enq_ptr;
	reg [1:0] siq_sss_ptr;
	reg [1:0] siq_sas_ptr;
	reg [1:0] siq_deq_ptr;
	wire [3:0] _GEN_2 = {siq_valids_3, siq_valids_2, siq_valids_1, siq_valids_0};
	wire _GEN_3 = _GEN_2[siq_enq_ptr];
	wire [3:0] _GEN_4 = {siq_sas_3, siq_sas_2, siq_sas_1, siq_sas_0};
	wire siq_sas_valid = ~_GEN_4[siq_sas_ptr] & _GEN_2[siq_sas_ptr];
	wire liq_enq_fire = (io_enq_valid & ~_GEN_0) & ~io_enq_bits_store;
	wire siq_enq_fire = (io_enq_valid & ~_GEN_3) & io_enq_bits_store;
	wire [79:0] _GEN_5 = {liq_3_op_page, liq_2_op_page, liq_1_op_page, liq_0_op_page};
	wire [3:0] _GEN_6 = {liq_3_op_fast_sg, liq_2_op_fast_sg, liq_1_op_fast_sg, liq_0_op_fast_sg};
	wire _GEN_7 = _GEN_6[liq_las_ptr];
	wire [3:0] _GEN_8 = {liq_3_st_dep_mask_0, liq_2_st_dep_mask_0, liq_1_st_dep_mask_0, liq_0_st_dep_mask_0};
	wire _GEN_9 = _GEN_8[liq_las_ptr];
	wire [3:0] _GEN_10 = {liq_3_st_dep_mask_1, liq_2_st_dep_mask_1, liq_1_st_dep_mask_1, liq_0_st_dep_mask_1};
	wire _GEN_11 = _GEN_10[liq_las_ptr];
	wire [3:0] _GEN_12 = {liq_3_st_dep_mask_2, liq_2_st_dep_mask_2, liq_1_st_dep_mask_2, liq_0_st_dep_mask_2};
	wire _GEN_13 = _GEN_12[liq_las_ptr];
	wire [3:0] _GEN_14 = {liq_3_st_dep_mask_3, liq_2_st_dep_mask_3, liq_1_st_dep_mask_3, liq_0_st_dep_mask_3};
	wire _GEN_15 = _GEN_14[liq_las_ptr];
	wire [3:0] _GEN_16 = {_GEN_15, _GEN_13, _GEN_11, _GEN_9};
	wire las_older_than_sas = (liq_las_valid & ~_GEN_16[siq_sas_ptr]) | ~siq_sas_valid;
	wire maskindex_load = (liq_las_valid & las_older_than_sas) & ~_GEN_7;
	wire [3:0] _GEN_17 = {siq_3_op_fast_sg, siq_2_op_fast_sg, siq_1_op_fast_sg, siq_0_op_fast_sg};
	wire _GEN_18 = _GEN_17[siq_sas_ptr];
	wire maskindex_store = (siq_sas_valid & ~las_older_than_sas) & ~_GEN_18;
	reg las_io_valid_REG;
	reg las_io_valid_REG_1;
	reg [1:0] las_io_lsiq_id_REG;
	reg [11:0] las_io_op_REG_base_offset;
	reg [19:0] las_io_op_REG_page;
	reg [11:0] las_io_op_REG_stride;
	reg [2:0] las_io_op_REG_segstart;
	reg [2:0] las_io_op_REG_segend;
	reg [7:0] las_io_op_REG_vstart;
	reg [1:0] las_io_op_REG_mop;
	reg las_io_op_REG_vm;
	reg [2:0] las_io_op_REG_nf;
	reg [1:0] las_io_op_REG_idx_size;
	reg [1:0] las_io_op_REG_elem_size;
	reg las_io_op_REG_whole_reg;
	reg las_io_pre_REG_fast_segmented;
	reg [11:0] las_io_pre_REG_eidx0;
	reg [11:0] las_io_pre_REG_start_addr;
	reg [12:0] las_io_pre_REG_max_eidx;
	wire liq_las_fire = ~_GEN_7 & _las_io_done;
	reg lss_io_valid_REG;
	reg lss_io_valid_REG_1;
	reg [15:0] lss_io_op_REG_debug_id;
	reg [2:0] lss_io_op_REG_segstart;
	reg [7:0] lss_io_op_REG_vstart;
	reg [8:0] lss_io_op_REG_vl;
	reg [2:0] lss_io_op_REG_nf;
	reg [1:0] lss_io_op_REG_elem_size;
	reg lss_io_op_REG_whole_reg;
	reg sss_io_valid_REG;
	reg sss_io_valid_REG_1;
	reg [15:0] sss_io_op_REG_debug_id;
	reg [2:0] sss_io_op_REG_segstart;
	reg [7:0] sss_io_op_REG_vstart;
	reg [8:0] sss_io_op_REG_vl;
	reg [2:0] sss_io_op_REG_nf;
	reg [1:0] sss_io_op_REG_elem_size;
	reg sss_io_op_REG_whole_reg;
	wire [63:0] _GEN_19 = {siq_3_op_debug_id, siq_2_op_debug_id, siq_1_op_debug_id, siq_0_op_debug_id};
	reg sas_io_valid_REG;
	reg sas_io_valid_REG_1;
	reg [1:0] sas_io_lsiq_id_REG;
	reg [11:0] sas_io_op_REG_base_offset;
	reg [19:0] sas_io_op_REG_page;
	reg [11:0] sas_io_op_REG_stride;
	reg [2:0] sas_io_op_REG_segstart;
	reg [2:0] sas_io_op_REG_segend;
	reg [7:0] sas_io_op_REG_vstart;
	reg [1:0] sas_io_op_REG_mop;
	reg sas_io_op_REG_vm;
	reg [2:0] sas_io_op_REG_nf;
	reg [1:0] sas_io_op_REG_idx_size;
	reg [1:0] sas_io_op_REG_elem_size;
	reg sas_io_op_REG_whole_reg;
	reg sas_io_pre_REG_fast_segmented;
	reg [11:0] sas_io_pre_REG_eidx0;
	reg [11:0] sas_io_pre_REG_start_addr;
	reg [12:0] sas_io_pre_REG_max_eidx;
	wire siq_sas_fire = ~_GEN_18 & _sas_io_done;
	wire [30:0] _store_req_bits_mask_T_2 = 31'h0000ffff << _store_req_q_io_deq_bits_sifq_head;
	assign store_req_valid = ((_store_req_q_io_deq_valid & ~_store_req_q_io_deq_bits_sifq_masked) & _scu_io_pop_ready) & _sifq_io_enq_ready;
	wire _scu_io_pop_valid_T_1 = _store_req_q_io_deq_bits_sifq_masked | io_dmem_store_req_ready;
	wire scu_io_pop_valid = (_store_req_q_io_deq_valid & _sifq_io_enq_ready) & _scu_io_pop_valid_T_1;
	wire sifq_io_deq_ready = _sifq_io_deq_bits_masked | _store_rob_io_deq_valid;
	assign siq_deq_fire = (sifq_io_deq_ready & _sifq_io_deq_valid) & _sifq_io_deq_bits_last;
	wire [2:0] n = {1'h0, liq_enq_ptr} + 3'h1;
	wire [2:0] n_1 = {1'h0, liq_las_ptr} + 3'h1;
	wire [2:0] n_2 = {1'h0, liq_lss_ptr} + 3'h1;
	wire [2:0] n_3 = {1'h0, siq_enq_ptr} + 3'h1;
	wire [2:0] n_4 = {1'h0, siq_sss_ptr} + 3'h1;
	wire [2:0] n_5 = {1'h0, siq_sas_ptr} + 3'h1;
	wire [2:0] n_6 = {1'h0, siq_deq_ptr} + 3'h1;
	wire [47:0] _GEN_22 = {liq_3_bound_offset, liq_2_bound_offset, liq_1_bound_offset, liq_0_bound_offset};
	wire [11:0] _GEN_23 = _GEN_22[liq_las_ptr * 12+:12];
	wire [47:0] _GEN_24 = {siq_3_bound_offset, siq_2_bound_offset, siq_1_bound_offset, siq_0_bound_offset};
	wire [11:0] _GEN_25 = _GEN_24[siq_sas_ptr * 12+:12];
	wire [3:0] _GEN_26 = {siq_sss_3, siq_sss_2, siq_sss_1, siq_sss_0};
	wire [3:0] _GEN_27 = {siq_3_ld_dep_mask_3, siq_2_ld_dep_mask_3, siq_1_ld_dep_mask_3, siq_0_ld_dep_mask_3};
	wire [3:0] _GEN_28 = {siq_3_ld_dep_mask_2, siq_2_ld_dep_mask_2, siq_1_ld_dep_mask_2, siq_0_ld_dep_mask_2};
	wire [3:0] _GEN_29 = {siq_3_ld_dep_mask_1, siq_2_ld_dep_mask_1, siq_1_ld_dep_mask_1, siq_0_ld_dep_mask_1};
	wire [3:0] _GEN_30 = {siq_3_ld_dep_mask_0, siq_2_ld_dep_mask_0, siq_1_ld_dep_mask_0, siq_0_ld_dep_mask_0};
	wire [12:0] _GEN_31 = {4'h0, io_enq_bits_vl};
	wire [15:0] _enq_bound_max_T_5 = (({3'h0, {9'h000, {1'h0, io_enq_bits_nf} + 4'h1} * _GEN_31} << io_enq_bits_elem_size) + {4'h0, io_enq_bits_base_offset}) - 16'h0001;
	wire [11:0] enq_bound = (|_enq_bound_max_T_5[15:12] ? 12'hfff : _enq_bound_max_T_5[11:0]);
	wire _GEN_32 = liq_enq_fire & (liq_enq_ptr == 2'h0);
	wire _GEN_33 = liq_enq_fire & (liq_enq_ptr == 2'h1);
	wire _GEN_34 = liq_enq_fire & (liq_enq_ptr == 2'h2);
	wire _GEN_35 = liq_enq_fire & (&liq_enq_ptr);
	wire [2:0] _liq_pre_max_eidx_T = (io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf);
	wire fs = (~(|io_enq_bits_mop) & (io_enq_bits_segend == _liq_pre_max_eidx_T)) & ~(|io_enq_bits_segstart);
	wire [11:0] _GEN_36 = {4'h0, io_enq_bits_vstart};
	wire [11:0] _liq_pre_eidx0_T_3 = _GEN_36 * {8'h00, {1'h0, (~fs | io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf)} + 4'h1};
	wire [3:0] _GEN_37 = {1'h0, _liq_pre_max_eidx_T};
	wire [6:0] _GEN_38 = {5'h00, io_enq_bits_elem_size};
	wire [5:0] _GEN_39 = {3'h0, io_enq_bits_segstart};
	wire [5:0] _GEN_40 = {4'h0, io_enq_bits_elem_size};
	wire [11:0] _liq_pre_start_addr_T_3 = (io_enq_bits_base_offset + (_GEN_36 * (io_enq_bits_mop == 2'h2 ? io_enq_bits_stride : {5'h00, {3'h0, _GEN_37 + 4'h1} << _GEN_38}))) + {6'h00, _GEN_39 << _GEN_40};
	wire [12:0] _liq_pre_max_eidx_T_3 = (fs ? _GEN_31 * {9'h000, _GEN_37 + 4'h1} : _GEN_31);
	wire _GEN_41 = _lss_io_done & (liq_lss_ptr == 2'h0);
	wire _GEN_42 = _lss_io_done & (liq_lss_ptr == 2'h1);
	wire _GEN_43 = _lss_io_done & (liq_lss_ptr == 2'h2);
	wire _GEN_44 = _lss_io_done & (&liq_lss_ptr);
	wire _GEN_45 = siq_enq_fire & (siq_enq_ptr == 2'h0);
	wire _GEN_46 = siq_enq_fire & (siq_enq_ptr == 2'h1);
	wire _GEN_47 = siq_enq_fire & (siq_enq_ptr == 2'h2);
	wire _GEN_48 = siq_enq_fire & (&siq_enq_ptr);
	wire [2:0] _siq_pre_max_eidx_T = (io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf);
	wire fs_1 = (~(|io_enq_bits_mop) & (io_enq_bits_segend == _siq_pre_max_eidx_T)) & ~(|io_enq_bits_segstart);
	wire [11:0] _siq_pre_eidx0_T_3 = _GEN_36 * {8'h00, {1'h0, (~fs_1 | io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf)} + 4'h1};
	wire [3:0] _GEN_49 = {1'h0, _siq_pre_max_eidx_T};
	wire [11:0] _siq_pre_start_addr_T_3 = (io_enq_bits_base_offset + (_GEN_36 * (io_enq_bits_mop == 2'h2 ? io_enq_bits_stride : {5'h00, {3'h0, _GEN_49 + 4'h1} << _GEN_38}))) + {6'h00, _GEN_39 << _GEN_40};
	wire [12:0] _siq_pre_max_eidx_T_3 = (fs_1 ? _GEN_31 * {9'h000, _GEN_49 + 4'h1} : _GEN_31);
	wire _GEN_50 = siq_deq_fire & (siq_deq_ptr == 2'h0);
	wire _GEN_51 = siq_deq_fire & (siq_deq_ptr == 2'h1);
	wire _GEN_52 = siq_deq_fire & (siq_deq_ptr == 2'h2);
	wire _GEN_53 = siq_deq_fire & (&siq_deq_ptr);
	wire [47:0] _GEN_54 = {liq_3_op_base_offset, liq_2_op_base_offset, liq_1_op_base_offset, liq_0_op_base_offset};
	wire [11:0] _GEN_55 = _GEN_54[liq_las_ptr * 12+:12];
	wire [19:0] _GEN_56 = _GEN_5[liq_las_ptr * 20+:20];
	wire [11:0] _GEN_57 = {liq_3_op_segstart, liq_2_op_segstart, liq_1_op_segstart, liq_0_op_segstart};
	wire [31:0] _GEN_58 = {liq_3_op_vstart, liq_2_op_vstart, liq_1_op_vstart, liq_0_op_vstart};
	wire [7:0] _GEN_59 = {liq_3_op_mop, liq_2_op_mop, liq_1_op_mop, liq_0_op_mop};
	wire [1:0] _GEN_60 = _GEN_59[liq_las_ptr * 2+:2];
	wire [11:0] _GEN_61 = {liq_3_op_nf, liq_2_op_nf, liq_1_op_nf, liq_0_op_nf};
	wire [7:0] _GEN_62 = {liq_3_op_elem_size, liq_2_op_elem_size, liq_1_op_elem_size, liq_0_op_elem_size};
	wire [3:0] _GEN_63 = {liq_3_op_whole_reg, liq_2_op_whole_reg, liq_1_op_whole_reg, liq_0_op_whole_reg};
	wire [47:0] _GEN_64 = {siq_3_op_base_offset, siq_2_op_base_offset, siq_1_op_base_offset, siq_0_op_base_offset};
	wire [11:0] _GEN_65 = _GEN_64[siq_sas_ptr * 12+:12];
	wire [79:0] _GEN_66 = {siq_3_op_page, siq_2_op_page, siq_1_op_page, siq_0_op_page};
	wire [19:0] _GEN_67 = _GEN_66[siq_sas_ptr * 20+:20];
	wire [11:0] _GEN_68 = {siq_3_op_segstart, siq_2_op_segstart, siq_1_op_segstart, siq_0_op_segstart};
	wire [31:0] _GEN_69 = {siq_3_op_vstart, siq_2_op_vstart, siq_1_op_vstart, siq_0_op_vstart};
	wire [7:0] _GEN_70 = {siq_3_op_mop, siq_2_op_mop, siq_1_op_mop, siq_0_op_mop};
	wire [1:0] _GEN_71 = _GEN_70[siq_sas_ptr * 2+:2];
	wire [11:0] _GEN_72 = {siq_3_op_nf, siq_2_op_nf, siq_1_op_nf, siq_0_op_nf};
	wire [7:0] _GEN_73 = {siq_3_op_elem_size, siq_2_op_elem_size, siq_1_op_elem_size, siq_0_op_elem_size};
	wire [3:0] _GEN_74 = {siq_3_op_whole_reg, siq_2_op_whole_reg, siq_1_op_whole_reg, siq_0_op_whole_reg};
	wire [47:0] _GEN_75 = {liq_3_op_stride, liq_2_op_stride, liq_1_op_stride, liq_0_op_stride};
	wire [11:0] _GEN_76 = {liq_3_op_segend, liq_2_op_segend, liq_1_op_segend, liq_0_op_segend};
	wire [3:0] _GEN_77 = {liq_3_op_vm, liq_2_op_vm, liq_1_op_vm, liq_0_op_vm};
	wire [7:0] _GEN_78 = {liq_3_op_idx_size, liq_2_op_idx_size, liq_1_op_idx_size, liq_0_op_idx_size};
	wire [3:0] _GEN_79 = {liq_3_pre_fast_segmented, liq_2_pre_fast_segmented, liq_1_pre_fast_segmented, liq_0_pre_fast_segmented};
	wire [47:0] _GEN_80 = {liq_3_pre_eidx0, liq_2_pre_eidx0, liq_1_pre_eidx0, liq_0_pre_eidx0};
	wire [47:0] _GEN_81 = {liq_3_pre_start_addr, liq_2_pre_start_addr, liq_1_pre_start_addr, liq_0_pre_start_addr};
	wire [51:0] _GEN_82 = {liq_3_pre_max_eidx, liq_2_pre_max_eidx, liq_1_pre_max_eidx, liq_0_pre_max_eidx};
	wire [63:0] _GEN_83 = {liq_3_op_debug_id, liq_2_op_debug_id, liq_1_op_debug_id, liq_0_op_debug_id};
	wire [35:0] _GEN_84 = {liq_3_op_vl, liq_2_op_vl, liq_1_op_vl, liq_0_op_vl};
	wire [35:0] _GEN_85 = {siq_3_op_vl, siq_2_op_vl, siq_1_op_vl, siq_0_op_vl};
	wire [47:0] _GEN_86 = {siq_3_op_stride, siq_2_op_stride, siq_1_op_stride, siq_0_op_stride};
	wire [11:0] _GEN_87 = {siq_3_op_segend, siq_2_op_segend, siq_1_op_segend, siq_0_op_segend};
	wire [3:0] _GEN_88 = {siq_3_op_vm, siq_2_op_vm, siq_1_op_vm, siq_0_op_vm};
	wire [7:0] _GEN_89 = {siq_3_op_idx_size, siq_2_op_idx_size, siq_1_op_idx_size, siq_0_op_idx_size};
	wire [3:0] _GEN_90 = {siq_3_pre_fast_segmented, siq_2_pre_fast_segmented, siq_1_pre_fast_segmented, siq_0_pre_fast_segmented};
	wire [47:0] _GEN_91 = {siq_3_pre_eidx0, siq_2_pre_eidx0, siq_1_pre_eidx0, siq_0_pre_eidx0};
	wire [47:0] _GEN_92 = {siq_3_pre_start_addr, siq_2_pre_start_addr, siq_1_pre_start_addr, siq_0_pre_start_addr};
	wire [51:0] _GEN_93 = {siq_3_pre_max_eidx, siq_2_pre_max_eidx, siq_1_pre_max_eidx, siq_0_pre_max_eidx};
	always @(posedge clock) begin
		if (_GEN_32) begin
			liq_0_op_debug_id <= io_enq_bits_debug_id;
			liq_0_op_base_offset <= io_enq_bits_base_offset;
			liq_0_op_page <= io_enq_bits_page;
			liq_0_op_stride <= io_enq_bits_stride;
			liq_0_op_segstart <= io_enq_bits_segstart;
			liq_0_op_segend <= io_enq_bits_segend;
			liq_0_op_vstart <= io_enq_bits_vstart;
			liq_0_op_vl <= io_enq_bits_vl;
			liq_0_op_mop <= io_enq_bits_mop;
			liq_0_op_vm <= io_enq_bits_vm;
			liq_0_op_nf <= io_enq_bits_nf;
			liq_0_op_idx_size <= io_enq_bits_idx_size;
			liq_0_op_elem_size <= io_enq_bits_elem_size;
			liq_0_op_whole_reg <= io_enq_bits_whole_reg;
			liq_0_pre_fast_segmented <= fs;
			liq_0_pre_eidx0 <= _liq_pre_eidx0_T_3;
			liq_0_pre_start_addr <= _liq_pre_start_addr_T_3;
			liq_0_pre_max_eidx <= _liq_pre_max_eidx_T_3;
			liq_0_bound_offset <= enq_bound;
		end
		liq_0_op_fast_sg <= ~_GEN_32 & liq_0_op_fast_sg;
		liq_0_st_dep_mask_0 <= ~_GEN_50 & (_GEN_32 ? siq_valids_0 : liq_0_st_dep_mask_0);
		liq_0_st_dep_mask_1 <= ~_GEN_51 & (_GEN_32 ? siq_valids_1 : liq_0_st_dep_mask_1);
		liq_0_st_dep_mask_2 <= ~_GEN_52 & (_GEN_32 ? siq_valids_2 : liq_0_st_dep_mask_2);
		liq_0_st_dep_mask_3 <= ~_GEN_53 & (_GEN_32 ? siq_valids_3 : liq_0_st_dep_mask_3);
		if (_GEN_33) begin
			liq_1_op_debug_id <= io_enq_bits_debug_id;
			liq_1_op_base_offset <= io_enq_bits_base_offset;
			liq_1_op_page <= io_enq_bits_page;
			liq_1_op_stride <= io_enq_bits_stride;
			liq_1_op_segstart <= io_enq_bits_segstart;
			liq_1_op_segend <= io_enq_bits_segend;
			liq_1_op_vstart <= io_enq_bits_vstart;
			liq_1_op_vl <= io_enq_bits_vl;
			liq_1_op_mop <= io_enq_bits_mop;
			liq_1_op_vm <= io_enq_bits_vm;
			liq_1_op_nf <= io_enq_bits_nf;
			liq_1_op_idx_size <= io_enq_bits_idx_size;
			liq_1_op_elem_size <= io_enq_bits_elem_size;
			liq_1_op_whole_reg <= io_enq_bits_whole_reg;
			liq_1_pre_fast_segmented <= fs;
			liq_1_pre_eidx0 <= _liq_pre_eidx0_T_3;
			liq_1_pre_start_addr <= _liq_pre_start_addr_T_3;
			liq_1_pre_max_eidx <= _liq_pre_max_eidx_T_3;
			liq_1_bound_offset <= enq_bound;
		end
		liq_1_op_fast_sg <= ~_GEN_33 & liq_1_op_fast_sg;
		liq_1_st_dep_mask_0 <= ~_GEN_50 & (_GEN_33 ? siq_valids_0 : liq_1_st_dep_mask_0);
		liq_1_st_dep_mask_1 <= ~_GEN_51 & (_GEN_33 ? siq_valids_1 : liq_1_st_dep_mask_1);
		liq_1_st_dep_mask_2 <= ~_GEN_52 & (_GEN_33 ? siq_valids_2 : liq_1_st_dep_mask_2);
		liq_1_st_dep_mask_3 <= ~_GEN_53 & (_GEN_33 ? siq_valids_3 : liq_1_st_dep_mask_3);
		if (_GEN_34) begin
			liq_2_op_debug_id <= io_enq_bits_debug_id;
			liq_2_op_base_offset <= io_enq_bits_base_offset;
			liq_2_op_page <= io_enq_bits_page;
			liq_2_op_stride <= io_enq_bits_stride;
			liq_2_op_segstart <= io_enq_bits_segstart;
			liq_2_op_segend <= io_enq_bits_segend;
			liq_2_op_vstart <= io_enq_bits_vstart;
			liq_2_op_vl <= io_enq_bits_vl;
			liq_2_op_mop <= io_enq_bits_mop;
			liq_2_op_vm <= io_enq_bits_vm;
			liq_2_op_nf <= io_enq_bits_nf;
			liq_2_op_idx_size <= io_enq_bits_idx_size;
			liq_2_op_elem_size <= io_enq_bits_elem_size;
			liq_2_op_whole_reg <= io_enq_bits_whole_reg;
			liq_2_pre_fast_segmented <= fs;
			liq_2_pre_eidx0 <= _liq_pre_eidx0_T_3;
			liq_2_pre_start_addr <= _liq_pre_start_addr_T_3;
			liq_2_pre_max_eidx <= _liq_pre_max_eidx_T_3;
			liq_2_bound_offset <= enq_bound;
		end
		liq_2_op_fast_sg <= ~_GEN_34 & liq_2_op_fast_sg;
		liq_2_st_dep_mask_0 <= ~_GEN_50 & (_GEN_34 ? siq_valids_0 : liq_2_st_dep_mask_0);
		liq_2_st_dep_mask_1 <= ~_GEN_51 & (_GEN_34 ? siq_valids_1 : liq_2_st_dep_mask_1);
		liq_2_st_dep_mask_2 <= ~_GEN_52 & (_GEN_34 ? siq_valids_2 : liq_2_st_dep_mask_2);
		liq_2_st_dep_mask_3 <= ~_GEN_53 & (_GEN_34 ? siq_valids_3 : liq_2_st_dep_mask_3);
		if (_GEN_35) begin
			liq_3_op_debug_id <= io_enq_bits_debug_id;
			liq_3_op_base_offset <= io_enq_bits_base_offset;
			liq_3_op_page <= io_enq_bits_page;
			liq_3_op_stride <= io_enq_bits_stride;
			liq_3_op_segstart <= io_enq_bits_segstart;
			liq_3_op_segend <= io_enq_bits_segend;
			liq_3_op_vstart <= io_enq_bits_vstart;
			liq_3_op_vl <= io_enq_bits_vl;
			liq_3_op_mop <= io_enq_bits_mop;
			liq_3_op_vm <= io_enq_bits_vm;
			liq_3_op_nf <= io_enq_bits_nf;
			liq_3_op_idx_size <= io_enq_bits_idx_size;
			liq_3_op_elem_size <= io_enq_bits_elem_size;
			liq_3_op_whole_reg <= io_enq_bits_whole_reg;
			liq_3_pre_fast_segmented <= fs;
			liq_3_pre_eidx0 <= _liq_pre_eidx0_T_3;
			liq_3_pre_start_addr <= _liq_pre_start_addr_T_3;
			liq_3_pre_max_eidx <= _liq_pre_max_eidx_T_3;
			liq_3_bound_offset <= enq_bound;
		end
		liq_3_op_fast_sg <= ~_GEN_35 & liq_3_op_fast_sg;
		liq_3_st_dep_mask_0 <= ~_GEN_50 & (_GEN_35 ? siq_valids_0 : liq_3_st_dep_mask_0);
		liq_3_st_dep_mask_1 <= ~_GEN_51 & (_GEN_35 ? siq_valids_1 : liq_3_st_dep_mask_1);
		liq_3_st_dep_mask_2 <= ~_GEN_52 & (_GEN_35 ? siq_valids_2 : liq_3_st_dep_mask_2);
		liq_3_st_dep_mask_3 <= ~_GEN_53 & (_GEN_35 ? siq_valids_3 : liq_3_st_dep_mask_3);
		if (_GEN_45) begin
			siq_0_op_debug_id <= io_enq_bits_debug_id;
			siq_0_op_base_offset <= io_enq_bits_base_offset;
			siq_0_op_page <= io_enq_bits_page;
			siq_0_op_stride <= io_enq_bits_stride;
			siq_0_op_segstart <= io_enq_bits_segstart;
			siq_0_op_segend <= io_enq_bits_segend;
			siq_0_op_vstart <= io_enq_bits_vstart;
			siq_0_op_vl <= io_enq_bits_vl;
			siq_0_op_mop <= io_enq_bits_mop;
			siq_0_op_vm <= io_enq_bits_vm;
			siq_0_op_nf <= io_enq_bits_nf;
			siq_0_op_idx_size <= io_enq_bits_idx_size;
			siq_0_op_elem_size <= io_enq_bits_elem_size;
			siq_0_op_whole_reg <= io_enq_bits_whole_reg;
			siq_0_pre_fast_segmented <= fs_1;
			siq_0_pre_eidx0 <= _siq_pre_eidx0_T_3;
			siq_0_pre_start_addr <= _siq_pre_start_addr_T_3;
			siq_0_pre_max_eidx <= _siq_pre_max_eidx_T_3;
			siq_0_bound_offset <= enq_bound;
		end
		siq_0_op_fast_sg <= ~_GEN_45 & siq_0_op_fast_sg;
		siq_0_ld_dep_mask_0 <= ~_GEN_41 & (_GEN_45 ? liq_valids_0 : siq_0_ld_dep_mask_0);
		siq_0_ld_dep_mask_1 <= ~_GEN_42 & (_GEN_45 ? liq_valids_1 : siq_0_ld_dep_mask_1);
		siq_0_ld_dep_mask_2 <= ~_GEN_43 & (_GEN_45 ? liq_valids_2 : siq_0_ld_dep_mask_2);
		siq_0_ld_dep_mask_3 <= ~_GEN_44 & (_GEN_45 ? liq_valids_3 : siq_0_ld_dep_mask_3);
		if (_GEN_46) begin
			siq_1_op_debug_id <= io_enq_bits_debug_id;
			siq_1_op_base_offset <= io_enq_bits_base_offset;
			siq_1_op_page <= io_enq_bits_page;
			siq_1_op_stride <= io_enq_bits_stride;
			siq_1_op_segstart <= io_enq_bits_segstart;
			siq_1_op_segend <= io_enq_bits_segend;
			siq_1_op_vstart <= io_enq_bits_vstart;
			siq_1_op_vl <= io_enq_bits_vl;
			siq_1_op_mop <= io_enq_bits_mop;
			siq_1_op_vm <= io_enq_bits_vm;
			siq_1_op_nf <= io_enq_bits_nf;
			siq_1_op_idx_size <= io_enq_bits_idx_size;
			siq_1_op_elem_size <= io_enq_bits_elem_size;
			siq_1_op_whole_reg <= io_enq_bits_whole_reg;
			siq_1_pre_fast_segmented <= fs_1;
			siq_1_pre_eidx0 <= _siq_pre_eidx0_T_3;
			siq_1_pre_start_addr <= _siq_pre_start_addr_T_3;
			siq_1_pre_max_eidx <= _siq_pre_max_eidx_T_3;
			siq_1_bound_offset <= enq_bound;
		end
		siq_1_op_fast_sg <= ~_GEN_46 & siq_1_op_fast_sg;
		siq_1_ld_dep_mask_0 <= ~_GEN_41 & (_GEN_46 ? liq_valids_0 : siq_1_ld_dep_mask_0);
		siq_1_ld_dep_mask_1 <= ~_GEN_42 & (_GEN_46 ? liq_valids_1 : siq_1_ld_dep_mask_1);
		siq_1_ld_dep_mask_2 <= ~_GEN_43 & (_GEN_46 ? liq_valids_2 : siq_1_ld_dep_mask_2);
		siq_1_ld_dep_mask_3 <= ~_GEN_44 & (_GEN_46 ? liq_valids_3 : siq_1_ld_dep_mask_3);
		if (_GEN_47) begin
			siq_2_op_debug_id <= io_enq_bits_debug_id;
			siq_2_op_base_offset <= io_enq_bits_base_offset;
			siq_2_op_page <= io_enq_bits_page;
			siq_2_op_stride <= io_enq_bits_stride;
			siq_2_op_segstart <= io_enq_bits_segstart;
			siq_2_op_segend <= io_enq_bits_segend;
			siq_2_op_vstart <= io_enq_bits_vstart;
			siq_2_op_vl <= io_enq_bits_vl;
			siq_2_op_mop <= io_enq_bits_mop;
			siq_2_op_vm <= io_enq_bits_vm;
			siq_2_op_nf <= io_enq_bits_nf;
			siq_2_op_idx_size <= io_enq_bits_idx_size;
			siq_2_op_elem_size <= io_enq_bits_elem_size;
			siq_2_op_whole_reg <= io_enq_bits_whole_reg;
			siq_2_pre_fast_segmented <= fs_1;
			siq_2_pre_eidx0 <= _siq_pre_eidx0_T_3;
			siq_2_pre_start_addr <= _siq_pre_start_addr_T_3;
			siq_2_pre_max_eidx <= _siq_pre_max_eidx_T_3;
			siq_2_bound_offset <= enq_bound;
		end
		siq_2_op_fast_sg <= ~_GEN_47 & siq_2_op_fast_sg;
		siq_2_ld_dep_mask_0 <= ~_GEN_41 & (_GEN_47 ? liq_valids_0 : siq_2_ld_dep_mask_0);
		siq_2_ld_dep_mask_1 <= ~_GEN_42 & (_GEN_47 ? liq_valids_1 : siq_2_ld_dep_mask_1);
		siq_2_ld_dep_mask_2 <= ~_GEN_43 & (_GEN_47 ? liq_valids_2 : siq_2_ld_dep_mask_2);
		siq_2_ld_dep_mask_3 <= ~_GEN_44 & (_GEN_47 ? liq_valids_3 : siq_2_ld_dep_mask_3);
		if (_GEN_48) begin
			siq_3_op_debug_id <= io_enq_bits_debug_id;
			siq_3_op_base_offset <= io_enq_bits_base_offset;
			siq_3_op_page <= io_enq_bits_page;
			siq_3_op_stride <= io_enq_bits_stride;
			siq_3_op_segstart <= io_enq_bits_segstart;
			siq_3_op_segend <= io_enq_bits_segend;
			siq_3_op_vstart <= io_enq_bits_vstart;
			siq_3_op_vl <= io_enq_bits_vl;
			siq_3_op_mop <= io_enq_bits_mop;
			siq_3_op_vm <= io_enq_bits_vm;
			siq_3_op_nf <= io_enq_bits_nf;
			siq_3_op_idx_size <= io_enq_bits_idx_size;
			siq_3_op_elem_size <= io_enq_bits_elem_size;
			siq_3_op_whole_reg <= io_enq_bits_whole_reg;
			siq_3_pre_fast_segmented <= fs_1;
			siq_3_pre_eidx0 <= _siq_pre_eidx0_T_3;
			siq_3_pre_start_addr <= _siq_pre_start_addr_T_3;
			siq_3_pre_max_eidx <= _siq_pre_max_eidx_T_3;
			siq_3_bound_offset <= enq_bound;
		end
		siq_3_op_fast_sg <= ~_GEN_48 & siq_3_op_fast_sg;
		siq_3_ld_dep_mask_0 <= ~_GEN_41 & (_GEN_48 ? liq_valids_0 : siq_3_ld_dep_mask_0);
		siq_3_ld_dep_mask_1 <= ~_GEN_42 & (_GEN_48 ? liq_valids_1 : siq_3_ld_dep_mask_1);
		siq_3_ld_dep_mask_2 <= ~_GEN_43 & (_GEN_48 ? liq_valids_2 : siq_3_ld_dep_mask_2);
		siq_3_ld_dep_mask_3 <= ~_GEN_44 & (_GEN_48 ? liq_valids_3 : siq_3_ld_dep_mask_3);
		las_io_lsiq_id_REG <= liq_las_ptr;
		las_io_op_REG_base_offset <= _GEN_55;
		las_io_op_REG_page <= _GEN_56;
		las_io_op_REG_stride <= _GEN_75[liq_las_ptr * 12+:12];
		las_io_op_REG_segstart <= _GEN_57[liq_las_ptr * 3+:3];
		las_io_op_REG_segend <= _GEN_76[liq_las_ptr * 3+:3];
		las_io_op_REG_vstart <= _GEN_58[liq_las_ptr * 8+:8];
		las_io_op_REG_mop <= _GEN_60;
		las_io_op_REG_vm <= _GEN_77[liq_las_ptr];
		las_io_op_REG_nf <= _GEN_61[liq_las_ptr * 3+:3];
		las_io_op_REG_idx_size <= _GEN_78[liq_las_ptr * 2+:2];
		las_io_op_REG_elem_size <= _GEN_62[liq_las_ptr * 2+:2];
		las_io_op_REG_whole_reg <= _GEN_63[liq_las_ptr];
		las_io_pre_REG_fast_segmented <= _GEN_79[liq_las_ptr];
		las_io_pre_REG_eidx0 <= _GEN_80[liq_las_ptr * 12+:12];
		las_io_pre_REG_start_addr <= _GEN_81[liq_las_ptr * 12+:12];
		las_io_pre_REG_max_eidx <= _GEN_82[liq_las_ptr * 13+:13];
		lss_io_op_REG_debug_id <= _GEN_83[liq_lss_ptr * 16+:16];
		lss_io_op_REG_segstart <= _GEN_57[liq_lss_ptr * 3+:3];
		lss_io_op_REG_vstart <= _GEN_58[liq_lss_ptr * 8+:8];
		lss_io_op_REG_vl <= _GEN_84[liq_lss_ptr * 9+:9];
		lss_io_op_REG_nf <= _GEN_61[liq_lss_ptr * 3+:3];
		lss_io_op_REG_elem_size <= _GEN_62[liq_lss_ptr * 2+:2];
		lss_io_op_REG_whole_reg <= _GEN_63[liq_lss_ptr];
		sss_io_op_REG_debug_id <= _GEN_19[siq_sss_ptr * 16+:16];
		sss_io_op_REG_segstart <= _GEN_68[siq_sss_ptr * 3+:3];
		sss_io_op_REG_vstart <= _GEN_69[siq_sss_ptr * 8+:8];
		sss_io_op_REG_vl <= _GEN_85[siq_sss_ptr * 9+:9];
		sss_io_op_REG_nf <= _GEN_72[siq_sss_ptr * 3+:3];
		sss_io_op_REG_elem_size <= _GEN_73[siq_sss_ptr * 2+:2];
		sss_io_op_REG_whole_reg <= _GEN_74[siq_sss_ptr];
		sas_io_lsiq_id_REG <= siq_sas_ptr;
		sas_io_op_REG_base_offset <= _GEN_65;
		sas_io_op_REG_page <= _GEN_67;
		sas_io_op_REG_stride <= _GEN_86[siq_sas_ptr * 12+:12];
		sas_io_op_REG_segstart <= _GEN_68[siq_sas_ptr * 3+:3];
		sas_io_op_REG_segend <= _GEN_87[siq_sas_ptr * 3+:3];
		sas_io_op_REG_vstart <= _GEN_69[siq_sas_ptr * 8+:8];
		sas_io_op_REG_mop <= _GEN_71;
		sas_io_op_REG_vm <= _GEN_88[siq_sas_ptr];
		sas_io_op_REG_nf <= _GEN_72[siq_sas_ptr * 3+:3];
		sas_io_op_REG_idx_size <= _GEN_89[siq_sas_ptr * 2+:2];
		sas_io_op_REG_elem_size <= _GEN_73[siq_sas_ptr * 2+:2];
		sas_io_op_REG_whole_reg <= _GEN_74[siq_sas_ptr];
		sas_io_pre_REG_fast_segmented <= _GEN_90[siq_sas_ptr];
		sas_io_pre_REG_eidx0 <= _GEN_91[siq_sas_ptr * 12+:12];
		sas_io_pre_REG_start_addr <= _GEN_92[siq_sas_ptr * 12+:12];
		sas_io_pre_REG_max_eidx <= _GEN_93[siq_sas_ptr * 13+:13];
		if (reset) begin
			liq_valids_0 <= 1'h0;
			liq_valids_1 <= 1'h0;
			liq_valids_2 <= 1'h0;
			liq_valids_3 <= 1'h0;
			liq_las_0 <= 1'h0;
			liq_las_1 <= 1'h0;
			liq_las_2 <= 1'h0;
			liq_las_3 <= 1'h0;
			liq_enq_ptr <= 2'h0;
			liq_las_ptr <= 2'h0;
			liq_lss_ptr <= 2'h0;
			siq_valids_0 <= 1'h0;
			siq_valids_1 <= 1'h0;
			siq_valids_2 <= 1'h0;
			siq_valids_3 <= 1'h0;
			siq_sss_0 <= 1'h0;
			siq_sss_1 <= 1'h0;
			siq_sss_2 <= 1'h0;
			siq_sss_3 <= 1'h0;
			siq_sas_0 <= 1'h0;
			siq_sas_1 <= 1'h0;
			siq_sas_2 <= 1'h0;
			siq_sas_3 <= 1'h0;
			siq_enq_ptr <= 2'h0;
			siq_sss_ptr <= 2'h0;
			siq_sas_ptr <= 2'h0;
			siq_deq_ptr <= 2'h0;
			las_io_valid_REG <= 1'h0;
			las_io_valid_REG_1 <= 1'h0;
			lss_io_valid_REG <= 1'h0;
			lss_io_valid_REG_1 <= 1'h0;
			sss_io_valid_REG <= 1'h0;
			sss_io_valid_REG_1 <= 1'h0;
			sas_io_valid_REG <= 1'h0;
			sas_io_valid_REG_1 <= 1'h0;
		end
		else begin
			liq_valids_0 <= ~_GEN_41 & (_GEN_32 | liq_valids_0);
			liq_valids_1 <= ~_GEN_42 & (_GEN_33 | liq_valids_1);
			liq_valids_2 <= ~_GEN_43 & (_GEN_34 | liq_valids_2);
			liq_valids_3 <= ~_GEN_44 & (_GEN_35 | liq_valids_3);
			liq_las_0 <= (liq_las_fire & (liq_las_ptr == 2'h0)) | (~_GEN_32 & liq_las_0);
			liq_las_1 <= (liq_las_fire & (liq_las_ptr == 2'h1)) | (~_GEN_33 & liq_las_1);
			liq_las_2 <= (liq_las_fire & (liq_las_ptr == 2'h2)) | (~_GEN_34 & liq_las_2);
			liq_las_3 <= (liq_las_fire & (&liq_las_ptr)) | (~_GEN_35 & liq_las_3);
			if (liq_enq_fire)
				liq_enq_ptr <= (n == 3'h4 ? 2'h0 : n[1:0]);
			if (liq_las_fire)
				liq_las_ptr <= (n_1 == 3'h4 ? 2'h0 : n_1[1:0]);
			if (_lss_io_done)
				liq_lss_ptr <= (n_2 == 3'h4 ? 2'h0 : n_2[1:0]);
			siq_valids_0 <= ~_GEN_50 & (_GEN_45 | siq_valids_0);
			siq_valids_1 <= ~_GEN_51 & (_GEN_46 | siq_valids_1);
			siq_valids_2 <= ~_GEN_52 & (_GEN_47 | siq_valids_2);
			siq_valids_3 <= ~_GEN_53 & (_GEN_48 | siq_valids_3);
			siq_sss_0 <= (_sss_io_done & (siq_sss_ptr == 2'h0)) | (~_GEN_45 & siq_sss_0);
			siq_sss_1 <= (_sss_io_done & (siq_sss_ptr == 2'h1)) | (~_GEN_46 & siq_sss_1);
			siq_sss_2 <= (_sss_io_done & (siq_sss_ptr == 2'h2)) | (~_GEN_47 & siq_sss_2);
			siq_sss_3 <= (_sss_io_done & (&siq_sss_ptr)) | (~_GEN_48 & siq_sss_3);
			siq_sas_0 <= (siq_sas_fire & (siq_sas_ptr == 2'h0)) | (~_GEN_45 & siq_sas_0);
			siq_sas_1 <= (siq_sas_fire & (siq_sas_ptr == 2'h1)) | (~_GEN_46 & siq_sas_1);
			siq_sas_2 <= (siq_sas_fire & (siq_sas_ptr == 2'h2)) | (~_GEN_47 & siq_sas_2);
			siq_sas_3 <= (siq_sas_fire & (&siq_sas_ptr)) | (~_GEN_48 & siq_sas_3);
			if (siq_enq_fire)
				siq_enq_ptr <= (n_3 == 3'h4 ? 2'h0 : n_3[1:0]);
			if (_sss_io_done)
				siq_sss_ptr <= (n_4 == 3'h4 ? 2'h0 : n_4[1:0]);
			if (siq_sas_fire)
				siq_sas_ptr <= (n_5 == 3'h4 ? 2'h0 : n_5[1:0]);
			if (siq_deq_fire)
				siq_deq_ptr <= (n_6 == 3'h4 ? 2'h0 : n_6[1:0]);
			las_io_valid_REG <= (liq_las_valid & ~((((((siq_valids_0 & (siq_0_op_page == _GEN_56)) & (|{siq_0_op_mop, _GEN_60} | ((siq_0_op_base_offset <= _GEN_23) & (siq_0_bound_offset >= _GEN_55)))) & _GEN_9) | (((siq_valids_1 & (siq_1_op_page == _GEN_56)) & (|{siq_1_op_mop, _GEN_60} | ((siq_1_op_base_offset <= _GEN_23) & (siq_1_bound_offset >= _GEN_55)))) & _GEN_11)) | (((siq_valids_2 & (siq_2_op_page == _GEN_56)) & (|{siq_2_op_mop, _GEN_60} | ((siq_2_op_base_offset <= _GEN_23) & (siq_2_bound_offset >= _GEN_55)))) & _GEN_13)) | (((siq_valids_3 & (siq_3_op_page == _GEN_56)) & (|{siq_3_op_mop, _GEN_60} | ((siq_3_op_base_offset <= _GEN_23) & (siq_3_bound_offset >= _GEN_55)))) & _GEN_15))) & ~_GEN_7;
			las_io_valid_REG_1 <= _las_io_done;
			lss_io_valid_REG <= _GEN[liq_lss_ptr];
			lss_io_valid_REG_1 <= _lss_io_done;
			sss_io_valid_REG <= ~_GEN_26[siq_sss_ptr] & _GEN_2[siq_sss_ptr];
			sss_io_valid_REG_1 <= _sss_io_done;
			sas_io_valid_REG <= (siq_sas_valid & ~((((((liq_valids_0 & (liq_0_op_page == _GEN_67)) & (|{liq_0_op_mop, _GEN_71} | ((liq_0_op_base_offset <= _GEN_25) & (liq_0_bound_offset >= _GEN_65)))) & _GEN_30[siq_sas_ptr]) | (((liq_valids_1 & (liq_1_op_page == _GEN_67)) & (|{liq_1_op_mop, _GEN_71} | ((liq_1_op_base_offset <= _GEN_25) & (liq_1_bound_offset >= _GEN_65)))) & _GEN_29[siq_sas_ptr])) | (((liq_valids_2 & (liq_2_op_page == _GEN_67)) & (|{liq_2_op_mop, _GEN_71} | ((liq_2_op_base_offset <= _GEN_25) & (liq_2_bound_offset >= _GEN_65)))) & _GEN_28[siq_sas_ptr])) | (((liq_valids_3 & (liq_3_op_page == _GEN_67)) & (|{liq_3_op_mop, _GEN_71} | ((liq_3_op_base_offset <= _GEN_25) & (liq_3_bound_offset >= _GEN_65)))) & _GEN_27[siq_sas_ptr]))) & ~_GEN_18;
			sas_io_valid_REG_1 <= _sas_io_done;
		end
	end
	AddrGen las(
		.clock(clock),
		.reset(reset),
		.io_pre_fast_segmented(las_io_pre_REG_fast_segmented),
		.io_pre_eidx0(las_io_pre_REG_eidx0),
		.io_pre_start_addr(las_io_pre_REG_start_addr),
		.io_pre_max_eidx(las_io_pre_REG_max_eidx),
		.io_valid(las_io_valid_REG & ~las_io_valid_REG_1),
		.io_lsiq_id(las_io_lsiq_id_REG),
		.io_done(_las_io_done),
		.io_tag_ready(_las_io_tag_ready),
		.io_tag_valid(_lifq_io_reserve_valid),
		.io_tag_bits({1'h0, _lifq_io_reserve_bits}),
		.io_op_base_offset(las_io_op_REG_base_offset),
		.io_op_page(las_io_op_REG_page),
		.io_op_stride(las_io_op_REG_stride),
		.io_op_segstart(las_io_op_REG_segstart),
		.io_op_segend(las_io_op_REG_segend),
		.io_op_vstart(las_io_op_REG_vstart),
		.io_op_mop(las_io_op_REG_mop),
		.io_op_vm(las_io_op_REG_vm),
		.io_op_nf(las_io_op_REG_nf),
		.io_op_idx_size(las_io_op_REG_idx_size),
		.io_op_elem_size(las_io_op_REG_elem_size),
		.io_op_whole_reg(las_io_op_REG_whole_reg),
		.io_maskindex_index({io_vu_index_data_7, io_vu_index_data_6, io_vu_index_data_5, io_vu_index_data_4, io_vu_index_data_3, io_vu_index_data_2, io_vu_index_data_1, io_vu_index_data_0}),
		.io_maskindex_mask(io_vu_mask_data_0),
		.io_maskindex_eew(_las_io_maskindex_eew),
		.io_maskindex_needs_mask(_las_io_maskindex_needs_mask),
		.io_maskindex_needs_index(_las_io_maskindex_needs_index),
		.io_maskindex_valid((maskindex_load & (io_vu_mask_pop_ready | ~_las_io_maskindex_needs_mask)) & (io_vu_index_pop_ready | ~_las_io_maskindex_needs_index)),
		.io_maskindex_ready(_las_io_maskindex_ready),
		.io_req_ready(_load_arb_io_in_1_ready),
		.io_req_valid(_las_io_req_valid),
		.io_req_bits_addr(_las_io_req_bits_addr),
		.io_req_bits_tag(_las_io_req_bits_tag),
		.io_out_ready(_lifq_io_reserve_valid),
		.io_out_valid(),
		.io_out_bits_head(_las_io_out_bits_head),
		.io_out_bits_tail(_las_io_out_bits_tail),
		.io_out_bits_masked(_las_io_out_bits_masked),
		.io_out_bits_last(),
		.io_out_bits_lsiq_id(_las_io_out_bits_lsiq_id),
		.io_out_bits_page_offset(_las_io_out_bits_page_offset)
	);
	LoadOrderBuffer lifq(
		.clock(clock),
		.reset(reset),
		.io_reserve_ready(_las_io_tag_ready),
		.io_reserve_valid(_lifq_io_reserve_valid),
		.io_reserve_bits(_lifq_io_reserve_bits),
		.io_entry_head(_las_io_out_bits_head),
		.io_entry_tail(_las_io_out_bits_tail),
		.io_entry_masked(_las_io_out_bits_masked),
		.io_entry_lsiq_id(_las_io_out_bits_lsiq_id),
		.io_entry_page_offset(_las_io_out_bits_page_offset),
		.io_push_valid(io_dmem_load_resp_valid),
		.io_push_bits_data(io_dmem_load_resp_bits_data),
		.io_push_bits_tag(io_dmem_load_resp_bits_tag[2:0]),
		.io_replay_liq_id(_lifq_io_replay_liq_id),
		.io_replay_ready(~store_req_valid & _load_arb_io_in_0_ready),
		.io_replay_valid(_lifq_io_replay_valid),
		.io_replay_bits_addr(_lifq_io_replay_bits_addr),
		.io_replay_bits_tag(_lifq_io_replay_bits_tag),
		.io_deq_ready(_lcu_io_push_ready),
		.io_deq_valid(_lifq_io_deq_valid),
		.io_deq_bits_head(_lifq_io_deq_bits_head),
		.io_deq_bits_tail(_lifq_io_deq_bits_tail),
		.io_deq_data(_lifq_io_deq_data)
	);
	Compactor_3 lcu(
		.clock(clock),
		.reset(reset),
		.io_push_ready(_lcu_io_push_ready),
		.io_push_valid(_lifq_io_deq_valid),
		.io_push_bits_head(_lifq_io_deq_bits_head),
		.io_push_bits_tail(_lifq_io_deq_bits_tail),
		.io_push_data_0(_lifq_io_deq_data[7:0]),
		.io_push_data_1(_lifq_io_deq_data[15:8]),
		.io_push_data_2(_lifq_io_deq_data[23:16]),
		.io_push_data_3(_lifq_io_deq_data[31:24]),
		.io_push_data_4(_lifq_io_deq_data[39:32]),
		.io_push_data_5(_lifq_io_deq_data[47:40]),
		.io_push_data_6(_lifq_io_deq_data[55:48]),
		.io_push_data_7(_lifq_io_deq_data[63:56]),
		.io_push_data_8(_lifq_io_deq_data[71:64]),
		.io_push_data_9(_lifq_io_deq_data[79:72]),
		.io_push_data_10(_lifq_io_deq_data[87:80]),
		.io_push_data_11(_lifq_io_deq_data[95:88]),
		.io_push_data_12(_lifq_io_deq_data[103:96]),
		.io_push_data_13(_lifq_io_deq_data[111:104]),
		.io_push_data_14(_lifq_io_deq_data[119:112]),
		.io_push_data_15(_lifq_io_deq_data[127:120]),
		.io_pop_ready(_lcu_io_pop_ready),
		.io_pop_valid(_lss_io_compactor_valid),
		.io_pop_bits_head(_lss_io_compactor_bits_head),
		.io_pop_bits_tail(_lss_io_compactor_bits_tail),
		.io_pop_data_0(_lcu_io_pop_data_0),
		.io_pop_data_1(_lcu_io_pop_data_1),
		.io_pop_data_2(_lcu_io_pop_data_2),
		.io_pop_data_3(_lcu_io_pop_data_3),
		.io_pop_data_4(_lcu_io_pop_data_4),
		.io_pop_data_5(_lcu_io_pop_data_5),
		.io_pop_data_6(_lcu_io_pop_data_6),
		.io_pop_data_7(_lcu_io_pop_data_7),
		.io_pop_data_8(_lcu_io_pop_data_8),
		.io_pop_data_9(_lcu_io_pop_data_9),
		.io_pop_data_10(_lcu_io_pop_data_10),
		.io_pop_data_11(_lcu_io_pop_data_11),
		.io_pop_data_12(_lcu_io_pop_data_12),
		.io_pop_data_13(_lcu_io_pop_data_13),
		.io_pop_data_14(_lcu_io_pop_data_14),
		.io_pop_data_15(_lcu_io_pop_data_15)
	);
	LoadSegmenter lss(
		.clock(clock),
		.reset(reset),
		.io_valid(lss_io_valid_REG & ~lss_io_valid_REG_1),
		.io_done(_lss_io_done),
		.io_op_debug_id(lss_io_op_REG_debug_id),
		.io_op_segstart(lss_io_op_REG_segstart),
		.io_op_vstart(lss_io_op_REG_vstart),
		.io_op_vl(lss_io_op_REG_vl),
		.io_op_nf(lss_io_op_REG_nf),
		.io_op_elem_size(lss_io_op_REG_elem_size),
		.io_op_whole_reg(lss_io_op_REG_whole_reg),
		.io_compactor_ready(_lcu_io_pop_ready),
		.io_compactor_valid(_lss_io_compactor_valid),
		.io_compactor_bits_head(_lss_io_compactor_bits_head),
		.io_compactor_bits_tail(_lss_io_compactor_bits_tail),
		.io_compactor_data({_lcu_io_pop_data_15, _lcu_io_pop_data_14, _lcu_io_pop_data_13, _lcu_io_pop_data_12, _lcu_io_pop_data_11, _lcu_io_pop_data_10, _lcu_io_pop_data_9, _lcu_io_pop_data_8, _lcu_io_pop_data_7, _lcu_io_pop_data_6, _lcu_io_pop_data_5, _lcu_io_pop_data_4, _lcu_io_pop_data_3, _lcu_io_pop_data_2, _lcu_io_pop_data_1, _lcu_io_pop_data_0}),
		.io_resp_ready(_io_vu_lresp_q_io_enq_ready),
		.io_resp_valid(_lss_io_resp_valid),
		.io_resp_bits_data(_lss_io_resp_bits_data),
		.io_resp_bits_debug_id(_lss_io_resp_bits_debug_id)
	);
	Compactor_4 scu(
		.clock(clock),
		.reset(reset),
		.io_push_ready(_scu_io_push_ready),
		.io_push_valid(_sss_io_compactor_valid),
		.io_push_bits_head(_sss_io_compactor_bits_head),
		.io_push_bits_tail(_sss_io_compactor_bits_tail),
		.io_push_data_0_debug_id(_sss_io_compactor_data_0_debug_id),
		.io_push_data_0_data(_sss_io_compactor_data_0_data),
		.io_push_data_0_mask(_sss_io_compactor_data_0_mask),
		.io_push_data_1_debug_id(_sss_io_compactor_data_1_debug_id),
		.io_push_data_1_data(_sss_io_compactor_data_1_data),
		.io_push_data_1_mask(_sss_io_compactor_data_1_mask),
		.io_push_data_2_debug_id(_sss_io_compactor_data_2_debug_id),
		.io_push_data_2_data(_sss_io_compactor_data_2_data),
		.io_push_data_2_mask(_sss_io_compactor_data_2_mask),
		.io_push_data_3_debug_id(_sss_io_compactor_data_3_debug_id),
		.io_push_data_3_data(_sss_io_compactor_data_3_data),
		.io_push_data_3_mask(_sss_io_compactor_data_3_mask),
		.io_push_data_4_debug_id(_sss_io_compactor_data_4_debug_id),
		.io_push_data_4_data(_sss_io_compactor_data_4_data),
		.io_push_data_4_mask(_sss_io_compactor_data_4_mask),
		.io_push_data_5_debug_id(_sss_io_compactor_data_5_debug_id),
		.io_push_data_5_data(_sss_io_compactor_data_5_data),
		.io_push_data_5_mask(_sss_io_compactor_data_5_mask),
		.io_push_data_6_debug_id(_sss_io_compactor_data_6_debug_id),
		.io_push_data_6_data(_sss_io_compactor_data_6_data),
		.io_push_data_6_mask(_sss_io_compactor_data_6_mask),
		.io_push_data_7_debug_id(_sss_io_compactor_data_7_debug_id),
		.io_push_data_7_data(_sss_io_compactor_data_7_data),
		.io_push_data_7_mask(_sss_io_compactor_data_7_mask),
		.io_push_data_8_debug_id(_sss_io_compactor_data_8_debug_id),
		.io_push_data_8_data(_sss_io_compactor_data_8_data),
		.io_push_data_8_mask(_sss_io_compactor_data_8_mask),
		.io_push_data_9_debug_id(_sss_io_compactor_data_9_debug_id),
		.io_push_data_9_data(_sss_io_compactor_data_9_data),
		.io_push_data_9_mask(_sss_io_compactor_data_9_mask),
		.io_push_data_10_debug_id(_sss_io_compactor_data_10_debug_id),
		.io_push_data_10_data(_sss_io_compactor_data_10_data),
		.io_push_data_10_mask(_sss_io_compactor_data_10_mask),
		.io_push_data_11_debug_id(_sss_io_compactor_data_11_debug_id),
		.io_push_data_11_data(_sss_io_compactor_data_11_data),
		.io_push_data_11_mask(_sss_io_compactor_data_11_mask),
		.io_push_data_12_debug_id(_sss_io_compactor_data_12_debug_id),
		.io_push_data_12_data(_sss_io_compactor_data_12_data),
		.io_push_data_12_mask(_sss_io_compactor_data_12_mask),
		.io_push_data_13_debug_id(_sss_io_compactor_data_13_debug_id),
		.io_push_data_13_data(_sss_io_compactor_data_13_data),
		.io_push_data_13_mask(_sss_io_compactor_data_13_mask),
		.io_push_data_14_debug_id(_sss_io_compactor_data_14_debug_id),
		.io_push_data_14_data(_sss_io_compactor_data_14_data),
		.io_push_data_14_mask(_sss_io_compactor_data_14_mask),
		.io_push_data_15_debug_id(_sss_io_compactor_data_15_debug_id),
		.io_push_data_15_data(_sss_io_compactor_data_15_data),
		.io_push_data_15_mask(_sss_io_compactor_data_15_mask),
		.io_pop_ready(_scu_io_pop_ready),
		.io_pop_valid(scu_io_pop_valid),
		.io_pop_bits_head(_store_req_q_io_deq_bits_sifq_head),
		.io_pop_bits_tail(_store_req_q_io_deq_bits_sifq_tail),
		.io_pop_data_0_debug_id(_scu_io_pop_data_0_debug_id),
		.io_pop_data_0_data(_scu_io_pop_data_0_data),
		.io_pop_data_0_mask(_scu_io_pop_data_0_mask),
		.io_pop_data_1_debug_id(_scu_io_pop_data_1_debug_id),
		.io_pop_data_1_data(_scu_io_pop_data_1_data),
		.io_pop_data_1_mask(_scu_io_pop_data_1_mask),
		.io_pop_data_2_debug_id(_scu_io_pop_data_2_debug_id),
		.io_pop_data_2_data(_scu_io_pop_data_2_data),
		.io_pop_data_2_mask(_scu_io_pop_data_2_mask),
		.io_pop_data_3_debug_id(_scu_io_pop_data_3_debug_id),
		.io_pop_data_3_data(_scu_io_pop_data_3_data),
		.io_pop_data_3_mask(_scu_io_pop_data_3_mask),
		.io_pop_data_4_debug_id(_scu_io_pop_data_4_debug_id),
		.io_pop_data_4_data(_scu_io_pop_data_4_data),
		.io_pop_data_4_mask(_scu_io_pop_data_4_mask),
		.io_pop_data_5_debug_id(_scu_io_pop_data_5_debug_id),
		.io_pop_data_5_data(_scu_io_pop_data_5_data),
		.io_pop_data_5_mask(_scu_io_pop_data_5_mask),
		.io_pop_data_6_debug_id(_scu_io_pop_data_6_debug_id),
		.io_pop_data_6_data(_scu_io_pop_data_6_data),
		.io_pop_data_6_mask(_scu_io_pop_data_6_mask),
		.io_pop_data_7_debug_id(_scu_io_pop_data_7_debug_id),
		.io_pop_data_7_data(_scu_io_pop_data_7_data),
		.io_pop_data_7_mask(_scu_io_pop_data_7_mask),
		.io_pop_data_8_debug_id(_scu_io_pop_data_8_debug_id),
		.io_pop_data_8_data(_scu_io_pop_data_8_data),
		.io_pop_data_8_mask(_scu_io_pop_data_8_mask),
		.io_pop_data_9_debug_id(_scu_io_pop_data_9_debug_id),
		.io_pop_data_9_data(_scu_io_pop_data_9_data),
		.io_pop_data_9_mask(_scu_io_pop_data_9_mask),
		.io_pop_data_10_debug_id(_scu_io_pop_data_10_debug_id),
		.io_pop_data_10_data(_scu_io_pop_data_10_data),
		.io_pop_data_10_mask(_scu_io_pop_data_10_mask),
		.io_pop_data_11_debug_id(_scu_io_pop_data_11_debug_id),
		.io_pop_data_11_data(_scu_io_pop_data_11_data),
		.io_pop_data_11_mask(_scu_io_pop_data_11_mask),
		.io_pop_data_12_debug_id(_scu_io_pop_data_12_debug_id),
		.io_pop_data_12_data(_scu_io_pop_data_12_data),
		.io_pop_data_12_mask(_scu_io_pop_data_12_mask),
		.io_pop_data_13_debug_id(_scu_io_pop_data_13_debug_id),
		.io_pop_data_13_data(_scu_io_pop_data_13_data),
		.io_pop_data_13_mask(_scu_io_pop_data_13_mask),
		.io_pop_data_14_debug_id(_scu_io_pop_data_14_debug_id),
		.io_pop_data_14_data(_scu_io_pop_data_14_data),
		.io_pop_data_14_mask(_scu_io_pop_data_14_mask),
		.io_pop_data_15_debug_id(_scu_io_pop_data_15_debug_id),
		.io_pop_data_15_data(_scu_io_pop_data_15_data),
		.io_pop_data_15_mask(_scu_io_pop_data_15_mask)
	);
	StoreSegmenter sss(
		.clock(clock),
		.reset(reset),
		.io_valid(sss_io_valid_REG & ~sss_io_valid_REG_1),
		.io_done(_sss_io_done),
		.io_op_debug_id(sss_io_op_REG_debug_id),
		.io_op_segstart(sss_io_op_REG_segstart),
		.io_op_vstart(sss_io_op_REG_vstart),
		.io_op_vl(sss_io_op_REG_vl),
		.io_op_nf(sss_io_op_REG_nf),
		.io_op_elem_size(sss_io_op_REG_elem_size),
		.io_op_whole_reg(sss_io_op_REG_whole_reg),
		.io_compactor_ready(_scu_io_push_ready),
		.io_compactor_valid(_sss_io_compactor_valid),
		.io_compactor_bits_head(_sss_io_compactor_bits_head),
		.io_compactor_bits_tail(_sss_io_compactor_bits_tail),
		.io_compactor_data_0_debug_id(_sss_io_compactor_data_0_debug_id),
		.io_compactor_data_0_data(_sss_io_compactor_data_0_data),
		.io_compactor_data_0_mask(_sss_io_compactor_data_0_mask),
		.io_compactor_data_1_debug_id(_sss_io_compactor_data_1_debug_id),
		.io_compactor_data_1_data(_sss_io_compactor_data_1_data),
		.io_compactor_data_1_mask(_sss_io_compactor_data_1_mask),
		.io_compactor_data_2_debug_id(_sss_io_compactor_data_2_debug_id),
		.io_compactor_data_2_data(_sss_io_compactor_data_2_data),
		.io_compactor_data_2_mask(_sss_io_compactor_data_2_mask),
		.io_compactor_data_3_debug_id(_sss_io_compactor_data_3_debug_id),
		.io_compactor_data_3_data(_sss_io_compactor_data_3_data),
		.io_compactor_data_3_mask(_sss_io_compactor_data_3_mask),
		.io_compactor_data_4_debug_id(_sss_io_compactor_data_4_debug_id),
		.io_compactor_data_4_data(_sss_io_compactor_data_4_data),
		.io_compactor_data_4_mask(_sss_io_compactor_data_4_mask),
		.io_compactor_data_5_debug_id(_sss_io_compactor_data_5_debug_id),
		.io_compactor_data_5_data(_sss_io_compactor_data_5_data),
		.io_compactor_data_5_mask(_sss_io_compactor_data_5_mask),
		.io_compactor_data_6_debug_id(_sss_io_compactor_data_6_debug_id),
		.io_compactor_data_6_data(_sss_io_compactor_data_6_data),
		.io_compactor_data_6_mask(_sss_io_compactor_data_6_mask),
		.io_compactor_data_7_debug_id(_sss_io_compactor_data_7_debug_id),
		.io_compactor_data_7_data(_sss_io_compactor_data_7_data),
		.io_compactor_data_7_mask(_sss_io_compactor_data_7_mask),
		.io_compactor_data_8_debug_id(_sss_io_compactor_data_8_debug_id),
		.io_compactor_data_8_data(_sss_io_compactor_data_8_data),
		.io_compactor_data_8_mask(_sss_io_compactor_data_8_mask),
		.io_compactor_data_9_debug_id(_sss_io_compactor_data_9_debug_id),
		.io_compactor_data_9_data(_sss_io_compactor_data_9_data),
		.io_compactor_data_9_mask(_sss_io_compactor_data_9_mask),
		.io_compactor_data_10_debug_id(_sss_io_compactor_data_10_debug_id),
		.io_compactor_data_10_data(_sss_io_compactor_data_10_data),
		.io_compactor_data_10_mask(_sss_io_compactor_data_10_mask),
		.io_compactor_data_11_debug_id(_sss_io_compactor_data_11_debug_id),
		.io_compactor_data_11_data(_sss_io_compactor_data_11_data),
		.io_compactor_data_11_mask(_sss_io_compactor_data_11_mask),
		.io_compactor_data_12_debug_id(_sss_io_compactor_data_12_debug_id),
		.io_compactor_data_12_data(_sss_io_compactor_data_12_data),
		.io_compactor_data_12_mask(_sss_io_compactor_data_12_mask),
		.io_compactor_data_13_debug_id(_sss_io_compactor_data_13_debug_id),
		.io_compactor_data_13_data(_sss_io_compactor_data_13_data),
		.io_compactor_data_13_mask(_sss_io_compactor_data_13_mask),
		.io_compactor_data_14_debug_id(_sss_io_compactor_data_14_debug_id),
		.io_compactor_data_14_data(_sss_io_compactor_data_14_data),
		.io_compactor_data_14_mask(_sss_io_compactor_data_14_mask),
		.io_compactor_data_15_debug_id(_sss_io_compactor_data_15_debug_id),
		.io_compactor_data_15_data(_sss_io_compactor_data_15_data),
		.io_compactor_data_15_mask(_sss_io_compactor_data_15_mask),
		.io_stdata_ready(io_vu_sdata_ready),
		.io_stdata_valid(io_vu_sdata_valid),
		.io_stdata_bits_stdata(io_vu_sdata_bits_stdata),
		.io_stdata_bits_stmask(io_vu_sdata_bits_stmask),
		.io_stdata_bits_debug_id(io_vu_sdata_bits_debug_id)
	);
	AddrGen sas(
		.clock(clock),
		.reset(reset),
		.io_pre_fast_segmented(sas_io_pre_REG_fast_segmented),
		.io_pre_eidx0(sas_io_pre_REG_eidx0),
		.io_pre_start_addr(sas_io_pre_REG_start_addr),
		.io_pre_max_eidx(sas_io_pre_REG_max_eidx),
		.io_valid(sas_io_valid_REG & ~sas_io_valid_REG_1),
		.io_lsiq_id(sas_io_lsiq_id_REG),
		.io_done(_sas_io_done),
		.io_tag_ready(),
		.io_tag_valid(_store_rob_io_reserve_valid),
		.io_tag_bits(_store_rob_io_reserve_bits),
		.io_op_base_offset(sas_io_op_REG_base_offset),
		.io_op_page(sas_io_op_REG_page),
		.io_op_stride(sas_io_op_REG_stride),
		.io_op_segstart(sas_io_op_REG_segstart),
		.io_op_segend(sas_io_op_REG_segend),
		.io_op_vstart(sas_io_op_REG_vstart),
		.io_op_mop(sas_io_op_REG_mop),
		.io_op_vm(sas_io_op_REG_vm),
		.io_op_nf(sas_io_op_REG_nf),
		.io_op_idx_size(sas_io_op_REG_idx_size),
		.io_op_elem_size(sas_io_op_REG_elem_size),
		.io_op_whole_reg(sas_io_op_REG_whole_reg),
		.io_maskindex_index({io_vu_index_data_7, io_vu_index_data_6, io_vu_index_data_5, io_vu_index_data_4, io_vu_index_data_3, io_vu_index_data_2, io_vu_index_data_1, io_vu_index_data_0}),
		.io_maskindex_mask(io_vu_mask_data_0),
		.io_maskindex_eew(_sas_io_maskindex_eew),
		.io_maskindex_needs_mask(_sas_io_maskindex_needs_mask),
		.io_maskindex_needs_index(_sas_io_maskindex_needs_index),
		.io_maskindex_valid((~maskindex_load & (io_vu_mask_pop_ready | ~_sas_io_maskindex_needs_mask)) & (io_vu_index_pop_ready | ~_sas_io_maskindex_needs_index)),
		.io_maskindex_ready(_sas_io_maskindex_ready),
		.io_req_ready(_store_req_q_io_enq_ready),
		.io_req_valid(_sas_io_req_valid),
		.io_req_bits_addr(_sas_io_req_bits_addr),
		.io_req_bits_tag(_sas_io_req_bits_tag),
		.io_out_ready(_store_req_q_io_enq_ready),
		.io_out_valid(_sas_io_out_valid),
		.io_out_bits_head(_sas_io_out_bits_head),
		.io_out_bits_tail(_sas_io_out_bits_tail),
		.io_out_bits_masked(_sas_io_out_bits_masked),
		.io_out_bits_last(_sas_io_out_bits_last),
		.io_out_bits_lsiq_id(_sas_io_out_bits_lsiq_id),
		.io_out_bits_page_offset()
	);
	DCEQueue_6 sifq(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_sifq_io_enq_ready),
		.io_enq_valid((_store_req_q_io_deq_valid & _scu_io_pop_ready) & _scu_io_pop_valid_T_1),
		.io_enq_bits_masked(_store_req_q_io_deq_bits_sifq_masked),
		.io_enq_bits_last(_store_req_q_io_deq_bits_sifq_last),
		.io_deq_ready(sifq_io_deq_ready),
		.io_deq_valid(_sifq_io_deq_valid),
		.io_deq_bits_masked(_sifq_io_deq_bits_masked),
		.io_deq_bits_last(_sifq_io_deq_bits_last)
	);
	Arbiter2_MemRequest load_arb(
		.io_in_0_ready(_load_arb_io_in_0_ready),
		.io_in_0_valid(~store_req_valid & _lifq_io_replay_valid),
		.io_in_0_bits_addr({8'h00, _GEN_5[_lifq_io_replay_liq_id * 20+:20], _lifq_io_replay_bits_addr[11:0]}),
		.io_in_0_bits_tag(_lifq_io_replay_bits_tag),
		.io_in_1_ready(_load_arb_io_in_1_ready),
		.io_in_1_valid(_las_io_req_valid),
		.io_in_1_bits_addr(_las_io_req_bits_addr),
		.io_in_1_bits_tag(_las_io_req_bits_tag),
		.io_out_ready(io_dmem_load_req_ready),
		.io_out_valid(io_dmem_load_req_valid),
		.io_out_bits_addr(io_dmem_load_req_bits_addr),
		.io_out_bits_tag(io_dmem_load_req_bits_tag)
	);
	Queue2_1_Anon io_vu_lresp_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_io_vu_lresp_q_io_enq_ready),
		.io_enq_valid(_lss_io_resp_valid),
		.io_enq_bits_data(_lss_io_resp_bits_data),
		.io_enq_bits_debug_id(_lss_io_resp_bits_debug_id),
		.io_deq_ready(io_vu_lresp_ready),
		.io_deq_valid(io_vu_lresp_valid),
		.io_deq_bits_data(io_vu_lresp_bits_data),
		.io_deq_bits_debug_id(io_vu_lresp_bits_debug_id)
	);
	DCEQueue_7 store_req_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_store_req_q_io_enq_ready),
		.io_enq_valid(_sas_io_out_valid),
		.io_enq_bits_sifq_head(_sas_io_out_bits_head),
		.io_enq_bits_sifq_tail(_sas_io_out_bits_tail),
		.io_enq_bits_sifq_masked(_sas_io_out_bits_masked),
		.io_enq_bits_sifq_last(_sas_io_out_bits_last),
		.io_enq_bits_sifq_lsiq_id(_sas_io_out_bits_lsiq_id),
		.io_enq_bits_request_addr(_sas_io_req_bits_addr),
		.io_enq_bits_request_tag(_sas_io_req_bits_tag),
		.io_deq_ready((_sifq_io_enq_ready & _scu_io_pop_ready) & _scu_io_pop_valid_T_1),
		.io_deq_valid(_store_req_q_io_deq_valid),
		.io_deq_bits_sifq_head(_store_req_q_io_deq_bits_sifq_head),
		.io_deq_bits_sifq_tail(_store_req_q_io_deq_bits_sifq_tail),
		.io_deq_bits_sifq_masked(_store_req_q_io_deq_bits_sifq_masked),
		.io_deq_bits_sifq_last(_store_req_q_io_deq_bits_sifq_last),
		.io_deq_bits_sifq_lsiq_id(_store_req_q_io_deq_bits_sifq_lsiq_id),
		.io_deq_bits_request_addr(io_dmem_store_req_bits_addr),
		.io_deq_bits_request_tag(io_dmem_store_req_bits_tag)
	);
	ReorderBuffer store_rob(
		.clock(clock),
		.reset(reset),
		.io_reserve_ready(_store_req_q_io_enq_ready & _sas_io_req_valid),
		.io_reserve_valid(_store_rob_io_reserve_valid),
		.io_reserve_bits(_store_rob_io_reserve_bits),
		.io_push_valid(io_dmem_store_ack_valid),
		.io_push_bits_tag(io_dmem_store_ack_bits_tag),
		.io_deq_ready(~_sifq_io_deq_bits_masked & _sifq_io_deq_valid),
		.io_deq_valid(_store_rob_io_deq_valid)
	);
	assign io_enq_ready = (io_enq_bits_store ? ~_GEN_3 : ~_GEN_0);
	assign io_dmem_store_req_valid = store_req_valid;
	assign io_dmem_store_req_bits_data = {_scu_io_pop_data_15_data, _scu_io_pop_data_14_data, _scu_io_pop_data_13_data, _scu_io_pop_data_12_data, _scu_io_pop_data_11_data, _scu_io_pop_data_10_data, _scu_io_pop_data_9_data, _scu_io_pop_data_8_data, _scu_io_pop_data_7_data, _scu_io_pop_data_6_data, _scu_io_pop_data_5_data, _scu_io_pop_data_4_data, _scu_io_pop_data_3_data, _scu_io_pop_data_2_data, _scu_io_pop_data_1_data, _scu_io_pop_data_0_data};
	assign io_dmem_store_req_bits_mask = ({_scu_io_pop_data_15_mask, _scu_io_pop_data_14_mask, _scu_io_pop_data_13_mask, _scu_io_pop_data_12_mask, _scu_io_pop_data_11_mask, _scu_io_pop_data_10_mask, _scu_io_pop_data_9_mask, _scu_io_pop_data_8_mask, _scu_io_pop_data_7_mask, _scu_io_pop_data_6_mask, _scu_io_pop_data_5_mask, _scu_io_pop_data_4_mask, _scu_io_pop_data_3_mask, _scu_io_pop_data_2_mask, _scu_io_pop_data_1_mask, _scu_io_pop_data_0_mask} & _store_req_bits_mask_T_2[15:0]) & (_store_req_q_io_deq_bits_sifq_tail == 4'h0 ? 16'hffff : (16'h0001 << _store_req_q_io_deq_bits_sifq_tail) - 16'h0001);
	assign io_scalar_check_conflict = ((((siq_valids_0 & |{((io_scalar_check_addr[39:12] == {8'h00, siq_0_op_page}) & (siq_0_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (siq_0_bound_offset[11:6] >= io_scalar_check_addr[11:6]), siq_0_op_mop}) | (siq_valids_1 & |{((io_scalar_check_addr[39:12] == {8'h00, siq_1_op_page}) & (siq_1_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (siq_1_bound_offset[11:6] >= io_scalar_check_addr[11:6]), siq_1_op_mop})) | (siq_valids_2 & |{((io_scalar_check_addr[39:12] == {8'h00, siq_2_op_page}) & (siq_2_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (siq_2_bound_offset[11:6] >= io_scalar_check_addr[11:6]), siq_2_op_mop})) | (siq_valids_3 & |{((io_scalar_check_addr[39:12] == {8'h00, siq_3_op_page}) & (siq_3_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (siq_3_bound_offset[11:6] >= io_scalar_check_addr[11:6]), siq_3_op_mop})) | (((((liq_valids_0 & |{((io_scalar_check_addr[39:12] == {8'h00, liq_0_op_page}) & (liq_0_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (liq_0_bound_offset[11:6] >= io_scalar_check_addr[11:6]), liq_0_op_mop}) | (liq_valids_1 & |{((io_scalar_check_addr[39:12] == {8'h00, liq_1_op_page}) & (liq_1_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (liq_1_bound_offset[11:6] >= io_scalar_check_addr[11:6]), liq_1_op_mop})) | (liq_valids_2 & |{((io_scalar_check_addr[39:12] == {8'h00, liq_2_op_page}) & (liq_2_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (liq_2_bound_offset[11:6] >= io_scalar_check_addr[11:6]), liq_2_op_mop})) | (liq_valids_3 & |{((io_scalar_check_addr[39:12] == {8'h00, liq_3_op_page}) & (liq_3_op_base_offset[11:6] <= io_scalar_check_addr[11:6])) & (liq_3_bound_offset[11:6] >= io_scalar_check_addr[11:6]), liq_3_op_mop})) & io_scalar_check_store);
	assign io_vu_mask_pop_valid = (maskindex_store ? _sas_io_maskindex_needs_mask & _sas_io_maskindex_ready : (maskindex_load & _las_io_maskindex_needs_mask) & _las_io_maskindex_ready);
	assign io_vu_index_pop_valid = (maskindex_store ? _sas_io_maskindex_needs_index & _sas_io_maskindex_ready : (maskindex_load & _las_io_maskindex_needs_index) & _las_io_maskindex_ready);
	assign io_vu_index_pop_bits_tail = (maskindex_store ? 4'h1 << _sas_io_maskindex_eew : (maskindex_load ? 4'h1 << _las_io_maskindex_eew : 4'h1));
	assign io_busy = ((((((liq_valids_0 | liq_valids_1) | liq_valids_2) | liq_valids_3) | siq_valids_0) | siq_valids_1) | siq_valids_2) | siq_valids_3;
endmodule
module ram_2x144 (
	R0_addr,
	R0_en,
	R0_clk,
	R0_data,
	W0_addr,
	W0_en,
	W0_clk,
	W0_data
);
	input R0_addr;
	input R0_en;
	input R0_clk;
	output wire [143:0] R0_data;
	input W0_addr;
	input W0_en;
	input W0_clk;
	input [143:0] W0_data;
	reg [143:0] Memory [0:1];
	always @(posedge W0_clk)
		if (W0_en & 1'h1)
			Memory[W0_addr] <= W0_data;
	assign R0_data = (R0_en ? Memory[R0_addr] : 144'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
endmodule
