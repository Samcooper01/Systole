module AdderArray (
	io_in1_0,
	io_in1_1,
	io_in1_2,
	io_in1_3,
	io_in1_4,
	io_in1_5,
	io_in1_6,
	io_in1_7,
	io_in1_8,
	io_in1_9,
	io_in1_10,
	io_in1_11,
	io_in1_12,
	io_in1_13,
	io_in1_14,
	io_in1_15,
	io_in2_0,
	io_in2_1,
	io_in2_2,
	io_in2_3,
	io_in2_4,
	io_in2_5,
	io_in2_6,
	io_in2_7,
	io_in2_8,
	io_in2_9,
	io_in2_10,
	io_in2_11,
	io_in2_12,
	io_in2_13,
	io_in2_14,
	io_in2_15,
	io_incr_0,
	io_incr_1,
	io_incr_2,
	io_incr_3,
	io_incr_4,
	io_incr_5,
	io_incr_6,
	io_incr_7,
	io_incr_8,
	io_incr_9,
	io_incr_10,
	io_incr_11,
	io_incr_12,
	io_incr_13,
	io_incr_14,
	io_incr_15,
	io_mask_carry,
	io_signed,
	io_eew,
	io_avg,
	io_rm,
	io_sub,
	io_cmask,
	io_out_0,
	io_out_1,
	io_out_2,
	io_out_3,
	io_out_4,
	io_out_5,
	io_out_6,
	io_out_7,
	io_out_8,
	io_out_9,
	io_out_10,
	io_out_11,
	io_out_12,
	io_out_13,
	io_out_14,
	io_out_15,
	io_carry_0,
	io_carry_1,
	io_carry_2,
	io_carry_3,
	io_carry_4,
	io_carry_5,
	io_carry_6,
	io_carry_7,
	io_carry_8,
	io_carry_9,
	io_carry_10,
	io_carry_11,
	io_carry_12,
	io_carry_13,
	io_carry_14,
	io_carry_15
);
	input [7:0] io_in1_0;
	input [7:0] io_in1_1;
	input [7:0] io_in1_2;
	input [7:0] io_in1_3;
	input [7:0] io_in1_4;
	input [7:0] io_in1_5;
	input [7:0] io_in1_6;
	input [7:0] io_in1_7;
	input [7:0] io_in1_8;
	input [7:0] io_in1_9;
	input [7:0] io_in1_10;
	input [7:0] io_in1_11;
	input [7:0] io_in1_12;
	input [7:0] io_in1_13;
	input [7:0] io_in1_14;
	input [7:0] io_in1_15;
	input [7:0] io_in2_0;
	input [7:0] io_in2_1;
	input [7:0] io_in2_2;
	input [7:0] io_in2_3;
	input [7:0] io_in2_4;
	input [7:0] io_in2_5;
	input [7:0] io_in2_6;
	input [7:0] io_in2_7;
	input [7:0] io_in2_8;
	input [7:0] io_in2_9;
	input [7:0] io_in2_10;
	input [7:0] io_in2_11;
	input [7:0] io_in2_12;
	input [7:0] io_in2_13;
	input [7:0] io_in2_14;
	input [7:0] io_in2_15;
	input io_incr_0;
	input io_incr_1;
	input io_incr_2;
	input io_incr_3;
	input io_incr_4;
	input io_incr_5;
	input io_incr_6;
	input io_incr_7;
	input io_incr_8;
	input io_incr_9;
	input io_incr_10;
	input io_incr_11;
	input io_incr_12;
	input io_incr_13;
	input io_incr_14;
	input io_incr_15;
	input [15:0] io_mask_carry;
	input io_signed;
	input [1:0] io_eew;
	input io_avg;
	input [1:0] io_rm;
	input io_sub;
	input io_cmask;
	output wire [7:0] io_out_0;
	output wire [7:0] io_out_1;
	output wire [7:0] io_out_2;
	output wire [7:0] io_out_3;
	output wire [7:0] io_out_4;
	output wire [7:0] io_out_5;
	output wire [7:0] io_out_6;
	output wire [7:0] io_out_7;
	output wire [7:0] io_out_8;
	output wire [7:0] io_out_9;
	output wire [7:0] io_out_10;
	output wire [7:0] io_out_11;
	output wire [7:0] io_out_12;
	output wire [7:0] io_out_13;
	output wire [7:0] io_out_14;
	output wire [7:0] io_out_15;
	output wire io_carry_0;
	output wire io_carry_1;
	output wire io_carry_2;
	output wire io_carry_3;
	output wire io_carry_4;
	output wire io_carry_5;
	output wire io_carry_6;
	output wire io_carry_7;
	output wire io_carry_8;
	output wire io_carry_9;
	output wire io_carry_10;
	output wire io_carry_11;
	output wire io_carry_12;
	output wire io_carry_13;
	output wire io_carry_14;
	output wire io_carry_15;
	wire [63:0] _GEN = 64'hfefeeeeeaaaa0000;
	wire [72:0] carry_clear = (io_avg ? {_GEN[(io_eew * 16) + 8], 8'hff, _GEN[(io_eew * 16) + 7], 8'hff, _GEN[(io_eew * 16) + 6], 8'hff, _GEN[(io_eew * 16) + 5], 8'hff, _GEN[(io_eew * 16) + 4], 8'hff, _GEN[(io_eew * 16) + 3], 8'hff, _GEN[(io_eew * 16) + 2], 8'hff, _GEN[(io_eew * 16) + 1], 8'hff, _GEN[io_eew * 16]} : 73'h1ffffffffffffffffff);
	wire [72:0] carry_restore = (io_avg ? {_GEN[(io_eew * 16) + 8], 8'h00, _GEN[(io_eew * 16) + 7], 8'h00, _GEN[(io_eew * 16) + 6], 8'h00, _GEN[(io_eew * 16) + 5], 8'h00, _GEN[(io_eew * 16) + 4], 8'h00, _GEN[(io_eew * 16) + 3], 8'h00, _GEN[(io_eew * 16) + 2], 8'h00, _GEN[(io_eew * 16) + 1], 8'h00, _GEN[io_eew * 16]} : 73'h0000000000000000000);
	wire [511:0] _GEN_0 = {io_signed & io_in1_15[7], io_in1_15, io_in1_14, io_in1_13, io_in1_12, io_in1_11, io_in1_10, io_in1_9, io_in1_8[7:1], io_signed & io_in1_7[7], io_in1_7, io_in1_6, io_in1_5, io_in1_4, io_in1_3, io_in1_2, io_in1_1, io_in1_0[7:1], io_signed & io_in1_15[7], io_in1_15, io_in1_14, io_in1_13, io_in1_12[7:1], io_signed & io_in1_11[7], io_in1_11, io_in1_10, io_in1_9, io_in1_8[7:1], io_signed & io_in1_7[7], io_in1_7, io_in1_6, io_in1_5, io_in1_4[7:1], io_signed & io_in1_3[7], io_in1_3, io_in1_2, io_in1_1, io_in1_0[7:1], io_signed & io_in1_15[7], io_in1_15, io_in1_14[7:1], io_signed & io_in1_13[7], io_in1_13, io_in1_12[7:1], io_signed & io_in1_11[7], io_in1_11, io_in1_10[7:1], io_signed & io_in1_9[7], io_in1_9, io_in1_8[7:1], io_signed & io_in1_7[7], io_in1_7, io_in1_6[7:1], io_signed & io_in1_5[7], io_in1_5, io_in1_4[7:1], io_signed & io_in1_3[7], io_in1_3, io_in1_2[7:1], io_signed & io_in1_1[7], io_in1_1, io_in1_0[7:1], io_signed & io_in1_15[7], io_in1_15[7:1], io_signed & io_in1_14[7], io_in1_14[7:1], io_signed & io_in1_13[7], io_in1_13[7:1], io_signed & io_in1_12[7], io_in1_12[7:1], io_signed & io_in1_11[7], io_in1_11[7:1], io_signed & io_in1_10[7], io_in1_10[7:1], io_signed & io_in1_9[7], io_in1_9[7:1], io_signed & io_in1_8[7], io_in1_8[7:1], io_signed & io_in1_7[7], io_in1_7[7:1], io_signed & io_in1_6[7], io_in1_6[7:1], io_signed & io_in1_5[7], io_in1_5[7:1], io_signed & io_in1_4[7], io_in1_4[7:1], io_signed & io_in1_3[7], io_in1_3[7:1], io_signed & io_in1_2[7], io_in1_2[7:1], io_signed & io_in1_1[7], io_in1_1[7:1], io_signed & io_in1_0[7], io_in1_0[7:1]};
	wire [511:0] _GEN_1 = {io_signed & io_in2_15[7], io_in2_15, io_in2_14, io_in2_13, io_in2_12, io_in2_11, io_in2_10, io_in2_9, io_in2_8[7:1], io_signed & io_in2_7[7], io_in2_7, io_in2_6, io_in2_5, io_in2_4, io_in2_3, io_in2_2, io_in2_1, io_in2_0[7:1], io_signed & io_in2_15[7], io_in2_15, io_in2_14, io_in2_13, io_in2_12[7:1], io_signed & io_in2_11[7], io_in2_11, io_in2_10, io_in2_9, io_in2_8[7:1], io_signed & io_in2_7[7], io_in2_7, io_in2_6, io_in2_5, io_in2_4[7:1], io_signed & io_in2_3[7], io_in2_3, io_in2_2, io_in2_1, io_in2_0[7:1], io_signed & io_in2_15[7], io_in2_15, io_in2_14[7:1], io_signed & io_in2_13[7], io_in2_13, io_in2_12[7:1], io_signed & io_in2_11[7], io_in2_11, io_in2_10[7:1], io_signed & io_in2_9[7], io_in2_9, io_in2_8[7:1], io_signed & io_in2_7[7], io_in2_7, io_in2_6[7:1], io_signed & io_in2_5[7], io_in2_5, io_in2_4[7:1], io_signed & io_in2_3[7], io_in2_3, io_in2_2[7:1], io_signed & io_in2_1[7], io_in2_1, io_in2_0[7:1], io_signed & io_in2_15[7], io_in2_15[7:1], io_signed & io_in2_14[7], io_in2_14[7:1], io_signed & io_in2_13[7], io_in2_13[7:1], io_signed & io_in2_12[7], io_in2_12[7:1], io_signed & io_in2_11[7], io_in2_11[7:1], io_signed & io_in2_10[7], io_in2_10[7:1], io_signed & io_in2_9[7], io_in2_9[7:1], io_signed & io_in2_8[7], io_in2_8[7:1], io_signed & io_in2_7[7], io_in2_7[7:1], io_signed & io_in2_6[7], io_in2_6[7:1], io_signed & io_in2_5[7], io_in2_5[7:1], io_signed & io_in2_4[7], io_in2_4[7:1], io_signed & io_in2_3[7], io_in2_3[7:1], io_signed & io_in2_2[7], io_in2_2[7:1], io_signed & io_in2_1[7], io_in2_1[7:1], io_signed & io_in2_0[7], io_in2_0[7:1]};
	wire _in2_dummy_bits_bit_T_2 = io_sub ^ io_mask_carry[0];
	wire _in2_dummy_bits_bit_T_6 = io_sub ^ io_mask_carry[1];
	wire _in2_dummy_bits_bit_T_10 = io_sub ^ io_mask_carry[2];
	wire _in2_dummy_bits_bit_T_14 = io_sub ^ io_mask_carry[3];
	wire _in2_dummy_bits_bit_T_18 = io_sub ^ io_mask_carry[4];
	wire _in2_dummy_bits_bit_T_22 = io_sub ^ io_mask_carry[5];
	wire _in2_dummy_bits_bit_T_26 = io_sub ^ io_mask_carry[6];
	wire _in2_dummy_bits_bit_T_30 = io_sub ^ io_mask_carry[7];
	wire [1:0] _round_incrs_sum_T_77 = {2 {io_sub}};
	wire [1:0] _GEN_2 = {1'h0, io_sub};
	wire [1:0] round_incrs_sum = (io_in2_0[1:0] + (io_in1_0[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire _GEN_3 = io_rm != 2'h2;
	wire [1:0] round_incrs_sum_1 = (io_in2_1[1:0] + (io_in1_1[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_2 = (io_in2_2[1:0] + (io_in1_2[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_3 = (io_in2_3[1:0] + (io_in1_3[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_4 = (io_in2_4[1:0] + (io_in1_4[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_5 = (io_in2_5[1:0] + (io_in1_5[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_6 = (io_in2_6[1:0] + (io_in1_6[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_7 = (io_in2_7[1:0] + (io_in1_7[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [7:0] _in1_constructed_T_45 = {8 {io_sub}};
	wire [72:0] _sum_T = {1'h0, (io_avg ? _GEN_0[(io_eew * 128) + 63-:8] : io_in1_7) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 7] | (io_avg ? ((io_sub ^ io_in1_7[0]) & io_in2_7[0]) | (((io_sub ^ io_in1_7[0]) ^ io_in2_7[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_30)), (io_avg ? _GEN_0[(io_eew * 128) + 55-:8] : io_in1_6) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 6] | (io_avg ? ((io_sub ^ io_in1_6[0]) & io_in2_6[0]) | (((io_sub ^ io_in1_6[0]) ^ io_in2_6[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_26)), (io_avg ? _GEN_0[(io_eew * 128) + 47-:8] : io_in1_5) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 5] | (io_avg ? ((io_sub ^ io_in1_5[0]) & io_in2_5[0]) | (((io_sub ^ io_in1_5[0]) ^ io_in2_5[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_22)), (io_avg ? _GEN_0[(io_eew * 128) + 39-:8] : io_in1_4) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 4] | (io_avg ? ((io_sub ^ io_in1_4[0]) & io_in2_4[0]) | (((io_sub ^ io_in1_4[0]) ^ io_in2_4[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_18)), (io_avg ? _GEN_0[(io_eew * 128) + 31-:8] : io_in1_3) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 3] | (io_avg ? ((io_sub ^ io_in1_3[0]) & io_in2_3[0]) | (((io_sub ^ io_in1_3[0]) ^ io_in2_3[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_14)), (io_avg ? _GEN_0[(io_eew * 128) + 23-:8] : io_in1_2) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 2] | (io_avg ? ((io_sub ^ io_in1_2[0]) & io_in2_2[0]) | (((io_sub ^ io_in1_2[0]) ^ io_in2_2[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_10)), (io_avg ? _GEN_0[(io_eew * 128) + 15-:8] : io_in1_1) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 1] | (io_avg ? ((io_sub ^ io_in1_1[0]) & io_in2_1[0]) | (((io_sub ^ io_in1_1[0]) ^ io_in2_1[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_6)), (io_avg ? _GEN_0[(io_eew * 128) + 7-:8] : io_in1_0) ^ _in1_constructed_T_45, _GEN[io_eew * 16] | (io_avg ? ((io_sub ^ io_in1_0[0]) & io_in2_0[0]) | (((io_sub ^ io_in1_0[0]) ^ io_in2_0[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_2))} + {1'h0, (io_avg ? _GEN_1[(io_eew * 128) + 63-:8] : io_in2_7), ~_GEN[(io_eew * 16) + 7] & (io_avg ? ((io_sub ^ io_in1_7[0]) & io_in2_7[0]) | (((io_sub ^ io_in1_7[0]) ^ io_in2_7[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_30)), (io_avg ? _GEN_1[(io_eew * 128) + 55-:8] : io_in2_6), ~_GEN[(io_eew * 16) + 6] & (io_avg ? ((io_sub ^ io_in1_6[0]) & io_in2_6[0]) | (((io_sub ^ io_in1_6[0]) ^ io_in2_6[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_26)), (io_avg ? _GEN_1[(io_eew * 128) + 47-:8] : io_in2_5), ~_GEN[(io_eew * 16) + 5] & (io_avg ? ((io_sub ^ io_in1_5[0]) & io_in2_5[0]) | (((io_sub ^ io_in1_5[0]) ^ io_in2_5[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_22)), (io_avg ? _GEN_1[(io_eew * 128) + 39-:8] : io_in2_4), ~_GEN[(io_eew * 16) + 4] & (io_avg ? ((io_sub ^ io_in1_4[0]) & io_in2_4[0]) | (((io_sub ^ io_in1_4[0]) ^ io_in2_4[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_18)), (io_avg ? _GEN_1[(io_eew * 128) + 31-:8] : io_in2_3), ~_GEN[(io_eew * 16) + 3] & (io_avg ? ((io_sub ^ io_in1_3[0]) & io_in2_3[0]) | (((io_sub ^ io_in1_3[0]) ^ io_in2_3[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_14)), (io_avg ? _GEN_1[(io_eew * 128) + 23-:8] : io_in2_2), ~_GEN[(io_eew * 16) + 2] & (io_avg ? ((io_sub ^ io_in1_2[0]) & io_in2_2[0]) | (((io_sub ^ io_in1_2[0]) ^ io_in2_2[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_10)), (io_avg ? _GEN_1[(io_eew * 128) + 15-:8] : io_in2_1), ~_GEN[(io_eew * 16) + 1] & (io_avg ? ((io_sub ^ io_in1_1[0]) & io_in2_1[0]) | (((io_sub ^ io_in1_1[0]) ^ io_in2_1[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_6)), (io_avg ? _GEN_1[(io_eew * 128) + 7-:8] : io_in2_0), ~_GEN[io_eew * 16] & (io_avg ? ((io_sub ^ io_in1_0[0]) & io_in2_0[0]) | (((io_sub ^ io_in1_0[0]) ^ io_in2_0[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_2))};
	wire [72:0] sum = (((carry_clear & _sum_T) | carry_restore) + {8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_7[1] & round_incrs_sum_7[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_7 : round_incrs_sum_7[0]))) & ~_GEN[(io_eew * 16) + 7], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_6[1] & round_incrs_sum_6[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_6 : round_incrs_sum_6[0]))) & ~_GEN[(io_eew * 16) + 6], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_5[1] & round_incrs_sum_5[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_5 : round_incrs_sum_5[0]))) & ~_GEN[(io_eew * 16) + 5], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_4[1] & round_incrs_sum_4[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_4 : round_incrs_sum_4[0]))) & ~_GEN[(io_eew * 16) + 4], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_3[1] & round_incrs_sum_3[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_3 : round_incrs_sum_3[0]))) & ~_GEN[(io_eew * 16) + 3], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_2[1] & round_incrs_sum_2[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_2 : round_incrs_sum_2[0]))) & ~_GEN[(io_eew * 16) + 2], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_1[1] & round_incrs_sum_1[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_1 : round_incrs_sum_1[0]))) & ~_GEN[(io_eew * 16) + 1], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum[1] & round_incrs_sum[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum : round_incrs_sum[0]))) & ~_GEN[io_eew * 16], 1'h0}) + {8'h00, ~_GEN[(io_eew * 16) + 7] & io_incr_7, 8'h00, ~_GEN[(io_eew * 16) + 6] & io_incr_6, 8'h00, ~_GEN[(io_eew * 16) + 5] & io_incr_5, 8'h00, ~_GEN[(io_eew * 16) + 4] & io_incr_4, 8'h00, ~_GEN[(io_eew * 16) + 3] & io_incr_3, 8'h00, ~_GEN[(io_eew * 16) + 2] & io_incr_2, 8'h00, ~_GEN[(io_eew * 16) + 1] & io_incr_1, 8'h00, ~_GEN[io_eew * 16] & io_incr_0, 1'h0};
	wire _in2_dummy_bits_bit_T_34 = io_sub ^ io_mask_carry[8];
	wire _in2_dummy_bits_bit_T_38 = io_sub ^ io_mask_carry[9];
	wire _in2_dummy_bits_bit_T_42 = io_sub ^ io_mask_carry[10];
	wire _in2_dummy_bits_bit_T_46 = io_sub ^ io_mask_carry[11];
	wire _in2_dummy_bits_bit_T_50 = io_sub ^ io_mask_carry[12];
	wire _in2_dummy_bits_bit_T_54 = io_sub ^ io_mask_carry[13];
	wire _in2_dummy_bits_bit_T_58 = io_sub ^ io_mask_carry[14];
	wire _in2_dummy_bits_bit_T_62 = io_sub ^ io_mask_carry[15];
	wire [1:0] round_incrs_sum_8 = (io_in2_8[1:0] + (io_in1_8[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_9 = (io_in2_9[1:0] + (io_in1_9[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_10 = (io_in2_10[1:0] + (io_in1_10[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_11 = (io_in2_11[1:0] + (io_in1_11[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_12 = (io_in2_12[1:0] + (io_in1_12[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_13 = (io_in2_13[1:0] + (io_in1_13[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_14 = (io_in2_14[1:0] + (io_in1_14[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [1:0] round_incrs_sum_15 = (io_in2_15[1:0] + (io_in1_15[1:0] ^ _round_incrs_sum_T_77)) + _GEN_2;
	wire [72:0] _sum_T_4 = {1'h0, (io_avg ? _GEN_0[(io_eew * 128) + 127-:8] : io_in1_15) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 15] | (io_avg ? ((io_sub ^ io_in1_15[0]) & io_in2_15[0]) | (((io_sub ^ io_in1_15[0]) ^ io_in2_15[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_62)), (io_avg ? _GEN_0[(io_eew * 128) + 119-:8] : io_in1_14) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 14] | (io_avg ? ((io_sub ^ io_in1_14[0]) & io_in2_14[0]) | (((io_sub ^ io_in1_14[0]) ^ io_in2_14[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_58)), (io_avg ? _GEN_0[(io_eew * 128) + 111-:8] : io_in1_13) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 13] | (io_avg ? ((io_sub ^ io_in1_13[0]) & io_in2_13[0]) | (((io_sub ^ io_in1_13[0]) ^ io_in2_13[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_54)), (io_avg ? _GEN_0[(io_eew * 128) + 103-:8] : io_in1_12) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 12] | (io_avg ? ((io_sub ^ io_in1_12[0]) & io_in2_12[0]) | (((io_sub ^ io_in1_12[0]) ^ io_in2_12[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_50)), (io_avg ? _GEN_0[(io_eew * 128) + 95-:8] : io_in1_11) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 11] | (io_avg ? ((io_sub ^ io_in1_11[0]) & io_in2_11[0]) | (((io_sub ^ io_in1_11[0]) ^ io_in2_11[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_46)), (io_avg ? _GEN_0[(io_eew * 128) + 87-:8] : io_in1_10) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 10] | (io_avg ? ((io_sub ^ io_in1_10[0]) & io_in2_10[0]) | (((io_sub ^ io_in1_10[0]) ^ io_in2_10[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_42)), (io_avg ? _GEN_0[(io_eew * 128) + 79-:8] : io_in1_9) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 9] | (io_avg ? ((io_sub ^ io_in1_9[0]) & io_in2_9[0]) | (((io_sub ^ io_in1_9[0]) ^ io_in2_9[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_38)), (io_avg ? _GEN_0[(io_eew * 128) + 71-:8] : io_in1_8) ^ _in1_constructed_T_45, _GEN[(io_eew * 16) + 8] | (io_avg ? ((io_sub ^ io_in1_8[0]) & io_in2_8[0]) | (((io_sub ^ io_in1_8[0]) ^ io_in2_8[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_34))} + {1'h0, (io_avg ? _GEN_1[(io_eew * 128) + 127-:8] : io_in2_15), ~_GEN[(io_eew * 16) + 15] & (io_avg ? ((io_sub ^ io_in1_15[0]) & io_in2_15[0]) | (((io_sub ^ io_in1_15[0]) ^ io_in2_15[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_62)), (io_avg ? _GEN_1[(io_eew * 128) + 119-:8] : io_in2_14), ~_GEN[(io_eew * 16) + 14] & (io_avg ? ((io_sub ^ io_in1_14[0]) & io_in2_14[0]) | (((io_sub ^ io_in1_14[0]) ^ io_in2_14[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_58)), (io_avg ? _GEN_1[(io_eew * 128) + 111-:8] : io_in2_13), ~_GEN[(io_eew * 16) + 13] & (io_avg ? ((io_sub ^ io_in1_13[0]) & io_in2_13[0]) | (((io_sub ^ io_in1_13[0]) ^ io_in2_13[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_54)), (io_avg ? _GEN_1[(io_eew * 128) + 103-:8] : io_in2_12), ~_GEN[(io_eew * 16) + 12] & (io_avg ? ((io_sub ^ io_in1_12[0]) & io_in2_12[0]) | (((io_sub ^ io_in1_12[0]) ^ io_in2_12[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_50)), (io_avg ? _GEN_1[(io_eew * 128) + 95-:8] : io_in2_11), ~_GEN[(io_eew * 16) + 11] & (io_avg ? ((io_sub ^ io_in1_11[0]) & io_in2_11[0]) | (((io_sub ^ io_in1_11[0]) ^ io_in2_11[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_46)), (io_avg ? _GEN_1[(io_eew * 128) + 87-:8] : io_in2_10), ~_GEN[(io_eew * 16) + 10] & (io_avg ? ((io_sub ^ io_in1_10[0]) & io_in2_10[0]) | (((io_sub ^ io_in1_10[0]) ^ io_in2_10[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_42)), (io_avg ? _GEN_1[(io_eew * 128) + 79-:8] : io_in2_9), ~_GEN[(io_eew * 16) + 9] & (io_avg ? ((io_sub ^ io_in1_9[0]) & io_in2_9[0]) | (((io_sub ^ io_in1_9[0]) ^ io_in2_9[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_38)), (io_avg ? _GEN_1[(io_eew * 128) + 71-:8] : io_in2_8), ~_GEN[(io_eew * 16) + 8] & (io_avg ? ((io_sub ^ io_in1_8[0]) & io_in2_8[0]) | (((io_sub ^ io_in1_8[0]) ^ io_in2_8[0]) & io_sub) : (~io_cmask & io_sub) | (io_cmask & _in2_dummy_bits_bit_T_34))};
	wire [72:0] sum_1 = (((carry_clear & _sum_T_4) | carry_restore) + {8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_15[1] & round_incrs_sum_15[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_15 : round_incrs_sum_15[0]))) & ~_GEN[(io_eew * 16) + 15], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_14[1] & round_incrs_sum_14[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_14 : round_incrs_sum_14[0]))) & ~_GEN[(io_eew * 16) + 14], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_13[1] & round_incrs_sum_13[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_13 : round_incrs_sum_13[0]))) & ~_GEN[(io_eew * 16) + 13], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_12[1] & round_incrs_sum_12[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_12 : round_incrs_sum_12[0]))) & ~_GEN[(io_eew * 16) + 12], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_11[1] & round_incrs_sum_11[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_11 : round_incrs_sum_11[0]))) & ~_GEN[(io_eew * 16) + 11], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_10[1] & round_incrs_sum_10[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_10 : round_incrs_sum_10[0]))) & ~_GEN[(io_eew * 16) + 10], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_9[1] & round_incrs_sum_9[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_9 : round_incrs_sum_9[0]))) & ~_GEN[(io_eew * 16) + 9], 8'h00, (io_avg & (&io_rm ? ~round_incrs_sum_8[1] & round_incrs_sum_8[0] : _GEN_3 & (io_rm == 2'h1 ? &round_incrs_sum_8 : round_incrs_sum_8[0]))) & ~_GEN[(io_eew * 16) + 8], 1'h0}) + {8'h00, ~_GEN[(io_eew * 16) + 15] & io_incr_15, 8'h00, ~_GEN[(io_eew * 16) + 14] & io_incr_14, 8'h00, ~_GEN[(io_eew * 16) + 13] & io_incr_13, 8'h00, ~_GEN[(io_eew * 16) + 12] & io_incr_12, 8'h00, ~_GEN[(io_eew * 16) + 11] & io_incr_11, 8'h00, ~_GEN[(io_eew * 16) + 10] & io_incr_10, 8'h00, ~_GEN[(io_eew * 16) + 9] & io_incr_9, 8'h00, ~_GEN[(io_eew * 16) + 8] & io_incr_8, 1'h0};
	assign io_out_0 = sum[8:1];
	assign io_out_1 = sum[17:10];
	assign io_out_2 = sum[26:19];
	assign io_out_3 = sum[35:28];
	assign io_out_4 = sum[44:37];
	assign io_out_5 = sum[53:46];
	assign io_out_6 = sum[62:55];
	assign io_out_7 = sum[71:64];
	assign io_out_8 = sum_1[8:1];
	assign io_out_9 = sum_1[17:10];
	assign io_out_10 = sum_1[26:19];
	assign io_out_11 = sum_1[35:28];
	assign io_out_12 = sum_1[44:37];
	assign io_out_13 = sum_1[53:46];
	assign io_out_14 = sum_1[62:55];
	assign io_out_15 = sum_1[71:64];
	assign io_carry_0 = sum[9];
	assign io_carry_1 = sum[18];
	assign io_carry_2 = sum[27];
	assign io_carry_3 = sum[36];
	assign io_carry_4 = sum[45];
	assign io_carry_5 = sum[54];
	assign io_carry_6 = sum[63];
	assign io_carry_7 = sum[72];
	assign io_carry_8 = sum_1[9];
	assign io_carry_9 = sum_1[18];
	assign io_carry_10 = sum_1[27];
	assign io_carry_11 = sum_1[36];
	assign io_carry_12 = sum_1[45];
	assign io_carry_13 = sum_1[54];
	assign io_carry_14 = sum_1[63];
	assign io_carry_15 = sum_1[72];
endmodule
module Arbiter12_ScalarWrite (
	io_in_3_ready,
	io_in_3_valid,
	io_in_3_bits_data,
	io_in_3_bits_fp,
	io_in_3_bits_size,
	io_in_3_bits_rd,
	io_out_ready,
	io_out_valid,
	io_out_bits_data,
	io_out_bits_fp,
	io_out_bits_size,
	io_out_bits_rd
);
	output wire io_in_3_ready;
	input io_in_3_valid;
	input [63:0] io_in_3_bits_data;
	input io_in_3_bits_fp;
	input [1:0] io_in_3_bits_size;
	input [4:0] io_in_3_bits_rd;
	input io_out_ready;
	output wire io_out_valid;
	output wire [63:0] io_out_bits_data;
	output wire io_out_bits_fp;
	output wire [1:0] io_out_bits_size;
	output wire [4:0] io_out_bits_rd;
	assign io_in_3_ready = io_out_ready;
	assign io_out_valid = io_in_3_valid;
	assign io_out_bits_data = (io_in_3_valid ? io_in_3_bits_data : 64'h0000000000000000);
	assign io_out_bits_fp = io_in_3_valid & io_in_3_bits_fp;
	assign io_out_bits_size = (io_in_3_valid ? io_in_3_bits_size : 2'h0);
	assign io_out_bits_rd = (io_in_3_valid ? io_in_3_bits_rd : 5'h00);
endmodule
module Arbiter1_ScalarWrite (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_data,
	io_in_0_bits_fp,
	io_in_0_bits_size,
	io_in_0_bits_rd,
	io_out_ready,
	io_out_valid,
	io_out_bits_data,
	io_out_bits_fp,
	io_out_bits_size,
	io_out_bits_rd
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [63:0] io_in_0_bits_data;
	input io_in_0_bits_fp;
	input [1:0] io_in_0_bits_size;
	input [4:0] io_in_0_bits_rd;
	input io_out_ready;
	output wire io_out_valid;
	output wire [63:0] io_out_bits_data;
	output wire io_out_bits_fp;
	output wire [1:0] io_out_bits_size;
	output wire [4:0] io_out_bits_rd;
	assign io_in_0_ready = io_out_ready;
	assign io_out_valid = io_in_0_valid;
	assign io_out_bits_data = io_in_0_bits_data;
	assign io_out_bits_fp = io_in_0_bits_fp;
	assign io_out_bits_size = io_in_0_bits_size;
	assign io_out_bits_rd = io_in_0_bits_rd;
endmodule
module Arbiter2_VectorWrite (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_eg,
	io_in_0_bits_data,
	io_in_0_bits_mask,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_eg,
	io_in_1_bits_data,
	io_in_1_bits_mask,
	io_out_ready,
	io_out_valid,
	io_out_bits_eg,
	io_out_bits_data,
	io_out_bits_mask
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	input [127:0] io_in_0_bits_data;
	input [127:0] io_in_0_bits_mask;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [5:0] io_in_1_bits_eg;
	input [127:0] io_in_1_bits_data;
	input [127:0] io_in_1_bits_mask;
	input io_out_ready;
	output wire io_out_valid;
	output wire [5:0] io_out_bits_eg;
	output wire [127:0] io_out_bits_data;
	output wire [127:0] io_out_bits_mask;
	assign io_in_0_ready = io_out_ready;
	assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
	assign io_out_valid = io_in_0_valid | io_in_1_valid;
	assign io_out_bits_eg = (io_in_0_valid ? io_in_0_bits_eg : io_in_1_bits_eg);
	assign io_out_bits_data = (io_in_0_valid ? io_in_0_bits_data : io_in_1_bits_data);
	assign io_out_bits_mask = (io_in_0_valid ? io_in_0_bits_mask : io_in_1_bits_mask);
endmodule
module Arbiter3_VectorWrite (
	io_in_0_valid,
	io_in_0_bits_eg,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_eg,
	io_in_1_bits_data,
	io_in_1_bits_mask,
	io_in_2_ready,
	io_in_2_valid,
	io_in_2_bits_eg,
	io_in_2_bits_data,
	io_in_2_bits_mask,
	io_out_ready,
	io_out_valid,
	io_out_bits_eg,
	io_out_bits_data,
	io_out_bits_mask
);
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [5:0] io_in_1_bits_eg;
	input [127:0] io_in_1_bits_data;
	input [127:0] io_in_1_bits_mask;
	output wire io_in_2_ready;
	input io_in_2_valid;
	input [5:0] io_in_2_bits_eg;
	input [127:0] io_in_2_bits_data;
	input [127:0] io_in_2_bits_mask;
	input io_out_ready;
	output wire io_out_valid;
	output wire [5:0] io_out_bits_eg;
	output wire [127:0] io_out_bits_data;
	output wire [127:0] io_out_bits_mask;
	wire _io_out_valid_T = io_in_0_valid | io_in_1_valid;
	assign io_in_1_ready = ~io_in_0_valid & io_out_ready;
	assign io_in_2_ready = ~_io_out_valid_T & io_out_ready;
	assign io_out_valid = _io_out_valid_T | io_in_2_valid;
	assign io_out_bits_eg = (io_in_0_valid ? io_in_0_bits_eg : (io_in_1_valid ? io_in_1_bits_eg : io_in_2_bits_eg));
	assign io_out_bits_data = (io_in_0_valid ? 128'h00000000000000000000000000000000 : (io_in_1_valid ? io_in_1_bits_data : io_in_2_bits_data));
	assign io_out_bits_mask = (io_in_0_valid ? 128'hffffffffffffffffffffffffffffffff : (io_in_1_valid ? io_in_1_bits_mask : io_in_2_bits_mask));
endmodule
module BitmanipPipe (
	clock,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_sew,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rs2,
	io_pipe_0_bits_rvs2_data,
	io_pipe_1_valid,
	io_pipe_1_bits_wvd_eg,
	io_pipe_1_bits_wmask
);
	input clock;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [1:0] io_pipe_0_bits_sew;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rs2;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input io_pipe_1_valid;
	input [5:0] io_pipe_1_bits_wvd_eg;
	input [15:0] io_pipe_1_bits_wmask;
	reg [127:0] pipe_out_pipe_b;
	wire [18:0] _GEN = {io_pipe_0_bits_rvs2_data[5:4], io_pipe_0_bits_rvs2_data[7:6], io_pipe_0_bits_rvs2_data[9:8], io_pipe_0_bits_rvs2_data[11:10], io_pipe_0_bits_rvs2_data[13:12], io_pipe_0_bits_rvs2_data[15:14], io_pipe_0_bits_rvs2_data[17:16], io_pipe_0_bits_rvs2_data[19:18], io_pipe_0_bits_rvs2_data[21:20], io_pipe_0_bits_rvs2_data[23]} & 19'h55555;
	wire [3:0] _GEN_0 = {io_pipe_0_bits_rvs2_data[7:6], io_pipe_0_bits_rvs2_data[9:8]} & 4'h5;
	wire [3:0] _GEN_1 = {io_pipe_0_bits_rvs2_data[23:22], io_pipe_0_bits_rvs2_data[25:24]} & 4'h5;
	wire [18:0] _GEN_2 = {io_pipe_0_bits_rvs2_data[37:36], io_pipe_0_bits_rvs2_data[39:38], io_pipe_0_bits_rvs2_data[41:40], io_pipe_0_bits_rvs2_data[43:42], io_pipe_0_bits_rvs2_data[45:44], io_pipe_0_bits_rvs2_data[47:46], io_pipe_0_bits_rvs2_data[49:48], io_pipe_0_bits_rvs2_data[51:50], io_pipe_0_bits_rvs2_data[53:52], io_pipe_0_bits_rvs2_data[55]} & 19'h55555;
	wire [3:0] _GEN_3 = {io_pipe_0_bits_rvs2_data[39:38], io_pipe_0_bits_rvs2_data[41:40]} & 4'h5;
	wire [3:0] _GEN_4 = {io_pipe_0_bits_rvs2_data[55:54], io_pipe_0_bits_rvs2_data[57:56]} & 4'h5;
	wire [18:0] _GEN_5 = {io_pipe_0_bits_rvs2_data[69:68], io_pipe_0_bits_rvs2_data[71:70], io_pipe_0_bits_rvs2_data[73:72], io_pipe_0_bits_rvs2_data[75:74], io_pipe_0_bits_rvs2_data[77:76], io_pipe_0_bits_rvs2_data[79:78], io_pipe_0_bits_rvs2_data[81:80], io_pipe_0_bits_rvs2_data[83:82], io_pipe_0_bits_rvs2_data[85:84], io_pipe_0_bits_rvs2_data[87]} & 19'h55555;
	wire [3:0] _GEN_6 = {io_pipe_0_bits_rvs2_data[71:70], io_pipe_0_bits_rvs2_data[73:72]} & 4'h5;
	wire [3:0] _GEN_7 = {io_pipe_0_bits_rvs2_data[87:86], io_pipe_0_bits_rvs2_data[89:88]} & 4'h5;
	wire [18:0] _GEN_8 = {io_pipe_0_bits_rvs2_data[101:100], io_pipe_0_bits_rvs2_data[103:102], io_pipe_0_bits_rvs2_data[105:104], io_pipe_0_bits_rvs2_data[107:106], io_pipe_0_bits_rvs2_data[109:108], io_pipe_0_bits_rvs2_data[111:110], io_pipe_0_bits_rvs2_data[113:112], io_pipe_0_bits_rvs2_data[115:114], io_pipe_0_bits_rvs2_data[117:116], io_pipe_0_bits_rvs2_data[119]} & 19'h55555;
	wire [3:0] _GEN_9 = {io_pipe_0_bits_rvs2_data[103:102], io_pipe_0_bits_rvs2_data[105:104]} & 4'h5;
	wire [3:0] _GEN_10 = {io_pipe_0_bits_rvs2_data[119:118], io_pipe_0_bits_rvs2_data[121:120]} & 4'h5;
	wire [37:0] _GEN_11 = {io_pipe_0_bits_rvs2_data[11:8], io_pipe_0_bits_rvs2_data[15:12], io_pipe_0_bits_rvs2_data[19:16], io_pipe_0_bits_rvs2_data[23:20], io_pipe_0_bits_rvs2_data[27:24], io_pipe_0_bits_rvs2_data[31:28], io_pipe_0_bits_rvs2_data[35:32], io_pipe_0_bits_rvs2_data[39:36], io_pipe_0_bits_rvs2_data[43:40], io_pipe_0_bits_rvs2_data[47:46]} & 38'h3333333333;
	wire [7:0] _GEN_12 = _GEN_11[37:30] | ({io_pipe_0_bits_rvs2_data[15:12], io_pipe_0_bits_rvs2_data[19:16]} & 8'h33);
	wire [1:0] _GEN_13 = _GEN_11[27:26] | io_pipe_0_bits_rvs2_data[21:20];
	wire [7:0] _GEN_14 = _GEN_11[21:14] | ({io_pipe_0_bits_rvs2_data[31:28], io_pipe_0_bits_rvs2_data[35:32]} & 8'h33);
	wire [1:0] _GEN_15 = _GEN_11[11:10] | io_pipe_0_bits_rvs2_data[37:36];
	wire [7:0] _GEN_16 = {_GEN_11[5:0], 2'h0} | ({io_pipe_0_bits_rvs2_data[47:44], io_pipe_0_bits_rvs2_data[51:48]} & 8'h33);
	wire [50:0] _GEN_17 = {io_pipe_0_bits_rvs2_data[5:4], io_pipe_0_bits_rvs2_data[7:6], io_pipe_0_bits_rvs2_data[9:8], _GEN_12, io_pipe_0_bits_rvs2_data[19:18], _GEN_13, io_pipe_0_bits_rvs2_data[23:22], io_pipe_0_bits_rvs2_data[25:24], _GEN_14, io_pipe_0_bits_rvs2_data[35:34], _GEN_15, io_pipe_0_bits_rvs2_data[39:38], io_pipe_0_bits_rvs2_data[41:40], _GEN_16, io_pipe_0_bits_rvs2_data[51:50], io_pipe_0_bits_rvs2_data[53:52], io_pipe_0_bits_rvs2_data[55]} & 51'h5555555555555;
	wire [37:0] _GEN_18 = {io_pipe_0_bits_rvs2_data[75:72], io_pipe_0_bits_rvs2_data[79:76], io_pipe_0_bits_rvs2_data[83:80], io_pipe_0_bits_rvs2_data[87:84], io_pipe_0_bits_rvs2_data[91:88], io_pipe_0_bits_rvs2_data[95:92], io_pipe_0_bits_rvs2_data[99:96], io_pipe_0_bits_rvs2_data[103:100], io_pipe_0_bits_rvs2_data[107:104], io_pipe_0_bits_rvs2_data[111:110]} & 38'h3333333333;
	wire [7:0] _GEN_19 = _GEN_18[37:30] | ({io_pipe_0_bits_rvs2_data[79:76], io_pipe_0_bits_rvs2_data[83:80]} & 8'h33);
	wire [1:0] _GEN_20 = _GEN_18[27:26] | io_pipe_0_bits_rvs2_data[85:84];
	wire [7:0] _GEN_21 = _GEN_18[21:14] | ({io_pipe_0_bits_rvs2_data[95:92], io_pipe_0_bits_rvs2_data[99:96]} & 8'h33);
	wire [1:0] _GEN_22 = _GEN_18[11:10] | io_pipe_0_bits_rvs2_data[101:100];
	wire [7:0] _GEN_23 = {_GEN_18[5:0], 2'h0} | ({io_pipe_0_bits_rvs2_data[111:108], io_pipe_0_bits_rvs2_data[115:112]} & 8'h33);
	wire [50:0] _GEN_24 = {io_pipe_0_bits_rvs2_data[69:68], io_pipe_0_bits_rvs2_data[71:70], io_pipe_0_bits_rvs2_data[73:72], _GEN_19, io_pipe_0_bits_rvs2_data[83:82], _GEN_20, io_pipe_0_bits_rvs2_data[87:86], io_pipe_0_bits_rvs2_data[89:88], _GEN_21, io_pipe_0_bits_rvs2_data[99:98], _GEN_22, io_pipe_0_bits_rvs2_data[103:102], io_pipe_0_bits_rvs2_data[105:104], _GEN_23, io_pipe_0_bits_rvs2_data[115:114], io_pipe_0_bits_rvs2_data[117:116], io_pipe_0_bits_rvs2_data[119]} & 51'h5555555555555;
	wire [511:0] _GEN_25 = {io_pipe_0_bits_rvs2_data[64], io_pipe_0_bits_rvs2_data[65], io_pipe_0_bits_rvs2_data[66], io_pipe_0_bits_rvs2_data[67], io_pipe_0_bits_rvs2_data[68], _GEN_24[50:47] | _GEN_6, _GEN_24[46:39] | (_GEN_19 & 8'h55), _GEN_19[1], _GEN_24[37] | io_pipe_0_bits_rvs2_data[82], {io_pipe_0_bits_rvs2_data[83], 1'h0} | (_GEN_20 & 2'h1), _GEN_24[34:31] | _GEN_7, _GEN_24[30:23] | (_GEN_21 & 8'h55), _GEN_21[1], _GEN_24[21] | io_pipe_0_bits_rvs2_data[98], {io_pipe_0_bits_rvs2_data[99], 1'h0} | (_GEN_22 & 2'h1), _GEN_24[18:15] | _GEN_9, _GEN_24[14:7] | (_GEN_23 & 8'h55), _GEN_23[1], _GEN_24[5] | io_pipe_0_bits_rvs2_data[114], io_pipe_0_bits_rvs2_data[115], io_pipe_0_bits_rvs2_data[116], {_GEN_24[2:0], 1'h0} | _GEN_10, io_pipe_0_bits_rvs2_data[121], io_pipe_0_bits_rvs2_data[122], io_pipe_0_bits_rvs2_data[123], io_pipe_0_bits_rvs2_data[124], io_pipe_0_bits_rvs2_data[125], io_pipe_0_bits_rvs2_data[126], io_pipe_0_bits_rvs2_data[127], io_pipe_0_bits_rvs2_data[0], io_pipe_0_bits_rvs2_data[1], io_pipe_0_bits_rvs2_data[2], io_pipe_0_bits_rvs2_data[3], io_pipe_0_bits_rvs2_data[4], _GEN_17[50:47] | _GEN_0, _GEN_17[46:39] | (_GEN_12 & 8'h55), _GEN_12[1], _GEN_17[37] | io_pipe_0_bits_rvs2_data[18], {io_pipe_0_bits_rvs2_data[19], 1'h0} | (_GEN_13 & 2'h1), _GEN_17[34:31] | _GEN_1, _GEN_17[30:23] | (_GEN_14 & 8'h55), _GEN_14[1], _GEN_17[21] | io_pipe_0_bits_rvs2_data[34], {io_pipe_0_bits_rvs2_data[35], 1'h0} | (_GEN_15 & 2'h1), _GEN_17[18:15] | _GEN_3, _GEN_17[14:7] | (_GEN_16 & 8'h55), _GEN_16[1], _GEN_17[5] | io_pipe_0_bits_rvs2_data[50], io_pipe_0_bits_rvs2_data[51], io_pipe_0_bits_rvs2_data[52], {_GEN_17[2:0], 1'h0} | _GEN_4, io_pipe_0_bits_rvs2_data[57], io_pipe_0_bits_rvs2_data[58], io_pipe_0_bits_rvs2_data[59], io_pipe_0_bits_rvs2_data[60], io_pipe_0_bits_rvs2_data[61], io_pipe_0_bits_rvs2_data[62], io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[96], io_pipe_0_bits_rvs2_data[97], io_pipe_0_bits_rvs2_data[98], io_pipe_0_bits_rvs2_data[99], io_pipe_0_bits_rvs2_data[100], _GEN_8[18:15] | _GEN_9, io_pipe_0_bits_rvs2_data[105], _GEN_8[13] | io_pipe_0_bits_rvs2_data[106], io_pipe_0_bits_rvs2_data[107], io_pipe_0_bits_rvs2_data[108], _GEN_8[10:7] | ({io_pipe_0_bits_rvs2_data[111:110], io_pipe_0_bits_rvs2_data[113:112]} & 4'h5), io_pipe_0_bits_rvs2_data[113], _GEN_8[5] | io_pipe_0_bits_rvs2_data[114], io_pipe_0_bits_rvs2_data[115], io_pipe_0_bits_rvs2_data[116], {_GEN_8[2:0], 1'h0} | _GEN_10, io_pipe_0_bits_rvs2_data[121], io_pipe_0_bits_rvs2_data[122], io_pipe_0_bits_rvs2_data[123], io_pipe_0_bits_rvs2_data[124], io_pipe_0_bits_rvs2_data[125], io_pipe_0_bits_rvs2_data[126], io_pipe_0_bits_rvs2_data[127], io_pipe_0_bits_rvs2_data[64], io_pipe_0_bits_rvs2_data[65], io_pipe_0_bits_rvs2_data[66], io_pipe_0_bits_rvs2_data[67], io_pipe_0_bits_rvs2_data[68], _GEN_5[18:15] | _GEN_6, io_pipe_0_bits_rvs2_data[73], _GEN_5[13] | io_pipe_0_bits_rvs2_data[74], io_pipe_0_bits_rvs2_data[75], io_pipe_0_bits_rvs2_data[76], _GEN_5[10:7] | ({io_pipe_0_bits_rvs2_data[79:78], io_pipe_0_bits_rvs2_data[81:80]} & 4'h5), io_pipe_0_bits_rvs2_data[81], _GEN_5[5] | io_pipe_0_bits_rvs2_data[82], io_pipe_0_bits_rvs2_data[83], io_pipe_0_bits_rvs2_data[84], {_GEN_5[2:0], 1'h0} | _GEN_7, io_pipe_0_bits_rvs2_data[89], io_pipe_0_bits_rvs2_data[90], io_pipe_0_bits_rvs2_data[91], io_pipe_0_bits_rvs2_data[92], io_pipe_0_bits_rvs2_data[93], io_pipe_0_bits_rvs2_data[94], io_pipe_0_bits_rvs2_data[95], io_pipe_0_bits_rvs2_data[32], io_pipe_0_bits_rvs2_data[33], io_pipe_0_bits_rvs2_data[34], io_pipe_0_bits_rvs2_data[35], io_pipe_0_bits_rvs2_data[36], _GEN_2[18:15] | _GEN_3, io_pipe_0_bits_rvs2_data[41], _GEN_2[13] | io_pipe_0_bits_rvs2_data[42], io_pipe_0_bits_rvs2_data[43], io_pipe_0_bits_rvs2_data[44], _GEN_2[10:7] | ({io_pipe_0_bits_rvs2_data[47:46], io_pipe_0_bits_rvs2_data[49:48]} & 4'h5), io_pipe_0_bits_rvs2_data[49], _GEN_2[5] | io_pipe_0_bits_rvs2_data[50], io_pipe_0_bits_rvs2_data[51], io_pipe_0_bits_rvs2_data[52], {_GEN_2[2:0], 1'h0} | _GEN_4, io_pipe_0_bits_rvs2_data[57], io_pipe_0_bits_rvs2_data[58], io_pipe_0_bits_rvs2_data[59], io_pipe_0_bits_rvs2_data[60], io_pipe_0_bits_rvs2_data[61], io_pipe_0_bits_rvs2_data[62], io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[0], io_pipe_0_bits_rvs2_data[1], io_pipe_0_bits_rvs2_data[2], io_pipe_0_bits_rvs2_data[3], io_pipe_0_bits_rvs2_data[4], _GEN[18:15] | _GEN_0, io_pipe_0_bits_rvs2_data[9], _GEN[13] | io_pipe_0_bits_rvs2_data[10], io_pipe_0_bits_rvs2_data[11], io_pipe_0_bits_rvs2_data[12], _GEN[10:7] | ({io_pipe_0_bits_rvs2_data[15:14], io_pipe_0_bits_rvs2_data[17:16]} & 4'h5), io_pipe_0_bits_rvs2_data[17], _GEN[5] | io_pipe_0_bits_rvs2_data[18], io_pipe_0_bits_rvs2_data[19], io_pipe_0_bits_rvs2_data[20], {_GEN[2:0], 1'h0} | _GEN_1, io_pipe_0_bits_rvs2_data[25], io_pipe_0_bits_rvs2_data[26], io_pipe_0_bits_rvs2_data[27], io_pipe_0_bits_rvs2_data[28], io_pipe_0_bits_rvs2_data[29], io_pipe_0_bits_rvs2_data[30], io_pipe_0_bits_rvs2_data[31], io_pipe_0_bits_rvs2_data[112], io_pipe_0_bits_rvs2_data[113], io_pipe_0_bits_rvs2_data[114], io_pipe_0_bits_rvs2_data[115], io_pipe_0_bits_rvs2_data[116], io_pipe_0_bits_rvs2_data[117], io_pipe_0_bits_rvs2_data[118], io_pipe_0_bits_rvs2_data[119], io_pipe_0_bits_rvs2_data[120], io_pipe_0_bits_rvs2_data[121], io_pipe_0_bits_rvs2_data[122], io_pipe_0_bits_rvs2_data[123], io_pipe_0_bits_rvs2_data[124], io_pipe_0_bits_rvs2_data[125], io_pipe_0_bits_rvs2_data[126], io_pipe_0_bits_rvs2_data[127], io_pipe_0_bits_rvs2_data[96], io_pipe_0_bits_rvs2_data[97], io_pipe_0_bits_rvs2_data[98], io_pipe_0_bits_rvs2_data[99], io_pipe_0_bits_rvs2_data[100], io_pipe_0_bits_rvs2_data[101], io_pipe_0_bits_rvs2_data[102], io_pipe_0_bits_rvs2_data[103], io_pipe_0_bits_rvs2_data[104], io_pipe_0_bits_rvs2_data[105], io_pipe_0_bits_rvs2_data[106], io_pipe_0_bits_rvs2_data[107], io_pipe_0_bits_rvs2_data[108], io_pipe_0_bits_rvs2_data[109], io_pipe_0_bits_rvs2_data[110], io_pipe_0_bits_rvs2_data[111], io_pipe_0_bits_rvs2_data[80], io_pipe_0_bits_rvs2_data[81], io_pipe_0_bits_rvs2_data[82], io_pipe_0_bits_rvs2_data[83], io_pipe_0_bits_rvs2_data[84], io_pipe_0_bits_rvs2_data[85], io_pipe_0_bits_rvs2_data[86], io_pipe_0_bits_rvs2_data[87], io_pipe_0_bits_rvs2_data[88], io_pipe_0_bits_rvs2_data[89], io_pipe_0_bits_rvs2_data[90], io_pipe_0_bits_rvs2_data[91], io_pipe_0_bits_rvs2_data[92], io_pipe_0_bits_rvs2_data[93], io_pipe_0_bits_rvs2_data[94], io_pipe_0_bits_rvs2_data[95], io_pipe_0_bits_rvs2_data[64], io_pipe_0_bits_rvs2_data[65], io_pipe_0_bits_rvs2_data[66], io_pipe_0_bits_rvs2_data[67], io_pipe_0_bits_rvs2_data[68], io_pipe_0_bits_rvs2_data[69], io_pipe_0_bits_rvs2_data[70], io_pipe_0_bits_rvs2_data[71], io_pipe_0_bits_rvs2_data[72], io_pipe_0_bits_rvs2_data[73], io_pipe_0_bits_rvs2_data[74], io_pipe_0_bits_rvs2_data[75], io_pipe_0_bits_rvs2_data[76], io_pipe_0_bits_rvs2_data[77], io_pipe_0_bits_rvs2_data[78], io_pipe_0_bits_rvs2_data[79], io_pipe_0_bits_rvs2_data[48], io_pipe_0_bits_rvs2_data[49], io_pipe_0_bits_rvs2_data[50], io_pipe_0_bits_rvs2_data[51], io_pipe_0_bits_rvs2_data[52], io_pipe_0_bits_rvs2_data[53], io_pipe_0_bits_rvs2_data[54], io_pipe_0_bits_rvs2_data[55], io_pipe_0_bits_rvs2_data[56], io_pipe_0_bits_rvs2_data[57], io_pipe_0_bits_rvs2_data[58], io_pipe_0_bits_rvs2_data[59], io_pipe_0_bits_rvs2_data[60], io_pipe_0_bits_rvs2_data[61], io_pipe_0_bits_rvs2_data[62], io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[32], io_pipe_0_bits_rvs2_data[33], io_pipe_0_bits_rvs2_data[34], io_pipe_0_bits_rvs2_data[35], io_pipe_0_bits_rvs2_data[36], io_pipe_0_bits_rvs2_data[37], io_pipe_0_bits_rvs2_data[38], io_pipe_0_bits_rvs2_data[39], io_pipe_0_bits_rvs2_data[40], io_pipe_0_bits_rvs2_data[41], io_pipe_0_bits_rvs2_data[42], io_pipe_0_bits_rvs2_data[43], io_pipe_0_bits_rvs2_data[44], io_pipe_0_bits_rvs2_data[45], io_pipe_0_bits_rvs2_data[46], io_pipe_0_bits_rvs2_data[47], io_pipe_0_bits_rvs2_data[16], io_pipe_0_bits_rvs2_data[17], io_pipe_0_bits_rvs2_data[18], io_pipe_0_bits_rvs2_data[19], io_pipe_0_bits_rvs2_data[20], io_pipe_0_bits_rvs2_data[21], io_pipe_0_bits_rvs2_data[22], io_pipe_0_bits_rvs2_data[23], io_pipe_0_bits_rvs2_data[24], io_pipe_0_bits_rvs2_data[25], io_pipe_0_bits_rvs2_data[26], io_pipe_0_bits_rvs2_data[27], io_pipe_0_bits_rvs2_data[28], io_pipe_0_bits_rvs2_data[29], io_pipe_0_bits_rvs2_data[30], io_pipe_0_bits_rvs2_data[31], io_pipe_0_bits_rvs2_data[0], io_pipe_0_bits_rvs2_data[1], io_pipe_0_bits_rvs2_data[2], io_pipe_0_bits_rvs2_data[3], io_pipe_0_bits_rvs2_data[4], io_pipe_0_bits_rvs2_data[5], io_pipe_0_bits_rvs2_data[6], io_pipe_0_bits_rvs2_data[7], io_pipe_0_bits_rvs2_data[8], io_pipe_0_bits_rvs2_data[9], io_pipe_0_bits_rvs2_data[10], io_pipe_0_bits_rvs2_data[11], io_pipe_0_bits_rvs2_data[12], io_pipe_0_bits_rvs2_data[13], io_pipe_0_bits_rvs2_data[14], io_pipe_0_bits_rvs2_data[15], io_pipe_0_bits_rvs2_data[120], io_pipe_0_bits_rvs2_data[121], io_pipe_0_bits_rvs2_data[122], io_pipe_0_bits_rvs2_data[123], io_pipe_0_bits_rvs2_data[124], io_pipe_0_bits_rvs2_data[125], io_pipe_0_bits_rvs2_data[126], io_pipe_0_bits_rvs2_data[127], io_pipe_0_bits_rvs2_data[112], io_pipe_0_bits_rvs2_data[113], io_pipe_0_bits_rvs2_data[114], io_pipe_0_bits_rvs2_data[115], io_pipe_0_bits_rvs2_data[116], io_pipe_0_bits_rvs2_data[117], io_pipe_0_bits_rvs2_data[118], io_pipe_0_bits_rvs2_data[119], io_pipe_0_bits_rvs2_data[104], io_pipe_0_bits_rvs2_data[105], io_pipe_0_bits_rvs2_data[106], io_pipe_0_bits_rvs2_data[107], io_pipe_0_bits_rvs2_data[108], io_pipe_0_bits_rvs2_data[109], io_pipe_0_bits_rvs2_data[110], io_pipe_0_bits_rvs2_data[111], io_pipe_0_bits_rvs2_data[96], io_pipe_0_bits_rvs2_data[97], io_pipe_0_bits_rvs2_data[98], io_pipe_0_bits_rvs2_data[99], io_pipe_0_bits_rvs2_data[100], io_pipe_0_bits_rvs2_data[101], io_pipe_0_bits_rvs2_data[102], io_pipe_0_bits_rvs2_data[103], io_pipe_0_bits_rvs2_data[88], io_pipe_0_bits_rvs2_data[89], io_pipe_0_bits_rvs2_data[90], io_pipe_0_bits_rvs2_data[91], io_pipe_0_bits_rvs2_data[92], io_pipe_0_bits_rvs2_data[93], io_pipe_0_bits_rvs2_data[94], io_pipe_0_bits_rvs2_data[95], io_pipe_0_bits_rvs2_data[80], io_pipe_0_bits_rvs2_data[81], io_pipe_0_bits_rvs2_data[82], io_pipe_0_bits_rvs2_data[83], io_pipe_0_bits_rvs2_data[84], io_pipe_0_bits_rvs2_data[85], io_pipe_0_bits_rvs2_data[86], io_pipe_0_bits_rvs2_data[87], io_pipe_0_bits_rvs2_data[72], io_pipe_0_bits_rvs2_data[73], io_pipe_0_bits_rvs2_data[74], io_pipe_0_bits_rvs2_data[75], io_pipe_0_bits_rvs2_data[76], io_pipe_0_bits_rvs2_data[77], io_pipe_0_bits_rvs2_data[78], io_pipe_0_bits_rvs2_data[79], io_pipe_0_bits_rvs2_data[64], io_pipe_0_bits_rvs2_data[65], io_pipe_0_bits_rvs2_data[66], io_pipe_0_bits_rvs2_data[67], io_pipe_0_bits_rvs2_data[68], io_pipe_0_bits_rvs2_data[69], io_pipe_0_bits_rvs2_data[70], io_pipe_0_bits_rvs2_data[71], io_pipe_0_bits_rvs2_data[56], io_pipe_0_bits_rvs2_data[57], io_pipe_0_bits_rvs2_data[58], io_pipe_0_bits_rvs2_data[59], io_pipe_0_bits_rvs2_data[60], io_pipe_0_bits_rvs2_data[61], io_pipe_0_bits_rvs2_data[62], io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[48], io_pipe_0_bits_rvs2_data[49], io_pipe_0_bits_rvs2_data[50], io_pipe_0_bits_rvs2_data[51], io_pipe_0_bits_rvs2_data[52], io_pipe_0_bits_rvs2_data[53], io_pipe_0_bits_rvs2_data[54], io_pipe_0_bits_rvs2_data[55], io_pipe_0_bits_rvs2_data[40], io_pipe_0_bits_rvs2_data[41], io_pipe_0_bits_rvs2_data[42], io_pipe_0_bits_rvs2_data[43], io_pipe_0_bits_rvs2_data[44], io_pipe_0_bits_rvs2_data[45], io_pipe_0_bits_rvs2_data[46], io_pipe_0_bits_rvs2_data[47], io_pipe_0_bits_rvs2_data[32], io_pipe_0_bits_rvs2_data[33], io_pipe_0_bits_rvs2_data[34], io_pipe_0_bits_rvs2_data[35], io_pipe_0_bits_rvs2_data[36], io_pipe_0_bits_rvs2_data[37], io_pipe_0_bits_rvs2_data[38], io_pipe_0_bits_rvs2_data[39], io_pipe_0_bits_rvs2_data[24], io_pipe_0_bits_rvs2_data[25], io_pipe_0_bits_rvs2_data[26], io_pipe_0_bits_rvs2_data[27], io_pipe_0_bits_rvs2_data[28], io_pipe_0_bits_rvs2_data[29], io_pipe_0_bits_rvs2_data[30], io_pipe_0_bits_rvs2_data[31], io_pipe_0_bits_rvs2_data[16], io_pipe_0_bits_rvs2_data[17], io_pipe_0_bits_rvs2_data[18], io_pipe_0_bits_rvs2_data[19], io_pipe_0_bits_rvs2_data[20], io_pipe_0_bits_rvs2_data[21], io_pipe_0_bits_rvs2_data[22], io_pipe_0_bits_rvs2_data[23], io_pipe_0_bits_rvs2_data[8], io_pipe_0_bits_rvs2_data[9], io_pipe_0_bits_rvs2_data[10], io_pipe_0_bits_rvs2_data[11], io_pipe_0_bits_rvs2_data[12], io_pipe_0_bits_rvs2_data[13], io_pipe_0_bits_rvs2_data[14], io_pipe_0_bits_rvs2_data[15], io_pipe_0_bits_rvs2_data[0], io_pipe_0_bits_rvs2_data[1], io_pipe_0_bits_rvs2_data[2], io_pipe_0_bits_rvs2_data[3], io_pipe_0_bits_rvs2_data[4], io_pipe_0_bits_rvs2_data[5], io_pipe_0_bits_rvs2_data[6], io_pipe_0_bits_rvs2_data[7]};
	wire [7:0] tz_in_0 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[7:0] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 7-:8]);
	wire [7:0] tz_in_1 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[15:8] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 15-:8]);
	wire [7:0] tz_in_2 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[23:16] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 23-:8]);
	wire [7:0] tz_in_3 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[31:24] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 31-:8]);
	wire [7:0] tz_in_4 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[39:32] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 39-:8]);
	wire [7:0] tz_in_5 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[47:40] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 47-:8]);
	wire [7:0] tz_in_6 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[55:48] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 55-:8]);
	wire [7:0] tz_in_7 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[63:56] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 63-:8]);
	wire [7:0] tz_in_8 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[71:64] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 71-:8]);
	wire [7:0] tz_in_9 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[79:72] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 79-:8]);
	wire [7:0] tz_in_10 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[87:80] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 87-:8]);
	wire [7:0] tz_in_11 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[95:88] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 95-:8]);
	wire [7:0] tz_in_12 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[103:96] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 103-:8]);
	wire [7:0] tz_in_13 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[111:104] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 111-:8]);
	wire [7:0] tz_in_14 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[119:112] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 119-:8]);
	wire [7:0] tz_in_15 = (io_pipe_0_bits_rs1[0] ? io_pipe_0_bits_rvs2_data[127:120] : _GEN_25[(io_pipe_0_bits_vd_eew * 128) + 127-:8]);
	wire tz_8b_0_1 = tz_in_0 == 8'h00;
	wire [7:0] _tz_8b_T_19 = (tz_in_0[0] ? 8'h01 : (tz_in_0[1] ? 8'h02 : (tz_in_0[2] ? 8'h04 : (tz_in_0[3] ? 8'h08 : (tz_in_0[4] ? 8'h10 : (tz_in_0[5] ? 8'h20 : (tz_in_0[6] ? 8'h40 : {tz_in_0[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_40 = (tz_in_1[0] ? 8'h01 : (tz_in_1[1] ? 8'h02 : (tz_in_1[2] ? 8'h04 : (tz_in_1[3] ? 8'h08 : (tz_in_1[4] ? 8'h10 : (tz_in_1[5] ? 8'h20 : (tz_in_1[6] ? 8'h40 : {tz_in_1[7], 7'h00}))))))) - 8'h01;
	wire tz_8b_2_1 = tz_in_2 == 8'h00;
	wire [7:0] _tz_8b_T_61 = (tz_in_2[0] ? 8'h01 : (tz_in_2[1] ? 8'h02 : (tz_in_2[2] ? 8'h04 : (tz_in_2[3] ? 8'h08 : (tz_in_2[4] ? 8'h10 : (tz_in_2[5] ? 8'h20 : (tz_in_2[6] ? 8'h40 : {tz_in_2[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_82 = (tz_in_3[0] ? 8'h01 : (tz_in_3[1] ? 8'h02 : (tz_in_3[2] ? 8'h04 : (tz_in_3[3] ? 8'h08 : (tz_in_3[4] ? 8'h10 : (tz_in_3[5] ? 8'h20 : (tz_in_3[6] ? 8'h40 : {tz_in_3[7], 7'h00}))))))) - 8'h01;
	wire tz_8b_4_1 = tz_in_4 == 8'h00;
	wire [7:0] _tz_8b_T_103 = (tz_in_4[0] ? 8'h01 : (tz_in_4[1] ? 8'h02 : (tz_in_4[2] ? 8'h04 : (tz_in_4[3] ? 8'h08 : (tz_in_4[4] ? 8'h10 : (tz_in_4[5] ? 8'h20 : (tz_in_4[6] ? 8'h40 : {tz_in_4[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_124 = (tz_in_5[0] ? 8'h01 : (tz_in_5[1] ? 8'h02 : (tz_in_5[2] ? 8'h04 : (tz_in_5[3] ? 8'h08 : (tz_in_5[4] ? 8'h10 : (tz_in_5[5] ? 8'h20 : (tz_in_5[6] ? 8'h40 : {tz_in_5[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_145 = (tz_in_6[0] ? 8'h01 : (tz_in_6[1] ? 8'h02 : (tz_in_6[2] ? 8'h04 : (tz_in_6[3] ? 8'h08 : (tz_in_6[4] ? 8'h10 : (tz_in_6[5] ? 8'h20 : (tz_in_6[6] ? 8'h40 : {tz_in_6[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_166 = (tz_in_7[0] ? 8'h01 : (tz_in_7[1] ? 8'h02 : (tz_in_7[2] ? 8'h04 : (tz_in_7[3] ? 8'h08 : (tz_in_7[4] ? 8'h10 : (tz_in_7[5] ? 8'h20 : (tz_in_7[6] ? 8'h40 : {tz_in_7[7], 7'h00}))))))) - 8'h01;
	wire tz_8b_8_1 = tz_in_8 == 8'h00;
	wire [7:0] _tz_8b_T_187 = (tz_in_8[0] ? 8'h01 : (tz_in_8[1] ? 8'h02 : (tz_in_8[2] ? 8'h04 : (tz_in_8[3] ? 8'h08 : (tz_in_8[4] ? 8'h10 : (tz_in_8[5] ? 8'h20 : (tz_in_8[6] ? 8'h40 : {tz_in_8[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_208 = (tz_in_9[0] ? 8'h01 : (tz_in_9[1] ? 8'h02 : (tz_in_9[2] ? 8'h04 : (tz_in_9[3] ? 8'h08 : (tz_in_9[4] ? 8'h10 : (tz_in_9[5] ? 8'h20 : (tz_in_9[6] ? 8'h40 : {tz_in_9[7], 7'h00}))))))) - 8'h01;
	wire tz_8b_10_1 = tz_in_10 == 8'h00;
	wire [7:0] _tz_8b_T_229 = (tz_in_10[0] ? 8'h01 : (tz_in_10[1] ? 8'h02 : (tz_in_10[2] ? 8'h04 : (tz_in_10[3] ? 8'h08 : (tz_in_10[4] ? 8'h10 : (tz_in_10[5] ? 8'h20 : (tz_in_10[6] ? 8'h40 : {tz_in_10[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_250 = (tz_in_11[0] ? 8'h01 : (tz_in_11[1] ? 8'h02 : (tz_in_11[2] ? 8'h04 : (tz_in_11[3] ? 8'h08 : (tz_in_11[4] ? 8'h10 : (tz_in_11[5] ? 8'h20 : (tz_in_11[6] ? 8'h40 : {tz_in_11[7], 7'h00}))))))) - 8'h01;
	wire tz_8b_12_1 = tz_in_12 == 8'h00;
	wire [7:0] _tz_8b_T_271 = (tz_in_12[0] ? 8'h01 : (tz_in_12[1] ? 8'h02 : (tz_in_12[2] ? 8'h04 : (tz_in_12[3] ? 8'h08 : (tz_in_12[4] ? 8'h10 : (tz_in_12[5] ? 8'h20 : (tz_in_12[6] ? 8'h40 : {tz_in_12[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_292 = (tz_in_13[0] ? 8'h01 : (tz_in_13[1] ? 8'h02 : (tz_in_13[2] ? 8'h04 : (tz_in_13[3] ? 8'h08 : (tz_in_13[4] ? 8'h10 : (tz_in_13[5] ? 8'h20 : (tz_in_13[6] ? 8'h40 : {tz_in_13[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_313 = (tz_in_14[0] ? 8'h01 : (tz_in_14[1] ? 8'h02 : (tz_in_14[2] ? 8'h04 : (tz_in_14[3] ? 8'h08 : (tz_in_14[4] ? 8'h10 : (tz_in_14[5] ? 8'h20 : (tz_in_14[6] ? 8'h40 : {tz_in_14[7], 7'h00}))))))) - 8'h01;
	wire [7:0] _tz_8b_T_334 = (tz_in_15[0] ? 8'h01 : (tz_in_15[1] ? 8'h02 : (tz_in_15[2] ? 8'h04 : (tz_in_15[3] ? 8'h08 : (tz_in_15[4] ? 8'h10 : (tz_in_15[5] ? 8'h20 : (tz_in_15[6] ? 8'h40 : {tz_in_15[7], 7'h00}))))))) - 8'h01;
	wire tz_16b_0_1 = tz_8b_0_1 & (tz_in_1 == 8'h00);
	wire [15:0] tz_16b_0_2 = (tz_8b_0_1 ? {_tz_8b_T_40, 8'hff} : {8'h00, _tz_8b_T_19});
	wire [15:0] tz_16b_1_2 = (tz_8b_2_1 ? {_tz_8b_T_82, 8'hff} : {8'h00, _tz_8b_T_61});
	wire [15:0] tz_16b_2_2 = (tz_8b_4_1 ? {_tz_8b_T_124, 8'hff} : {8'h00, _tz_8b_T_103});
	wire [15:0] tz_16b_3_2 = (tz_in_6 == 8'h00 ? {_tz_8b_T_166, 8'hff} : {8'h00, _tz_8b_T_145});
	wire tz_16b_4_1 = tz_8b_8_1 & (tz_in_9 == 8'h00);
	wire [15:0] tz_16b_4_2 = (tz_8b_8_1 ? {_tz_8b_T_208, 8'hff} : {8'h00, _tz_8b_T_187});
	wire [15:0] tz_16b_5_2 = (tz_8b_10_1 ? {_tz_8b_T_250, 8'hff} : {8'h00, _tz_8b_T_229});
	wire [15:0] tz_16b_6_2 = (tz_8b_12_1 ? {_tz_8b_T_292, 8'hff} : {8'h00, _tz_8b_T_271});
	wire [15:0] tz_16b_7_2 = (tz_in_14 == 8'h00 ? {_tz_8b_T_334, 8'hff} : {8'h00, _tz_8b_T_313});
	wire [31:0] tz_32b_0_2 = (tz_16b_0_1 ? {tz_16b_1_2, 16'hffff} : {16'h0000, tz_16b_0_2});
	wire [31:0] tz_32b_1_2 = (tz_8b_4_1 & (tz_in_5 == 8'h00) ? {tz_16b_3_2, 16'hffff} : {16'h0000, tz_16b_2_2});
	wire [31:0] tz_32b_2_2 = (tz_16b_4_1 ? {tz_16b_5_2, 16'hffff} : {16'h0000, tz_16b_4_2});
	wire [31:0] tz_32b_3_2 = (tz_8b_12_1 & (tz_in_13 == 8'h00) ? {tz_16b_7_2, 16'hffff} : {16'h0000, tz_16b_6_2});
	wire [511:0] _GEN_26 = {((tz_16b_4_1 & tz_8b_10_1) & (tz_in_11 == 8'h00) ? {tz_32b_3_2, 32'hffffffff} : {32'h00000000, tz_32b_2_2}), ((tz_16b_0_1 & tz_8b_2_1) & (tz_in_3 == 8'h00) ? {tz_32b_1_2, 32'hffffffff} : {32'h00000000, tz_32b_0_2}), tz_32b_3_2, tz_32b_2_2, tz_32b_1_2, tz_32b_0_2, tz_16b_7_2, tz_16b_6_2, tz_16b_5_2, tz_16b_4_2, tz_16b_3_2, tz_16b_2_2, tz_16b_1_2, tz_16b_0_2, _tz_8b_T_334, _tz_8b_T_313, _tz_8b_T_292, _tz_8b_T_271, _tz_8b_T_250, _tz_8b_T_229, _tz_8b_T_208, _tz_8b_T_187, _tz_8b_T_166, _tz_8b_T_145, _tz_8b_T_124, _tz_8b_T_103, _tz_8b_T_82, _tz_8b_T_61, _tz_8b_T_40, _tz_8b_T_19};
	wire [7:0] cpop_in_0 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[7:0] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 7-:8]);
	wire [7:0] cpop_in_1 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[15:8] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 15-:8]);
	wire [7:0] cpop_in_2 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[23:16] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 23-:8]);
	wire [7:0] cpop_in_3 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[31:24] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 31-:8]);
	wire [7:0] cpop_in_4 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[39:32] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 39-:8]);
	wire [7:0] cpop_in_5 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[47:40] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 47-:8]);
	wire [7:0] cpop_in_6 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[55:48] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 55-:8]);
	wire [7:0] cpop_in_7 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[63:56] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 63-:8]);
	wire [7:0] cpop_in_8 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[71:64] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 71-:8]);
	wire [7:0] cpop_in_9 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[79:72] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 79-:8]);
	wire [7:0] cpop_in_10 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[87:80] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 87-:8]);
	wire [7:0] cpop_in_11 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[95:88] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 95-:8]);
	wire [7:0] cpop_in_12 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[103:96] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 103-:8]);
	wire [7:0] cpop_in_13 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[111:104] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 111-:8]);
	wire [7:0] cpop_in_14 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[119:112] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 119-:8]);
	wire [7:0] cpop_in_15 = (io_pipe_0_bits_rs1[1] ? io_pipe_0_bits_rvs2_data[127:120] : _GEN_26[(io_pipe_0_bits_vd_eew * 128) + 127-:8]);
	wire [3:0] cpop_8b_0 = {1'h0, {1'h0, {1'h0, cpop_in_0[0]} + {1'h0, cpop_in_0[1]}} + {1'h0, {1'h0, cpop_in_0[2]} + {1'h0, cpop_in_0[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_0[4]} + {1'h0, cpop_in_0[5]}} + {1'h0, {1'h0, cpop_in_0[6]} + {1'h0, cpop_in_0[7]}}};
	wire [3:0] cpop_8b_1 = {1'h0, {1'h0, {1'h0, cpop_in_1[0]} + {1'h0, cpop_in_1[1]}} + {1'h0, {1'h0, cpop_in_1[2]} + {1'h0, cpop_in_1[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_1[4]} + {1'h0, cpop_in_1[5]}} + {1'h0, {1'h0, cpop_in_1[6]} + {1'h0, cpop_in_1[7]}}};
	wire [3:0] cpop_8b_2 = {1'h0, {1'h0, {1'h0, cpop_in_2[0]} + {1'h0, cpop_in_2[1]}} + {1'h0, {1'h0, cpop_in_2[2]} + {1'h0, cpop_in_2[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_2[4]} + {1'h0, cpop_in_2[5]}} + {1'h0, {1'h0, cpop_in_2[6]} + {1'h0, cpop_in_2[7]}}};
	wire [3:0] cpop_8b_3 = {1'h0, {1'h0, {1'h0, cpop_in_3[0]} + {1'h0, cpop_in_3[1]}} + {1'h0, {1'h0, cpop_in_3[2]} + {1'h0, cpop_in_3[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_3[4]} + {1'h0, cpop_in_3[5]}} + {1'h0, {1'h0, cpop_in_3[6]} + {1'h0, cpop_in_3[7]}}};
	wire [3:0] cpop_8b_4 = {1'h0, {1'h0, {1'h0, cpop_in_4[0]} + {1'h0, cpop_in_4[1]}} + {1'h0, {1'h0, cpop_in_4[2]} + {1'h0, cpop_in_4[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_4[4]} + {1'h0, cpop_in_4[5]}} + {1'h0, {1'h0, cpop_in_4[6]} + {1'h0, cpop_in_4[7]}}};
	wire [3:0] cpop_8b_5 = {1'h0, {1'h0, {1'h0, cpop_in_5[0]} + {1'h0, cpop_in_5[1]}} + {1'h0, {1'h0, cpop_in_5[2]} + {1'h0, cpop_in_5[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_5[4]} + {1'h0, cpop_in_5[5]}} + {1'h0, {1'h0, cpop_in_5[6]} + {1'h0, cpop_in_5[7]}}};
	wire [3:0] cpop_8b_6 = {1'h0, {1'h0, {1'h0, cpop_in_6[0]} + {1'h0, cpop_in_6[1]}} + {1'h0, {1'h0, cpop_in_6[2]} + {1'h0, cpop_in_6[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_6[4]} + {1'h0, cpop_in_6[5]}} + {1'h0, {1'h0, cpop_in_6[6]} + {1'h0, cpop_in_6[7]}}};
	wire [3:0] cpop_8b_7 = {1'h0, {1'h0, {1'h0, cpop_in_7[0]} + {1'h0, cpop_in_7[1]}} + {1'h0, {1'h0, cpop_in_7[2]} + {1'h0, cpop_in_7[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_7[4]} + {1'h0, cpop_in_7[5]}} + {1'h0, {1'h0, cpop_in_7[6]} + {1'h0, cpop_in_7[7]}}};
	wire [3:0] cpop_8b_8 = {1'h0, {1'h0, {1'h0, cpop_in_8[0]} + {1'h0, cpop_in_8[1]}} + {1'h0, {1'h0, cpop_in_8[2]} + {1'h0, cpop_in_8[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_8[4]} + {1'h0, cpop_in_8[5]}} + {1'h0, {1'h0, cpop_in_8[6]} + {1'h0, cpop_in_8[7]}}};
	wire [3:0] cpop_8b_9 = {1'h0, {1'h0, {1'h0, cpop_in_9[0]} + {1'h0, cpop_in_9[1]}} + {1'h0, {1'h0, cpop_in_9[2]} + {1'h0, cpop_in_9[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_9[4]} + {1'h0, cpop_in_9[5]}} + {1'h0, {1'h0, cpop_in_9[6]} + {1'h0, cpop_in_9[7]}}};
	wire [3:0] cpop_8b_10 = {1'h0, {1'h0, {1'h0, cpop_in_10[0]} + {1'h0, cpop_in_10[1]}} + {1'h0, {1'h0, cpop_in_10[2]} + {1'h0, cpop_in_10[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_10[4]} + {1'h0, cpop_in_10[5]}} + {1'h0, {1'h0, cpop_in_10[6]} + {1'h0, cpop_in_10[7]}}};
	wire [3:0] cpop_8b_11 = {1'h0, {1'h0, {1'h0, cpop_in_11[0]} + {1'h0, cpop_in_11[1]}} + {1'h0, {1'h0, cpop_in_11[2]} + {1'h0, cpop_in_11[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_11[4]} + {1'h0, cpop_in_11[5]}} + {1'h0, {1'h0, cpop_in_11[6]} + {1'h0, cpop_in_11[7]}}};
	wire [3:0] cpop_8b_12 = {1'h0, {1'h0, {1'h0, cpop_in_12[0]} + {1'h0, cpop_in_12[1]}} + {1'h0, {1'h0, cpop_in_12[2]} + {1'h0, cpop_in_12[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_12[4]} + {1'h0, cpop_in_12[5]}} + {1'h0, {1'h0, cpop_in_12[6]} + {1'h0, cpop_in_12[7]}}};
	wire [3:0] cpop_8b_13 = {1'h0, {1'h0, {1'h0, cpop_in_13[0]} + {1'h0, cpop_in_13[1]}} + {1'h0, {1'h0, cpop_in_13[2]} + {1'h0, cpop_in_13[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_13[4]} + {1'h0, cpop_in_13[5]}} + {1'h0, {1'h0, cpop_in_13[6]} + {1'h0, cpop_in_13[7]}}};
	wire [3:0] cpop_8b_14 = {1'h0, {1'h0, {1'h0, cpop_in_14[0]} + {1'h0, cpop_in_14[1]}} + {1'h0, {1'h0, cpop_in_14[2]} + {1'h0, cpop_in_14[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_14[4]} + {1'h0, cpop_in_14[5]}} + {1'h0, {1'h0, cpop_in_14[6]} + {1'h0, cpop_in_14[7]}}};
	wire [3:0] cpop_8b_15 = {1'h0, {1'h0, {1'h0, cpop_in_15[0]} + {1'h0, cpop_in_15[1]}} + {1'h0, {1'h0, cpop_in_15[2]} + {1'h0, cpop_in_15[3]}}} + {1'h0, {1'h0, {1'h0, cpop_in_15[4]} + {1'h0, cpop_in_15[5]}} + {1'h0, {1'h0, cpop_in_15[6]} + {1'h0, cpop_in_15[7]}}};
	wire [4:0] cpop_16b_0 = {1'h0, cpop_8b_0} + {1'h0, cpop_8b_1};
	wire [4:0] cpop_16b_1 = {1'h0, cpop_8b_2} + {1'h0, cpop_8b_3};
	wire [4:0] cpop_16b_2 = {1'h0, cpop_8b_4} + {1'h0, cpop_8b_5};
	wire [4:0] cpop_16b_3 = {1'h0, cpop_8b_6} + {1'h0, cpop_8b_7};
	wire [4:0] cpop_16b_4 = {1'h0, cpop_8b_8} + {1'h0, cpop_8b_9};
	wire [4:0] cpop_16b_5 = {1'h0, cpop_8b_10} + {1'h0, cpop_8b_11};
	wire [4:0] cpop_16b_6 = {1'h0, cpop_8b_12} + {1'h0, cpop_8b_13};
	wire [4:0] cpop_16b_7 = {1'h0, cpop_8b_14} + {1'h0, cpop_8b_15};
	wire [5:0] cpop_32b_0 = {1'h0, cpop_16b_0} + {1'h0, cpop_16b_1};
	wire [5:0] cpop_32b_1 = {1'h0, cpop_16b_2} + {1'h0, cpop_16b_3};
	wire [5:0] cpop_32b_2 = {1'h0, cpop_16b_4} + {1'h0, cpop_16b_5};
	wire [5:0] cpop_32b_3 = {1'h0, cpop_16b_6} + {1'h0, cpop_16b_7};
	wire [511:0] _GEN_27 = {57'h000000000000000, {1'h0, cpop_32b_2} + {1'h0, cpop_32b_3}, 57'h000000000000000, {1'h0, cpop_32b_0} + {1'h0, cpop_32b_1}, 26'h0000000, cpop_32b_3, 26'h0000000, cpop_32b_2, 26'h0000000, cpop_32b_1, 26'h0000000, cpop_32b_0, 11'h000, cpop_16b_7, 11'h000, cpop_16b_6, 11'h000, cpop_16b_5, 11'h000, cpop_16b_4, 11'h000, cpop_16b_3, 11'h000, cpop_16b_2, 11'h000, cpop_16b_1, 11'h000, cpop_16b_0, 4'h0, cpop_8b_15, 4'h0, cpop_8b_14, 4'h0, cpop_8b_13, 4'h0, cpop_8b_12, 4'h0, cpop_8b_11, 4'h0, cpop_8b_10, 4'h0, cpop_8b_9, 4'h0, cpop_8b_8, 4'h0, cpop_8b_7, 4'h0, cpop_8b_6, 4'h0, cpop_8b_5, 4'h0, cpop_8b_4, 4'h0, cpop_8b_3, 4'h0, cpop_8b_2, 4'h0, cpop_8b_1, 4'h0, cpop_8b_0};
	wire [511:0] _GEN_28 = {io_pipe_0_bits_rvs2_data[71:64], io_pipe_0_bits_rvs2_data[79:72], io_pipe_0_bits_rvs2_data[87:80], io_pipe_0_bits_rvs2_data[95:88], io_pipe_0_bits_rvs2_data[103:96], io_pipe_0_bits_rvs2_data[111:104], io_pipe_0_bits_rvs2_data[119:112], io_pipe_0_bits_rvs2_data[127:120], io_pipe_0_bits_rvs2_data[7:0], io_pipe_0_bits_rvs2_data[15:8], io_pipe_0_bits_rvs2_data[23:16], io_pipe_0_bits_rvs2_data[31:24], io_pipe_0_bits_rvs2_data[39:32], io_pipe_0_bits_rvs2_data[47:40], io_pipe_0_bits_rvs2_data[55:48], io_pipe_0_bits_rvs2_data[63:56], io_pipe_0_bits_rvs2_data[103:96], io_pipe_0_bits_rvs2_data[111:104], io_pipe_0_bits_rvs2_data[119:112], io_pipe_0_bits_rvs2_data[127:120], io_pipe_0_bits_rvs2_data[71:64], io_pipe_0_bits_rvs2_data[79:72], io_pipe_0_bits_rvs2_data[87:80], io_pipe_0_bits_rvs2_data[95:88], io_pipe_0_bits_rvs2_data[39:32], io_pipe_0_bits_rvs2_data[47:40], io_pipe_0_bits_rvs2_data[55:48], io_pipe_0_bits_rvs2_data[63:56], io_pipe_0_bits_rvs2_data[7:0], io_pipe_0_bits_rvs2_data[15:8], io_pipe_0_bits_rvs2_data[23:16], io_pipe_0_bits_rvs2_data[31:24], io_pipe_0_bits_rvs2_data[119:112], io_pipe_0_bits_rvs2_data[127:120], io_pipe_0_bits_rvs2_data[103:96], io_pipe_0_bits_rvs2_data[111:104], io_pipe_0_bits_rvs2_data[87:80], io_pipe_0_bits_rvs2_data[95:88], io_pipe_0_bits_rvs2_data[71:64], io_pipe_0_bits_rvs2_data[79:72], io_pipe_0_bits_rvs2_data[55:48], io_pipe_0_bits_rvs2_data[63:56], io_pipe_0_bits_rvs2_data[39:32], io_pipe_0_bits_rvs2_data[47:40], io_pipe_0_bits_rvs2_data[23:16], io_pipe_0_bits_rvs2_data[31:24], io_pipe_0_bits_rvs2_data[7:0], io_pipe_0_bits_rvs2_data[15:8], io_pipe_0_bits_rvs2_data};
	always @(posedge clock)
		if (io_pipe_0_valid)
			pipe_out_pipe_b <= (io_pipe_0_bits_rs1[2] ? _GEN_27[io_pipe_0_bits_vd_eew * 128+:128] : ((io_pipe_0_bits_rs1[1:0] == 2'h0 ? {io_pipe_0_bits_rvs2_data[120], io_pipe_0_bits_rvs2_data[121], io_pipe_0_bits_rvs2_data[122], io_pipe_0_bits_rvs2_data[123], io_pipe_0_bits_rvs2_data[124], io_pipe_0_bits_rvs2_data[125], io_pipe_0_bits_rvs2_data[126], io_pipe_0_bits_rvs2_data[127], io_pipe_0_bits_rvs2_data[112], io_pipe_0_bits_rvs2_data[113], io_pipe_0_bits_rvs2_data[114], io_pipe_0_bits_rvs2_data[115], io_pipe_0_bits_rvs2_data[116], io_pipe_0_bits_rvs2_data[117], io_pipe_0_bits_rvs2_data[118], io_pipe_0_bits_rvs2_data[119], io_pipe_0_bits_rvs2_data[104], io_pipe_0_bits_rvs2_data[105], io_pipe_0_bits_rvs2_data[106], io_pipe_0_bits_rvs2_data[107], io_pipe_0_bits_rvs2_data[108], io_pipe_0_bits_rvs2_data[109], io_pipe_0_bits_rvs2_data[110], io_pipe_0_bits_rvs2_data[111], io_pipe_0_bits_rvs2_data[96], io_pipe_0_bits_rvs2_data[97], io_pipe_0_bits_rvs2_data[98], io_pipe_0_bits_rvs2_data[99], io_pipe_0_bits_rvs2_data[100], io_pipe_0_bits_rvs2_data[101], io_pipe_0_bits_rvs2_data[102], io_pipe_0_bits_rvs2_data[103], io_pipe_0_bits_rvs2_data[88], io_pipe_0_bits_rvs2_data[89], io_pipe_0_bits_rvs2_data[90], io_pipe_0_bits_rvs2_data[91], io_pipe_0_bits_rvs2_data[92], io_pipe_0_bits_rvs2_data[93], io_pipe_0_bits_rvs2_data[94], io_pipe_0_bits_rvs2_data[95], io_pipe_0_bits_rvs2_data[80], io_pipe_0_bits_rvs2_data[81], io_pipe_0_bits_rvs2_data[82], io_pipe_0_bits_rvs2_data[83], io_pipe_0_bits_rvs2_data[84], io_pipe_0_bits_rvs2_data[85], io_pipe_0_bits_rvs2_data[86], io_pipe_0_bits_rvs2_data[87], io_pipe_0_bits_rvs2_data[72], io_pipe_0_bits_rvs2_data[73], io_pipe_0_bits_rvs2_data[74], io_pipe_0_bits_rvs2_data[75], io_pipe_0_bits_rvs2_data[76], io_pipe_0_bits_rvs2_data[77], io_pipe_0_bits_rvs2_data[78], io_pipe_0_bits_rvs2_data[79], io_pipe_0_bits_rvs2_data[64], io_pipe_0_bits_rvs2_data[65], io_pipe_0_bits_rvs2_data[66], io_pipe_0_bits_rvs2_data[67], io_pipe_0_bits_rvs2_data[68], io_pipe_0_bits_rvs2_data[69], io_pipe_0_bits_rvs2_data[70], io_pipe_0_bits_rvs2_data[71], io_pipe_0_bits_rvs2_data[56], io_pipe_0_bits_rvs2_data[57], io_pipe_0_bits_rvs2_data[58], io_pipe_0_bits_rvs2_data[59], io_pipe_0_bits_rvs2_data[60], io_pipe_0_bits_rvs2_data[61], io_pipe_0_bits_rvs2_data[62], io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[48], io_pipe_0_bits_rvs2_data[49], io_pipe_0_bits_rvs2_data[50], io_pipe_0_bits_rvs2_data[51], io_pipe_0_bits_rvs2_data[52], io_pipe_0_bits_rvs2_data[53], io_pipe_0_bits_rvs2_data[54], io_pipe_0_bits_rvs2_data[55], io_pipe_0_bits_rvs2_data[40], io_pipe_0_bits_rvs2_data[41], io_pipe_0_bits_rvs2_data[42], io_pipe_0_bits_rvs2_data[43], io_pipe_0_bits_rvs2_data[44], io_pipe_0_bits_rvs2_data[45], io_pipe_0_bits_rvs2_data[46], io_pipe_0_bits_rvs2_data[47], io_pipe_0_bits_rvs2_data[32], io_pipe_0_bits_rvs2_data[33], io_pipe_0_bits_rvs2_data[34], io_pipe_0_bits_rvs2_data[35], io_pipe_0_bits_rvs2_data[36], io_pipe_0_bits_rvs2_data[37], io_pipe_0_bits_rvs2_data[38], io_pipe_0_bits_rvs2_data[39], io_pipe_0_bits_rvs2_data[24], io_pipe_0_bits_rvs2_data[25], io_pipe_0_bits_rvs2_data[26], io_pipe_0_bits_rvs2_data[27], io_pipe_0_bits_rvs2_data[28], io_pipe_0_bits_rvs2_data[29], io_pipe_0_bits_rvs2_data[30], io_pipe_0_bits_rvs2_data[31], io_pipe_0_bits_rvs2_data[16], io_pipe_0_bits_rvs2_data[17], io_pipe_0_bits_rvs2_data[18], io_pipe_0_bits_rvs2_data[19], io_pipe_0_bits_rvs2_data[20], io_pipe_0_bits_rvs2_data[21], io_pipe_0_bits_rvs2_data[22], io_pipe_0_bits_rvs2_data[23], io_pipe_0_bits_rvs2_data[8], io_pipe_0_bits_rvs2_data[9], io_pipe_0_bits_rvs2_data[10], io_pipe_0_bits_rvs2_data[11], io_pipe_0_bits_rvs2_data[12], io_pipe_0_bits_rvs2_data[13], io_pipe_0_bits_rvs2_data[14], io_pipe_0_bits_rvs2_data[15], io_pipe_0_bits_rvs2_data[0], io_pipe_0_bits_rvs2_data[1], io_pipe_0_bits_rvs2_data[2], io_pipe_0_bits_rvs2_data[3], io_pipe_0_bits_rvs2_data[4], io_pipe_0_bits_rvs2_data[5], io_pipe_0_bits_rvs2_data[6], io_pipe_0_bits_rvs2_data[7]} : 128'h00000000000000000000000000000000) | (io_pipe_0_bits_rs1[1:0] == 2'h1 ? _GEN_28[io_pipe_0_bits_vd_eew * 128+:128] : 128'h00000000000000000000000000000000)) | (io_pipe_0_bits_rs1[1:0] == 2'h2 ? _GEN_25[io_pipe_0_bits_vd_eew * 128+:128] : 128'h00000000000000000000000000000000));
	assign io_write_valid = io_pipe_1_valid;
	assign io_write_bits_eg = io_pipe_1_bits_wvd_eg;
	assign io_write_bits_data = pipe_out_pipe_b;
	assign io_write_bits_mask = {{8 {io_pipe_1_bits_wmask[15]}}, {8 {io_pipe_1_bits_wmask[14]}}, {8 {io_pipe_1_bits_wmask[13]}}, {8 {io_pipe_1_bits_wmask[12]}}, {8 {io_pipe_1_bits_wmask[11]}}, {8 {io_pipe_1_bits_wmask[10]}}, {8 {io_pipe_1_bits_wmask[9]}}, {8 {io_pipe_1_bits_wmask[8]}}, {8 {io_pipe_1_bits_wmask[7]}}, {8 {io_pipe_1_bits_wmask[6]}}, {8 {io_pipe_1_bits_wmask[5]}}, {8 {io_pipe_1_bits_wmask[4]}}, {8 {io_pipe_1_bits_wmask[3]}}, {8 {io_pipe_1_bits_wmask[2]}}, {8 {io_pipe_1_bits_wmask[1]}}, {8 {io_pipe_1_bits_wmask[0]}}};
endmodule
module BitwisePipe (
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_sew,
	io_pipe_0_bits_full_tail_mask,
	io_pipe_0_bits_acc,
	io_pipe_0_bits_wvd_eg,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rs2,
	io_pipe_0_bits_wmask,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data
);
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [1:0] io_pipe_0_bits_sew;
	input [127:0] io_pipe_0_bits_full_tail_mask;
	input io_pipe_0_bits_acc;
	input [5:0] io_pipe_0_bits_wvd_eg;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rs2;
	input [15:0] io_pipe_0_bits_wmask;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	wire [7:0] decode_invInputs = ~{io_pipe_0_bits_funct3[1:0], io_pipe_0_bits_funct6};
	wire [2:0] _decode_andMatrixOutputs_T = {decode_invInputs[0], decode_invInputs[1], decode_invInputs[2]};
	wire [2:0] _decode_andMatrixOutputs_T_7 = {decode_invInputs[0], decode_invInputs[1], io_pipe_0_bits_funct6[2]};
	wire [127:0] in1 = {128 {|{&_decode_andMatrixOutputs_T, &{decode_invInputs[3], decode_invInputs[7]}, &_decode_andMatrixOutputs_T_7}}} ^ io_pipe_0_bits_rvs1_data;
	assign io_write_valid = io_pipe_0_valid;
	assign io_write_bits_eg = io_pipe_0_bits_wvd_eg;
	assign io_write_bits_data = {128 {|{&{io_pipe_0_bits_funct6[0], io_pipe_0_bits_funct6[2]}, &{io_pipe_0_bits_funct6[1], io_pipe_0_bits_funct6[2]}}}} ^ (((|{&_decode_andMatrixOutputs_T, &{io_pipe_0_bits_funct6[0], decode_invInputs[1]}} ? in1 & io_pipe_0_bits_rvs2_data : 128'h00000000000000000000000000000000) | (|{&{decode_invInputs[0], io_pipe_0_bits_funct6[1]}, &_decode_andMatrixOutputs_T_7} ? in1 | io_pipe_0_bits_rvs2_data : 128'h00000000000000000000000000000000)) | (&{io_pipe_0_bits_funct6[0], io_pipe_0_bits_funct6[1]} ? in1 ^ io_pipe_0_bits_rvs2_data : 128'h00000000000000000000000000000000));
	assign io_write_bits_mask = (((io_pipe_0_bits_funct3 == 3'h2) | (io_pipe_0_bits_funct3 == 3'h6)) & ~io_pipe_0_bits_acc ? io_pipe_0_bits_full_tail_mask : {{8 {io_pipe_0_bits_wmask[15]}}, {8 {io_pipe_0_bits_wmask[14]}}, {8 {io_pipe_0_bits_wmask[13]}}, {8 {io_pipe_0_bits_wmask[12]}}, {8 {io_pipe_0_bits_wmask[11]}}, {8 {io_pipe_0_bits_wmask[10]}}, {8 {io_pipe_0_bits_wmask[9]}}, {8 {io_pipe_0_bits_wmask[8]}}, {8 {io_pipe_0_bits_wmask[7]}}, {8 {io_pipe_0_bits_wmask[6]}}, {8 {io_pipe_0_bits_wmask[5]}}, {8 {io_pipe_0_bits_wmask[4]}}, {8 {io_pipe_0_bits_wmask[3]}}, {8 {io_pipe_0_bits_wmask[2]}}, {8 {io_pipe_0_bits_wmask[1]}}, {8 {io_pipe_0_bits_wmask[0]}}});
endmodule
module Compactor (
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
	wire _push_q_io_deq_valid;
	wire [3:0] _push_q_io_deq_bits_head;
	wire [3:0] _push_q_io_deq_bits_tail;
	wire [7:0] _push_q_io_deq_bits_data_0;
	wire [7:0] _push_q_io_deq_bits_data_1;
	wire [7:0] _push_q_io_deq_bits_data_2;
	wire [7:0] _push_q_io_deq_bits_data_3;
	wire [7:0] _push_q_io_deq_bits_data_4;
	wire [7:0] _push_q_io_deq_bits_data_5;
	wire [7:0] _push_q_io_deq_bits_data_6;
	wire [7:0] _push_q_io_deq_bits_data_7;
	wire [7:0] _push_q_io_deq_bits_data_8;
	wire [7:0] _push_q_io_deq_bits_data_9;
	wire [7:0] _push_q_io_deq_bits_data_10;
	wire [7:0] _push_q_io_deq_bits_data_11;
	wire [7:0] _push_q_io_deq_bits_data_12;
	wire [7:0] _push_q_io_deq_bits_data_13;
	wire [7:0] _push_q_io_deq_bits_data_14;
	wire [7:0] _push_q_io_deq_bits_data_15;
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
	wire [4:0] _GEN_14 = {1'h0, _push_q_io_deq_bits_head};
	wire _push_shr_pop_T_1 = io_pop_bits_tail == 4'h0;
	wire [4:0] _GEN_15 = {1'h0, io_pop_bits_tail};
	wire [4:0] _GEN_16 = {1'h0, io_pop_bits_head};
	wire [4:0] _pop_count_T_2 = (_push_shr_pop_T_1 ? 5'h10 : _GEN_15) - _GEN_16;
	wire [5:0] _GEN_17 = {1'h0, _pop_count_T_2};
	wire [5:0] count_push = {1'h0, count} + {1'h0, (_push_q_io_deq_bits_tail == 4'h0 ? 5'h10 : {1'h0, _push_q_io_deq_bits_tail}) - _GEN_14};
	wire push_q_io_deq_ready = (io_pop_valid ? (_GEN_17 + 6'h10) >= count_push : count_push < 6'h11);
	wire io_pop_ready_0 = (_push_q_io_deq_valid ? count_push >= _GEN_17 : count >= _pop_count_T_2);
	wire [4:0] _push_shr_pop_T = _GEN_14 - 5'h10;
	wire [4:0] _push_shr_T_1 = _push_shr_pop_T - count;
	wire [255:0] _GEN_18 = {_push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 128'h00000000000000000000000000000000};
	wire [255:0] _GEN_19 = {_GEN_13, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 120'h000000000000000000000000000000};
	wire [255:0] _GEN_20 = {_GEN_12, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 112'h0000000000000000000000000000};
	wire [255:0] _GEN_21 = {_GEN_11, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 104'h00000000000000000000000000};
	wire [255:0] _GEN_22 = {_GEN_10, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 96'h000000000000000000000000};
	wire [255:0] _GEN_23 = {_GEN_9, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 88'h0000000000000000000000};
	wire [255:0] _GEN_24 = {_GEN_8, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 80'h00000000000000000000};
	wire [255:0] _GEN_25 = {_GEN_7, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 72'h000000000000000000};
	wire [255:0] _GEN_26 = {_GEN_6, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 64'h0000000000000000};
	wire [255:0] _GEN_27 = {_GEN_5, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 56'h00000000000000};
	wire [255:0] _GEN_28 = {_GEN_4, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 48'h000000000000};
	wire [255:0] _GEN_29 = {_GEN_3, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 40'h0000000000};
	wire [255:0] _GEN_30 = {_GEN_2, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 32'h00000000};
	wire [255:0] _GEN_31 = {_GEN_1, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 24'h000000};
	wire [255:0] _GEN_32 = {_GEN_0, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 16'h0000};
	wire [255:0] _GEN_33 = {_GEN, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 8'h00};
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
	wire _count_T_1 = push_q_io_deq_ready & _push_q_io_deq_valid;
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
	DCEQueue_1 push_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_push_ready),
		.io_enq_valid(io_push_valid),
		.io_enq_bits_head(io_push_bits_head),
		.io_enq_bits_tail(io_push_bits_tail),
		.io_enq_bits_data_0(io_push_data_0),
		.io_enq_bits_data_1(io_push_data_1),
		.io_enq_bits_data_2(io_push_data_2),
		.io_enq_bits_data_3(io_push_data_3),
		.io_enq_bits_data_4(io_push_data_4),
		.io_enq_bits_data_5(io_push_data_5),
		.io_enq_bits_data_6(io_push_data_6),
		.io_enq_bits_data_7(io_push_data_7),
		.io_enq_bits_data_8(io_push_data_8),
		.io_enq_bits_data_9(io_push_data_9),
		.io_enq_bits_data_10(io_push_data_10),
		.io_enq_bits_data_11(io_push_data_11),
		.io_enq_bits_data_12(io_push_data_12),
		.io_enq_bits_data_13(io_push_data_13),
		.io_enq_bits_data_14(io_push_data_14),
		.io_enq_bits_data_15(io_push_data_15),
		.io_deq_ready(push_q_io_deq_ready),
		.io_deq_valid(_push_q_io_deq_valid),
		.io_deq_bits_head(_push_q_io_deq_bits_head),
		.io_deq_bits_tail(_push_q_io_deq_bits_tail),
		.io_deq_bits_data_0(_push_q_io_deq_bits_data_0),
		.io_deq_bits_data_1(_push_q_io_deq_bits_data_1),
		.io_deq_bits_data_2(_push_q_io_deq_bits_data_2),
		.io_deq_bits_data_3(_push_q_io_deq_bits_data_3),
		.io_deq_bits_data_4(_push_q_io_deq_bits_data_4),
		.io_deq_bits_data_5(_push_q_io_deq_bits_data_5),
		.io_deq_bits_data_6(_push_q_io_deq_bits_data_6),
		.io_deq_bits_data_7(_push_q_io_deq_bits_data_7),
		.io_deq_bits_data_8(_push_q_io_deq_bits_data_8),
		.io_deq_bits_data_9(_push_q_io_deq_bits_data_9),
		.io_deq_bits_data_10(_push_q_io_deq_bits_data_10),
		.io_deq_bits_data_11(_push_q_io_deq_bits_data_11),
		.io_deq_bits_data_12(_push_q_io_deq_bits_data_12),
		.io_deq_bits_data_13(_push_q_io_deq_bits_data_13),
		.io_deq_bits_data_14(_push_q_io_deq_bits_data_14),
		.io_deq_bits_data_15(_push_q_io_deq_bits_data_15)
	);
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
module Compactor_1 (
	clock,
	reset,
	io_push_ready,
	io_push_valid,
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
	io_pop_data_0
);
	input clock;
	input reset;
	output wire io_push_ready;
	input io_push_valid;
	input [3:0] io_push_bits_tail;
	input io_push_data_0;
	input io_push_data_1;
	input io_push_data_2;
	input io_push_data_3;
	input io_push_data_4;
	input io_push_data_5;
	input io_push_data_6;
	input io_push_data_7;
	input io_push_data_8;
	input io_push_data_9;
	input io_push_data_10;
	input io_push_data_11;
	input io_push_data_12;
	input io_push_data_13;
	input io_push_data_14;
	input io_push_data_15;
	output wire io_pop_ready;
	input io_pop_valid;
	output wire io_pop_data_0;
	wire _push_q_io_deq_valid;
	wire [3:0] _push_q_io_deq_bits_tail;
	wire _push_q_io_deq_bits_data_0;
	wire _push_q_io_deq_bits_data_1;
	wire _push_q_io_deq_bits_data_2;
	wire _push_q_io_deq_bits_data_3;
	wire _push_q_io_deq_bits_data_4;
	wire _push_q_io_deq_bits_data_5;
	wire _push_q_io_deq_bits_data_6;
	wire _push_q_io_deq_bits_data_7;
	wire _push_q_io_deq_bits_data_8;
	wire _push_q_io_deq_bits_data_9;
	wire _push_q_io_deq_bits_data_10;
	wire _push_q_io_deq_bits_data_11;
	wire _push_q_io_deq_bits_data_12;
	wire _push_q_io_deq_bits_data_13;
	wire _push_q_io_deq_bits_data_14;
	wire _push_q_io_deq_bits_data_15;
	reg [4:0] count;
	reg regs_0;
	reg regs_1;
	reg regs_2;
	reg regs_3;
	reg regs_4;
	reg regs_5;
	reg regs_6;
	reg regs_7;
	reg regs_8;
	reg regs_9;
	reg regs_10;
	reg regs_11;
	reg regs_12;
	reg regs_13;
	reg regs_14;
	reg regs_15;
	wire [31:0] _valid_T = 32'h00000001 << count;
	wire [16:0] _valid_T_1 = _valid_T[16:0] - 17'h00001;
	wire [5:0] count_push = {1'h0, count} + {1'h0, (_push_q_io_deq_bits_tail == 4'h0 ? 5'h10 : {1'h0, _push_q_io_deq_bits_tail})};
	wire push_q_io_deq_ready = (io_pop_valid ? count_push < 6'h12 : count_push < 6'h11);
	wire io_pop_ready_0 = (_push_q_io_deq_valid ? |count_push : |count);
	wire [4:0] _push_shr_T_1 = 5'h10 - count;
	wire [31:0] _GEN = {_push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 16'h0000};
	wire [4:0] _push_shr_pop_T_6 = 5'h11 - count;
	wire [14:0] _GEN_0 = 15'h0000;
	wire [13:0] _GEN_1 = 14'h0000;
	wire [12:0] _GEN_2 = 13'h0000;
	wire [11:0] _GEN_3 = 12'h000;
	wire [10:0] _GEN_4 = 11'h000;
	wire [9:0] _GEN_5 = 10'h000;
	wire [8:0] _GEN_6 = 9'h000;
	wire [7:0] _GEN_7 = 8'h00;
	wire [6:0] _GEN_8 = 7'h00;
	wire [5:0] _GEN_9 = 6'h00;
	wire [4:0] _GEN_10 = 5'h00;
	wire [3:0] _GEN_11 = 4'h0;
	wire [2:0] _GEN_12 = 3'h0;
	wire [1:0] _GEN_13 = 2'h0;
	wire [0:0] _GEN_14 = 1'h0;
	wire _count_T_1 = push_q_io_deq_ready & _push_q_io_deq_valid;
	wire _count_T = io_pop_ready_0 & io_pop_valid;
	wire [31:0] _GEN_15 = {_GEN_14, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 15'h0000};
	wire [31:0] _GEN_16 = {_GEN_13, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 14'h0000};
	wire [31:0] _GEN_17 = {_GEN_12, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 13'h0000};
	wire [31:0] _GEN_18 = {_GEN_11, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 12'h000};
	wire [31:0] _GEN_19 = {_GEN_10, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 11'h000};
	wire [31:0] _GEN_20 = {_GEN_9, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 10'h000};
	wire [31:0] _GEN_21 = {_GEN_8, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 9'h000};
	wire [31:0] _GEN_22 = {_GEN_7, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 8'h00};
	wire [31:0] _GEN_23 = {_GEN_6, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 7'h00};
	wire [31:0] _GEN_24 = {_GEN_5, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 6'h00};
	wire [31:0] _GEN_25 = {_GEN_4, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 5'h00};
	wire [31:0] _GEN_26 = {_GEN_3, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 4'h0};
	wire [31:0] _GEN_27 = {_GEN_2, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 3'h0};
	wire [31:0] _GEN_28 = {_GEN_1, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 2'h0};
	wire [31:0] _GEN_29 = {_GEN_0, _push_q_io_deq_bits_data_15, _push_q_io_deq_bits_data_14, _push_q_io_deq_bits_data_13, _push_q_io_deq_bits_data_12, _push_q_io_deq_bits_data_11, _push_q_io_deq_bits_data_10, _push_q_io_deq_bits_data_9, _push_q_io_deq_bits_data_8, _push_q_io_deq_bits_data_7, _push_q_io_deq_bits_data_6, _push_q_io_deq_bits_data_5, _push_q_io_deq_bits_data_4, _push_q_io_deq_bits_data_3, _push_q_io_deq_bits_data_2, _push_q_io_deq_bits_data_1, _push_q_io_deq_bits_data_0, 1'h0};
	always @(posedge clock) begin
		if (reset)
			count <= 5'h00;
		else if (_count_T_1 | _count_T)
			count <= (_count_T ? (_count_T_1 ? count_push[4:0] - 5'h01 : count - 5'h01) : count_push[4:0]);
		if (_count_T) begin
			regs_0 <= (_valid_T_1[1] ? regs_1 : _GEN[_push_shr_pop_T_6]);
			regs_1 <= (_valid_T_1[2] ? regs_2 : _GEN_15[_push_shr_pop_T_6]);
			regs_2 <= (_valid_T_1[3] ? regs_3 : _GEN_16[_push_shr_pop_T_6]);
			regs_3 <= (_valid_T_1[4] ? regs_4 : _GEN_17[_push_shr_pop_T_6]);
			regs_4 <= (_valid_T_1[5] ? regs_5 : _GEN_18[_push_shr_pop_T_6]);
			regs_5 <= (_valid_T_1[6] ? regs_6 : _GEN_19[_push_shr_pop_T_6]);
			regs_6 <= (_valid_T_1[7] ? regs_7 : _GEN_20[_push_shr_pop_T_6]);
			regs_7 <= (_valid_T_1[8] ? regs_8 : _GEN_21[_push_shr_pop_T_6]);
			regs_8 <= (_valid_T_1[9] ? regs_9 : _GEN_22[_push_shr_pop_T_6]);
			regs_9 <= (_valid_T_1[10] ? regs_10 : _GEN_23[_push_shr_pop_T_6]);
			regs_10 <= (_valid_T_1[11] ? regs_11 : _GEN_24[_push_shr_pop_T_6]);
			regs_11 <= (_valid_T_1[12] ? regs_12 : _GEN_25[_push_shr_pop_T_6]);
			regs_12 <= (_valid_T_1[13] ? regs_13 : _GEN_26[_push_shr_pop_T_6]);
			regs_13 <= (_valid_T_1[14] ? regs_14 : _GEN_27[_push_shr_pop_T_6]);
			regs_14 <= (_valid_T_1[15] ? regs_15 : _GEN_28[_push_shr_pop_T_6]);
			if (_valid_T_1[16])
				;
			else
				regs_15 <= _GEN_29[_push_shr_pop_T_6];
		end
		else begin
			if (_count_T_1 & ~_valid_T_1[0])
				regs_0 <= _GEN[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[1])
				regs_1 <= _GEN_15[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[2])
				regs_2 <= _GEN_16[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[3])
				regs_3 <= _GEN_17[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[4])
				regs_4 <= _GEN_18[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[5])
				regs_5 <= _GEN_19[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[6])
				regs_6 <= _GEN_20[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[7])
				regs_7 <= _GEN_21[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[8])
				regs_8 <= _GEN_22[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[9])
				regs_9 <= _GEN_23[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[10])
				regs_10 <= _GEN_24[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[11])
				regs_11 <= _GEN_25[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[12])
				regs_12 <= _GEN_26[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[13])
				regs_13 <= _GEN_27[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[14])
				regs_14 <= _GEN_28[_push_shr_T_1];
			if (_count_T_1 & ~_valid_T_1[15])
				regs_15 <= _GEN_29[_push_shr_T_1];
		end
	end
	DCEQueue_2 push_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_push_ready),
		.io_enq_valid(io_push_valid),
		.io_enq_bits_tail(io_push_bits_tail),
		.io_enq_bits_data_0(io_push_data_0),
		.io_enq_bits_data_1(io_push_data_1),
		.io_enq_bits_data_2(io_push_data_2),
		.io_enq_bits_data_3(io_push_data_3),
		.io_enq_bits_data_4(io_push_data_4),
		.io_enq_bits_data_5(io_push_data_5),
		.io_enq_bits_data_6(io_push_data_6),
		.io_enq_bits_data_7(io_push_data_7),
		.io_enq_bits_data_8(io_push_data_8),
		.io_enq_bits_data_9(io_push_data_9),
		.io_enq_bits_data_10(io_push_data_10),
		.io_enq_bits_data_11(io_push_data_11),
		.io_enq_bits_data_12(io_push_data_12),
		.io_enq_bits_data_13(io_push_data_13),
		.io_enq_bits_data_14(io_push_data_14),
		.io_enq_bits_data_15(io_push_data_15),
		.io_deq_ready(push_q_io_deq_ready),
		.io_deq_valid(_push_q_io_deq_valid),
		.io_deq_bits_tail(_push_q_io_deq_bits_tail),
		.io_deq_bits_data_0(_push_q_io_deq_bits_data_0),
		.io_deq_bits_data_1(_push_q_io_deq_bits_data_1),
		.io_deq_bits_data_2(_push_q_io_deq_bits_data_2),
		.io_deq_bits_data_3(_push_q_io_deq_bits_data_3),
		.io_deq_bits_data_4(_push_q_io_deq_bits_data_4),
		.io_deq_bits_data_5(_push_q_io_deq_bits_data_5),
		.io_deq_bits_data_6(_push_q_io_deq_bits_data_6),
		.io_deq_bits_data_7(_push_q_io_deq_bits_data_7),
		.io_deq_bits_data_8(_push_q_io_deq_bits_data_8),
		.io_deq_bits_data_9(_push_q_io_deq_bits_data_9),
		.io_deq_bits_data_10(_push_q_io_deq_bits_data_10),
		.io_deq_bits_data_11(_push_q_io_deq_bits_data_11),
		.io_deq_bits_data_12(_push_q_io_deq_bits_data_12),
		.io_deq_bits_data_13(_push_q_io_deq_bits_data_13),
		.io_deq_bits_data_14(_push_q_io_deq_bits_data_14),
		.io_deq_bits_data_15(_push_q_io_deq_bits_data_15)
	);
	assign io_pop_ready = io_pop_ready_0;
	assign io_pop_data_0 = (_valid_T_1[0] ? regs_0 : _GEN[_push_shr_T_1]);
endmodule
module CompareArray (
	io_in1_0,
	io_in1_1,
	io_in1_2,
	io_in1_3,
	io_in1_4,
	io_in1_5,
	io_in1_6,
	io_in1_7,
	io_in1_8,
	io_in1_9,
	io_in1_10,
	io_in1_11,
	io_in1_12,
	io_in1_13,
	io_in1_14,
	io_in1_15,
	io_in2_0,
	io_in2_1,
	io_in2_2,
	io_in2_3,
	io_in2_4,
	io_in2_5,
	io_in2_6,
	io_in2_7,
	io_in2_8,
	io_in2_9,
	io_in2_10,
	io_in2_11,
	io_in2_12,
	io_in2_13,
	io_in2_14,
	io_in2_15,
	io_eew,
	io_signed,
	io_less,
	io_sle,
	io_inv,
	io_minmax,
	io_result
);
	input [7:0] io_in1_0;
	input [7:0] io_in1_1;
	input [7:0] io_in1_2;
	input [7:0] io_in1_3;
	input [7:0] io_in1_4;
	input [7:0] io_in1_5;
	input [7:0] io_in1_6;
	input [7:0] io_in1_7;
	input [7:0] io_in1_8;
	input [7:0] io_in1_9;
	input [7:0] io_in1_10;
	input [7:0] io_in1_11;
	input [7:0] io_in1_12;
	input [7:0] io_in1_13;
	input [7:0] io_in1_14;
	input [7:0] io_in1_15;
	input [7:0] io_in2_0;
	input [7:0] io_in2_1;
	input [7:0] io_in2_2;
	input [7:0] io_in2_3;
	input [7:0] io_in2_4;
	input [7:0] io_in2_5;
	input [7:0] io_in2_6;
	input [7:0] io_in2_7;
	input [7:0] io_in2_8;
	input [7:0] io_in2_9;
	input [7:0] io_in2_10;
	input [7:0] io_in2_11;
	input [7:0] io_in2_12;
	input [7:0] io_in2_13;
	input [7:0] io_in2_14;
	input [7:0] io_in2_15;
	input [1:0] io_eew;
	input io_signed;
	input io_less;
	input io_sle;
	input io_inv;
	output wire [15:0] io_minmax;
	output wire [15:0] io_result;
	wire [15:0] result_bits_3;
	wire [15:0] minmax_bits_3;
	wire [15:0] result_bits_2;
	wire [15:0] minmax_bits_2;
	wire [15:0] result_bits_1;
	wire [15:0] minmax_bits_1;
	wire [15:0] bits;
	wire eq_0 = io_in2_0 == io_in1_0;
	wire eq_1 = io_in2_1 == io_in1_1;
	wire eq_2 = io_in2_2 == io_in1_2;
	wire eq_3 = io_in2_3 == io_in1_3;
	wire eq_4 = io_in2_4 == io_in1_4;
	wire eq_5 = io_in2_5 == io_in1_5;
	wire eq_6 = io_in2_6 == io_in1_6;
	wire eq_7 = io_in2_7 == io_in1_7;
	wire eq_8 = io_in2_8 == io_in1_8;
	wire eq_9 = io_in2_9 == io_in1_9;
	wire eq_10 = io_in2_10 == io_in1_10;
	wire eq_11 = io_in2_11 == io_in1_11;
	wire eq_12 = io_in2_12 == io_in1_12;
	wire eq_13 = io_in2_13 == io_in1_13;
	wire eq_14 = io_in2_14 == io_in1_14;
	wire eq_15 = io_in2_15 == io_in1_15;
	wire lt_0 = io_in2_0 < io_in1_0;
	wire lt_1 = io_in2_1 < io_in1_1;
	wire lt_2 = io_in2_2 < io_in1_2;
	wire lt_3 = io_in2_3 < io_in1_3;
	wire lt_4 = io_in2_4 < io_in1_4;
	wire lt_5 = io_in2_5 < io_in1_5;
	wire lt_6 = io_in2_6 < io_in1_6;
	wire lt_7 = io_in2_7 < io_in1_7;
	wire lt_8 = io_in2_8 < io_in1_8;
	wire lt_9 = io_in2_9 < io_in1_9;
	wire lt_10 = io_in2_10 < io_in1_10;
	wire lt_11 = io_in2_11 < io_in1_11;
	wire lt_12 = io_in2_12 < io_in1_12;
	wire lt_13 = io_in2_13 < io_in1_13;
	wire lt_14 = io_in2_14 < io_in1_14;
	wire lt_15 = io_in2_15 < io_in1_15;
	wire [63:0] _GEN = {minmax_bits_3, minmax_bits_2, minmax_bits_1, bits};
	wire [63:0] _GEN_0 = {result_bits_3, result_bits_2, result_bits_1, bits};
	assign bits = {(io_less ? ((io_signed ? io_in2_15[7] & ~io_in1_15[7] : ~io_in2_15[7] & io_in1_15[7]) | ((io_in1_15[7] == io_in2_15[7]) & lt_15)) | (io_sle & eq_15) : io_inv ^ eq_15), (io_less ? ((io_signed ? io_in2_14[7] & ~io_in1_14[7] : ~io_in2_14[7] & io_in1_14[7]) | ((io_in1_14[7] == io_in2_14[7]) & lt_14)) | (io_sle & eq_14) : io_inv ^ eq_14), (io_less ? ((io_signed ? io_in2_13[7] & ~io_in1_13[7] : ~io_in2_13[7] & io_in1_13[7]) | ((io_in1_13[7] == io_in2_13[7]) & lt_13)) | (io_sle & eq_13) : io_inv ^ eq_13), (io_less ? ((io_signed ? io_in2_12[7] & ~io_in1_12[7] : ~io_in2_12[7] & io_in1_12[7]) | ((io_in1_12[7] == io_in2_12[7]) & lt_12)) | (io_sle & eq_12) : io_inv ^ eq_12), (io_less ? ((io_signed ? io_in2_11[7] & ~io_in1_11[7] : ~io_in2_11[7] & io_in1_11[7]) | ((io_in1_11[7] == io_in2_11[7]) & lt_11)) | (io_sle & eq_11) : io_inv ^ eq_11), (io_less ? ((io_signed ? io_in2_10[7] & ~io_in1_10[7] : ~io_in2_10[7] & io_in1_10[7]) | ((io_in1_10[7] == io_in2_10[7]) & lt_10)) | (io_sle & eq_10) : io_inv ^ eq_10), (io_less ? ((io_signed ? io_in2_9[7] & ~io_in1_9[7] : ~io_in2_9[7] & io_in1_9[7]) | ((io_in1_9[7] == io_in2_9[7]) & lt_9)) | (io_sle & eq_9) : io_inv ^ eq_9), (io_less ? ((io_signed ? io_in2_8[7] & ~io_in1_8[7] : ~io_in2_8[7] & io_in1_8[7]) | ((io_in1_8[7] == io_in2_8[7]) & lt_8)) | (io_sle & eq_8) : io_inv ^ eq_8), (io_less ? ((io_signed ? io_in2_7[7] & ~io_in1_7[7] : ~io_in2_7[7] & io_in1_7[7]) | ((io_in1_7[7] == io_in2_7[7]) & lt_7)) | (io_sle & eq_7) : io_inv ^ eq_7), (io_less ? ((io_signed ? io_in2_6[7] & ~io_in1_6[7] : ~io_in2_6[7] & io_in1_6[7]) | ((io_in1_6[7] == io_in2_6[7]) & lt_6)) | (io_sle & eq_6) : io_inv ^ eq_6), (io_less ? ((io_signed ? io_in2_5[7] & ~io_in1_5[7] : ~io_in2_5[7] & io_in1_5[7]) | ((io_in1_5[7] == io_in2_5[7]) & lt_5)) | (io_sle & eq_5) : io_inv ^ eq_5), (io_less ? ((io_signed ? io_in2_4[7] & ~io_in1_4[7] : ~io_in2_4[7] & io_in1_4[7]) | ((io_in1_4[7] == io_in2_4[7]) & lt_4)) | (io_sle & eq_4) : io_inv ^ eq_4), (io_less ? ((io_signed ? io_in2_3[7] & ~io_in1_3[7] : ~io_in2_3[7] & io_in1_3[7]) | ((io_in1_3[7] == io_in2_3[7]) & lt_3)) | (io_sle & eq_3) : io_inv ^ eq_3), (io_less ? ((io_signed ? io_in2_2[7] & ~io_in1_2[7] : ~io_in2_2[7] & io_in1_2[7]) | ((io_in1_2[7] == io_in2_2[7]) & lt_2)) | (io_sle & eq_2) : io_inv ^ eq_2), (io_less ? ((io_signed ? io_in2_1[7] & ~io_in1_1[7] : ~io_in2_1[7] & io_in1_1[7]) | ((io_in1_1[7] == io_in2_1[7]) & lt_1)) | (io_sle & eq_1) : io_inv ^ eq_1), (io_less ? ((io_signed ? io_in2_0[7] & ~io_in1_0[7] : ~io_in2_0[7] & io_in1_0[7]) | ((io_in1_0[7] == io_in2_0[7]) & lt_0)) | (io_sle & eq_0) : io_inv ^ eq_0)};
	wire bits_eq = eq_0 & eq_1;
	wire _bits_T_67 = (io_less ? ((io_signed ? io_in2_1[7] & ~io_in1_1[7] : ~io_in2_1[7] & io_in1_1[7]) | ((io_in1_1[7] == io_in2_1[7]) & (lt_1 | (eq_1 & lt_0)))) | (io_sle & bits_eq) : io_inv ^ bits_eq);
	wire bits_eq_1 = eq_2 & eq_3;
	wire _bits_T_71 = (io_less ? ((io_signed ? io_in2_3[7] & ~io_in1_3[7] : ~io_in2_3[7] & io_in1_3[7]) | ((io_in1_3[7] == io_in2_3[7]) & (lt_3 | (eq_3 & lt_2)))) | (io_sle & bits_eq_1) : io_inv ^ bits_eq_1);
	wire bits_eq_2 = eq_4 & eq_5;
	wire _bits_T_75 = (io_less ? ((io_signed ? io_in2_5[7] & ~io_in1_5[7] : ~io_in2_5[7] & io_in1_5[7]) | ((io_in1_5[7] == io_in2_5[7]) & (lt_5 | (eq_5 & lt_4)))) | (io_sle & bits_eq_2) : io_inv ^ bits_eq_2);
	wire bits_eq_3 = eq_6 & eq_7;
	wire _bits_T_79 = (io_less ? ((io_signed ? io_in2_7[7] & ~io_in1_7[7] : ~io_in2_7[7] & io_in1_7[7]) | ((io_in1_7[7] == io_in2_7[7]) & (lt_7 | (eq_7 & lt_6)))) | (io_sle & bits_eq_3) : io_inv ^ bits_eq_3);
	wire bits_eq_4 = eq_8 & eq_9;
	wire _bits_T_83 = (io_less ? ((io_signed ? io_in2_9[7] & ~io_in1_9[7] : ~io_in2_9[7] & io_in1_9[7]) | ((io_in1_9[7] == io_in2_9[7]) & (lt_9 | (eq_9 & lt_8)))) | (io_sle & bits_eq_4) : io_inv ^ bits_eq_4);
	wire bits_eq_5 = eq_10 & eq_11;
	wire _bits_T_87 = (io_less ? ((io_signed ? io_in2_11[7] & ~io_in1_11[7] : ~io_in2_11[7] & io_in1_11[7]) | ((io_in1_11[7] == io_in2_11[7]) & (lt_11 | (eq_11 & lt_10)))) | (io_sle & bits_eq_5) : io_inv ^ bits_eq_5);
	wire bits_eq_6 = eq_12 & eq_13;
	wire _bits_T_91 = (io_less ? ((io_signed ? io_in2_13[7] & ~io_in1_13[7] : ~io_in2_13[7] & io_in1_13[7]) | ((io_in1_13[7] == io_in2_13[7]) & (lt_13 | (eq_13 & lt_12)))) | (io_sle & bits_eq_6) : io_inv ^ bits_eq_6);
	wire bits_eq_7 = eq_14 & eq_15;
	wire _bits_T_95 = (io_less ? ((io_signed ? io_in2_15[7] & ~io_in1_15[7] : ~io_in2_15[7] & io_in1_15[7]) | ((io_in1_15[7] == io_in2_15[7]) & (lt_15 | (eq_15 & lt_14)))) | (io_sle & bits_eq_7) : io_inv ^ bits_eq_7);
	assign minmax_bits_1 = {{2 {_bits_T_95}}, {2 {_bits_T_91}}, {2 {_bits_T_87}}, {2 {_bits_T_83}}, {2 {_bits_T_79}}, {2 {_bits_T_75}}, {2 {_bits_T_71}}, {2 {_bits_T_67}}};
	assign result_bits_1 = {_bits_T_95, _bits_T_91, _bits_T_87, _bits_T_83, _bits_T_79, _bits_T_75, _bits_T_71, _bits_T_67, _bits_T_95, _bits_T_91, _bits_T_87, _bits_T_83, _bits_T_79, _bits_T_75, _bits_T_71, _bits_T_67};
	wire bits_eq_8 = (bits_eq & eq_2) & eq_3;
	wire _bits_T_99 = (io_less ? ((io_signed ? io_in2_3[7] & ~io_in1_3[7] : ~io_in2_3[7] & io_in1_3[7]) | ((io_in1_3[7] == io_in2_3[7]) & (lt_3 | (eq_3 & (lt_2 | (eq_2 & (lt_1 | (eq_1 & lt_0)))))))) | (io_sle & bits_eq_8) : io_inv ^ bits_eq_8);
	wire bits_eq_9 = (bits_eq_2 & eq_6) & eq_7;
	wire _bits_T_103 = (io_less ? ((io_signed ? io_in2_7[7] & ~io_in1_7[7] : ~io_in2_7[7] & io_in1_7[7]) | ((io_in1_7[7] == io_in2_7[7]) & (lt_7 | (eq_7 & (lt_6 | (eq_6 & (lt_5 | (eq_5 & lt_4)))))))) | (io_sle & bits_eq_9) : io_inv ^ bits_eq_9);
	wire bits_eq_10 = (bits_eq_4 & eq_10) & eq_11;
	wire _bits_T_107 = (io_less ? ((io_signed ? io_in2_11[7] & ~io_in1_11[7] : ~io_in2_11[7] & io_in1_11[7]) | ((io_in1_11[7] == io_in2_11[7]) & (lt_11 | (eq_11 & (lt_10 | (eq_10 & (lt_9 | (eq_9 & lt_8)))))))) | (io_sle & bits_eq_10) : io_inv ^ bits_eq_10);
	wire bits_eq_11 = (bits_eq_6 & eq_14) & eq_15;
	wire _bits_T_111 = (io_less ? ((io_signed ? io_in2_15[7] & ~io_in1_15[7] : ~io_in2_15[7] & io_in1_15[7]) | ((io_in1_15[7] == io_in2_15[7]) & (lt_15 | (eq_15 & (lt_14 | (eq_14 & (lt_13 | (eq_13 & lt_12)))))))) | (io_sle & bits_eq_11) : io_inv ^ bits_eq_11);
	assign minmax_bits_2 = {{4 {_bits_T_111}}, {4 {_bits_T_107}}, {4 {_bits_T_103}}, {4 {_bits_T_99}}};
	assign result_bits_2 = {_bits_T_111, _bits_T_107, _bits_T_103, _bits_T_99, _bits_T_111, _bits_T_107, _bits_T_103, _bits_T_99, _bits_T_111, _bits_T_107, _bits_T_103, _bits_T_99, _bits_T_111, _bits_T_107, _bits_T_103, _bits_T_99};
	wire bits_eq_12 = (((((bits_eq & eq_2) & eq_3) & eq_4) & eq_5) & eq_6) & eq_7;
	wire _bits_T_115 = (io_less ? ((io_signed ? io_in2_7[7] & ~io_in1_7[7] : ~io_in2_7[7] & io_in1_7[7]) | ((io_in1_7[7] == io_in2_7[7]) & (lt_7 | (eq_7 & (lt_6 | (eq_6 & (lt_5 | (eq_5 & (lt_4 | (eq_4 & (lt_3 | (eq_3 & (lt_2 | (eq_2 & (lt_1 | (eq_1 & lt_0)))))))))))))))) | (io_sle & bits_eq_12) : io_inv ^ bits_eq_12);
	wire bits_eq_13 = (((((bits_eq_4 & eq_10) & eq_11) & eq_12) & eq_13) & eq_14) & eq_15;
	wire _bits_T_119 = (io_less ? ((io_signed ? io_in2_15[7] & ~io_in1_15[7] : ~io_in2_15[7] & io_in1_15[7]) | ((io_in1_15[7] == io_in2_15[7]) & (lt_15 | (eq_15 & (lt_14 | (eq_14 & (lt_13 | (eq_13 & (lt_12 | (eq_12 & (lt_11 | (eq_11 & (lt_10 | (eq_10 & (lt_9 | (eq_9 & lt_8)))))))))))))))) | (io_sle & bits_eq_13) : io_inv ^ bits_eq_13);
	assign minmax_bits_3 = {{8 {_bits_T_119}}, {8 {_bits_T_115}}};
	assign result_bits_3 = {_bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115, _bits_T_119, _bits_T_115};
	assign io_minmax = _GEN[io_eew * 16+:16];
	assign io_result = _GEN_0[io_eew * 16+:16];
endmodule
module CompareRecFN_128 (
	io_a,
	io_b,
	io_lt,
	io_eq,
	io_gt,
	io_exceptionFlags
);
	input [16:0] io_a;
	input [16:0] io_b;
	output wire io_lt;
	output wire io_eq;
	output wire io_gt;
	output wire [4:0] io_exceptionFlags;
	wire rawA_isNaN = &io_a[15:14] & io_a[13];
	wire rawB_isNaN = &io_b[15:14] & io_b[13];
	wire ordered = ~rawA_isNaN & ~rawB_isNaN;
	wire bothInfs = ((&io_a[15:14] & ~io_a[13]) & (&io_b[15:14])) & ~io_b[13];
	wire bothZeros = ~(|io_a[15:13]) & ~(|io_b[15:13]);
	wire eqExps = io_a[15:10] == io_b[15:10];
	wire [10:0] _GEN = {|io_a[15:13], io_a[9:0]};
	wire [10:0] _GEN_0 = {|io_b[15:13], io_b[9:0]};
	wire common_ltMags = ($signed({1'h0, io_a[15:10]}) < $signed({1'h0, io_b[15:10]})) | (eqExps & (_GEN < _GEN_0));
	wire common_eqMags = eqExps & (_GEN == _GEN_0);
	wire ordered_lt = ~bothZeros & ((io_a[16] & ~io_b[16]) | (~bothInfs & (((io_a[16] & ~common_ltMags) & ~common_eqMags) | (~io_b[16] & common_ltMags))));
	wire ordered_eq = bothZeros | ((io_a[16] == io_b[16]) & (bothInfs | common_eqMags));
	assign io_lt = ordered & ordered_lt;
	assign io_eq = ordered & ordered_eq;
	assign io_gt = (ordered & ~ordered_lt) & ~ordered_eq;
	assign io_exceptionFlags = {((rawA_isNaN & ~io_a[9]) | (rawB_isNaN & ~io_b[9])) | ~ordered, 4'h0};
endmodule
module CompareRecFN_136 (
	io_a,
	io_b,
	io_lt,
	io_eq,
	io_gt,
	io_exceptionFlags
);
	input [32:0] io_a;
	input [32:0] io_b;
	output wire io_lt;
	output wire io_eq;
	output wire io_gt;
	output wire [4:0] io_exceptionFlags;
	wire rawA_isNaN = &io_a[31:30] & io_a[29];
	wire rawB_isNaN = &io_b[31:30] & io_b[29];
	wire ordered = ~rawA_isNaN & ~rawB_isNaN;
	wire bothInfs = ((&io_a[31:30] & ~io_a[29]) & (&io_b[31:30])) & ~io_b[29];
	wire bothZeros = ~(|io_a[31:29]) & ~(|io_b[31:29]);
	wire eqExps = io_a[31:23] == io_b[31:23];
	wire [23:0] _GEN = {|io_a[31:29], io_a[22:0]};
	wire [23:0] _GEN_0 = {|io_b[31:29], io_b[22:0]};
	wire common_ltMags = ($signed({1'h0, io_a[31:23]}) < $signed({1'h0, io_b[31:23]})) | (eqExps & (_GEN < _GEN_0));
	wire common_eqMags = eqExps & (_GEN == _GEN_0);
	wire ordered_lt = ~bothZeros & ((io_a[32] & ~io_b[32]) | (~bothInfs & (((io_a[32] & ~common_ltMags) & ~common_eqMags) | (~io_b[32] & common_ltMags))));
	wire ordered_eq = bothZeros | ((io_a[32] == io_b[32]) & (bothInfs | common_eqMags));
	assign io_lt = ordered & ordered_lt;
	assign io_eq = ordered & ordered_eq;
	assign io_gt = (ordered & ~ordered_lt) & ~ordered_eq;
	assign io_exceptionFlags = {((rawA_isNaN & ~io_a[22]) | (rawB_isNaN & ~io_b[22])) | ~ordered, 4'h0};
endmodule
module CompareRecFN_140 (
	io_a,
	io_b,
	io_signaling,
	io_lt,
	io_eq,
	io_gt,
	io_exceptionFlags
);
	input [64:0] io_a;
	input [64:0] io_b;
	input io_signaling;
	output wire io_lt;
	output wire io_eq;
	output wire io_gt;
	output wire [4:0] io_exceptionFlags;
	wire rawA_isNaN = &io_a[63:62] & io_a[61];
	wire rawB_isNaN = &io_b[63:62] & io_b[61];
	wire ordered = ~rawA_isNaN & ~rawB_isNaN;
	wire bothInfs = ((&io_a[63:62] & ~io_a[61]) & (&io_b[63:62])) & ~io_b[61];
	wire bothZeros = ~(|io_a[63:61]) & ~(|io_b[63:61]);
	wire eqExps = io_a[63:52] == io_b[63:52];
	wire [52:0] _GEN = {|io_a[63:61], io_a[51:0]};
	wire [52:0] _GEN_0 = {|io_b[63:61], io_b[51:0]};
	wire common_ltMags = ($signed({1'h0, io_a[63:52]}) < $signed({1'h0, io_b[63:52]})) | (eqExps & (_GEN < _GEN_0));
	wire common_eqMags = eqExps & (_GEN == _GEN_0);
	wire ordered_lt = ~bothZeros & ((io_a[64] & ~io_b[64]) | (~bothInfs & (((io_a[64] & ~common_ltMags) & ~common_eqMags) | (~io_b[64] & common_ltMags))));
	wire ordered_eq = bothZeros | ((io_a[64] == io_b[64]) & (bothInfs | common_eqMags));
	assign io_lt = ordered & ordered_lt;
	assign io_eq = ordered & ordered_eq;
	assign io_gt = (ordered & ~ordered_lt) & ~ordered_eq;
	assign io_exceptionFlags = {((rawA_isNaN & ~io_a[51]) | (rawB_isNaN & ~io_b[51])) | (io_signaling & ~ordered), 4'h0};
endmodule
module DCEQueue (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_bits,
	io_enq_bits_vconfig_vl,
	io_enq_bits_vconfig_vtype_vsew,
	io_enq_bits_vconfig_vtype_vlmul_sign,
	io_enq_bits_vconfig_vtype_vlmul_mag,
	io_enq_bits_vstart,
	io_enq_bits_segstart,
	io_enq_bits_segend,
	io_enq_bits_rs1_data,
	io_enq_bits_vat,
	io_enq_bits_rm,
	io_enq_bits_emul,
	io_enq_bits_debug_id,
	io_enq_bits_mop,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_bits,
	io_deq_bits_vconfig_vl,
	io_deq_bits_vconfig_vtype_vsew,
	io_deq_bits_vconfig_vtype_vlmul_sign,
	io_deq_bits_vconfig_vtype_vlmul_mag,
	io_deq_bits_vstart,
	io_deq_bits_segstart,
	io_deq_bits_segend,
	io_deq_bits_rs1_data,
	io_deq_bits_vat,
	io_deq_bits_rm,
	io_deq_bits_emul,
	io_deq_bits_debug_id,
	io_deq_bits_mop,
	io_peek_0_valid,
	io_peek_0_bits_bits,
	io_peek_1_valid,
	io_peek_1_bits_bits,
	io_peek_2_valid,
	io_peek_2_bits_bits,
	io_peek_3_valid,
	io_peek_3_bits_bits
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [31:0] io_enq_bits_bits;
	input [8:0] io_enq_bits_vconfig_vl;
	input [2:0] io_enq_bits_vconfig_vtype_vsew;
	input io_enq_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_enq_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_enq_bits_vstart;
	input [2:0] io_enq_bits_segstart;
	input [2:0] io_enq_bits_segend;
	input [63:0] io_enq_bits_rs1_data;
	input [2:0] io_enq_bits_vat;
	input [2:0] io_enq_bits_rm;
	input [1:0] io_enq_bits_emul;
	input [15:0] io_enq_bits_debug_id;
	input [1:0] io_enq_bits_mop;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [31:0] io_deq_bits_bits;
	output wire [8:0] io_deq_bits_vconfig_vl;
	output wire [2:0] io_deq_bits_vconfig_vtype_vsew;
	output wire io_deq_bits_vconfig_vtype_vlmul_sign;
	output wire [1:0] io_deq_bits_vconfig_vtype_vlmul_mag;
	output wire [7:0] io_deq_bits_vstart;
	output wire [2:0] io_deq_bits_segstart;
	output wire [2:0] io_deq_bits_segend;
	output wire [63:0] io_deq_bits_rs1_data;
	output wire [2:0] io_deq_bits_vat;
	output wire [2:0] io_deq_bits_rm;
	output wire [1:0] io_deq_bits_emul;
	output wire [15:0] io_deq_bits_debug_id;
	output wire [1:0] io_deq_bits_mop;
	output wire io_peek_0_valid;
	output wire [31:0] io_peek_0_bits_bits;
	output wire io_peek_1_valid;
	output wire [31:0] io_peek_1_bits_bits;
	output wire io_peek_2_valid;
	output wire [31:0] io_peek_2_bits_bits;
	output wire io_peek_3_valid;
	output wire [31:0] io_peek_3_bits_bits;
	reg valids_0;
	reg valids_1;
	reg valids_2;
	reg valids_3;
	reg [31:0] ram_0_bits;
	reg [8:0] ram_0_vconfig_vl;
	reg [2:0] ram_0_vconfig_vtype_vsew;
	reg ram_0_vconfig_vtype_vlmul_sign;
	reg [1:0] ram_0_vconfig_vtype_vlmul_mag;
	reg [7:0] ram_0_vstart;
	reg [2:0] ram_0_segstart;
	reg [2:0] ram_0_segend;
	reg [63:0] ram_0_rs1_data;
	reg [2:0] ram_0_vat;
	reg [2:0] ram_0_rm;
	reg [1:0] ram_0_emul;
	reg [15:0] ram_0_debug_id;
	reg [1:0] ram_0_mop;
	reg [31:0] ram_1_bits;
	reg [8:0] ram_1_vconfig_vl;
	reg [2:0] ram_1_vconfig_vtype_vsew;
	reg ram_1_vconfig_vtype_vlmul_sign;
	reg [1:0] ram_1_vconfig_vtype_vlmul_mag;
	reg [7:0] ram_1_vstart;
	reg [2:0] ram_1_segstart;
	reg [2:0] ram_1_segend;
	reg [63:0] ram_1_rs1_data;
	reg [2:0] ram_1_vat;
	reg [2:0] ram_1_rm;
	reg [1:0] ram_1_emul;
	reg [15:0] ram_1_debug_id;
	reg [1:0] ram_1_mop;
	reg [31:0] ram_2_bits;
	reg [8:0] ram_2_vconfig_vl;
	reg [2:0] ram_2_vconfig_vtype_vsew;
	reg ram_2_vconfig_vtype_vlmul_sign;
	reg [1:0] ram_2_vconfig_vtype_vlmul_mag;
	reg [7:0] ram_2_vstart;
	reg [2:0] ram_2_segstart;
	reg [2:0] ram_2_segend;
	reg [63:0] ram_2_rs1_data;
	reg [2:0] ram_2_vat;
	reg [2:0] ram_2_rm;
	reg [1:0] ram_2_emul;
	reg [15:0] ram_2_debug_id;
	reg [1:0] ram_2_mop;
	reg [31:0] ram_3_bits;
	reg [8:0] ram_3_vconfig_vl;
	reg [2:0] ram_3_vconfig_vtype_vsew;
	reg ram_3_vconfig_vtype_vlmul_sign;
	reg [1:0] ram_3_vconfig_vtype_vlmul_mag;
	reg [7:0] ram_3_vstart;
	reg [2:0] ram_3_segstart;
	reg [2:0] ram_3_segend;
	reg [63:0] ram_3_rs1_data;
	reg [2:0] ram_3_vat;
	reg [2:0] ram_3_rm;
	reg [1:0] ram_3_emul;
	reg [15:0] ram_3_debug_id;
	reg [1:0] ram_3_mop;
	reg [1:0] enq_ptr_value;
	reg [1:0] deq_ptr_value;
	reg maybe_full;
	wire ptr_match = enq_ptr_value == deq_ptr_value;
	wire empty = ptr_match & ~maybe_full;
	wire full = ptr_match & maybe_full;
	wire [127:0] _GEN = {ram_3_bits, ram_2_bits, ram_1_bits, ram_0_bits};
	wire [35:0] _GEN_0 = {ram_3_vconfig_vl, ram_2_vconfig_vl, ram_1_vconfig_vl, ram_0_vconfig_vl};
	wire [11:0] _GEN_1 = {ram_3_vconfig_vtype_vsew, ram_2_vconfig_vtype_vsew, ram_1_vconfig_vtype_vsew, ram_0_vconfig_vtype_vsew};
	wire [3:0] _GEN_2 = {ram_3_vconfig_vtype_vlmul_sign, ram_2_vconfig_vtype_vlmul_sign, ram_1_vconfig_vtype_vlmul_sign, ram_0_vconfig_vtype_vlmul_sign};
	wire [7:0] _GEN_3 = {ram_3_vconfig_vtype_vlmul_mag, ram_2_vconfig_vtype_vlmul_mag, ram_1_vconfig_vtype_vlmul_mag, ram_0_vconfig_vtype_vlmul_mag};
	wire [31:0] _GEN_4 = {ram_3_vstart, ram_2_vstart, ram_1_vstart, ram_0_vstart};
	wire [11:0] _GEN_5 = {ram_3_segstart, ram_2_segstart, ram_1_segstart, ram_0_segstart};
	wire [11:0] _GEN_6 = {ram_3_segend, ram_2_segend, ram_1_segend, ram_0_segend};
	wire [255:0] _GEN_7 = {ram_3_rs1_data, ram_2_rs1_data, ram_1_rs1_data, ram_0_rs1_data};
	wire [11:0] _GEN_8 = {ram_3_vat, ram_2_vat, ram_1_vat, ram_0_vat};
	wire [11:0] _GEN_9 = {ram_3_rm, ram_2_rm, ram_1_rm, ram_0_rm};
	wire [7:0] _GEN_10 = {ram_3_emul, ram_2_emul, ram_1_emul, ram_0_emul};
	wire [63:0] _GEN_11 = {ram_3_debug_id, ram_2_debug_id, ram_1_debug_id, ram_0_debug_id};
	wire [7:0] _GEN_12 = {ram_3_mop, ram_2_mop, ram_1_mop, ram_0_mop};
	wire do_deq = io_deq_ready & ~empty;
	wire do_enq = ~full & io_enq_valid;
	wire _GEN_13 = do_enq & (enq_ptr_value == 2'h0);
	wire _GEN_14 = do_enq & (enq_ptr_value == 2'h1);
	wire _GEN_15 = do_enq & (enq_ptr_value == 2'h2);
	wire _GEN_16 = do_enq & (&enq_ptr_value);
	always @(posedge clock) begin
		if (reset) begin
			valids_0 <= 1'h0;
			valids_1 <= 1'h0;
			valids_2 <= 1'h0;
			valids_3 <= 1'h0;
			enq_ptr_value <= 2'h0;
			deq_ptr_value <= 2'h0;
			maybe_full <= 1'h0;
		end
		else begin
			valids_0 <= _GEN_13 | (~(do_deq & (deq_ptr_value == 2'h0)) & valids_0);
			valids_1 <= _GEN_14 | (~(do_deq & (deq_ptr_value == 2'h1)) & valids_1);
			valids_2 <= _GEN_15 | (~(do_deq & (deq_ptr_value == 2'h2)) & valids_2);
			valids_3 <= _GEN_16 | (~(do_deq & (&deq_ptr_value)) & valids_3);
			if (do_enq)
				enq_ptr_value <= enq_ptr_value + 2'h1;
			if (do_deq)
				deq_ptr_value <= deq_ptr_value + 2'h1;
			if (~(do_enq == do_deq))
				maybe_full <= do_enq;
		end
		if (_GEN_13) begin
			ram_0_bits <= io_enq_bits_bits;
			ram_0_vconfig_vl <= io_enq_bits_vconfig_vl;
			ram_0_vconfig_vtype_vsew <= io_enq_bits_vconfig_vtype_vsew;
			ram_0_vconfig_vtype_vlmul_sign <= io_enq_bits_vconfig_vtype_vlmul_sign;
			ram_0_vconfig_vtype_vlmul_mag <= io_enq_bits_vconfig_vtype_vlmul_mag;
			ram_0_vstart <= io_enq_bits_vstart;
			ram_0_segstart <= io_enq_bits_segstart;
			ram_0_segend <= io_enq_bits_segend;
			ram_0_rs1_data <= io_enq_bits_rs1_data;
			ram_0_vat <= io_enq_bits_vat;
			ram_0_rm <= io_enq_bits_rm;
			ram_0_emul <= io_enq_bits_emul;
			ram_0_debug_id <= io_enq_bits_debug_id;
			ram_0_mop <= io_enq_bits_mop;
		end
		if (_GEN_14) begin
			ram_1_bits <= io_enq_bits_bits;
			ram_1_vconfig_vl <= io_enq_bits_vconfig_vl;
			ram_1_vconfig_vtype_vsew <= io_enq_bits_vconfig_vtype_vsew;
			ram_1_vconfig_vtype_vlmul_sign <= io_enq_bits_vconfig_vtype_vlmul_sign;
			ram_1_vconfig_vtype_vlmul_mag <= io_enq_bits_vconfig_vtype_vlmul_mag;
			ram_1_vstart <= io_enq_bits_vstart;
			ram_1_segstart <= io_enq_bits_segstart;
			ram_1_segend <= io_enq_bits_segend;
			ram_1_rs1_data <= io_enq_bits_rs1_data;
			ram_1_vat <= io_enq_bits_vat;
			ram_1_rm <= io_enq_bits_rm;
			ram_1_emul <= io_enq_bits_emul;
			ram_1_debug_id <= io_enq_bits_debug_id;
			ram_1_mop <= io_enq_bits_mop;
		end
		if (_GEN_15) begin
			ram_2_bits <= io_enq_bits_bits;
			ram_2_vconfig_vl <= io_enq_bits_vconfig_vl;
			ram_2_vconfig_vtype_vsew <= io_enq_bits_vconfig_vtype_vsew;
			ram_2_vconfig_vtype_vlmul_sign <= io_enq_bits_vconfig_vtype_vlmul_sign;
			ram_2_vconfig_vtype_vlmul_mag <= io_enq_bits_vconfig_vtype_vlmul_mag;
			ram_2_vstart <= io_enq_bits_vstart;
			ram_2_segstart <= io_enq_bits_segstart;
			ram_2_segend <= io_enq_bits_segend;
			ram_2_rs1_data <= io_enq_bits_rs1_data;
			ram_2_vat <= io_enq_bits_vat;
			ram_2_rm <= io_enq_bits_rm;
			ram_2_emul <= io_enq_bits_emul;
			ram_2_debug_id <= io_enq_bits_debug_id;
			ram_2_mop <= io_enq_bits_mop;
		end
		if (_GEN_16) begin
			ram_3_bits <= io_enq_bits_bits;
			ram_3_vconfig_vl <= io_enq_bits_vconfig_vl;
			ram_3_vconfig_vtype_vsew <= io_enq_bits_vconfig_vtype_vsew;
			ram_3_vconfig_vtype_vlmul_sign <= io_enq_bits_vconfig_vtype_vlmul_sign;
			ram_3_vconfig_vtype_vlmul_mag <= io_enq_bits_vconfig_vtype_vlmul_mag;
			ram_3_vstart <= io_enq_bits_vstart;
			ram_3_segstart <= io_enq_bits_segstart;
			ram_3_segend <= io_enq_bits_segend;
			ram_3_rs1_data <= io_enq_bits_rs1_data;
			ram_3_vat <= io_enq_bits_vat;
			ram_3_rm <= io_enq_bits_rm;
			ram_3_emul <= io_enq_bits_emul;
			ram_3_debug_id <= io_enq_bits_debug_id;
			ram_3_mop <= io_enq_bits_mop;
		end
	end
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_bits = _GEN[deq_ptr_value * 32+:32];
	assign io_deq_bits_vconfig_vl = _GEN_0[deq_ptr_value * 9+:9];
	assign io_deq_bits_vconfig_vtype_vsew = _GEN_1[deq_ptr_value * 3+:3];
	assign io_deq_bits_vconfig_vtype_vlmul_sign = _GEN_2[deq_ptr_value];
	assign io_deq_bits_vconfig_vtype_vlmul_mag = _GEN_3[deq_ptr_value * 2+:2];
	assign io_deq_bits_vstart = _GEN_4[deq_ptr_value * 8+:8];
	assign io_deq_bits_segstart = _GEN_5[deq_ptr_value * 3+:3];
	assign io_deq_bits_segend = _GEN_6[deq_ptr_value * 3+:3];
	assign io_deq_bits_rs1_data = _GEN_7[deq_ptr_value * 64+:64];
	assign io_deq_bits_vat = _GEN_8[deq_ptr_value * 3+:3];
	assign io_deq_bits_rm = _GEN_9[deq_ptr_value * 3+:3];
	assign io_deq_bits_emul = _GEN_10[deq_ptr_value * 2+:2];
	assign io_deq_bits_debug_id = _GEN_11[deq_ptr_value * 16+:16];
	assign io_deq_bits_mop = _GEN_12[deq_ptr_value * 2+:2];
	assign io_peek_0_valid = valids_0;
	assign io_peek_0_bits_bits = ram_0_bits;
	assign io_peek_1_valid = valids_1;
	assign io_peek_1_bits_bits = ram_1_bits;
	assign io_peek_2_valid = valids_2;
	assign io_peek_2_bits_bits = ram_2_bits;
	assign io_peek_3_valid = valids_3;
	assign io_peek_3_bits_bits = ram_3_bits;
endmodule
module DCEQueue_1 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_head,
	io_enq_bits_tail,
	io_enq_bits_data_0,
	io_enq_bits_data_1,
	io_enq_bits_data_2,
	io_enq_bits_data_3,
	io_enq_bits_data_4,
	io_enq_bits_data_5,
	io_enq_bits_data_6,
	io_enq_bits_data_7,
	io_enq_bits_data_8,
	io_enq_bits_data_9,
	io_enq_bits_data_10,
	io_enq_bits_data_11,
	io_enq_bits_data_12,
	io_enq_bits_data_13,
	io_enq_bits_data_14,
	io_enq_bits_data_15,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_head,
	io_deq_bits_tail,
	io_deq_bits_data_0,
	io_deq_bits_data_1,
	io_deq_bits_data_2,
	io_deq_bits_data_3,
	io_deq_bits_data_4,
	io_deq_bits_data_5,
	io_deq_bits_data_6,
	io_deq_bits_data_7,
	io_deq_bits_data_8,
	io_deq_bits_data_9,
	io_deq_bits_data_10,
	io_deq_bits_data_11,
	io_deq_bits_data_12,
	io_deq_bits_data_13,
	io_deq_bits_data_14,
	io_deq_bits_data_15
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [3:0] io_enq_bits_head;
	input [3:0] io_enq_bits_tail;
	input [7:0] io_enq_bits_data_0;
	input [7:0] io_enq_bits_data_1;
	input [7:0] io_enq_bits_data_2;
	input [7:0] io_enq_bits_data_3;
	input [7:0] io_enq_bits_data_4;
	input [7:0] io_enq_bits_data_5;
	input [7:0] io_enq_bits_data_6;
	input [7:0] io_enq_bits_data_7;
	input [7:0] io_enq_bits_data_8;
	input [7:0] io_enq_bits_data_9;
	input [7:0] io_enq_bits_data_10;
	input [7:0] io_enq_bits_data_11;
	input [7:0] io_enq_bits_data_12;
	input [7:0] io_enq_bits_data_13;
	input [7:0] io_enq_bits_data_14;
	input [7:0] io_enq_bits_data_15;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [3:0] io_deq_bits_head;
	output wire [3:0] io_deq_bits_tail;
	output wire [7:0] io_deq_bits_data_0;
	output wire [7:0] io_deq_bits_data_1;
	output wire [7:0] io_deq_bits_data_2;
	output wire [7:0] io_deq_bits_data_3;
	output wire [7:0] io_deq_bits_data_4;
	output wire [7:0] io_deq_bits_data_5;
	output wire [7:0] io_deq_bits_data_6;
	output wire [7:0] io_deq_bits_data_7;
	output wire [7:0] io_deq_bits_data_8;
	output wire [7:0] io_deq_bits_data_9;
	output wire [7:0] io_deq_bits_data_10;
	output wire [7:0] io_deq_bits_data_11;
	output wire [7:0] io_deq_bits_data_12;
	output wire [7:0] io_deq_bits_data_13;
	output wire [7:0] io_deq_bits_data_14;
	output wire [7:0] io_deq_bits_data_15;
	reg [3:0] ram_0_head;
	reg [3:0] ram_0_tail;
	reg [7:0] ram_0_data_0;
	reg [7:0] ram_0_data_1;
	reg [7:0] ram_0_data_2;
	reg [7:0] ram_0_data_3;
	reg [7:0] ram_0_data_4;
	reg [7:0] ram_0_data_5;
	reg [7:0] ram_0_data_6;
	reg [7:0] ram_0_data_7;
	reg [7:0] ram_0_data_8;
	reg [7:0] ram_0_data_9;
	reg [7:0] ram_0_data_10;
	reg [7:0] ram_0_data_11;
	reg [7:0] ram_0_data_12;
	reg [7:0] ram_0_data_13;
	reg [7:0] ram_0_data_14;
	reg [7:0] ram_0_data_15;
	reg [3:0] ram_1_head;
	reg [3:0] ram_1_tail;
	reg [7:0] ram_1_data_0;
	reg [7:0] ram_1_data_1;
	reg [7:0] ram_1_data_2;
	reg [7:0] ram_1_data_3;
	reg [7:0] ram_1_data_4;
	reg [7:0] ram_1_data_5;
	reg [7:0] ram_1_data_6;
	reg [7:0] ram_1_data_7;
	reg [7:0] ram_1_data_8;
	reg [7:0] ram_1_data_9;
	reg [7:0] ram_1_data_10;
	reg [7:0] ram_1_data_11;
	reg [7:0] ram_1_data_12;
	reg [7:0] ram_1_data_13;
	reg [7:0] ram_1_data_14;
	reg [7:0] ram_1_data_15;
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
			ram_0_data_0 <= io_enq_bits_data_0;
			ram_0_data_1 <= io_enq_bits_data_1;
			ram_0_data_2 <= io_enq_bits_data_2;
			ram_0_data_3 <= io_enq_bits_data_3;
			ram_0_data_4 <= io_enq_bits_data_4;
			ram_0_data_5 <= io_enq_bits_data_5;
			ram_0_data_6 <= io_enq_bits_data_6;
			ram_0_data_7 <= io_enq_bits_data_7;
			ram_0_data_8 <= io_enq_bits_data_8;
			ram_0_data_9 <= io_enq_bits_data_9;
			ram_0_data_10 <= io_enq_bits_data_10;
			ram_0_data_11 <= io_enq_bits_data_11;
			ram_0_data_12 <= io_enq_bits_data_12;
			ram_0_data_13 <= io_enq_bits_data_13;
			ram_0_data_14 <= io_enq_bits_data_14;
			ram_0_data_15 <= io_enq_bits_data_15;
		end
		if (do_enq & wrap_1) begin
			ram_1_head <= io_enq_bits_head;
			ram_1_tail <= io_enq_bits_tail;
			ram_1_data_0 <= io_enq_bits_data_0;
			ram_1_data_1 <= io_enq_bits_data_1;
			ram_1_data_2 <= io_enq_bits_data_2;
			ram_1_data_3 <= io_enq_bits_data_3;
			ram_1_data_4 <= io_enq_bits_data_4;
			ram_1_data_5 <= io_enq_bits_data_5;
			ram_1_data_6 <= io_enq_bits_data_6;
			ram_1_data_7 <= io_enq_bits_data_7;
			ram_1_data_8 <= io_enq_bits_data_8;
			ram_1_data_9 <= io_enq_bits_data_9;
			ram_1_data_10 <= io_enq_bits_data_10;
			ram_1_data_11 <= io_enq_bits_data_11;
			ram_1_data_12 <= io_enq_bits_data_12;
			ram_1_data_13 <= io_enq_bits_data_13;
			ram_1_data_14 <= io_enq_bits_data_14;
			ram_1_data_15 <= io_enq_bits_data_15;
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
	assign io_deq_bits_data_0 = (wrap ? ram_1_data_0 : ram_0_data_0);
	assign io_deq_bits_data_1 = (wrap ? ram_1_data_1 : ram_0_data_1);
	assign io_deq_bits_data_2 = (wrap ? ram_1_data_2 : ram_0_data_2);
	assign io_deq_bits_data_3 = (wrap ? ram_1_data_3 : ram_0_data_3);
	assign io_deq_bits_data_4 = (wrap ? ram_1_data_4 : ram_0_data_4);
	assign io_deq_bits_data_5 = (wrap ? ram_1_data_5 : ram_0_data_5);
	assign io_deq_bits_data_6 = (wrap ? ram_1_data_6 : ram_0_data_6);
	assign io_deq_bits_data_7 = (wrap ? ram_1_data_7 : ram_0_data_7);
	assign io_deq_bits_data_8 = (wrap ? ram_1_data_8 : ram_0_data_8);
	assign io_deq_bits_data_9 = (wrap ? ram_1_data_9 : ram_0_data_9);
	assign io_deq_bits_data_10 = (wrap ? ram_1_data_10 : ram_0_data_10);
	assign io_deq_bits_data_11 = (wrap ? ram_1_data_11 : ram_0_data_11);
	assign io_deq_bits_data_12 = (wrap ? ram_1_data_12 : ram_0_data_12);
	assign io_deq_bits_data_13 = (wrap ? ram_1_data_13 : ram_0_data_13);
	assign io_deq_bits_data_14 = (wrap ? ram_1_data_14 : ram_0_data_14);
	assign io_deq_bits_data_15 = (wrap ? ram_1_data_15 : ram_0_data_15);
endmodule
module DCEQueue_2 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_tail,
	io_enq_bits_data_0,
	io_enq_bits_data_1,
	io_enq_bits_data_2,
	io_enq_bits_data_3,
	io_enq_bits_data_4,
	io_enq_bits_data_5,
	io_enq_bits_data_6,
	io_enq_bits_data_7,
	io_enq_bits_data_8,
	io_enq_bits_data_9,
	io_enq_bits_data_10,
	io_enq_bits_data_11,
	io_enq_bits_data_12,
	io_enq_bits_data_13,
	io_enq_bits_data_14,
	io_enq_bits_data_15,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_tail,
	io_deq_bits_data_0,
	io_deq_bits_data_1,
	io_deq_bits_data_2,
	io_deq_bits_data_3,
	io_deq_bits_data_4,
	io_deq_bits_data_5,
	io_deq_bits_data_6,
	io_deq_bits_data_7,
	io_deq_bits_data_8,
	io_deq_bits_data_9,
	io_deq_bits_data_10,
	io_deq_bits_data_11,
	io_deq_bits_data_12,
	io_deq_bits_data_13,
	io_deq_bits_data_14,
	io_deq_bits_data_15
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [3:0] io_enq_bits_tail;
	input io_enq_bits_data_0;
	input io_enq_bits_data_1;
	input io_enq_bits_data_2;
	input io_enq_bits_data_3;
	input io_enq_bits_data_4;
	input io_enq_bits_data_5;
	input io_enq_bits_data_6;
	input io_enq_bits_data_7;
	input io_enq_bits_data_8;
	input io_enq_bits_data_9;
	input io_enq_bits_data_10;
	input io_enq_bits_data_11;
	input io_enq_bits_data_12;
	input io_enq_bits_data_13;
	input io_enq_bits_data_14;
	input io_enq_bits_data_15;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [3:0] io_deq_bits_tail;
	output wire io_deq_bits_data_0;
	output wire io_deq_bits_data_1;
	output wire io_deq_bits_data_2;
	output wire io_deq_bits_data_3;
	output wire io_deq_bits_data_4;
	output wire io_deq_bits_data_5;
	output wire io_deq_bits_data_6;
	output wire io_deq_bits_data_7;
	output wire io_deq_bits_data_8;
	output wire io_deq_bits_data_9;
	output wire io_deq_bits_data_10;
	output wire io_deq_bits_data_11;
	output wire io_deq_bits_data_12;
	output wire io_deq_bits_data_13;
	output wire io_deq_bits_data_14;
	output wire io_deq_bits_data_15;
	reg [3:0] ram_0_tail;
	reg ram_0_data_0;
	reg ram_0_data_1;
	reg ram_0_data_2;
	reg ram_0_data_3;
	reg ram_0_data_4;
	reg ram_0_data_5;
	reg ram_0_data_6;
	reg ram_0_data_7;
	reg ram_0_data_8;
	reg ram_0_data_9;
	reg ram_0_data_10;
	reg ram_0_data_11;
	reg ram_0_data_12;
	reg ram_0_data_13;
	reg ram_0_data_14;
	reg ram_0_data_15;
	reg [3:0] ram_1_tail;
	reg ram_1_data_0;
	reg ram_1_data_1;
	reg ram_1_data_2;
	reg ram_1_data_3;
	reg ram_1_data_4;
	reg ram_1_data_5;
	reg ram_1_data_6;
	reg ram_1_data_7;
	reg ram_1_data_8;
	reg ram_1_data_9;
	reg ram_1_data_10;
	reg ram_1_data_11;
	reg ram_1_data_12;
	reg ram_1_data_13;
	reg ram_1_data_14;
	reg ram_1_data_15;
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
			ram_0_tail <= io_enq_bits_tail;
			ram_0_data_0 <= io_enq_bits_data_0;
			ram_0_data_1 <= io_enq_bits_data_1;
			ram_0_data_2 <= io_enq_bits_data_2;
			ram_0_data_3 <= io_enq_bits_data_3;
			ram_0_data_4 <= io_enq_bits_data_4;
			ram_0_data_5 <= io_enq_bits_data_5;
			ram_0_data_6 <= io_enq_bits_data_6;
			ram_0_data_7 <= io_enq_bits_data_7;
			ram_0_data_8 <= io_enq_bits_data_8;
			ram_0_data_9 <= io_enq_bits_data_9;
			ram_0_data_10 <= io_enq_bits_data_10;
			ram_0_data_11 <= io_enq_bits_data_11;
			ram_0_data_12 <= io_enq_bits_data_12;
			ram_0_data_13 <= io_enq_bits_data_13;
			ram_0_data_14 <= io_enq_bits_data_14;
			ram_0_data_15 <= io_enq_bits_data_15;
		end
		if (do_enq & wrap_1) begin
			ram_1_tail <= io_enq_bits_tail;
			ram_1_data_0 <= io_enq_bits_data_0;
			ram_1_data_1 <= io_enq_bits_data_1;
			ram_1_data_2 <= io_enq_bits_data_2;
			ram_1_data_3 <= io_enq_bits_data_3;
			ram_1_data_4 <= io_enq_bits_data_4;
			ram_1_data_5 <= io_enq_bits_data_5;
			ram_1_data_6 <= io_enq_bits_data_6;
			ram_1_data_7 <= io_enq_bits_data_7;
			ram_1_data_8 <= io_enq_bits_data_8;
			ram_1_data_9 <= io_enq_bits_data_9;
			ram_1_data_10 <= io_enq_bits_data_10;
			ram_1_data_11 <= io_enq_bits_data_11;
			ram_1_data_12 <= io_enq_bits_data_12;
			ram_1_data_13 <= io_enq_bits_data_13;
			ram_1_data_14 <= io_enq_bits_data_14;
			ram_1_data_15 <= io_enq_bits_data_15;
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
	assign io_deq_bits_tail = (wrap ? ram_1_tail : ram_0_tail);
	assign io_deq_bits_data_0 = (wrap ? ram_1_data_0 : ram_0_data_0);
	assign io_deq_bits_data_1 = (wrap ? ram_1_data_1 : ram_0_data_1);
	assign io_deq_bits_data_2 = (wrap ? ram_1_data_2 : ram_0_data_2);
	assign io_deq_bits_data_3 = (wrap ? ram_1_data_3 : ram_0_data_3);
	assign io_deq_bits_data_4 = (wrap ? ram_1_data_4 : ram_0_data_4);
	assign io_deq_bits_data_5 = (wrap ? ram_1_data_5 : ram_0_data_5);
	assign io_deq_bits_data_6 = (wrap ? ram_1_data_6 : ram_0_data_6);
	assign io_deq_bits_data_7 = (wrap ? ram_1_data_7 : ram_0_data_7);
	assign io_deq_bits_data_8 = (wrap ? ram_1_data_8 : ram_0_data_8);
	assign io_deq_bits_data_9 = (wrap ? ram_1_data_9 : ram_0_data_9);
	assign io_deq_bits_data_10 = (wrap ? ram_1_data_10 : ram_0_data_10);
	assign io_deq_bits_data_11 = (wrap ? ram_1_data_11 : ram_0_data_11);
	assign io_deq_bits_data_12 = (wrap ? ram_1_data_12 : ram_0_data_12);
	assign io_deq_bits_data_13 = (wrap ? ram_1_data_13 : ram_0_data_13);
	assign io_deq_bits_data_14 = (wrap ? ram_1_data_14 : ram_0_data_14);
	assign io_deq_bits_data_15 = (wrap ? ram_1_data_15 : ram_0_data_15);
endmodule
module DCEQueue_3 (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_slide,
	io_enq_bits_eidx,
	io_enq_bits_rvs2_eew,
	io_enq_bits_sew,
	io_enq_bits_vl,
	io_enq_bits_tail,
	io_enq_bits_gather_vreg,
	io_enq_bits_rvs2_data,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_slide,
	io_deq_bits_eidx,
	io_deq_bits_rvs2_eew,
	io_deq_bits_sew,
	io_deq_bits_vl,
	io_deq_bits_tail,
	io_deq_bits_gather_vreg,
	io_deq_bits_rvs2_data
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input io_enq_bits_slide;
	input [7:0] io_enq_bits_eidx;
	input [1:0] io_enq_bits_rvs2_eew;
	input [1:0] io_enq_bits_sew;
	input [8:0] io_enq_bits_vl;
	input io_enq_bits_tail;
	input [4:0] io_enq_bits_gather_vreg;
	input [127:0] io_enq_bits_rvs2_data;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire io_deq_bits_slide;
	output wire [7:0] io_deq_bits_eidx;
	output wire [1:0] io_deq_bits_rvs2_eew;
	output wire [1:0] io_deq_bits_sew;
	output wire [8:0] io_deq_bits_vl;
	output wire io_deq_bits_tail;
	output wire [4:0] io_deq_bits_gather_vreg;
	output wire [127:0] io_deq_bits_rvs2_data;
	reg ram_0_slide;
	reg [7:0] ram_0_eidx;
	reg [1:0] ram_0_rvs2_eew;
	reg [1:0] ram_0_sew;
	reg [8:0] ram_0_vl;
	reg ram_0_tail;
	reg [4:0] ram_0_gather_vreg;
	reg [127:0] ram_0_rvs2_data;
	reg ram_1_slide;
	reg [7:0] ram_1_eidx;
	reg [1:0] ram_1_rvs2_eew;
	reg [1:0] ram_1_sew;
	reg [8:0] ram_1_vl;
	reg ram_1_tail;
	reg [4:0] ram_1_gather_vreg;
	reg [127:0] ram_1_rvs2_data;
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
			ram_0_slide <= io_enq_bits_slide;
			ram_0_eidx <= io_enq_bits_eidx;
			ram_0_rvs2_eew <= io_enq_bits_rvs2_eew;
			ram_0_sew <= io_enq_bits_sew;
			ram_0_vl <= io_enq_bits_vl;
			ram_0_tail <= io_enq_bits_tail;
			ram_0_gather_vreg <= io_enq_bits_gather_vreg;
			ram_0_rvs2_data <= io_enq_bits_rvs2_data;
		end
		if (do_enq & wrap_1) begin
			ram_1_slide <= io_enq_bits_slide;
			ram_1_eidx <= io_enq_bits_eidx;
			ram_1_rvs2_eew <= io_enq_bits_rvs2_eew;
			ram_1_sew <= io_enq_bits_sew;
			ram_1_vl <= io_enq_bits_vl;
			ram_1_tail <= io_enq_bits_tail;
			ram_1_gather_vreg <= io_enq_bits_gather_vreg;
			ram_1_rvs2_data <= io_enq_bits_rvs2_data;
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
	assign io_deq_bits_slide = (wrap ? ram_1_slide : ram_0_slide);
	assign io_deq_bits_eidx = (wrap ? ram_1_eidx : ram_0_eidx);
	assign io_deq_bits_rvs2_eew = (wrap ? ram_1_rvs2_eew : ram_0_rvs2_eew);
	assign io_deq_bits_sew = (wrap ? ram_1_sew : ram_0_sew);
	assign io_deq_bits_vl = (wrap ? ram_1_vl : ram_0_vl);
	assign io_deq_bits_tail = (wrap ? ram_1_tail : ram_0_tail);
	assign io_deq_bits_gather_vreg = (wrap ? ram_1_gather_vreg : ram_0_gather_vreg);
	assign io_deq_bits_rvs2_data = (wrap ? ram_1_rvs2_data : ram_0_rvs2_data);
endmodule
module DivSqrtRawFN_small_e11_s53 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a_isNaN,
	io_a_isInf,
	io_a_isZero,
	io_a_sign,
	io_a_sExp,
	io_a_sig,
	io_b_isNaN,
	io_b_isInf,
	io_b_isZero,
	io_b_sign,
	io_b_sExp,
	io_b_sig,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input io_a_isNaN;
	input io_a_isInf;
	input io_a_isZero;
	input io_a_sign;
	input [12:0] io_a_sExp;
	input [53:0] io_a_sig;
	input io_b_isNaN;
	input io_b_isInf;
	input io_b_isZero;
	input io_b_sign;
	input [12:0] io_b_sExp;
	input [53:0] io_b_sig;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [12:0] io_rawOut_sExp;
	output wire [55:0] io_rawOut_sig;
	reg [5:0] cycleNum;
	reg inReady;
	reg rawOutValid;
	reg sqrtOp_Z;
	reg majorExc_Z;
	reg isNaN_Z;
	reg isInf_Z;
	reg isZero_Z;
	reg sign_Z;
	reg [12:0] sExp_Z;
	reg [52:0] fractB_Z;
	reg [2:0] roundingMode_Z;
	reg [54:0] rem_Z;
	reg notZeroRem_Z;
	reg [54:0] sigX_Z;
	wire specialCaseA_S = (io_a_isNaN | io_a_isInf) | io_a_isZero;
	wire normalCase_S = (io_sqrtOp ? ~specialCaseA_S & ~io_a_sign : ~specialCaseA_S & ~((io_b_isNaN | io_b_isInf) | io_b_isZero));
	wire skipCycle2 = (cycleNum == 6'h03) & sigX_Z[54];
	wire notSigNaNIn_invalidExc_S_div = (io_a_isZero & io_b_isZero) | (io_a_isInf & io_b_isInf);
	wire notSigNaNIn_invalidExc_S_sqrt = (~io_a_isNaN & ~io_a_isZero) & io_a_sign;
	wire [13:0] sExpQuot_S_div = {io_a_sExp[12], io_a_sExp} + {{3 {io_b_sExp[11]}}, ~io_b_sExp[10:0]};
	wire [52:0] _fractB_Z_T_4 = (inReady & ~io_sqrtOp ? {io_b_sig[51:0], 1'h0} : 53'h00000000000000);
	wire _fractB_Z_T_10 = inReady & io_sqrtOp;
	wire [63:0] _bitMask_T = 64'h0000000000000001 << cycleNum;
	wire oddSqrt_S = io_sqrtOp & io_a_sExp[0];
	wire entering = inReady & io_inValid;
	wire _sigX_Z_T_7 = inReady & oddSqrt_S;
	wire [55:0] rem = ({1'h0, (inReady & ~oddSqrt_S ? {io_a_sig, 1'h0} : 55'h00000000000000)} | (_sigX_Z_T_7 ? {io_a_sig[52:51] - 2'h1, io_a_sig[50:0], 3'h0} : 56'h00000000000000)) | (inReady ? 56'h00000000000000 : {rem_Z, 1'h0});
	wire [54:0] _trialTerm_T_3 = (inReady & ~io_sqrtOp ? {io_b_sig, 1'h0} : 55'h00000000000000);
	wire [54:0] _trialTerm_T_9 = {_trialTerm_T_3[54], _trialTerm_T_3[53:0] | {(inReady & io_sqrtOp) & ~io_a_sExp[0], 53'h00000000000000}} | (_sigX_Z_T_7 ? 55'h50000000000000 : 55'h00000000000000);
	wire [57:0] trialRem = {2'h0, rem} - {2'h0, {1'h0, _trialTerm_T_9[54], _trialTerm_T_9[53] | (~inReady & ~sqrtOp_Z), _trialTerm_T_9[52:0] | (inReady ? 53'h00000000000000 : fractB_Z)} | (~inReady & sqrtOp_Z ? {sigX_Z, 1'h0} : 56'h00000000000000)};
	wire newBit = $signed(trialRem) > -58'sh000000000000001;
	wire _GEN = entering | ~inReady;
	wire [5:0] _cycleNum_T_15 = ({5'h00, entering & ~normalCase_S} | (entering & normalCase_S ? (io_sqrtOp ? (io_a_sExp[0] ? 6'h35 : 6'h36) : 6'h37) : 6'h00)) | (entering | skipCycle2 ? 6'h00 : cycleNum - 6'h01);
	wire [54:0] _sigX_Z_T_3 = (inReady & ~io_sqrtOp ? {newBit, 54'h00000000000000} : 55'h00000000000000);
	wire [53:0] _GEN_0 = _sigX_Z_T_3[53:0] | {inReady & io_sqrtOp, 53'h00000000000000};
	always @(posedge clock) begin
		if (reset) begin
			cycleNum <= 6'h00;
			inReady <= 1'h1;
			rawOutValid <= 1'h0;
		end
		else if (|cycleNum | entering) begin
			cycleNum <= {_cycleNum_T_15[5:1], _cycleNum_T_15[0] | skipCycle2};
			inReady <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 6'h01) < 6'h02))) | skipCycle2;
			rawOutValid <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 6'h01) == 6'h01))) | skipCycle2;
		end
		if (entering) begin
			sqrtOp_Z <= io_sqrtOp;
			majorExc_Z <= (io_sqrtOp ? (io_a_isNaN & ~io_a_sig[51]) | notSigNaNIn_invalidExc_S_sqrt : (((io_a_isNaN & ~io_a_sig[51]) | (io_b_isNaN & ~io_b_sig[51])) | notSigNaNIn_invalidExc_S_div) | ((~io_a_isNaN & ~io_a_isInf) & io_b_isZero));
			isNaN_Z <= (io_sqrtOp ? io_a_isNaN | notSigNaNIn_invalidExc_S_sqrt : (io_a_isNaN | io_b_isNaN) | notSigNaNIn_invalidExc_S_div);
			isInf_Z <= (~io_sqrtOp & io_b_isZero) | io_a_isInf;
			isZero_Z <= (~io_sqrtOp & io_b_isInf) | io_a_isZero;
			sign_Z <= io_a_sign ^ (~io_sqrtOp & io_b_sign);
			sExp_Z <= (io_sqrtOp ? {io_a_sExp[12], io_a_sExp[12:1]} + 13'h0400 : {($signed(sExpQuot_S_div) > 14'sh0dff ? 4'h6 : sExpQuot_S_div[12:9]), sExpQuot_S_div[8:0]});
			roundingMode_Z <= io_roundingMode;
		end
		if (entering | (~inReady & sqrtOp_Z))
			fractB_Z <= {_fractB_Z_T_4[52] | (_fractB_Z_T_10 & ~io_a_sExp[0]), (_fractB_Z_T_4[51:0] | {_fractB_Z_T_10 & io_a_sExp[0], 51'h0000000000000}) | (inReady ? 52'h0000000000000 : fractB_Z[52:1])};
		if (_GEN) begin
			rem_Z <= (newBit ? trialRem[54:0] : rem[54:0]);
			sigX_Z <= ({_sigX_Z_T_3[54], _GEN_0[53], _GEN_0[52:0] | (_sigX_Z_T_7 ? {newBit, 52'h0000000000000} : 53'h00000000000000)} | (inReady ? 55'h00000000000000 : sigX_Z)) | (~inReady & newBit ? _bitMask_T[56:2] : 55'h00000000000000);
		end
		if (_GEN & (inReady | newBit))
			notZeroRem_Z <= |trialRem;
	end
	assign io_inReady = inReady;
	assign io_rawOutValid_div = rawOutValid & ~sqrtOp_Z;
	assign io_rawOutValid_sqrt = rawOutValid & sqrtOp_Z;
	assign io_roundingModeOut = roundingMode_Z;
	assign io_invalidExc = majorExc_Z & isNaN_Z;
	assign io_infiniteExc = majorExc_Z & ~isNaN_Z;
	assign io_rawOut_isNaN = isNaN_Z;
	assign io_rawOut_isInf = isInf_Z;
	assign io_rawOut_isZero = isZero_Z;
	assign io_rawOut_sign = sign_Z;
	assign io_rawOut_sExp = sExp_Z;
	assign io_rawOut_sig = {sigX_Z, notZeroRem_Z};
endmodule
module DivSqrtRawFN_small_e5_s11 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a_isNaN,
	io_a_isInf,
	io_a_isZero,
	io_a_sign,
	io_a_sExp,
	io_a_sig,
	io_b_isNaN,
	io_b_isInf,
	io_b_isZero,
	io_b_sign,
	io_b_sExp,
	io_b_sig,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input io_a_isNaN;
	input io_a_isInf;
	input io_a_isZero;
	input io_a_sign;
	input [6:0] io_a_sExp;
	input [11:0] io_a_sig;
	input io_b_isNaN;
	input io_b_isInf;
	input io_b_isZero;
	input io_b_sign;
	input [6:0] io_b_sExp;
	input [11:0] io_b_sig;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [6:0] io_rawOut_sExp;
	output wire [13:0] io_rawOut_sig;
	reg [3:0] cycleNum;
	reg inReady;
	reg rawOutValid;
	reg sqrtOp_Z;
	reg majorExc_Z;
	reg isNaN_Z;
	reg isInf_Z;
	reg isZero_Z;
	reg sign_Z;
	reg [6:0] sExp_Z;
	reg [10:0] fractB_Z;
	reg [2:0] roundingMode_Z;
	reg [12:0] rem_Z;
	reg notZeroRem_Z;
	reg [12:0] sigX_Z;
	wire specialCaseA_S = (io_a_isNaN | io_a_isInf) | io_a_isZero;
	wire normalCase_S = (io_sqrtOp ? ~specialCaseA_S & ~io_a_sign : ~specialCaseA_S & ~((io_b_isNaN | io_b_isInf) | io_b_isZero));
	wire skipCycle2 = (cycleNum == 4'h3) & sigX_Z[12];
	wire notSigNaNIn_invalidExc_S_div = (io_a_isZero & io_b_isZero) | (io_a_isInf & io_b_isInf);
	wire notSigNaNIn_invalidExc_S_sqrt = (~io_a_isNaN & ~io_a_isZero) & io_a_sign;
	wire [7:0] sExpQuot_S_div = {io_a_sExp[6], io_a_sExp} + {{3 {io_b_sExp[5]}}, ~io_b_sExp[4:0]};
	wire [10:0] _fractB_Z_T_4 = (inReady & ~io_sqrtOp ? {io_b_sig[9:0], 1'h0} : 11'h000);
	wire _fractB_Z_T_10 = inReady & io_sqrtOp;
	wire [15:0] _bitMask_T = 16'h0001 << cycleNum;
	wire oddSqrt_S = io_sqrtOp & io_a_sExp[0];
	wire entering = inReady & io_inValid;
	wire _sigX_Z_T_7 = inReady & oddSqrt_S;
	wire [13:0] rem = ({1'h0, (inReady & ~oddSqrt_S ? {io_a_sig, 1'h0} : 13'h0000)} | (_sigX_Z_T_7 ? {io_a_sig[10:9] - 2'h1, io_a_sig[8:0], 3'h0} : 14'h0000)) | (inReady ? 14'h0000 : {rem_Z, 1'h0});
	wire [12:0] _trialTerm_T_3 = (inReady & ~io_sqrtOp ? {io_b_sig, 1'h0} : 13'h0000);
	wire [12:0] _trialTerm_T_9 = {_trialTerm_T_3[12], _trialTerm_T_3[11:0] | {(inReady & io_sqrtOp) & ~io_a_sExp[0], 11'h000}} | (_sigX_Z_T_7 ? 13'h1400 : 13'h0000);
	wire [15:0] trialRem = {2'h0, rem} - {2'h0, {1'h0, _trialTerm_T_9[12], _trialTerm_T_9[11] | (~inReady & ~sqrtOp_Z), _trialTerm_T_9[10:0] | (inReady ? 11'h000 : fractB_Z)} | (~inReady & sqrtOp_Z ? {sigX_Z, 1'h0} : 14'h0000)};
	wire newBit = $signed(trialRem) > -16'sh0001;
	wire _GEN = entering | ~inReady;
	wire [3:0] _cycleNum_T_15 = ({3'h0, entering & ~normalCase_S} | (entering & normalCase_S ? (io_sqrtOp ? (io_a_sExp[0] ? 4'hb : 4'hc) : 4'hd) : 4'h0)) | (entering | skipCycle2 ? 4'h0 : cycleNum - 4'h1);
	wire [12:0] _sigX_Z_T_3 = (inReady & ~io_sqrtOp ? {newBit, 12'h000} : 13'h0000);
	wire [11:0] _GEN_0 = _sigX_Z_T_3[11:0] | {inReady & io_sqrtOp, 11'h000};
	always @(posedge clock) begin
		if (reset) begin
			cycleNum <= 4'h0;
			inReady <= 1'h1;
			rawOutValid <= 1'h0;
		end
		else if (|cycleNum | entering) begin
			cycleNum <= {_cycleNum_T_15[3:1], _cycleNum_T_15[0] | skipCycle2};
			inReady <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 4'h1) < 4'h2))) | skipCycle2;
			rawOutValid <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 4'h1) == 4'h1))) | skipCycle2;
		end
		if (entering) begin
			sqrtOp_Z <= io_sqrtOp;
			majorExc_Z <= (io_sqrtOp ? (io_a_isNaN & ~io_a_sig[9]) | notSigNaNIn_invalidExc_S_sqrt : (((io_a_isNaN & ~io_a_sig[9]) | (io_b_isNaN & ~io_b_sig[9])) | notSigNaNIn_invalidExc_S_div) | ((~io_a_isNaN & ~io_a_isInf) & io_b_isZero));
			isNaN_Z <= (io_sqrtOp ? io_a_isNaN | notSigNaNIn_invalidExc_S_sqrt : (io_a_isNaN | io_b_isNaN) | notSigNaNIn_invalidExc_S_div);
			isInf_Z <= (~io_sqrtOp & io_b_isZero) | io_a_isInf;
			isZero_Z <= (~io_sqrtOp & io_b_isInf) | io_a_isZero;
			sign_Z <= io_a_sign ^ (~io_sqrtOp & io_b_sign);
			sExp_Z <= (io_sqrtOp ? {io_a_sExp[6], io_a_sExp[6:1]} + 7'h10 : {($signed(sExpQuot_S_div) > 8'sh37 ? 4'h6 : sExpQuot_S_div[6:3]), sExpQuot_S_div[2:0]});
			roundingMode_Z <= io_roundingMode;
		end
		if (entering | (~inReady & sqrtOp_Z))
			fractB_Z <= {_fractB_Z_T_4[10] | (_fractB_Z_T_10 & ~io_a_sExp[0]), (_fractB_Z_T_4[9:0] | {_fractB_Z_T_10 & io_a_sExp[0], 9'h000}) | (inReady ? 10'h000 : fractB_Z[10:1])};
		if (_GEN) begin
			rem_Z <= (newBit ? trialRem[12:0] : rem[12:0]);
			sigX_Z <= ({_sigX_Z_T_3[12], _GEN_0[11], _GEN_0[10:0] | (_sigX_Z_T_7 ? {newBit, 10'h000} : 11'h000)} | (inReady ? 13'h0000 : sigX_Z)) | (~inReady & newBit ? _bitMask_T[14:2] : 13'h0000);
		end
		if (_GEN & (inReady | newBit))
			notZeroRem_Z <= |trialRem;
	end
	assign io_inReady = inReady;
	assign io_rawOutValid_div = rawOutValid & ~sqrtOp_Z;
	assign io_rawOutValid_sqrt = rawOutValid & sqrtOp_Z;
	assign io_roundingModeOut = roundingMode_Z;
	assign io_invalidExc = majorExc_Z & isNaN_Z;
	assign io_infiniteExc = majorExc_Z & ~isNaN_Z;
	assign io_rawOut_isNaN = isNaN_Z;
	assign io_rawOut_isInf = isInf_Z;
	assign io_rawOut_isZero = isZero_Z;
	assign io_rawOut_sign = sign_Z;
	assign io_rawOut_sExp = sExp_Z;
	assign io_rawOut_sig = {sigX_Z, notZeroRem_Z};
endmodule
module DivSqrtRawFN_small_e8_s24 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a_isNaN,
	io_a_isInf,
	io_a_isZero,
	io_a_sign,
	io_a_sExp,
	io_a_sig,
	io_b_isNaN,
	io_b_isInf,
	io_b_isZero,
	io_b_sign,
	io_b_sExp,
	io_b_sig,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input io_a_isNaN;
	input io_a_isInf;
	input io_a_isZero;
	input io_a_sign;
	input [9:0] io_a_sExp;
	input [24:0] io_a_sig;
	input io_b_isNaN;
	input io_b_isInf;
	input io_b_isZero;
	input io_b_sign;
	input [9:0] io_b_sExp;
	input [24:0] io_b_sig;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [9:0] io_rawOut_sExp;
	output wire [26:0] io_rawOut_sig;
	reg [4:0] cycleNum;
	reg inReady;
	reg rawOutValid;
	reg sqrtOp_Z;
	reg majorExc_Z;
	reg isNaN_Z;
	reg isInf_Z;
	reg isZero_Z;
	reg sign_Z;
	reg [9:0] sExp_Z;
	reg [23:0] fractB_Z;
	reg [2:0] roundingMode_Z;
	reg [25:0] rem_Z;
	reg notZeroRem_Z;
	reg [25:0] sigX_Z;
	wire specialCaseA_S = (io_a_isNaN | io_a_isInf) | io_a_isZero;
	wire normalCase_S = (io_sqrtOp ? ~specialCaseA_S & ~io_a_sign : ~specialCaseA_S & ~((io_b_isNaN | io_b_isInf) | io_b_isZero));
	wire skipCycle2 = (cycleNum == 5'h03) & sigX_Z[25];
	wire notSigNaNIn_invalidExc_S_div = (io_a_isZero & io_b_isZero) | (io_a_isInf & io_b_isInf);
	wire notSigNaNIn_invalidExc_S_sqrt = (~io_a_isNaN & ~io_a_isZero) & io_a_sign;
	wire [10:0] sExpQuot_S_div = {io_a_sExp[9], io_a_sExp} + {{3 {io_b_sExp[8]}}, ~io_b_sExp[7:0]};
	wire [23:0] _fractB_Z_T_4 = (inReady & ~io_sqrtOp ? {io_b_sig[22:0], 1'h0} : 24'h000000);
	wire _fractB_Z_T_10 = inReady & io_sqrtOp;
	wire [31:0] _bitMask_T = 32'h00000001 << cycleNum;
	wire oddSqrt_S = io_sqrtOp & io_a_sExp[0];
	wire entering = inReady & io_inValid;
	wire _sigX_Z_T_7 = inReady & oddSqrt_S;
	wire [26:0] rem = ({1'h0, (inReady & ~oddSqrt_S ? {io_a_sig, 1'h0} : 26'h0000000)} | (_sigX_Z_T_7 ? {io_a_sig[23:22] - 2'h1, io_a_sig[21:0], 3'h0} : 27'h0000000)) | (inReady ? 27'h0000000 : {rem_Z, 1'h0});
	wire [25:0] _trialTerm_T_3 = (inReady & ~io_sqrtOp ? {io_b_sig, 1'h0} : 26'h0000000);
	wire [25:0] _trialTerm_T_9 = {_trialTerm_T_3[25], _trialTerm_T_3[24:0] | {(inReady & io_sqrtOp) & ~io_a_sExp[0], 24'h000000}} | (_sigX_Z_T_7 ? 26'h2800000 : 26'h0000000);
	wire [28:0] trialRem = {2'h0, rem} - {2'h0, {1'h0, _trialTerm_T_9[25], _trialTerm_T_9[24] | (~inReady & ~sqrtOp_Z), _trialTerm_T_9[23:0] | (inReady ? 24'h000000 : fractB_Z)} | (~inReady & sqrtOp_Z ? {sigX_Z, 1'h0} : 27'h0000000)};
	wire newBit = $signed(trialRem) > -29'sh00000001;
	wire _GEN = entering | ~inReady;
	wire [4:0] _cycleNum_T_15 = ({4'h0, entering & ~normalCase_S} | (entering & normalCase_S ? (io_sqrtOp ? {4'hc, ~io_a_sExp[0]} : 5'h1a) : 5'h00)) | (entering | skipCycle2 ? 5'h00 : cycleNum - 5'h01);
	wire [25:0] _sigX_Z_T_3 = (inReady & ~io_sqrtOp ? {newBit, 25'h0000000} : 26'h0000000);
	wire [24:0] _GEN_0 = _sigX_Z_T_3[24:0] | {inReady & io_sqrtOp, 24'h000000};
	always @(posedge clock) begin
		if (reset) begin
			cycleNum <= 5'h00;
			inReady <= 1'h1;
			rawOutValid <= 1'h0;
		end
		else if (|cycleNum | entering) begin
			cycleNum <= {_cycleNum_T_15[4:1], _cycleNum_T_15[0] | skipCycle2};
			inReady <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 5'h01) < 5'h02))) | skipCycle2;
			rawOutValid <= ((entering & ~normalCase_S) | ((~entering & ~skipCycle2) & ((cycleNum - 5'h01) == 5'h01))) | skipCycle2;
		end
		if (entering) begin
			sqrtOp_Z <= io_sqrtOp;
			majorExc_Z <= (io_sqrtOp ? (io_a_isNaN & ~io_a_sig[22]) | notSigNaNIn_invalidExc_S_sqrt : (((io_a_isNaN & ~io_a_sig[22]) | (io_b_isNaN & ~io_b_sig[22])) | notSigNaNIn_invalidExc_S_div) | ((~io_a_isNaN & ~io_a_isInf) & io_b_isZero));
			isNaN_Z <= (io_sqrtOp ? io_a_isNaN | notSigNaNIn_invalidExc_S_sqrt : (io_a_isNaN | io_b_isNaN) | notSigNaNIn_invalidExc_S_div);
			isInf_Z <= (~io_sqrtOp & io_b_isZero) | io_a_isInf;
			isZero_Z <= (~io_sqrtOp & io_b_isInf) | io_a_isZero;
			sign_Z <= io_a_sign ^ (~io_sqrtOp & io_b_sign);
			sExp_Z <= (io_sqrtOp ? {io_a_sExp[9], io_a_sExp[9:1]} + 10'h080 : {($signed(sExpQuot_S_div) > 11'sh1bf ? 4'h6 : sExpQuot_S_div[9:6]), sExpQuot_S_div[5:0]});
			roundingMode_Z <= io_roundingMode;
		end
		if (entering | (~inReady & sqrtOp_Z))
			fractB_Z <= {_fractB_Z_T_4[23] | (_fractB_Z_T_10 & ~io_a_sExp[0]), (_fractB_Z_T_4[22:0] | {_fractB_Z_T_10 & io_a_sExp[0], 22'h000000}) | (inReady ? 23'h000000 : fractB_Z[23:1])};
		if (_GEN) begin
			rem_Z <= (newBit ? trialRem[25:0] : rem[25:0]);
			sigX_Z <= ({_sigX_Z_T_3[25], _GEN_0[24], _GEN_0[23:0] | (_sigX_Z_T_7 ? {newBit, 23'h000000} : 24'h000000)} | (inReady ? 26'h0000000 : sigX_Z)) | (~inReady & newBit ? _bitMask_T[27:2] : 26'h0000000);
		end
		if (_GEN & (inReady | newBit))
			notZeroRem_Z <= |trialRem;
	end
	assign io_inReady = inReady;
	assign io_rawOutValid_div = rawOutValid & ~sqrtOp_Z;
	assign io_rawOutValid_sqrt = rawOutValid & sqrtOp_Z;
	assign io_roundingModeOut = roundingMode_Z;
	assign io_invalidExc = majorExc_Z & isNaN_Z;
	assign io_infiniteExc = majorExc_Z & ~isNaN_Z;
	assign io_rawOut_isNaN = isNaN_Z;
	assign io_rawOut_isInf = isInf_Z;
	assign io_rawOut_isZero = isZero_Z;
	assign io_rawOut_sign = sign_Z;
	assign io_rawOut_sExp = sExp_Z;
	assign io_rawOut_sig = {sigX_Z, notZeroRem_Z};
endmodule
module DivSqrtRecFMToRaw_small_e11_s53 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [64:0] io_a;
	input [64:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [12:0] io_rawOut_sExp;
	output wire [55:0] io_rawOut_sig;
	DivSqrtRawFN_small_e11_s53 divSqrtRawFN(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a_isNaN(&io_a[63:62] & io_a[61]),
		.io_a_isInf(&io_a[63:62] & ~io_a[61]),
		.io_a_isZero(~(|io_a[63:61])),
		.io_a_sign(io_a[64]),
		.io_a_sExp({1'h0, io_a[63:52]}),
		.io_a_sig({1'h0, |io_a[63:61], io_a[51:0]}),
		.io_b_isNaN(&io_b[63:62] & io_b[61]),
		.io_b_isInf(&io_b[63:62] & ~io_b[61]),
		.io_b_isZero(~(|io_b[63:61])),
		.io_b_sign(io_b[64]),
		.io_b_sExp({1'h0, io_b[63:52]}),
		.io_b_sig({1'h0, |io_b[63:61], io_b[51:0]}),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_rawOutValid_div),
		.io_rawOutValid_sqrt(io_rawOutValid_sqrt),
		.io_roundingModeOut(io_roundingModeOut),
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_rawOut_isNaN(io_rawOut_isNaN),
		.io_rawOut_isInf(io_rawOut_isInf),
		.io_rawOut_isZero(io_rawOut_isZero),
		.io_rawOut_sign(io_rawOut_sign),
		.io_rawOut_sExp(io_rawOut_sExp),
		.io_rawOut_sig(io_rawOut_sig)
	);
endmodule
module DivSqrtRecFMToRaw_small_e5_s11 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [16:0] io_a;
	input [16:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [6:0] io_rawOut_sExp;
	output wire [13:0] io_rawOut_sig;
	DivSqrtRawFN_small_e5_s11 divSqrtRawFN(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a_isNaN(&io_a[15:14] & io_a[13]),
		.io_a_isInf(&io_a[15:14] & ~io_a[13]),
		.io_a_isZero(~(|io_a[15:13])),
		.io_a_sign(io_a[16]),
		.io_a_sExp({1'h0, io_a[15:10]}),
		.io_a_sig({1'h0, |io_a[15:13], io_a[9:0]}),
		.io_b_isNaN(&io_b[15:14] & io_b[13]),
		.io_b_isInf(&io_b[15:14] & ~io_b[13]),
		.io_b_isZero(~(|io_b[15:13])),
		.io_b_sign(io_b[16]),
		.io_b_sExp({1'h0, io_b[15:10]}),
		.io_b_sig({1'h0, |io_b[15:13], io_b[9:0]}),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_rawOutValid_div),
		.io_rawOutValid_sqrt(io_rawOutValid_sqrt),
		.io_roundingModeOut(io_roundingModeOut),
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_rawOut_isNaN(io_rawOut_isNaN),
		.io_rawOut_isInf(io_rawOut_isInf),
		.io_rawOut_isZero(io_rawOut_isZero),
		.io_rawOut_sign(io_rawOut_sign),
		.io_rawOut_sExp(io_rawOut_sExp),
		.io_rawOut_sig(io_rawOut_sig)
	);
endmodule
module DivSqrtRecFMToRaw_small_e8_s24 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_rawOutValid_div,
	io_rawOutValid_sqrt,
	io_roundingModeOut,
	io_invalidExc,
	io_infiniteExc,
	io_rawOut_isNaN,
	io_rawOut_isInf,
	io_rawOut_isZero,
	io_rawOut_sign,
	io_rawOut_sExp,
	io_rawOut_sig
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [32:0] io_a;
	input [32:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_rawOutValid_div;
	output wire io_rawOutValid_sqrt;
	output wire [2:0] io_roundingModeOut;
	output wire io_invalidExc;
	output wire io_infiniteExc;
	output wire io_rawOut_isNaN;
	output wire io_rawOut_isInf;
	output wire io_rawOut_isZero;
	output wire io_rawOut_sign;
	output wire [9:0] io_rawOut_sExp;
	output wire [26:0] io_rawOut_sig;
	DivSqrtRawFN_small_e8_s24 divSqrtRawFN(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a_isNaN(&io_a[31:30] & io_a[29]),
		.io_a_isInf(&io_a[31:30] & ~io_a[29]),
		.io_a_isZero(~(|io_a[31:29])),
		.io_a_sign(io_a[32]),
		.io_a_sExp({1'h0, io_a[31:23]}),
		.io_a_sig({1'h0, |io_a[31:29], io_a[22:0]}),
		.io_b_isNaN(&io_b[31:30] & io_b[29]),
		.io_b_isInf(&io_b[31:30] & ~io_b[29]),
		.io_b_isZero(~(|io_b[31:29])),
		.io_b_sign(io_b[32]),
		.io_b_sExp({1'h0, io_b[31:23]}),
		.io_b_sig({1'h0, |io_b[31:29], io_b[22:0]}),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_rawOutValid_div),
		.io_rawOutValid_sqrt(io_rawOutValid_sqrt),
		.io_roundingModeOut(io_roundingModeOut),
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_rawOut_isNaN(io_rawOut_isNaN),
		.io_rawOut_isInf(io_rawOut_isInf),
		.io_rawOut_isZero(io_rawOut_isZero),
		.io_rawOut_sign(io_rawOut_sign),
		.io_rawOut_sExp(io_rawOut_sExp),
		.io_rawOut_sig(io_rawOut_sig)
	);
endmodule
module DivSqrtRecFM_small_e11_s53 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_outValid_div,
	io_outValid_sqrt,
	io_out,
	io_exceptionFlags
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [64:0] io_a;
	input [64:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_outValid_div;
	output wire io_outValid_sqrt;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire [2:0] _divSqrtRecFNToRaw_io_roundingModeOut;
	wire _divSqrtRecFNToRaw_io_invalidExc;
	wire _divSqrtRecFNToRaw_io_infiniteExc;
	wire _divSqrtRecFNToRaw_io_rawOut_isNaN;
	wire _divSqrtRecFNToRaw_io_rawOut_isInf;
	wire _divSqrtRecFNToRaw_io_rawOut_isZero;
	wire _divSqrtRecFNToRaw_io_rawOut_sign;
	wire [12:0] _divSqrtRecFNToRaw_io_rawOut_sExp;
	wire [55:0] _divSqrtRecFNToRaw_io_rawOut_sig;
	DivSqrtRecFMToRaw_small_e11_s53 divSqrtRecFNToRaw(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a(io_a),
		.io_b(io_b),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_outValid_div),
		.io_rawOutValid_sqrt(io_outValid_sqrt),
		.io_roundingModeOut(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_rawOut_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_rawOut_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_rawOut_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_rawOut_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_rawOut_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_rawOut_sig(_divSqrtRecFNToRaw_io_rawOut_sig)
	);
	RoundRawFNToRecFN_e11_s53 roundRawFNToRecFN(
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_in_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_in_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_in_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_in_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_in_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_in_sig(_divSqrtRecFNToRaw_io_rawOut_sig),
		.io_roundingMode(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module DivSqrtRecFM_small_e5_s11 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_outValid_div,
	io_outValid_sqrt,
	io_out,
	io_exceptionFlags
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [16:0] io_a;
	input [16:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_outValid_div;
	output wire io_outValid_sqrt;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire [2:0] _divSqrtRecFNToRaw_io_roundingModeOut;
	wire _divSqrtRecFNToRaw_io_invalidExc;
	wire _divSqrtRecFNToRaw_io_infiniteExc;
	wire _divSqrtRecFNToRaw_io_rawOut_isNaN;
	wire _divSqrtRecFNToRaw_io_rawOut_isInf;
	wire _divSqrtRecFNToRaw_io_rawOut_isZero;
	wire _divSqrtRecFNToRaw_io_rawOut_sign;
	wire [6:0] _divSqrtRecFNToRaw_io_rawOut_sExp;
	wire [13:0] _divSqrtRecFNToRaw_io_rawOut_sig;
	DivSqrtRecFMToRaw_small_e5_s11 divSqrtRecFNToRaw(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a(io_a),
		.io_b(io_b),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_outValid_div),
		.io_rawOutValid_sqrt(io_outValid_sqrt),
		.io_roundingModeOut(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_rawOut_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_rawOut_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_rawOut_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_rawOut_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_rawOut_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_rawOut_sig(_divSqrtRecFNToRaw_io_rawOut_sig)
	);
	RoundRawFNToRecFN_e5_s11 roundRawFNToRecFN(
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_in_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_in_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_in_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_in_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_in_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_in_sig(_divSqrtRecFNToRaw_io_rawOut_sig),
		.io_roundingMode(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module DivSqrtRecFM_small_e8_s24 (
	clock,
	reset,
	io_inReady,
	io_inValid,
	io_sqrtOp,
	io_a,
	io_b,
	io_roundingMode,
	io_outValid_div,
	io_outValid_sqrt,
	io_out,
	io_exceptionFlags
);
	input clock;
	input reset;
	output wire io_inReady;
	input io_inValid;
	input io_sqrtOp;
	input [32:0] io_a;
	input [32:0] io_b;
	input [2:0] io_roundingMode;
	output wire io_outValid_div;
	output wire io_outValid_sqrt;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire [2:0] _divSqrtRecFNToRaw_io_roundingModeOut;
	wire _divSqrtRecFNToRaw_io_invalidExc;
	wire _divSqrtRecFNToRaw_io_infiniteExc;
	wire _divSqrtRecFNToRaw_io_rawOut_isNaN;
	wire _divSqrtRecFNToRaw_io_rawOut_isInf;
	wire _divSqrtRecFNToRaw_io_rawOut_isZero;
	wire _divSqrtRecFNToRaw_io_rawOut_sign;
	wire [9:0] _divSqrtRecFNToRaw_io_rawOut_sExp;
	wire [26:0] _divSqrtRecFNToRaw_io_rawOut_sig;
	DivSqrtRecFMToRaw_small_e8_s24 divSqrtRecFNToRaw(
		.clock(clock),
		.reset(reset),
		.io_inReady(io_inReady),
		.io_inValid(io_inValid),
		.io_sqrtOp(io_sqrtOp),
		.io_a(io_a),
		.io_b(io_b),
		.io_roundingMode(io_roundingMode),
		.io_rawOutValid_div(io_outValid_div),
		.io_rawOutValid_sqrt(io_outValid_sqrt),
		.io_roundingModeOut(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_rawOut_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_rawOut_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_rawOut_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_rawOut_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_rawOut_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_rawOut_sig(_divSqrtRecFNToRaw_io_rawOut_sig)
	);
	RoundRawFNToRecFN_e8_s24 roundRawFNToRecFN(
		.io_invalidExc(_divSqrtRecFNToRaw_io_invalidExc),
		.io_infiniteExc(_divSqrtRecFNToRaw_io_infiniteExc),
		.io_in_isNaN(_divSqrtRecFNToRaw_io_rawOut_isNaN),
		.io_in_isInf(_divSqrtRecFNToRaw_io_rawOut_isInf),
		.io_in_isZero(_divSqrtRecFNToRaw_io_rawOut_isZero),
		.io_in_sign(_divSqrtRecFNToRaw_io_rawOut_sign),
		.io_in_sExp(_divSqrtRecFNToRaw_io_rawOut_sExp),
		.io_in_sig(_divSqrtRecFNToRaw_io_rawOut_sig),
		.io_roundingMode(_divSqrtRecFNToRaw_io_roundingModeOut),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module ElementwiseMultiplyPipe (
	clock,
	reset,
	io_set_vxsat,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_rvs1_eew,
	io_pipe_0_bits_sew,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rs2,
	io_pipe_0_bits_rvs1_elem,
	io_pipe_0_bits_rvs2_elem,
	io_pipe_0_bits_rvd_elem,
	io_pipe_1_valid,
	io_pipe_2_valid,
	io_pipe_3_valid,
	io_pipe_3_bits_vd_eew,
	io_pipe_3_bits_rm,
	io_pipe_3_bits_wvd_eg,
	io_pipe_3_bits_funct3,
	io_pipe_3_bits_wmask
);
	input clock;
	input reset;
	output wire io_set_vxsat;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [1:0] io_pipe_0_bits_rvs1_eew;
	input [1:0] io_pipe_0_bits_sew;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rs2;
	input [63:0] io_pipe_0_bits_rvs1_elem;
	input [63:0] io_pipe_0_bits_rvs2_elem;
	input [63:0] io_pipe_0_bits_rvd_elem;
	input io_pipe_1_valid;
	input io_pipe_2_valid;
	input io_pipe_3_valid;
	input [1:0] io_pipe_3_bits_vd_eew;
	input [2:0] io_pipe_3_bits_rm;
	input [5:0] io_pipe_3_bits_wvd_eg;
	input [2:0] io_pipe_3_bits_funct3;
	input [15:0] io_pipe_3_bits_wmask;
	wire [127:0] _GEN = 128'h8000000080000000ffff8000ffffff80;
	wire [127:0] _GEN_0 = 128'h7fffffff7fffffff00007fff0000007f;
	reg [64:0] mul_a_pipe_b;
	reg [64:0] mul_b_pipe_b;
	reg [129:0] pp_sum_s2_pipe_b;
	reg [129:0] pp_carry_s2_pipe_b;
	reg [129:0] prod_pipe_pipe_b;
	reg in_vs2_pipe_pipe_v;
	reg [64:0] in_vs2_pipe_pipe_b;
	reg in_vs2_pipe_pipe_pipe_v;
	reg [64:0] in_vs2_pipe_pipe_pipe_b;
	reg [64:0] in_vs2_pipe_pipe_pipe_pipe_b;
	reg in_vd_pipe_pipe_v;
	reg [63:0] in_vd_pipe_pipe_b;
	reg in_vd_pipe_pipe_pipe_v;
	reg [63:0] in_vd_pipe_pipe_pipe_b;
	reg [63:0] in_vd_pipe_pipe_pipe_pipe_b;
	reg ctrl_MULSub_pipe_v;
	reg ctrl_MULSub_pipe_b;
	reg ctrl_MULSub_pipe_pipe_v;
	reg ctrl_MULSub_pipe_pipe_b;
	reg ctrl_MULSub_pipe_pipe_pipe_b;
	reg ctrl_MULSwapVdV2_pipe_v;
	reg ctrl_MULSwapVdV2_pipe_b;
	reg ctrl_MULSwapVdV2_pipe_pipe_v;
	reg ctrl_MULSwapVdV2_pipe_pipe_b;
	reg ctrl_MULSwapVdV2_pipe_pipe_pipe_b;
	reg ctrl_MULAccumulate_pipe_v;
	reg ctrl_MULAccumulate_pipe_b;
	reg ctrl_MULAccumulate_pipe_pipe_v;
	reg ctrl_MULAccumulate_pipe_pipe_b;
	reg ctrl_MULAccumulate_pipe_pipe_pipe_b;
	reg ctrl_MULHi_pipe_v;
	reg ctrl_MULHi_pipe_b;
	reg ctrl_MULHi_pipe_pipe_v;
	reg ctrl_MULHi_pipe_pipe_b;
	reg ctrl_MULHi_pipe_pipe_pipe_b;
	wire ctrl_smul = ((io_pipe_3_bits_funct3 == 3'h0) | (io_pipe_3_bits_funct3 == 3'h3)) | (io_pipe_3_bits_funct3 == 3'h4);
	wire [7:0] _GEN_1 = {8 {prod_pipe_pipe_b[129]}};
	wire [23:0] _GEN_2 = {24 {prod_pipe_pipe_b[129]}};
	wire [55:0] _GEN_3 = {56 {prod_pipe_pipe_b[129]}};
	wire [487:0] _GEN_4 = {_GEN_3, prod_pipe_pipe_b[129:64], _GEN_2, prod_pipe_pipe_b[129:32], _GEN_1, prod_pipe_pipe_b[129:16], prod_pipe_pipe_b[129:8]};
	wire [255:0] _GEN_5 = {prod_pipe_pipe_b[63:0], 32'h00000000, prod_pipe_pipe_b[31:0], 48'h000000000000, prod_pipe_pipe_b[15:0], 56'h00000000000000, prod_pipe_pipe_b[7:0]};
	wire _GEN_6 = io_pipe_3_bits_rm[1:0] != 2'h1;
	wire _GEN_7 = io_pipe_3_bits_rm[1:0] != 2'h2;
	wire [3:0] _GEN_8 = {(&io_pipe_3_bits_rm[1:0] ? ~prod_pipe_pipe_b[63] & |prod_pipe_pipe_b[62:0] : (_GEN_7 & ((_GEN_6 | (|prod_pipe_pipe_b[61:0])) | prod_pipe_pipe_b[63])) & prod_pipe_pipe_b[62]), (&io_pipe_3_bits_rm[1:0] ? ~prod_pipe_pipe_b[31] & |prod_pipe_pipe_b[30:0] : (_GEN_7 & ((_GEN_6 | (|prod_pipe_pipe_b[29:0])) | prod_pipe_pipe_b[31])) & prod_pipe_pipe_b[30]), (&io_pipe_3_bits_rm[1:0] ? ~prod_pipe_pipe_b[15] & |prod_pipe_pipe_b[14:0] : (_GEN_7 & ((_GEN_6 | (|prod_pipe_pipe_b[13:0])) | prod_pipe_pipe_b[15])) & prod_pipe_pipe_b[14]), (&io_pipe_3_bits_rm[1:0] ? ~prod_pipe_pipe_b[7] & |prod_pipe_pipe_b[6:0] : (_GEN_7 & ((_GEN_6 | (|prod_pipe_pipe_b[5:0])) | prod_pipe_pipe_b[7])) & prod_pipe_pipe_b[6])};
	wire [491:0] _GEN_9 = {_GEN_3, prod_pipe_pipe_b[129:63], _GEN_2, prod_pipe_pipe_b[129:31], _GEN_1, prod_pipe_pipe_b[129:15], prod_pipe_pipe_b[129:7]};
	wire [122:0] _smul_T_6 = _GEN_9[io_pipe_3_bits_vd_eew * 123+:123] + {122'h0000000000000000000000000000000, _GEN_8[io_pipe_3_bits_vd_eew]};
	wire [122:0] _GEN_10 = {{91 {_GEN_0[(io_pipe_3_bits_vd_eew * 32) + 31]}}, _GEN_0[io_pipe_3_bits_vd_eew * 32+:32]};
	wire smul_clip_hi = $signed(_smul_T_6) > $signed(_GEN_10);
	wire [122:0] _GEN_11 = {{91 {_GEN[(io_pipe_3_bits_vd_eew * 32) + 31]}}, _GEN[io_pipe_3_bits_vd_eew * 32+:32]};
	wire smul_clip_lo = $signed(_smul_T_6) < $signed(_GEN_11);
	wire [31:0] _smul_clipped_T_2 = (smul_clip_hi ? _GEN_0[io_pipe_3_bits_vd_eew * 32+:32] : 32'h00000000) | (smul_clip_lo ? _GEN[io_pipe_3_bits_vd_eew * 32+:32] : 32'h00000000);
	wire [63:0] pipe_out = ((ctrl_MULAccumulate_pipe_pipe_pipe_b ? (({64 {ctrl_MULSub_pipe_pipe_pipe_b}} ^ _GEN_5[io_pipe_3_bits_vd_eew * 64+:64]) + {63'h0000000000000000, ctrl_MULSub_pipe_pipe_pipe_b}) + (ctrl_MULSwapVdV2_pipe_pipe_pipe_b ? in_vs2_pipe_pipe_pipe_pipe_b[63:0] : in_vd_pipe_pipe_pipe_pipe_b) : 64'h0000000000000000) | (ctrl_smul ? {{32 {_smul_clipped_T_2[31]}}, _smul_clipped_T_2} | (($signed(_smul_T_6) <= $signed(_GEN_10)) & ($signed(_smul_T_6) >= $signed(_GEN_11)) ? _smul_T_6[63:0] : 64'h0000000000000000) : 64'h0000000000000000)) | (ctrl_MULAccumulate_pipe_pipe_pipe_b | ctrl_smul ? 64'h0000000000000000 : (ctrl_MULHi_pipe_pipe_pipe_b ? _GEN_4[(io_pipe_3_bits_vd_eew * 122) + 63-:64] : _GEN_5[io_pipe_3_bits_vd_eew * 64+:64]));
	wire [511:0] _GEN_12 = {{2 {pipe_out}}, {2 {{2 {pipe_out[31:0]}}}}, {2 {{2 {{2 {pipe_out[15:0]}}}}}}, {2 {{2 {{2 {{2 {pipe_out[7:0]}}}}}}}}};
	wire [4:0] decode_invInputs = ~io_pipe_0_bits_funct6[4:0];
	wire [1:0] _decode_andMatrixOutputs_T_1 = {decode_invInputs[2], decode_invInputs[4]};
	wire [259:0] _GEN_13 = {io_pipe_0_bits_rvs2_elem[63], io_pipe_0_bits_rvs2_elem, {33 {io_pipe_0_bits_rvs2_elem[31]}}, io_pipe_0_bits_rvs2_elem[31:0], {49 {io_pipe_0_bits_rvs2_elem[15]}}, io_pipe_0_bits_rvs2_elem[15:0], {57 {io_pipe_0_bits_rvs2_elem[7]}}, io_pipe_0_bits_rvs2_elem[7:0]};
	wire [64:0] in_vs2 = (|{&{io_pipe_0_bits_funct6[0], decode_invInputs[1]}, &{io_pipe_0_bits_funct6[0], decode_invInputs[2]}, &{io_pipe_0_bits_funct6[0], decode_invInputs[3]}, &{decode_invInputs[0], io_pipe_0_bits_funct6[1]}} ? _GEN_13[io_pipe_0_bits_rvs1_eew * 65+:65] : {1'h0, io_pipe_0_bits_rvs2_elem});
	wire [259:0] _GEN_14 = {io_pipe_0_bits_rvs1_elem[63], io_pipe_0_bits_rvs1_elem, {33 {io_pipe_0_bits_rvs1_elem[31]}}, io_pipe_0_bits_rvs1_elem[31:0], {49 {io_pipe_0_bits_rvs1_elem[15]}}, io_pipe_0_bits_rvs1_elem[15:0], {57 {io_pipe_0_bits_rvs1_elem[7]}}, io_pipe_0_bits_rvs1_elem[7:0]};
	wire [129:0] pp_rows_0 = (mul_b_pipe_b[0] ? {{65 {mul_a_pipe_b[64]}}, mul_a_pipe_b} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_1 = (mul_b_pipe_b[1] ? {{64 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 1'h0} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_2 = (mul_b_pipe_b[2] ? {{63 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 2'h0} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_3 = (mul_b_pipe_b[3] ? {{62 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 3'h0} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_4 = (mul_b_pipe_b[4] ? {{61 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 4'h0} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_5 = (mul_b_pipe_b[5] ? {{60 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 5'h00} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_6 = (mul_b_pipe_b[6] ? {{59 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 6'h00} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_7 = (mul_b_pipe_b[7] ? {{58 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 7'h00} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_8 = (mul_b_pipe_b[8] ? {{57 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 8'h00} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_9 = (mul_b_pipe_b[9] ? {{56 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 9'h000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_10 = (mul_b_pipe_b[10] ? {{55 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 10'h000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_11 = (mul_b_pipe_b[11] ? {{54 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 11'h000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_12 = (mul_b_pipe_b[12] ? {{53 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 12'h000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_13 = (mul_b_pipe_b[13] ? {{52 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 13'h0000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_14 = (mul_b_pipe_b[14] ? {{51 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 14'h0000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_15 = (mul_b_pipe_b[15] ? {{50 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 15'h0000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_16 = (mul_b_pipe_b[16] ? {{49 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 16'h0000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_17 = (mul_b_pipe_b[17] ? {{48 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 17'h00000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_18 = (mul_b_pipe_b[18] ? {{47 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 18'h00000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_19 = (mul_b_pipe_b[19] ? {{46 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 19'h00000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_20 = (mul_b_pipe_b[20] ? {{45 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 20'h00000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_21 = (mul_b_pipe_b[21] ? {{44 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 21'h000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_22 = (mul_b_pipe_b[22] ? {{43 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 22'h000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_23 = (mul_b_pipe_b[23] ? {{42 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 23'h000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_24 = (mul_b_pipe_b[24] ? {{41 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 24'h000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_25 = (mul_b_pipe_b[25] ? {{40 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 25'h0000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_26 = (mul_b_pipe_b[26] ? {{39 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 26'h0000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_27 = (mul_b_pipe_b[27] ? {{38 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 27'h0000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_28 = (mul_b_pipe_b[28] ? {{37 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 28'h0000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_29 = (mul_b_pipe_b[29] ? {{36 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 29'h00000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_30 = (mul_b_pipe_b[30] ? {{35 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 30'h00000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_31 = (mul_b_pipe_b[31] ? {{34 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 31'h00000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_32 = (mul_b_pipe_b[32] ? {{33 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 32'h00000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_33 = (mul_b_pipe_b[33] ? {{32 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 33'h000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_34 = (mul_b_pipe_b[34] ? {{31 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 34'h000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_35 = (mul_b_pipe_b[35] ? {{30 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 35'h000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_36 = (mul_b_pipe_b[36] ? {{29 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 36'h000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_37 = (mul_b_pipe_b[37] ? {{28 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 37'h0000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_38 = (mul_b_pipe_b[38] ? {{27 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 38'h0000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_39 = (mul_b_pipe_b[39] ? {{26 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 39'h0000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_40 = (mul_b_pipe_b[40] ? {{25 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 40'h0000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_41 = (mul_b_pipe_b[41] ? {{24 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 41'h00000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_42 = (mul_b_pipe_b[42] ? {{23 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 42'h00000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_43 = (mul_b_pipe_b[43] ? {{22 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 43'h00000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_44 = (mul_b_pipe_b[44] ? {{21 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 44'h00000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_45 = (mul_b_pipe_b[45] ? {{20 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 45'h000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_46 = (mul_b_pipe_b[46] ? {{19 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 46'h000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_47 = (mul_b_pipe_b[47] ? {{18 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 47'h000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_48 = (mul_b_pipe_b[48] ? {{17 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 48'h000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_49 = (mul_b_pipe_b[49] ? {{16 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 49'h0000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_50 = (mul_b_pipe_b[50] ? {{15 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 50'h0000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_51 = (mul_b_pipe_b[51] ? {{14 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 51'h0000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_52 = (mul_b_pipe_b[52] ? {{13 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 52'h0000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_53 = (mul_b_pipe_b[53] ? {{12 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 53'h00000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_54 = (mul_b_pipe_b[54] ? {{11 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 54'h00000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_55 = (mul_b_pipe_b[55] ? {{10 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 55'h00000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_56 = (mul_b_pipe_b[56] ? {{9 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 56'h00000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_57 = (mul_b_pipe_b[57] ? {{8 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 57'h000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_58 = (mul_b_pipe_b[58] ? {{7 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 58'h000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_59 = (mul_b_pipe_b[59] ? {{6 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 59'h000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_60 = (mul_b_pipe_b[60] ? {{5 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 60'h000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_61 = (mul_b_pipe_b[61] ? {{4 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 61'h0000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_62 = (mul_b_pipe_b[62] ? {{3 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 62'h0000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_63 = (mul_b_pipe_b[63] ? {{2 {mul_a_pipe_b[64]}}, mul_a_pipe_b, 63'h0000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_64 = (mul_b_pipe_b[64] ? {mul_a_pipe_b[64], mul_a_pipe_b, 64'h0000000000000000} : 130'h000000000000000000000000000000000);
	wire [129:0] pp_rows_65 = (mul_b_pipe_b[64] ? {~mul_a_pipe_b, 65'h1ffffffffffffffff} : 130'h000000000000000000000000000000000);
	wire [129:0] s = (pp_rows_0 ^ pp_rows_1) ^ pp_rows_2;
	wire [128:0] _GEN_15 = ((pp_rows_0[128:0] & pp_rows_1[128:0]) | (pp_rows_0[128:0] & pp_rows_2[128:0])) | (pp_rows_1[128:0] & pp_rows_2[128:0]);
	wire [129:0] s_1 = (pp_rows_3 ^ pp_rows_4) ^ pp_rows_5;
	wire [128:0] _GEN_16 = ((pp_rows_3[128:0] & pp_rows_4[128:0]) | (pp_rows_3[128:0] & pp_rows_5[128:0])) | (pp_rows_4[128:0] & pp_rows_5[128:0]);
	wire [129:0] s_2 = (pp_rows_6 ^ pp_rows_7) ^ pp_rows_8;
	wire [128:0] _GEN_17 = ((pp_rows_6[128:0] & pp_rows_7[128:0]) | (pp_rows_6[128:0] & pp_rows_8[128:0])) | (pp_rows_7[128:0] & pp_rows_8[128:0]);
	wire [129:0] s_3 = (pp_rows_9 ^ pp_rows_10) ^ pp_rows_11;
	wire [128:0] _GEN_18 = ((pp_rows_9[128:0] & pp_rows_10[128:0]) | (pp_rows_9[128:0] & pp_rows_11[128:0])) | (pp_rows_10[128:0] & pp_rows_11[128:0]);
	wire [129:0] s_4 = (pp_rows_12 ^ pp_rows_13) ^ pp_rows_14;
	wire [128:0] _GEN_19 = ((pp_rows_12[128:0] & pp_rows_13[128:0]) | (pp_rows_12[128:0] & pp_rows_14[128:0])) | (pp_rows_13[128:0] & pp_rows_14[128:0]);
	wire [129:0] s_5 = (pp_rows_15 ^ pp_rows_16) ^ pp_rows_17;
	wire [128:0] _GEN_20 = ((pp_rows_15[128:0] & pp_rows_16[128:0]) | (pp_rows_15[128:0] & pp_rows_17[128:0])) | (pp_rows_16[128:0] & pp_rows_17[128:0]);
	wire [129:0] s_6 = (pp_rows_18 ^ pp_rows_19) ^ pp_rows_20;
	wire [128:0] _GEN_21 = ((pp_rows_18[128:0] & pp_rows_19[128:0]) | (pp_rows_18[128:0] & pp_rows_20[128:0])) | (pp_rows_19[128:0] & pp_rows_20[128:0]);
	wire [129:0] s_7 = (pp_rows_21 ^ pp_rows_22) ^ pp_rows_23;
	wire [128:0] _GEN_22 = ((pp_rows_21[128:0] & pp_rows_22[128:0]) | (pp_rows_21[128:0] & pp_rows_23[128:0])) | (pp_rows_22[128:0] & pp_rows_23[128:0]);
	wire [129:0] s_8 = (pp_rows_24 ^ pp_rows_25) ^ pp_rows_26;
	wire [128:0] _GEN_23 = ((pp_rows_24[128:0] & pp_rows_25[128:0]) | (pp_rows_24[128:0] & pp_rows_26[128:0])) | (pp_rows_25[128:0] & pp_rows_26[128:0]);
	wire [129:0] s_9 = (pp_rows_27 ^ pp_rows_28) ^ pp_rows_29;
	wire [128:0] _GEN_24 = ((pp_rows_27[128:0] & pp_rows_28[128:0]) | (pp_rows_27[128:0] & pp_rows_29[128:0])) | (pp_rows_28[128:0] & pp_rows_29[128:0]);
	wire [129:0] s_10 = (pp_rows_30 ^ pp_rows_31) ^ pp_rows_32;
	wire [128:0] _GEN_25 = ((pp_rows_30[128:0] & pp_rows_31[128:0]) | (pp_rows_30[128:0] & pp_rows_32[128:0])) | (pp_rows_31[128:0] & pp_rows_32[128:0]);
	wire [129:0] s_11 = (pp_rows_33 ^ pp_rows_34) ^ pp_rows_35;
	wire [128:0] _GEN_26 = ((pp_rows_33[128:0] & pp_rows_34[128:0]) | (pp_rows_33[128:0] & pp_rows_35[128:0])) | (pp_rows_34[128:0] & pp_rows_35[128:0]);
	wire [129:0] s_12 = (pp_rows_36 ^ pp_rows_37) ^ pp_rows_38;
	wire [128:0] _GEN_27 = ((pp_rows_36[128:0] & pp_rows_37[128:0]) | (pp_rows_36[128:0] & pp_rows_38[128:0])) | (pp_rows_37[128:0] & pp_rows_38[128:0]);
	wire [129:0] s_13 = (pp_rows_39 ^ pp_rows_40) ^ pp_rows_41;
	wire [128:0] _GEN_28 = ((pp_rows_39[128:0] & pp_rows_40[128:0]) | (pp_rows_39[128:0] & pp_rows_41[128:0])) | (pp_rows_40[128:0] & pp_rows_41[128:0]);
	wire [129:0] s_14 = (pp_rows_42 ^ pp_rows_43) ^ pp_rows_44;
	wire [128:0] _GEN_29 = ((pp_rows_42[128:0] & pp_rows_43[128:0]) | (pp_rows_42[128:0] & pp_rows_44[128:0])) | (pp_rows_43[128:0] & pp_rows_44[128:0]);
	wire [129:0] s_15 = (pp_rows_45 ^ pp_rows_46) ^ pp_rows_47;
	wire [128:0] _GEN_30 = ((pp_rows_45[128:0] & pp_rows_46[128:0]) | (pp_rows_45[128:0] & pp_rows_47[128:0])) | (pp_rows_46[128:0] & pp_rows_47[128:0]);
	wire [129:0] s_16 = (pp_rows_48 ^ pp_rows_49) ^ pp_rows_50;
	wire [128:0] _GEN_31 = ((pp_rows_48[128:0] & pp_rows_49[128:0]) | (pp_rows_48[128:0] & pp_rows_50[128:0])) | (pp_rows_49[128:0] & pp_rows_50[128:0]);
	wire [129:0] s_17 = (pp_rows_51 ^ pp_rows_52) ^ pp_rows_53;
	wire [128:0] _GEN_32 = ((pp_rows_51[128:0] & pp_rows_52[128:0]) | (pp_rows_51[128:0] & pp_rows_53[128:0])) | (pp_rows_52[128:0] & pp_rows_53[128:0]);
	wire [129:0] s_18 = (pp_rows_54 ^ pp_rows_55) ^ pp_rows_56;
	wire [128:0] _GEN_33 = ((pp_rows_54[128:0] & pp_rows_55[128:0]) | (pp_rows_54[128:0] & pp_rows_56[128:0])) | (pp_rows_55[128:0] & pp_rows_56[128:0]);
	wire [129:0] s_19 = (pp_rows_57 ^ pp_rows_58) ^ pp_rows_59;
	wire [128:0] _GEN_34 = ((pp_rows_57[128:0] & pp_rows_58[128:0]) | (pp_rows_57[128:0] & pp_rows_59[128:0])) | (pp_rows_58[128:0] & pp_rows_59[128:0]);
	wire [129:0] s_20 = (pp_rows_60 ^ pp_rows_61) ^ pp_rows_62;
	wire [128:0] _GEN_35 = ((pp_rows_60[128:0] & pp_rows_61[128:0]) | (pp_rows_60[128:0] & pp_rows_62[128:0])) | (pp_rows_61[128:0] & pp_rows_62[128:0]);
	wire [129:0] s_21 = (pp_rows_63 ^ pp_rows_64) ^ pp_rows_65;
	wire [128:0] _GEN_36 = ((pp_rows_63[128:0] & pp_rows_64[128:0]) | (pp_rows_63[128:0] & pp_rows_65[128:0])) | (pp_rows_64[128:0] & pp_rows_65[128:0]);
	wire [129:0] s_22 = (s ^ {_GEN_15, 1'h0}) ^ s_1;
	wire [128:0] _GEN_37 = {_GEN_15[127:0], 1'h0};
	wire [128:0] _GEN_38 = ((s[128:0] & _GEN_37) | (s[128:0] & s_1[128:0])) | (_GEN_37 & s_1[128:0]);
	wire [129:0] s_23 = ({_GEN_16, 1'h0} ^ s_2) ^ {_GEN_17, 1'h0};
	wire [128:0] _GEN_39 = {_GEN_16[127:0], 1'h0};
	wire [128:0] _GEN_40 = {_GEN_17[127:0], 1'h0};
	wire [128:0] _GEN_41 = ((_GEN_39 & s_2[128:0]) | (_GEN_39 & _GEN_40)) | (s_2[128:0] & _GEN_40);
	wire [129:0] s_24 = (s_3 ^ {_GEN_18, 1'h0}) ^ s_4;
	wire [128:0] _GEN_42 = {_GEN_18[127:0], 1'h0};
	wire [128:0] _GEN_43 = ((s_3[128:0] & _GEN_42) | (s_3[128:0] & s_4[128:0])) | (_GEN_42 & s_4[128:0]);
	wire [129:0] s_25 = ({_GEN_19, 1'h0} ^ s_5) ^ {_GEN_20, 1'h0};
	wire [128:0] _GEN_44 = {_GEN_19[127:0], 1'h0};
	wire [128:0] _GEN_45 = {_GEN_20[127:0], 1'h0};
	wire [128:0] _GEN_46 = ((_GEN_44 & s_5[128:0]) | (_GEN_44 & _GEN_45)) | (s_5[128:0] & _GEN_45);
	wire [129:0] s_26 = (s_6 ^ {_GEN_21, 1'h0}) ^ s_7;
	wire [128:0] _GEN_47 = {_GEN_21[127:0], 1'h0};
	wire [128:0] _GEN_48 = ((s_6[128:0] & _GEN_47) | (s_6[128:0] & s_7[128:0])) | (_GEN_47 & s_7[128:0]);
	wire [129:0] s_27 = ({_GEN_22, 1'h0} ^ s_8) ^ {_GEN_23, 1'h0};
	wire [128:0] _GEN_49 = {_GEN_22[127:0], 1'h0};
	wire [128:0] _GEN_50 = {_GEN_23[127:0], 1'h0};
	wire [128:0] _GEN_51 = ((_GEN_49 & s_8[128:0]) | (_GEN_49 & _GEN_50)) | (s_8[128:0] & _GEN_50);
	wire [129:0] s_28 = (s_9 ^ {_GEN_24, 1'h0}) ^ s_10;
	wire [128:0] _GEN_52 = {_GEN_24[127:0], 1'h0};
	wire [128:0] _GEN_53 = ((s_9[128:0] & _GEN_52) | (s_9[128:0] & s_10[128:0])) | (_GEN_52 & s_10[128:0]);
	wire [129:0] s_29 = ({_GEN_25, 1'h0} ^ s_11) ^ {_GEN_26, 1'h0};
	wire [128:0] _GEN_54 = {_GEN_25[127:0], 1'h0};
	wire [128:0] _GEN_55 = {_GEN_26[127:0], 1'h0};
	wire [128:0] _GEN_56 = ((_GEN_54 & s_11[128:0]) | (_GEN_54 & _GEN_55)) | (s_11[128:0] & _GEN_55);
	wire [129:0] s_30 = (s_12 ^ {_GEN_27, 1'h0}) ^ s_13;
	wire [128:0] _GEN_57 = {_GEN_27[127:0], 1'h0};
	wire [128:0] _GEN_58 = ((s_12[128:0] & _GEN_57) | (s_12[128:0] & s_13[128:0])) | (_GEN_57 & s_13[128:0]);
	wire [129:0] s_31 = ({_GEN_28, 1'h0} ^ s_14) ^ {_GEN_29, 1'h0};
	wire [128:0] _GEN_59 = {_GEN_28[127:0], 1'h0};
	wire [128:0] _GEN_60 = {_GEN_29[127:0], 1'h0};
	wire [128:0] _GEN_61 = ((_GEN_59 & s_14[128:0]) | (_GEN_59 & _GEN_60)) | (s_14[128:0] & _GEN_60);
	wire [129:0] s_32 = (s_15 ^ {_GEN_30, 1'h0}) ^ s_16;
	wire [128:0] _GEN_62 = {_GEN_30[127:0], 1'h0};
	wire [128:0] _GEN_63 = ((s_15[128:0] & _GEN_62) | (s_15[128:0] & s_16[128:0])) | (_GEN_62 & s_16[128:0]);
	wire [129:0] s_33 = ({_GEN_31, 1'h0} ^ s_17) ^ {_GEN_32, 1'h0};
	wire [128:0] _GEN_64 = {_GEN_31[127:0], 1'h0};
	wire [128:0] _GEN_65 = {_GEN_32[127:0], 1'h0};
	wire [128:0] _GEN_66 = ((_GEN_64 & s_17[128:0]) | (_GEN_64 & _GEN_65)) | (s_17[128:0] & _GEN_65);
	wire [129:0] s_34 = (s_18 ^ {_GEN_33, 1'h0}) ^ s_19;
	wire [128:0] _GEN_67 = {_GEN_33[127:0], 1'h0};
	wire [128:0] _GEN_68 = ((s_18[128:0] & _GEN_67) | (s_18[128:0] & s_19[128:0])) | (_GEN_67 & s_19[128:0]);
	wire [129:0] s_35 = ({_GEN_34, 1'h0} ^ s_20) ^ {_GEN_35, 1'h0};
	wire [128:0] _GEN_69 = {_GEN_34[127:0], 1'h0};
	wire [128:0] _GEN_70 = {_GEN_35[127:0], 1'h0};
	wire [128:0] _GEN_71 = ((_GEN_69 & s_20[128:0]) | (_GEN_69 & _GEN_70)) | (s_20[128:0] & _GEN_70);
	wire [129:0] s_36 = (s_21 ^ {_GEN_36, 1'h0}) ^ {129'h000000000000000000000000000000000, mul_b_pipe_b[64]};
	wire [128:0] _GEN_72 = {_GEN_36[127:0], 1'h0};
	wire [128:0] _GEN_73 = {128'h00000000000000000000000000000000, mul_b_pipe_b[64]};
	wire [128:0] _GEN_74 = ((s_21[128:0] & _GEN_72) | (s_21[128:0] & _GEN_73)) | (_GEN_72 & _GEN_73);
	wire [129:0] s_37 = (s_22 ^ {_GEN_38, 1'h0}) ^ s_23;
	wire [128:0] _GEN_75 = {_GEN_38[127:0], 1'h0};
	wire [128:0] _GEN_76 = ((s_22[128:0] & _GEN_75) | (s_22[128:0] & s_23[128:0])) | (_GEN_75 & s_23[128:0]);
	wire [129:0] s_38 = ({_GEN_41, 1'h0} ^ s_24) ^ {_GEN_43, 1'h0};
	wire [128:0] _GEN_77 = {_GEN_41[127:0], 1'h0};
	wire [128:0] _GEN_78 = {_GEN_43[127:0], 1'h0};
	wire [128:0] _GEN_79 = ((_GEN_77 & s_24[128:0]) | (_GEN_77 & _GEN_78)) | (s_24[128:0] & _GEN_78);
	wire [129:0] s_39 = (s_25 ^ {_GEN_46, 1'h0}) ^ s_26;
	wire [128:0] _GEN_80 = {_GEN_46[127:0], 1'h0};
	wire [128:0] _GEN_81 = ((s_25[128:0] & _GEN_80) | (s_25[128:0] & s_26[128:0])) | (_GEN_80 & s_26[128:0]);
	wire [129:0] s_40 = ({_GEN_48, 1'h0} ^ s_27) ^ {_GEN_51, 1'h0};
	wire [128:0] _GEN_82 = {_GEN_48[127:0], 1'h0};
	wire [128:0] _GEN_83 = {_GEN_51[127:0], 1'h0};
	wire [128:0] _GEN_84 = ((_GEN_82 & s_27[128:0]) | (_GEN_82 & _GEN_83)) | (s_27[128:0] & _GEN_83);
	wire [129:0] s_41 = (s_28 ^ {_GEN_53, 1'h0}) ^ s_29;
	wire [128:0] _GEN_85 = {_GEN_53[127:0], 1'h0};
	wire [128:0] _GEN_86 = ((s_28[128:0] & _GEN_85) | (s_28[128:0] & s_29[128:0])) | (_GEN_85 & s_29[128:0]);
	wire [129:0] s_42 = ({_GEN_56, 1'h0} ^ s_30) ^ {_GEN_58, 1'h0};
	wire [128:0] _GEN_87 = {_GEN_56[127:0], 1'h0};
	wire [128:0] _GEN_88 = {_GEN_58[127:0], 1'h0};
	wire [128:0] _GEN_89 = ((_GEN_87 & s_30[128:0]) | (_GEN_87 & _GEN_88)) | (s_30[128:0] & _GEN_88);
	wire [129:0] s_43 = (s_31 ^ {_GEN_61, 1'h0}) ^ s_32;
	wire [128:0] _GEN_90 = {_GEN_61[127:0], 1'h0};
	wire [128:0] _GEN_91 = ((s_31[128:0] & _GEN_90) | (s_31[128:0] & s_32[128:0])) | (_GEN_90 & s_32[128:0]);
	wire [129:0] s_44 = ({_GEN_63, 1'h0} ^ s_33) ^ {_GEN_66, 1'h0};
	wire [128:0] _GEN_92 = {_GEN_63[127:0], 1'h0};
	wire [128:0] _GEN_93 = {_GEN_66[127:0], 1'h0};
	wire [128:0] _GEN_94 = ((_GEN_92 & s_33[128:0]) | (_GEN_92 & _GEN_93)) | (s_33[128:0] & _GEN_93);
	wire [129:0] s_45 = (s_34 ^ {_GEN_68, 1'h0}) ^ s_35;
	wire [128:0] _GEN_95 = {_GEN_68[127:0], 1'h0};
	wire [128:0] _GEN_96 = ((s_34[128:0] & _GEN_95) | (s_34[128:0] & s_35[128:0])) | (_GEN_95 & s_35[128:0]);
	wire [129:0] s_46 = ({_GEN_71, 1'h0} ^ s_36) ^ {_GEN_74, 1'h0};
	wire [128:0] _GEN_97 = {_GEN_71[127:0], 1'h0};
	wire [128:0] _GEN_98 = {_GEN_74[127:0], 1'h0};
	wire [128:0] _GEN_99 = ((_GEN_97 & s_36[128:0]) | (_GEN_97 & _GEN_98)) | (s_36[128:0] & _GEN_98);
	wire [129:0] s_47 = (s_37 ^ {_GEN_76, 1'h0}) ^ s_38;
	wire [128:0] _GEN_100 = {_GEN_76[127:0], 1'h0};
	wire [128:0] _GEN_101 = ((s_37[128:0] & _GEN_100) | (s_37[128:0] & s_38[128:0])) | (_GEN_100 & s_38[128:0]);
	wire [129:0] s_48 = ({_GEN_79, 1'h0} ^ s_39) ^ {_GEN_81, 1'h0};
	wire [128:0] _GEN_102 = {_GEN_79[127:0], 1'h0};
	wire [128:0] _GEN_103 = {_GEN_81[127:0], 1'h0};
	wire [128:0] _GEN_104 = ((_GEN_102 & s_39[128:0]) | (_GEN_102 & _GEN_103)) | (s_39[128:0] & _GEN_103);
	wire [129:0] s_49 = (s_40 ^ {_GEN_84, 1'h0}) ^ s_41;
	wire [128:0] _GEN_105 = {_GEN_84[127:0], 1'h0};
	wire [128:0] _GEN_106 = ((s_40[128:0] & _GEN_105) | (s_40[128:0] & s_41[128:0])) | (_GEN_105 & s_41[128:0]);
	wire [129:0] s_50 = ({_GEN_86, 1'h0} ^ s_42) ^ {_GEN_89, 1'h0};
	wire [128:0] _GEN_107 = {_GEN_86[127:0], 1'h0};
	wire [128:0] _GEN_108 = {_GEN_89[127:0], 1'h0};
	wire [128:0] _GEN_109 = ((_GEN_107 & s_42[128:0]) | (_GEN_107 & _GEN_108)) | (s_42[128:0] & _GEN_108);
	wire [129:0] s_51 = (s_43 ^ {_GEN_91, 1'h0}) ^ s_44;
	wire [128:0] _GEN_110 = {_GEN_91[127:0], 1'h0};
	wire [128:0] _GEN_111 = ((s_43[128:0] & _GEN_110) | (s_43[128:0] & s_44[128:0])) | (_GEN_110 & s_44[128:0]);
	wire [129:0] s_52 = ({_GEN_94, 1'h0} ^ s_45) ^ {_GEN_96, 1'h0};
	wire [128:0] _GEN_112 = {_GEN_94[127:0], 1'h0};
	wire [128:0] _GEN_113 = {_GEN_96[127:0], 1'h0};
	wire [128:0] _GEN_114 = ((_GEN_112 & s_45[128:0]) | (_GEN_112 & _GEN_113)) | (s_45[128:0] & _GEN_113);
	wire [129:0] s_53 = (s_47 ^ {_GEN_101, 1'h0}) ^ s_48;
	wire [128:0] _GEN_115 = {_GEN_101[127:0], 1'h0};
	wire [128:0] _GEN_116 = ((s_47[128:0] & _GEN_115) | (s_47[128:0] & s_48[128:0])) | (_GEN_115 & s_48[128:0]);
	wire [129:0] s_54 = ({_GEN_104, 1'h0} ^ s_49) ^ {_GEN_106, 1'h0};
	wire [128:0] _GEN_117 = {_GEN_104[127:0], 1'h0};
	wire [128:0] _GEN_118 = {_GEN_106[127:0], 1'h0};
	wire [128:0] _GEN_119 = ((_GEN_117 & s_49[128:0]) | (_GEN_117 & _GEN_118)) | (s_49[128:0] & _GEN_118);
	wire [129:0] s_55 = (s_50 ^ {_GEN_109, 1'h0}) ^ s_51;
	wire [128:0] _GEN_120 = {_GEN_109[127:0], 1'h0};
	wire [128:0] _GEN_121 = ((s_50[128:0] & _GEN_120) | (s_50[128:0] & s_51[128:0])) | (_GEN_120 & s_51[128:0]);
	wire [129:0] s_56 = ({_GEN_111, 1'h0} ^ s_52) ^ {_GEN_114, 1'h0};
	wire [128:0] _GEN_122 = {_GEN_111[127:0], 1'h0};
	wire [128:0] _GEN_123 = {_GEN_114[127:0], 1'h0};
	wire [128:0] _GEN_124 = ((_GEN_122 & s_52[128:0]) | (_GEN_122 & _GEN_123)) | (s_52[128:0] & _GEN_123);
	wire [129:0] s_57 = (s_53 ^ {_GEN_116, 1'h0}) ^ s_54;
	wire [128:0] _GEN_125 = {_GEN_116[127:0], 1'h0};
	wire [128:0] _GEN_126 = ((s_53[128:0] & _GEN_125) | (s_53[128:0] & s_54[128:0])) | (_GEN_125 & s_54[128:0]);
	wire [129:0] s_58 = ({_GEN_119, 1'h0} ^ s_55) ^ {_GEN_121, 1'h0};
	wire [128:0] _GEN_127 = {_GEN_119[127:0], 1'h0};
	wire [128:0] _GEN_128 = {_GEN_121[127:0], 1'h0};
	wire [128:0] _GEN_129 = ((_GEN_127 & s_55[128:0]) | (_GEN_127 & _GEN_128)) | (s_55[128:0] & _GEN_128);
	wire [129:0] s_59 = (s_56 ^ {_GEN_124, 1'h0}) ^ s_46;
	wire [128:0] _GEN_130 = {_GEN_124[127:0], 1'h0};
	wire [128:0] _GEN_131 = ((s_56[128:0] & _GEN_130) | (s_56[128:0] & s_46[128:0])) | (_GEN_130 & s_46[128:0]);
	wire [129:0] s_60 = (s_57 ^ {_GEN_126, 1'h0}) ^ s_58;
	wire [128:0] _GEN_132 = {_GEN_126[127:0], 1'h0};
	wire [128:0] _GEN_133 = ((s_57[128:0] & _GEN_132) | (s_57[128:0] & s_58[128:0])) | (_GEN_132 & s_58[128:0]);
	wire [129:0] s_61 = ({_GEN_129, 1'h0} ^ s_59) ^ {_GEN_131, 1'h0};
	wire [128:0] _GEN_134 = {_GEN_129[127:0], 1'h0};
	wire [128:0] _GEN_135 = {_GEN_131[127:0], 1'h0};
	wire [128:0] _GEN_136 = ((_GEN_134 & s_59[128:0]) | (_GEN_134 & _GEN_135)) | (s_59[128:0] & _GEN_135);
	wire [129:0] s_62 = (s_60 ^ {_GEN_133, 1'h0}) ^ s_61;
	wire [128:0] _GEN_137 = {_GEN_133[127:0], 1'h0};
	wire [128:0] _GEN_138 = ((s_60[128:0] & _GEN_137) | (s_60[128:0] & s_61[128:0])) | (_GEN_137 & s_61[128:0]);
	wire [129:0] s_63 = (s_62 ^ {_GEN_138, 1'h0}) ^ {_GEN_136, 1'h0};
	wire [128:0] _GEN_139 = {_GEN_138[127:0], 1'h0};
	wire [128:0] _GEN_140 = {_GEN_136[127:0], 1'h0};
	wire [128:0] _GEN_141 = ((s_62[128:0] & _GEN_139) | (s_62[128:0] & _GEN_140)) | (_GEN_139 & _GEN_140);
	wire [128:0] _GEN_142 = {_GEN_141[127:0], 1'h0};
	wire [128:0] _GEN_143 = {_GEN_99[127:0], 1'h0};
	always @(posedge clock) begin
		if (io_pipe_0_valid) begin
			mul_a_pipe_b <= (io_pipe_0_bits_funct6[0] ? _GEN_14[io_pipe_0_bits_rvs1_eew * 65+:65] : {1'h0, io_pipe_0_bits_rvs1_elem});
			mul_b_pipe_b <= (&_decode_andMatrixOutputs_T_1 ? {1'h0, io_pipe_0_bits_rvd_elem} : in_vs2);
			in_vs2_pipe_pipe_b <= in_vs2;
			in_vd_pipe_pipe_b <= io_pipe_0_bits_rvd_elem;
			ctrl_MULSub_pipe_b <= &{io_pipe_0_bits_funct6[1], io_pipe_0_bits_funct6[3], decode_invInputs[4]};
			ctrl_MULSwapVdV2_pipe_b <= &_decode_andMatrixOutputs_T_1;
			ctrl_MULAccumulate_pipe_b <= |{&_decode_andMatrixOutputs_T_1, &{io_pipe_0_bits_funct6[2], io_pipe_0_bits_funct6[3]}};
			ctrl_MULHi_pipe_b <= |{&{decode_invInputs[0], decode_invInputs[3]}, &{io_pipe_0_bits_funct6[1], decode_invInputs[3], io_pipe_0_bits_funct3[1]}};
		end
		if (io_pipe_1_valid) begin
			pp_sum_s2_pipe_b <= (s_63 ^ {_GEN_141, 1'h0}) ^ {_GEN_99, 1'h0};
			pp_carry_s2_pipe_b <= {((s_63[128:0] & _GEN_142) | (s_63[128:0] & _GEN_143)) | (_GEN_142 & _GEN_143), 1'h0};
		end
		if (io_pipe_2_valid)
			prod_pipe_pipe_b <= pp_sum_s2_pipe_b + pp_carry_s2_pipe_b;
		if (in_vs2_pipe_pipe_v)
			in_vs2_pipe_pipe_pipe_b <= in_vs2_pipe_pipe_b;
		if (in_vs2_pipe_pipe_pipe_v)
			in_vs2_pipe_pipe_pipe_pipe_b <= in_vs2_pipe_pipe_pipe_b;
		if (in_vd_pipe_pipe_v)
			in_vd_pipe_pipe_pipe_b <= in_vd_pipe_pipe_b;
		if (in_vd_pipe_pipe_pipe_v)
			in_vd_pipe_pipe_pipe_pipe_b <= in_vd_pipe_pipe_pipe_b;
		if (ctrl_MULSub_pipe_v)
			ctrl_MULSub_pipe_pipe_b <= ctrl_MULSub_pipe_b;
		if (ctrl_MULSub_pipe_pipe_v)
			ctrl_MULSub_pipe_pipe_pipe_b <= ctrl_MULSub_pipe_pipe_b;
		if (ctrl_MULSwapVdV2_pipe_v)
			ctrl_MULSwapVdV2_pipe_pipe_b <= ctrl_MULSwapVdV2_pipe_b;
		if (ctrl_MULSwapVdV2_pipe_pipe_v)
			ctrl_MULSwapVdV2_pipe_pipe_pipe_b <= ctrl_MULSwapVdV2_pipe_pipe_b;
		if (ctrl_MULAccumulate_pipe_v)
			ctrl_MULAccumulate_pipe_pipe_b <= ctrl_MULAccumulate_pipe_b;
		if (ctrl_MULAccumulate_pipe_pipe_v)
			ctrl_MULAccumulate_pipe_pipe_pipe_b <= ctrl_MULAccumulate_pipe_pipe_b;
		if (ctrl_MULHi_pipe_v)
			ctrl_MULHi_pipe_pipe_b <= ctrl_MULHi_pipe_b;
		if (ctrl_MULHi_pipe_pipe_v)
			ctrl_MULHi_pipe_pipe_pipe_b <= ctrl_MULHi_pipe_pipe_b;
		if (reset) begin
			in_vs2_pipe_pipe_v <= 1'h0;
			in_vs2_pipe_pipe_pipe_v <= 1'h0;
			in_vd_pipe_pipe_v <= 1'h0;
			in_vd_pipe_pipe_pipe_v <= 1'h0;
			ctrl_MULSub_pipe_v <= 1'h0;
			ctrl_MULSub_pipe_pipe_v <= 1'h0;
			ctrl_MULSwapVdV2_pipe_v <= 1'h0;
			ctrl_MULSwapVdV2_pipe_pipe_v <= 1'h0;
			ctrl_MULAccumulate_pipe_v <= 1'h0;
			ctrl_MULAccumulate_pipe_pipe_v <= 1'h0;
			ctrl_MULHi_pipe_v <= 1'h0;
			ctrl_MULHi_pipe_pipe_v <= 1'h0;
		end
		else begin
			in_vs2_pipe_pipe_v <= io_pipe_0_valid;
			in_vs2_pipe_pipe_pipe_v <= in_vs2_pipe_pipe_v;
			in_vd_pipe_pipe_v <= io_pipe_0_valid;
			in_vd_pipe_pipe_pipe_v <= in_vd_pipe_pipe_v;
			ctrl_MULSub_pipe_v <= io_pipe_0_valid;
			ctrl_MULSub_pipe_pipe_v <= ctrl_MULSub_pipe_v;
			ctrl_MULSwapVdV2_pipe_v <= io_pipe_0_valid;
			ctrl_MULSwapVdV2_pipe_pipe_v <= ctrl_MULSwapVdV2_pipe_v;
			ctrl_MULAccumulate_pipe_v <= io_pipe_0_valid;
			ctrl_MULAccumulate_pipe_pipe_v <= ctrl_MULAccumulate_pipe_v;
			ctrl_MULHi_pipe_v <= io_pipe_0_valid;
			ctrl_MULHi_pipe_pipe_v <= ctrl_MULHi_pipe_v;
		end
	end
	assign io_set_vxsat = ((io_pipe_3_valid & (smul_clip_hi | smul_clip_lo)) & ctrl_smul) & |io_pipe_3_bits_wmask;
	assign io_write_valid = io_pipe_3_valid;
	assign io_write_bits_eg = io_pipe_3_bits_wvd_eg;
	assign io_write_bits_data = _GEN_12[io_pipe_3_bits_vd_eew * 128+:128];
	assign io_write_bits_mask = {{8 {io_pipe_3_bits_wmask[15]}}, {8 {io_pipe_3_bits_wmask[14]}}, {8 {io_pipe_3_bits_wmask[13]}}, {8 {io_pipe_3_bits_wmask[12]}}, {8 {io_pipe_3_bits_wmask[11]}}, {8 {io_pipe_3_bits_wmask[10]}}, {8 {io_pipe_3_bits_wmask[9]}}, {8 {io_pipe_3_bits_wmask[8]}}, {8 {io_pipe_3_bits_wmask[7]}}, {8 {io_pipe_3_bits_wmask[6]}}, {8 {io_pipe_3_bits_wmask[5]}}, {8 {io_pipe_3_bits_wmask[4]}}, {8 {io_pipe_3_bits_wmask[3]}}, {8 {io_pipe_3_bits_wmask[2]}}, {8 {io_pipe_3_bits_wmask[1]}}, {8 {io_pipe_3_bits_wmask[0]}}};
endmodule
module ExecuteSequencer (
	clock,
	reset,
	io_dis_ready,
	io_dis_valid,
	io_dis_bits_bits,
	io_dis_bits_vconfig_vl,
	io_dis_bits_vconfig_vtype_vsew,
	io_dis_bits_vconfig_vtype_vlmul_sign,
	io_dis_bits_vconfig_vtype_vlmul_mag,
	io_dis_bits_vstart,
	io_dis_bits_rs1_data,
	io_dis_bits_vat,
	io_dis_bits_rm,
	io_dis_bits_emul,
	io_dis_bits_reduction,
	io_dis_bits_scalar_to_vd0,
	io_dis_bits_wide_vd,
	io_dis_bits_wide_vs2,
	io_dis_bits_writes_mask,
	io_dis_bits_reads_vs1_mask,
	io_dis_bits_reads_vs2_mask,
	io_dis_bits_renv1,
	io_dis_bits_renv2,
	io_dis_bits_renvd,
	io_dis_bits_renvm,
	io_dis_bits_wvd,
	io_seq_hazard_valid,
	io_seq_hazard_bits_vat,
	io_seq_hazard_bits_rintent,
	io_seq_hazard_bits_wintent,
	io_vat,
	io_older_writes,
	io_older_reads,
	io_vat_head,
	io_busy,
	io_iss_ready,
	io_iss_valid,
	io_iss_bits_fu_sel,
	io_iss_bits_eidx,
	io_iss_bits_vl,
	io_iss_bits_rvs1_eew,
	io_iss_bits_rvs2_eew,
	io_iss_bits_rvd_eew,
	io_iss_bits_vd_eew,
	io_iss_bits_sew,
	io_iss_bits_scalar,
	io_iss_bits_use_scalar_rvs1,
	io_iss_bits_use_zero_rvs2,
	io_iss_bits_use_slide_rvs2,
	io_iss_bits_slide_data,
	io_iss_bits_use_wmask,
	io_iss_bits_eidx_mask,
	io_iss_bits_full_tail_mask,
	io_iss_bits_rm,
	io_iss_bits_acc,
	io_iss_bits_acc_copy,
	io_iss_bits_acc_fold,
	io_iss_bits_acc_fold_id,
	io_iss_bits_acc_ew,
	io_iss_bits_pipe_depth,
	io_iss_bits_wvd_eg,
	io_iss_bits_funct3,
	io_iss_bits_funct6,
	io_iss_bits_rs1,
	io_iss_bits_rs2,
	io_iss_bits_rd,
	io_iss_bits_vm,
	io_iss_bits_head,
	io_iss_bits_tail,
	io_iss_bits_vat,
	io_rvs1_ready,
	io_rvs1_valid,
	io_rvs1_bits_eg,
	io_rvs1_bits_oldest,
	io_rvs2_ready,
	io_rvs2_valid,
	io_rvs2_bits_eg,
	io_rvs2_bits_oldest,
	io_rvd_ready,
	io_rvd_valid,
	io_rvd_bits_eg,
	io_rvd_bits_oldest,
	io_rvm_ready,
	io_rvm_valid,
	io_rvm_bits_eg,
	io_rvm_bits_oldest,
	io_pipe_write_req_request,
	io_pipe_write_req_available,
	io_pipe_write_req_fire,
	io_pipe_write_req_bank_sel,
	io_pipe_write_req_pipe_depth,
	io_pipe_write_req_oldest,
	io_vgu_slide_req_ready,
	io_vgu_slide_req_valid,
	io_vgu_slide_req_bits_head,
	io_vgu_slide_req_bits_tail,
	io_vgu_slide_data,
	io_vgu_gather_eidx_ready,
	io_vgu_gather_eidx_valid,
	io_vgu_gather_eidx_bits_eidx,
	io_vgu_gather_eidx_bits_eg,
	io_acc_valid,
	io_acc_ready
);
	input clock;
	input reset;
	output wire io_dis_ready;
	input io_dis_valid;
	input [31:0] io_dis_bits_bits;
	input [8:0] io_dis_bits_vconfig_vl;
	input [2:0] io_dis_bits_vconfig_vtype_vsew;
	input io_dis_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_dis_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_dis_bits_vstart;
	input [63:0] io_dis_bits_rs1_data;
	input [2:0] io_dis_bits_vat;
	input [2:0] io_dis_bits_rm;
	input [1:0] io_dis_bits_emul;
	input io_dis_bits_reduction;
	input io_dis_bits_scalar_to_vd0;
	input io_dis_bits_wide_vd;
	input io_dis_bits_wide_vs2;
	input io_dis_bits_writes_mask;
	input io_dis_bits_reads_vs1_mask;
	input io_dis_bits_reads_vs2_mask;
	input io_dis_bits_renv1;
	input io_dis_bits_renv2;
	input io_dis_bits_renvd;
	input io_dis_bits_renvm;
	input io_dis_bits_wvd;
	output wire io_seq_hazard_valid;
	output wire [2:0] io_seq_hazard_bits_vat;
	output wire [63:0] io_seq_hazard_bits_rintent;
	output wire [63:0] io_seq_hazard_bits_wintent;
	output wire [2:0] io_vat;
	input [63:0] io_older_writes;
	input [63:0] io_older_reads;
	input [2:0] io_vat_head;
	output wire io_busy;
	input io_iss_ready;
	output wire io_iss_valid;
	output wire [11:0] io_iss_bits_fu_sel;
	output wire [7:0] io_iss_bits_eidx;
	output wire [8:0] io_iss_bits_vl;
	output wire [1:0] io_iss_bits_rvs1_eew;
	output wire [1:0] io_iss_bits_rvs2_eew;
	output wire [1:0] io_iss_bits_rvd_eew;
	output wire [1:0] io_iss_bits_vd_eew;
	output wire [1:0] io_iss_bits_sew;
	output wire [63:0] io_iss_bits_scalar;
	output wire io_iss_bits_use_scalar_rvs1;
	output wire io_iss_bits_use_zero_rvs2;
	output wire io_iss_bits_use_slide_rvs2;
	output wire [127:0] io_iss_bits_slide_data;
	output wire io_iss_bits_use_wmask;
	output wire [15:0] io_iss_bits_eidx_mask;
	output wire [127:0] io_iss_bits_full_tail_mask;
	output wire [2:0] io_iss_bits_rm;
	output wire io_iss_bits_acc;
	output wire io_iss_bits_acc_copy;
	output wire io_iss_bits_acc_fold;
	output wire [3:0] io_iss_bits_acc_fold_id;
	output wire io_iss_bits_acc_ew;
	output wire [2:0] io_iss_bits_pipe_depth;
	output wire [5:0] io_iss_bits_wvd_eg;
	output wire [2:0] io_iss_bits_funct3;
	output wire [5:0] io_iss_bits_funct6;
	output wire [4:0] io_iss_bits_rs1;
	output wire [4:0] io_iss_bits_rs2;
	output wire [4:0] io_iss_bits_rd;
	output wire io_iss_bits_vm;
	output wire io_iss_bits_head;
	output wire io_iss_bits_tail;
	output wire [2:0] io_iss_bits_vat;
	input io_rvs1_ready;
	output wire io_rvs1_valid;
	output wire [5:0] io_rvs1_bits_eg;
	output wire io_rvs1_bits_oldest;
	input io_rvs2_ready;
	output wire io_rvs2_valid;
	output wire [5:0] io_rvs2_bits_eg;
	output wire io_rvs2_bits_oldest;
	input io_rvd_ready;
	output wire io_rvd_valid;
	output wire [5:0] io_rvd_bits_eg;
	output wire io_rvd_bits_oldest;
	input io_rvm_ready;
	output wire io_rvm_valid;
	output wire [5:0] io_rvm_bits_eg;
	output wire io_rvm_bits_oldest;
	output wire io_pipe_write_req_request;
	input io_pipe_write_req_available;
	output wire io_pipe_write_req_fire;
	output wire [1:0] io_pipe_write_req_bank_sel;
	output wire [2:0] io_pipe_write_req_pipe_depth;
	output wire io_pipe_write_req_oldest;
	input io_vgu_slide_req_ready;
	output wire io_vgu_slide_req_valid;
	output wire [3:0] io_vgu_slide_req_bits_head;
	output wire [3:0] io_vgu_slide_req_bits_tail;
	input [127:0] io_vgu_slide_data;
	output wire io_vgu_gather_eidx_ready;
	input io_vgu_gather_eidx_valid;
	input [63:0] io_vgu_gather_eidx_bits_eidx;
	input [5:0] io_vgu_gather_eidx_bits_eg;
	input io_acc_valid;
	output wire io_acc_ready;
	wire iss_valid;
	wire [5:0] io_rvs2_bits_eg_0;
	wire _exu_scheduler_io_reqs_0_available;
	reg valid;
	reg [31:0] inst_bits;
	reg [8:0] inst_vconfig_vl;
	reg [2:0] inst_vconfig_vtype_vsew;
	reg inst_vconfig_vtype_vlmul_sign;
	reg [1:0] inst_vconfig_vtype_vlmul_mag;
	reg [2:0] inst_vat;
	reg [2:0] inst_rm;
	reg renacc;
	reg inst_writes_mask;
	reg inst_reads_vs1_mask;
	reg inst_reads_vs2_mask;
	reg inst_renv1;
	reg inst_renv2;
	reg renvd;
	reg inst_renvm;
	reg inst_wvd;
	reg head;
	reg [63:0] wvd_mask;
	reg [63:0] rvs1_mask;
	reg [63:0] rvs2_mask;
	reg [63:0] rvd_mask;
	reg [1:0] rvm_mask;
	reg [1:0] vs1_eew;
	reg [1:0] vs2_eew;
	reg [1:0] vs3_eew;
	reg [1:0] vd_eew;
	reg slide;
	reg slide_up;
	reg [8:0] slide_offset;
	reg [3:0] slide_head;
	reg [3:0] slide_tail;
	reg sets_wmask;
	reg uses_perm;
	reg elementwise;
	reg zext_imm5;
	reg pipelined;
	reg [2:0] pipe_stages;
	reg [11:0] fu_sel;
	reg [8:0] eff_vl;
	reg [8:0] next_eidx;
	reg rgatherei16;
	reg [1:0] incr_eew;
	reg increments_as_mask;
	reg [7:0] eidx;
	reg acc_fold;
	reg [3:0] acc_fold_id;
	reg [5:0] rvs1_eg;
	reg [5:0] rvs2_eg;
	reg [5:0] rvd_eg;
	reg [5:0] rvm_eg;
	reg [5:0] wvd_eg_r;
	reg compress;
	reg [63:0] uscalar;
	reg [63:0] sscalar;
	reg rgather;
	reg rgather_ix;
	reg rgather_v;
	wire [3:0] _acc_fold_id_T = acc_fold_id + 4'h1;
	wire [2:0] _wvd_eg_r_off_T_3 = 3'h4 - {1'h0, vd_eew};
	wire renv1 = inst_renv1 & ~renacc;
	wire renv2 = (rgather_ix ? head : inst_renv2) & (~renacc | ~acc_fold);
	wire eidx_tail = next_eidx == eff_vl;
	wire tail = (renacc ? acc_fold & ((_acc_fold_id_T == {1'h0, _wvd_eg_r_off_T_3}) | elementwise) : eidx_tail);
	wire io_pipe_write_req_fire_0 = io_iss_ready & iss_valid;
	wire io_dis_ready_0 = ~valid | (tail & io_pipe_write_req_fire_0);
	wire _GEN = io_dis_ready_0 & io_dis_valid;
	wire [6:0] _compress_WIRE = {1'h0, io_dis_bits_bits[31:26]};
	wire [17:0] dis_ctrl_decode_invInputs = ~{io_dis_bits_bits[18:15], io_dis_bits_bits[24:20], io_dis_bits_bits[14:12], io_dis_bits_bits[31:26]};
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_87 = {dis_ctrl_decode_invInputs[0], io_dis_bits_bits[27], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[13], dis_ctrl_decode_invInputs[17]};
	wire dis_rgatherei16 = ~(|io_dis_bits_bits[14:12]) & (((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? _compress_WIRE : 7'h40) == 7'h0e);
	wire [1:0] _GEN_0 = {1'h0, io_dis_bits_wide_vs2};
	wire [8:0] dis_eff_vl = (io_dis_bits_scalar_to_vd0 ? 9'h001 : ((io_dis_bits_bits[14:12] == 3'h3) & (((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? _compress_WIRE : 7'h40) == 7'h27) ? {3'h0, 6'h20 >> io_dis_bits_vconfig_vtype_vsew} << io_dis_bits_emul : io_dis_bits_vconfig_vl));
	wire [1:0] dis_vs1_eew = (dis_rgatherei16 ? 2'h1 : io_dis_bits_vconfig_vtype_vsew[1:0] + {1'h0, io_dis_bits_reduction & io_dis_bits_wide_vd});
	wire [2:0] dis_vs2_eew = (&_dis_ctrl_decode_andMatrixOutputs_T_87 ? io_dis_bits_vconfig_vtype_vsew - {1'h0, ~io_dis_bits_bits[17:16] + 2'h1} : {1'h0, io_dis_bits_vconfig_vtype_vsew[1:0] + _GEN_0});
	wire [63:0] _io_seq_hazard_bits_rintent_T_1 = (rvs1_mask | rvs2_mask) | rvd_mask;
	wire [63:0] _rvs1_mask_T_66 = 64'h0000000000000001 << rvs1_eg;
	wire [63:0] _rvs2_mask_T_66 = 64'h0000000000000001 << io_rvs2_bits_eg_0;
	wire [63:0] _rvd_mask_T_67 = 64'h0000000000000001 << rvd_eg;
	wire [63:0] _rvm_mask_T_2 = 64'h0000000000000001 << rvm_eg;
	wire [63:0] wvd_clr_mask = 64'h0000000000000001 << wvd_eg_r;
	wire [63:0] vd_write_oh = (inst_wvd ? wvd_clr_mask : 64'h0000000000000000);
	wire [63:0] rgather_eidx = (rgather_ix ? uscalar : io_vgu_gather_eidx_bits_eidx);
	wire [3:0] _GEN_1 = {1'h0, inst_vconfig_vtype_vsew};
	wire [3:0] _GEN_2 = {1'h0, inst_vconfig_vtype_vlmul_sign, ~inst_vconfig_vtype_vlmul_mag};
	wire read_eidx_buffer = rgather_v | rgatherei16;
	assign io_rvs2_bits_eg_0 = (read_eidx_buffer ? io_vgu_gather_eidx_bits_eg : rvs2_eg);
	wire [2:0] _GEN_3 = {1'h0, vs1_eew};
	wire [2:0] _GEN_4 = {1'h0, vs2_eew};
	wire [2:0] _GEN_5 = {1'h0, vs3_eew};
	wire oldest = inst_vat == io_vat_head;
	wire exu_scheduler_io_reqs_0_request = valid & pipelined;
	wire [9:0] _GEN_10 = {1'h0, slide_offset};
	wire [9:0] _slide_down_byte_mask_T_13 = {2'h0, eidx} + _GEN_10;
	wire read_slide_buffer = slide & (slide_up ? next_eidx > slide_offset : _slide_down_byte_mask_T_13 < {1'h0, 9'h100 >> (_GEN_1 + _GEN_2)});
	assign iss_valid = (((((((((valid & ({((((renv1 ? _rvs1_mask_T_66 : 64'h0000000000000000) | (renv2 ? _rvs2_mask_T_66 : 64'h0000000000000000)) | (renvd ? _rvd_mask_T_67 : 64'h0000000000000000)) | (inst_renvm ? _rvm_mask_T_2 : 64'h0000000000000000)) & io_older_writes, vd_write_oh & io_older_writes, vd_write_oh & io_older_reads} == 192'h000000000000000000000000000000000000000000000000)) & ~(renv1 & ~io_rvs1_ready)) & ~(renv2 & ~io_rvs2_ready)) & ~(renvd & ~io_rvd_ready)) & ~(inst_renvm & ~io_rvm_ready)) & ~(read_slide_buffer & ~io_vgu_slide_req_ready)) & ~(read_eidx_buffer & ~io_vgu_gather_eidx_valid)) & ~(pipelined & ~io_pipe_write_req_available)) & ~(pipelined & ~_exu_scheduler_io_reqs_0_available)) & ~(renacc & ~io_acc_valid);
	wire [10:0] _head_mask_T = {3'h0, eidx} << vd_eew;
	wire [30:0] head_mask = 31'h0000ffff << _head_mask_T[3:0];
	wire [11:0] _GEN_11 = {3'h0, next_eidx};
	wire [11:0] _GEN_12 = {10'h000, vd_eew};
	wire [11:0] _tail_mask_T = _GEN_11 << _GEN_12;
	wire [11:0] _GEN_13 = {3'h0, slide_offset};
	wire [11:0] _slideup_mask_T_4 = _GEN_13 << _GEN_12;
	wire [30:0] _slideup_mask_T_6 = 31'h0000ffff << _slideup_mask_T_4[3:0];
	wire [15:0] _slideup_mask_T_7 = (next_eidx <= slide_offset ? 16'h0000 : _slideup_mask_T_6[15:0]);
	wire [11:0] _GEN_14 = {10'h000, vs2_eew};
	wire [11:0] _slide_down_byte_mask_T_34 = {3'h0, (9'h100 >> (_GEN_1 + _GEN_2)) - slide_offset} << _GEN_14;
	wire [15:0] slide_down_byte_mask = ((slide & ~slide_up) & (({1'h0, next_eidx} + _GEN_10) > {1'h0, 9'h100 >> (_GEN_1 + _GEN_2)}) ? (_slide_down_byte_mask_T_13 >= {1'h0, 9'h100 >> (_GEN_1 + _GEN_2)} ? 16'h0000 : 16'hffff >> (4'h0 - _slide_down_byte_mask_T_34[3:0])) : 16'hffff);
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_141 = {dis_ctrl_decode_invInputs[0], io_dis_bits_bits[27], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[13], io_dis_bits_bits[18]};
	wire [5:0] _GEN_15 = {inst_bits[11:7], 1'h0};
	wire [2:0] rvs1_eg_off = 3'h0 >> (io_dis_bits_reads_vs1_mask ? 3'h7 : 3'h4 - {1'h0, dis_vs1_eew});
	wire [11:0] _slide_head_T_7 = _GEN_11 << _GEN_14;
	wire [11:0] _slide_head_T_4 = _GEN_13 << _GEN_14;
	wire [11:0] _slide_tail_T_11 = {3'h0, eff_vl} << _GEN_14;
	wire [8:0] dis_vlmax = 9'h100 >> ({1'h0, io_dis_bits_vconfig_vtype_vsew} + {1'h0, io_dis_bits_vconfig_vtype_vlmul_sign, ~io_dis_bits_vconfig_vtype_vlmul_mag});
	wire [2:0] _dis_next_eidx_next_T_8 = 3'h4 - io_dis_bits_vconfig_vtype_vsew;
	wire [2:0] _dis_next_eidx_next_T_6 = 3'h0 >> _dis_next_eidx_next_T_8;
	wire [8:0] dis_next_eidx_next = {7'h00, {1'h0, _dis_next_eidx_next_T_6[0]} + 2'h1} << _dis_next_eidx_next_T_8;
	wire [8:0] dis_next_eidx = (io_dis_bits_vconfig_vl > dis_next_eidx_next ? dis_next_eidx_next : io_dis_bits_vconfig_vl);
	wire [15:0] _GEN_16 = {13'h0000, io_dis_bits_vconfig_vtype_vsew};
	wire [15:0] _slide_tail_T = {7'h00, io_dis_bits_vconfig_vl} << _GEN_16;
	wire [2:0] _rvs2_eg_off_T_3 = 3'h4 - dis_vs2_eew;
	wire [5:0] _GEN_17 = {io_dis_bits_bits[24:20], 1'h0};
	wire [2:0] rvs2_eg_off_1 = 3'h0 >> (io_dis_bits_reads_vs2_mask ? 3'h7 : _rvs2_eg_off_T_3);
	wire [63:0] _GEN_18 = {59'h000000000000000, io_dis_bits_bits[19:15]};
	wire dis_rgather_ix = (((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? _compress_WIRE : 7'h40) == 7'h0c) & ((io_dis_bits_bits[14:12] == 3'h4) | (io_dis_bits_bits[14:12] == 3'h3));
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_23 = {io_dis_bits_bits[28], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[8]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_44 = {io_dis_bits_bits[27], io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_52 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_61 = {io_dis_bits_bits[26], dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_67 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_69 = {io_dis_bits_bits[28], io_dis_bits_bits[31], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_70 = {io_dis_bits_bits[29], io_dis_bits_bits[31], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_74 = {dis_ctrl_decode_invInputs[2], io_dis_bits_bits[30], io_dis_bits_bits[31], io_dis_bits_bits[12]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_86 = {io_dis_bits_bits[26], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_94 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_98 = {io_dis_bits_bits[28], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_105 = {io_dis_bits_bits[29], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [11:0] _dis_ctrl_decode_orMatrixOutputs_T_34 = {&_dis_ctrl_decode_andMatrixOutputs_T_23, &_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_52, &_dis_ctrl_decode_andMatrixOutputs_T_61, &_dis_ctrl_decode_andMatrixOutputs_T_67, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_70, &_dis_ctrl_decode_andMatrixOutputs_T_74, &_dis_ctrl_decode_andMatrixOutputs_T_86, &_dis_ctrl_decode_andMatrixOutputs_T_94, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105};
	wire dis_slide = ((io_dis_bits_bits[31:26] == 6'h0e) | (io_dis_bits_bits[31:26] == 6'h0f)) & |io_dis_bits_bits[14:12];
	wire [63:0] dis_uscalar = (io_dis_bits_bits[14] ? io_dis_bits_rs1_data : _GEN_18);
	wire [8:0] _dis_slide_offset_T_1 = 9'h100 >> io_dis_bits_vconfig_vtype_vsew;
	wire [8:0] dis_slide_offset = ((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? (dis_uscalar > {55'h00000000000000, _dis_slide_offset_T_1} ? _dis_slide_offset_T_1 : dis_uscalar[8:0]) : 9'h001);
	wire [1:0] _GEN_19 = {1'h0, io_dis_bits_wide_vd};
	wire dis_increments_as_mask = ((~io_dis_bits_renv1 | io_dis_bits_reads_vs1_mask) & (~io_dis_bits_renv2 | io_dis_bits_reads_vs2_mask)) & (~io_dis_bits_wvd | io_dis_bits_writes_mask);
	wire [1:0] dis_vd_eew = io_dis_bits_vconfig_vtype_vsew[1:0] + _GEN_19;
	wire [2:0] _dis_incr_eew_T_1 = (io_dis_bits_renv2 ? dis_vs2_eew : 3'h0);
	wire [2:0] _GEN_20 = {1'h0, (|(io_dis_bits_renv1 ? dis_vs1_eew : 2'h0) & io_dis_bits_renv1 ? dis_vs1_eew : 2'h0)};
	wire [2:0] _dis_incr_eew_T_6 = (_dis_incr_eew_T_1 > _GEN_20 ? _dis_incr_eew_T_1 : _GEN_20);
	wire [2:0] _GEN_21 = {1'h0, (io_dis_bits_renvd ? dis_vd_eew : 2'h0)};
	wire [2:0] _dis_incr_eew_T_8 = (_GEN_21 > _dis_incr_eew_T_6 ? _GEN_21 : _dis_incr_eew_T_6);
	wire [2:0] _GEN_22 = {1'h0, dis_vd_eew};
	wire [2:0] dis_incr_eew = (_GEN_22 > _dis_incr_eew_T_8 ? _GEN_22 : _dis_incr_eew_T_8);
	wire [127:0] _GEN_23 = {{8 {&io_dis_bits_bits[11:10]}}, {8 {io_dis_bits_bits[11:10] == 2'h2}}, {8 {io_dis_bits_bits[11:10] == 2'h1}}, {8 {io_dis_bits_bits[11:10] == 2'h0}}, {4 {&io_dis_bits_bits[11:9]}}, {4 {io_dis_bits_bits[11:9] == 3'h6}}, {4 {io_dis_bits_bits[11:9] == 3'h5}}, {4 {io_dis_bits_bits[11:9] == 3'h4}}, {4 {io_dis_bits_bits[11:9] == 3'h3}}, {4 {io_dis_bits_bits[11:9] == 3'h2}}, {4 {io_dis_bits_bits[11:9] == 3'h1}}, {4 {io_dis_bits_bits[11:9] == 3'h0}}, {2 {&io_dis_bits_bits[11:8]}}, {2 {io_dis_bits_bits[11:8] == 4'he}}, {2 {io_dis_bits_bits[11:8] == 4'hd}}, {2 {io_dis_bits_bits[11:8] == 4'hc}}, {2 {io_dis_bits_bits[11:8] == 4'hb}}, {2 {io_dis_bits_bits[11:8] == 4'ha}}, {2 {io_dis_bits_bits[11:8] == 4'h9}}, {2 {io_dis_bits_bits[11:8] == 4'h8}}, {2 {io_dis_bits_bits[11:8] == 4'h7}}, {2 {io_dis_bits_bits[11:8] == 4'h6}}, {2 {io_dis_bits_bits[11:8] == 4'h5}}, {2 {io_dis_bits_bits[11:8] == 4'h4}}, {2 {io_dis_bits_bits[11:8] == 4'h3}}, {2 {io_dis_bits_bits[11:8] == 4'h2}}, {2 {io_dis_bits_bits[11:8] == 4'h1}}, {2 {io_dis_bits_bits[11:8] == 4'h0}}, 32'h00000001 << io_dis_bits_bits[11:7]};
	wire [31:0] _GEN_24 = _GEN_23[(io_dis_bits_emul + _GEN_19) * 32+:32];
	wire [127:0] _GEN_25 = {{8 {&io_dis_bits_bits[24:23]}}, {8 {io_dis_bits_bits[24:23] == 2'h2}}, {8 {io_dis_bits_bits[24:23] == 2'h1}}, {8 {io_dis_bits_bits[24:23] == 2'h0}}, {4 {&io_dis_bits_bits[24:22]}}, {4 {io_dis_bits_bits[24:22] == 3'h6}}, {4 {io_dis_bits_bits[24:22] == 3'h5}}, {4 {io_dis_bits_bits[24:22] == 3'h4}}, {4 {io_dis_bits_bits[24:22] == 3'h3}}, {4 {io_dis_bits_bits[24:22] == 3'h2}}, {4 {io_dis_bits_bits[24:22] == 3'h1}}, {4 {io_dis_bits_bits[24:22] == 3'h0}}, {2 {&io_dis_bits_bits[24:21]}}, {2 {io_dis_bits_bits[24:21] == 4'he}}, {2 {io_dis_bits_bits[24:21] == 4'hd}}, {2 {io_dis_bits_bits[24:21] == 4'hc}}, {2 {io_dis_bits_bits[24:21] == 4'hb}}, {2 {io_dis_bits_bits[24:21] == 4'ha}}, {2 {io_dis_bits_bits[24:21] == 4'h9}}, {2 {io_dis_bits_bits[24:21] == 4'h8}}, {2 {io_dis_bits_bits[24:21] == 4'h7}}, {2 {io_dis_bits_bits[24:21] == 4'h6}}, {2 {io_dis_bits_bits[24:21] == 4'h5}}, {2 {io_dis_bits_bits[24:21] == 4'h4}}, {2 {io_dis_bits_bits[24:21] == 4'h3}}, {2 {io_dis_bits_bits[24:21] == 4'h2}}, {2 {io_dis_bits_bits[24:21] == 4'h1}}, {2 {io_dis_bits_bits[24:21] == 4'h0}}, 32'h00000001 << io_dis_bits_bits[24:20]};
	wire [31:0] _GEN_26 = _GEN_25[(io_dis_bits_reads_vs2_mask ? 2'h0 : io_dis_bits_emul + _GEN_0) * 32+:32];
	wire [63:0] _rvs2_mask_T_65 = (io_dis_bits_renv2 ? {{2 {_GEN_26[31]}}, {2 {_GEN_26[30]}}, {2 {_GEN_26[29]}}, {2 {_GEN_26[28]}}, {2 {_GEN_26[27]}}, {2 {_GEN_26[26]}}, {2 {_GEN_26[25]}}, {2 {_GEN_26[24]}}, {2 {_GEN_26[23]}}, {2 {_GEN_26[22]}}, {2 {_GEN_26[21]}}, {2 {_GEN_26[20]}}, {2 {_GEN_26[19]}}, {2 {_GEN_26[18]}}, {2 {_GEN_26[17]}}, {2 {_GEN_26[16]}}, {2 {_GEN_26[15]}}, {2 {_GEN_26[14]}}, {2 {_GEN_26[13]}}, {2 {_GEN_26[12]}}, {2 {_GEN_26[11]}}, {2 {_GEN_26[10]}}, {2 {_GEN_26[9]}}, {2 {_GEN_26[8]}}, {2 {_GEN_26[7]}}, {2 {_GEN_26[6]}}, {2 {_GEN_26[5]}}, {2 {_GEN_26[4]}}, {2 {_GEN_26[3]}}, {2 {_GEN_26[2]}}, {2 {_GEN_26[1]}}, {2 {_GEN_26[0]}}} : 64'h0000000000000000);
	wire _GEN_27 = io_pipe_write_req_fire_0 & ~tail;
	wire [2:0] offset = (inst_writes_mask ? 3'h7 : _wvd_eg_r_off_T_3);
	wire [2:0] _rvs2_eg_off_T_6 = 3'h4 - _GEN_4;
	wire [2:0] _rvs1_eg_off_T_3 = 3'h4 - _GEN_3;
	wire [2:0] offset_2 = (inst_reads_vs1_mask ? 3'h7 : _rvs1_eg_off_T_3);
	wire [2:0] _rvd_eg_off_T_3 = 3'h4 - _GEN_5;
	wire [7:0] _GEN_28 = {5'h00, _rvd_eg_off_T_3};
	wire [2:0] _next_next_eidx_next_T_8 = 3'h4 - {1'h0, incr_eew};
	wire [16:0] _next_next_eidx_next_T_12 = {7'h00, {1'h0, next_eidx >> _next_next_eidx_next_T_8} + 10'h001} << _next_next_eidx_next_T_8;
	wire [8:0] _next_next_eidx_next_T_14 = (elementwise ? next_eidx + 9'h001 : (increments_as_mask ? next_eidx + 9'h080 : _next_next_eidx_next_T_12[8:0]));
	wire [8:0] next_next_eidx = (eff_vl > _next_next_eidx_next_T_14 ? _next_next_eidx_next_T_14 : eff_vl);
	wire [1:0] _dis_ctrl_decode_andMatrixOutputs_T = {dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_6 = {io_dis_bits_bits[27], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_25 = {dis_ctrl_decode_invInputs[2], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_31 = {dis_ctrl_decode_invInputs[1], io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_32 = {io_dis_bits_bits[29], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [2:0] _dis_ctrl_decode_andMatrixOutputs_T_35 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_36 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_41 = {dis_ctrl_decode_invInputs[1], io_dis_bits_bits[28], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_46 = {io_dis_bits_bits[29], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_50 = {io_dis_bits_bits[28], io_dis_bits_bits[29], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_56 = {io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_57 = {dis_ctrl_decode_invInputs[2], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_60 = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_62 = {dis_ctrl_decode_invInputs[0], io_dis_bits_bits[27], dis_ctrl_decode_invInputs[2], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_63 = {io_dis_bits_bits[26], io_dis_bits_bits[27], io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], io_dis_bits_bits[12]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_64 = {io_dis_bits_bits[29], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_85 = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_89 = {io_dis_bits_bits[29], io_dis_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_108 = {dis_ctrl_decode_invInputs[3], io_dis_bits_bits[30], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_109 = {dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_110 = {dis_ctrl_decode_invInputs[1], io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_116 = {io_dis_bits_bits[29], io_dis_bits_bits[30], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_118 = {io_dis_bits_bits[27], dis_ctrl_decode_invInputs[3], io_dis_bits_bits[31], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [3:0] _dis_ctrl_decode_andMatrixOutputs_T_119 = {io_dis_bits_bits[29], io_dis_bits_bits[31], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_121 = {io_dis_bits_bits[28], io_dis_bits_bits[29], io_dis_bits_bits[31], io_dis_bits_bits[12], io_dis_bits_bits[13]};
	wire [127:0] _GEN_29 = {{8 {&io_dis_bits_bits[19:18]}}, {8 {io_dis_bits_bits[19:18] == 2'h2}}, {8 {io_dis_bits_bits[19:18] == 2'h1}}, {8 {io_dis_bits_bits[19:18] == 2'h0}}, {4 {&io_dis_bits_bits[19:17]}}, {4 {io_dis_bits_bits[19:17] == 3'h6}}, {4 {io_dis_bits_bits[19:17] == 3'h5}}, {4 {io_dis_bits_bits[19:17] == 3'h4}}, {4 {io_dis_bits_bits[19:17] == 3'h3}}, {4 {io_dis_bits_bits[19:17] == 3'h2}}, {4 {io_dis_bits_bits[19:17] == 3'h1}}, {4 {io_dis_bits_bits[19:17] == 3'h0}}, {2 {&io_dis_bits_bits[19:16]}}, {2 {io_dis_bits_bits[19:16] == 4'he}}, {2 {io_dis_bits_bits[19:16] == 4'hd}}, {2 {io_dis_bits_bits[19:16] == 4'hc}}, {2 {io_dis_bits_bits[19:16] == 4'hb}}, {2 {io_dis_bits_bits[19:16] == 4'ha}}, {2 {io_dis_bits_bits[19:16] == 4'h9}}, {2 {io_dis_bits_bits[19:16] == 4'h8}}, {2 {io_dis_bits_bits[19:16] == 4'h7}}, {2 {io_dis_bits_bits[19:16] == 4'h6}}, {2 {io_dis_bits_bits[19:16] == 4'h5}}, {2 {io_dis_bits_bits[19:16] == 4'h4}}, {2 {io_dis_bits_bits[19:16] == 4'h3}}, {2 {io_dis_bits_bits[19:16] == 4'h2}}, {2 {io_dis_bits_bits[19:16] == 4'h1}}, {2 {io_dis_bits_bits[19:16] == 4'h0}}, 32'h00000001 << io_dis_bits_bits[19:15]};
	wire [31:0] _GEN_30 = _GEN_29[(io_dis_bits_reads_vs1_mask ? 2'h0 : io_dis_bits_emul) * 32+:32];
	wire [2:0] offset_1 = (inst_reads_vs2_mask ? 3'h7 : _rvs2_eg_off_T_6);
	wire [7:0] rvs1_eg_off_1 = next_eidx[7:0] >> (inst_reads_vs1_mask ? 3'h7 : _rvs1_eg_off_T_3);
	wire [7:0] rvd_eg_off_1 = next_eidx[7:0] >> _GEN_28;
	wire [7:0] wvd_eg_r_off_1 = (renacc ? 8'h00 : next_eidx[7:0]) >> (inst_writes_mask ? 3'h7 : _wvd_eg_r_off_T_3);
	wire [2:0] _next_eidx_next_T_8 = 3'h4 - dis_incr_eew;
	wire [2:0] _next_eidx_next_T_6 = 3'h0 >> _next_eidx_next_T_8;
	wire [8:0] next_eidx_next = (|_dis_ctrl_decode_orMatrixOutputs_T_34 ? 9'h001 : (dis_increments_as_mask ? 9'h080 : {7'h00, {1'h0, _next_eidx_next_T_6[0]} + 2'h1} << _next_eidx_next_T_8));
	wire [5:0] _GEN_31 = {io_dis_bits_bits[11:7], 1'h0};
	wire [2:0] rvd_eg_off = 3'h0 >> (3'h4 - _GEN_22);
	wire [2:0] wvd_eg_r_off = 3'h0 >> (io_dis_bits_writes_mask ? 3'h7 : 3'h4 - _GEN_22);
	wire [11:0] _slide_tail_T_35 = {3'h0, ((next_next_eidx + slide_offset) <= (9'h100 >> (_GEN_1 + _GEN_2)) ? next_next_eidx : (9'h100 >> (_GEN_1 + _GEN_2)) - slide_offset)} << _GEN_14;
	wire [15:0] _slide_head_T = {7'h00, dis_slide_offset} << _GEN_16;
	wire [15:0] _slide_tail_T_8 = {7'h00, ((dis_next_eidx + dis_slide_offset) <= dis_vlmax ? dis_next_eidx : dis_vlmax - dis_slide_offset)} << _GEN_16;
	wire [7:0] rvs2_eg_off_2 = next_eidx[7:0] >> (inst_reads_vs2_mask ? 3'h7 : _rvs2_eg_off_T_6);
	wire [63:0] rvs2_eg_off = dis_uscalar >> _rvs2_eg_off_T_3;
	always @(posedge clock) begin
		if (reset)
			valid <= 1'h0;
		else
			valid <= _GEN | (io_pipe_write_req_fire_0 ? ~tail : valid);
		if (_GEN) begin
			inst_bits <= io_dis_bits_bits;
			inst_vconfig_vl <= io_dis_bits_vconfig_vl;
			inst_vconfig_vtype_vsew <= io_dis_bits_vconfig_vtype_vsew;
			inst_vconfig_vtype_vlmul_sign <= io_dis_bits_vconfig_vtype_vlmul_sign;
			inst_vconfig_vtype_vlmul_mag <= io_dis_bits_vconfig_vtype_vlmul_mag;
			inst_vat <= io_dis_bits_vat;
			inst_rm <= io_dis_bits_rm;
			renacc <= io_dis_bits_reduction;
			inst_writes_mask <= io_dis_bits_writes_mask;
			inst_reads_vs1_mask <= io_dis_bits_reads_vs1_mask;
			inst_reads_vs2_mask <= io_dis_bits_reads_vs2_mask;
			inst_renv1 <= io_dis_bits_renv1;
			inst_renv2 <= io_dis_bits_renv2;
			renvd <= io_dis_bits_renvd;
			inst_renvm <= io_dis_bits_renvm;
			inst_wvd <= io_dis_bits_wvd;
			vs1_eew <= dis_vs1_eew;
			vs2_eew <= dis_vs2_eew[1:0];
			vs3_eew <= dis_vd_eew;
			vd_eew <= dis_vd_eew;
			slide <= dis_slide;
			sets_wmask <= |{&_dis_ctrl_decode_andMatrixOutputs_T, &_dis_ctrl_decode_andMatrixOutputs_T_31, &_dis_ctrl_decode_andMatrixOutputs_T_32, &_dis_ctrl_decode_andMatrixOutputs_T_35, &_dis_ctrl_decode_andMatrixOutputs_T_36, &_dis_ctrl_decode_andMatrixOutputs_T_41, &_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_50, &_dis_ctrl_decode_andMatrixOutputs_T_60, &_dis_ctrl_decode_andMatrixOutputs_T_61, &_dis_ctrl_decode_andMatrixOutputs_T_62, &_dis_ctrl_decode_andMatrixOutputs_T_64, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_74, &_dis_ctrl_decode_andMatrixOutputs_T_85, &_dis_ctrl_decode_andMatrixOutputs_T_86, &_dis_ctrl_decode_andMatrixOutputs_T_87, &_dis_ctrl_decode_andMatrixOutputs_T_89, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105, &_dis_ctrl_decode_andMatrixOutputs_T_108, &_dis_ctrl_decode_andMatrixOutputs_T_110, &_dis_ctrl_decode_andMatrixOutputs_T_116, &_dis_ctrl_decode_andMatrixOutputs_T_118, &_dis_ctrl_decode_andMatrixOutputs_T_121, &_dis_ctrl_decode_andMatrixOutputs_T_141};
			uses_perm <= |{&_dis_ctrl_decode_andMatrixOutputs_T_23, &{io_dis_bits_bits[27], io_dis_bits_bits[28], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5]}};
			elementwise <= |_dis_ctrl_decode_orMatrixOutputs_T_34;
			zext_imm5 <= |{&{dis_ctrl_decode_invInputs[0], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6]}, &_dis_ctrl_decode_andMatrixOutputs_T_50, &{io_dis_bits_bits[28], io_dis_bits_bits[30], io_dis_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]}, &{dis_ctrl_decode_invInputs[0], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], io_dis_bits_bits[31], io_dis_bits_bits[13]}, &_dis_ctrl_decode_andMatrixOutputs_T_121, &{io_dis_bits_bits[30], io_dis_bits_bits[31], io_dis_bits_bits[12], io_dis_bits_bits[13]}};
			pipelined <= |{&_dis_ctrl_decode_andMatrixOutputs_T, &_dis_ctrl_decode_andMatrixOutputs_T_6, &_dis_ctrl_decode_andMatrixOutputs_T_25, &_dis_ctrl_decode_andMatrixOutputs_T_31, &_dis_ctrl_decode_andMatrixOutputs_T_32, &_dis_ctrl_decode_andMatrixOutputs_T_36, &_dis_ctrl_decode_andMatrixOutputs_T_41, &_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_46, &_dis_ctrl_decode_andMatrixOutputs_T_60, &_dis_ctrl_decode_andMatrixOutputs_T_62, &_dis_ctrl_decode_andMatrixOutputs_T_63, &_dis_ctrl_decode_andMatrixOutputs_T_64, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_70, &_dis_ctrl_decode_andMatrixOutputs_T_74, &_dis_ctrl_decode_andMatrixOutputs_T_85, &_dis_ctrl_decode_andMatrixOutputs_T_86, &_dis_ctrl_decode_andMatrixOutputs_T_87, &_dis_ctrl_decode_andMatrixOutputs_T_89, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105, &_dis_ctrl_decode_andMatrixOutputs_T_108, &_dis_ctrl_decode_andMatrixOutputs_T_109, &_dis_ctrl_decode_andMatrixOutputs_T_110, &_dis_ctrl_decode_andMatrixOutputs_T_116, &_dis_ctrl_decode_andMatrixOutputs_T_118, &_dis_ctrl_decode_andMatrixOutputs_T_119, &_dis_ctrl_decode_andMatrixOutputs_T_141};
			pipe_stages <= {|{&_dis_ctrl_decode_andMatrixOutputs_T_52, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_70, &_dis_ctrl_decode_andMatrixOutputs_T_74}, |{&_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_56, &_dis_ctrl_decode_andMatrixOutputs_T_57, &_dis_ctrl_decode_andMatrixOutputs_T_62, &_dis_ctrl_decode_andMatrixOutputs_T_64, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105}, |{&_dis_ctrl_decode_andMatrixOutputs_T_31, &_dis_ctrl_decode_andMatrixOutputs_T_35, &_dis_ctrl_decode_andMatrixOutputs_T_41, &_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_50, &_dis_ctrl_decode_andMatrixOutputs_T_52, &_dis_ctrl_decode_andMatrixOutputs_T_60, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_74, &_dis_ctrl_decode_andMatrixOutputs_T_85, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105, &_dis_ctrl_decode_andMatrixOutputs_T_110, &_dis_ctrl_decode_andMatrixOutputs_T_121, &_dis_ctrl_decode_andMatrixOutputs_T_141}};
			fu_sel <= {&_dis_ctrl_decode_andMatrixOutputs_T_62, |{&_dis_ctrl_decode_andMatrixOutputs_T_56, &_dis_ctrl_decode_andMatrixOutputs_T_57, &_dis_ctrl_decode_andMatrixOutputs_T_64}, |{&_dis_ctrl_decode_andMatrixOutputs_T_61, &_dis_ctrl_decode_andMatrixOutputs_T_67}, |{&_dis_ctrl_decode_andMatrixOutputs_T_52, &_dis_ctrl_decode_andMatrixOutputs_T_69, &_dis_ctrl_decode_andMatrixOutputs_T_70, &_dis_ctrl_decode_andMatrixOutputs_T_74}, |{&_dis_ctrl_decode_andMatrixOutputs_T_44, &_dis_ctrl_decode_andMatrixOutputs_T_98, &_dis_ctrl_decode_andMatrixOutputs_T_105}, |{&{io_dis_bits_bits[28], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5]}, &_dis_ctrl_decode_andMatrixOutputs_T_86, &_dis_ctrl_decode_andMatrixOutputs_T_118}, &_dis_ctrl_decode_andMatrixOutputs_T_94, &_dis_ctrl_decode_andMatrixOutputs_T_141, |{&_dis_ctrl_decode_andMatrixOutputs_T_60, &_dis_ctrl_decode_andMatrixOutputs_T_85}, |{&{io_dis_bits_bits[26], dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6]}, &{dis_ctrl_decode_invInputs[2], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]}, &{io_dis_bits_bits[27], dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]}, &_dis_ctrl_decode_andMatrixOutputs_T_89, &{dis_ctrl_decode_invInputs[2], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], io_dis_bits_bits[12], io_dis_bits_bits[13]}}, |{&_dis_ctrl_decode_andMatrixOutputs_T_31, &_dis_ctrl_decode_andMatrixOutputs_T_41, &_dis_ctrl_decode_andMatrixOutputs_T_46, &_dis_ctrl_decode_andMatrixOutputs_T_110, &_dis_ctrl_decode_andMatrixOutputs_T_119}, |{&{dis_ctrl_decode_invInputs[0], dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6]}, &_dis_ctrl_decode_andMatrixOutputs_T_6, &{io_dis_bits_bits[28], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6]}, &_dis_ctrl_decode_andMatrixOutputs_T_25, &_dis_ctrl_decode_andMatrixOutputs_T_32, &_dis_ctrl_decode_andMatrixOutputs_T_36, &_dis_ctrl_decode_andMatrixOutputs_T_63, &{dis_ctrl_decode_invInputs[2], io_dis_bits_bits[29], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], io_dis_bits_bits[13]}, &_dis_ctrl_decode_andMatrixOutputs_T_87, &_dis_ctrl_decode_andMatrixOutputs_T_108, &_dis_ctrl_decode_andMatrixOutputs_T_109, &_dis_ctrl_decode_andMatrixOutputs_T_116}};
			eff_vl <= dis_eff_vl;
			rgatherei16 <= dis_rgatherei16;
			incr_eew <= dis_incr_eew[1:0];
			increments_as_mask <= dis_increments_as_mask;
			compress <= ((io_dis_bits_bits[14:12] == 3'h2) | (io_dis_bits_bits[14:12] == 3'h6) ? _compress_WIRE : 7'h40) == 7'h17;
			uscalar <= (io_dis_bits_bits[14] ? io_dis_bits_rs1_data : _GEN_18);
			sscalar <= (io_dis_bits_bits[14] ? io_dis_bits_rs1_data : {{59 {io_dis_bits_bits[19]}}, io_dis_bits_bits[19:15]});
			rgather <= ((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? _compress_WIRE : 7'h40) == 7'h0c;
			rgather_ix <= dis_rgather_ix;
			rgather_v <= (((~(|io_dis_bits_bits[14:12]) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? _compress_WIRE : 7'h40) == 7'h0c) & ~(|io_dis_bits_bits[14:12]);
		end
		head <= _GEN | (~io_pipe_write_req_fire_0 & head);
		if (((_GEN_27 & ((next_eidx >> offset) != {1'h0, eidx >> offset})) & ~renacc) & ~compress)
			wvd_mask <= wvd_mask & ~wvd_clr_mask;
		else if (_GEN)
			wvd_mask <= (io_dis_bits_wvd ? {{2 {_GEN_24[31]}}, {2 {_GEN_24[30]}}, {2 {_GEN_24[29]}}, {2 {_GEN_24[28]}}, {2 {_GEN_24[27]}}, {2 {_GEN_24[26]}}, {2 {_GEN_24[25]}}, {2 {_GEN_24[24]}}, {2 {_GEN_24[23]}}, {2 {_GEN_24[22]}}, {2 {_GEN_24[21]}}, {2 {_GEN_24[20]}}, {2 {_GEN_24[19]}}, {2 {_GEN_24[18]}}, {2 {_GEN_24[17]}}, {2 {_GEN_24[16]}}, {2 {_GEN_24[15]}}, {2 {_GEN_24[14]}}, {2 {_GEN_24[13]}}, {2 {_GEN_24[12]}}, {2 {_GEN_24[11]}}, {2 {_GEN_24[10]}}, {2 {_GEN_24[9]}}, {2 {_GEN_24[8]}}, {2 {_GEN_24[7]}}, {2 {_GEN_24[6]}}, {2 {_GEN_24[5]}}, {2 {_GEN_24[4]}}, {2 {_GEN_24[3]}}, {2 {_GEN_24[2]}}, {2 {_GEN_24[1]}}, {2 {_GEN_24[0]}}} : 64'h0000000000000000);
		if (~_GEN_27 | ((next_eidx >> offset_2) == {1'h0, eidx >> offset_2})) begin
			if (_GEN)
				rvs1_mask <= (io_dis_bits_renv1 ? {{2 {_GEN_30[31]}}, {2 {_GEN_30[30]}}, {2 {_GEN_30[29]}}, {2 {_GEN_30[28]}}, {2 {_GEN_30[27]}}, {2 {_GEN_30[26]}}, {2 {_GEN_30[25]}}, {2 {_GEN_30[24]}}, {2 {_GEN_30[23]}}, {2 {_GEN_30[22]}}, {2 {_GEN_30[21]}}, {2 {_GEN_30[20]}}, {2 {_GEN_30[19]}}, {2 {_GEN_30[18]}}, {2 {_GEN_30[17]}}, {2 {_GEN_30[16]}}, {2 {_GEN_30[15]}}, {2 {_GEN_30[14]}}, {2 {_GEN_30[13]}}, {2 {_GEN_30[12]}}, {2 {_GEN_30[11]}}, {2 {_GEN_30[10]}}, {2 {_GEN_30[9]}}, {2 {_GEN_30[8]}}, {2 {_GEN_30[7]}}, {2 {_GEN_30[6]}}, {2 {_GEN_30[5]}}, {2 {_GEN_30[4]}}, {2 {_GEN_30[3]}}, {2 {_GEN_30[2]}}, {2 {_GEN_30[1]}}, {2 {_GEN_30[0]}}} : 64'h0000000000000000);
		end
		else
			rvs1_mask <= rvs1_mask & ~_rvs1_mask_T_66;
		if (_GEN_27) begin
			if (rgather_ix)
				rvs2_mask <= 64'h0000000000000000;
			else if (((((next_eidx >> offset_1) != {1'h0, eidx >> offset_1}) & ~(renacc & head)) & ~rgather_v) & ~rgatherei16)
				rvs2_mask <= rvs2_mask & ~_rvs2_mask_T_66;
			else if (_GEN)
				rvs2_mask <= _rvs2_mask_T_65;
			next_eidx <= next_next_eidx;
			eidx <= next_eidx[7:0];
			rvs1_eg <= {inst_bits[19:15], 1'h0} + rvs1_eg_off_1[5:0];
			rvd_eg <= _GEN_15 + rvd_eg_off_1[5:0];
			rvm_eg <= {5'h00, next_eidx[7]};
			wvd_eg_r <= _GEN_15 + wvd_eg_r_off_1[5:0];
		end
		else if (_GEN) begin
			rvs2_mask <= _rvs2_mask_T_65;
			next_eidx <= (dis_eff_vl > next_eidx_next ? next_eidx_next : dis_eff_vl);
			eidx <= 8'h00;
			rvs1_eg <= {io_dis_bits_bits[19:15], 1'h0} + {5'h00, rvs1_eg_off[0]};
			rvd_eg <= _GEN_31 + {5'h00, rvd_eg_off[0]};
			rvm_eg <= 6'h00;
			wvd_eg_r <= _GEN_31 + {5'h00, wvd_eg_r_off[0]};
		end
		if (~_GEN_27 | ((next_eidx >> _rvd_eg_off_T_3) == {1'h0, eidx >> _GEN_28})) begin
			if (_GEN)
				rvd_mask <= (io_dis_bits_renvd ? {{2 {_GEN_24[31]}}, {2 {_GEN_24[30]}}, {2 {_GEN_24[29]}}, {2 {_GEN_24[28]}}, {2 {_GEN_24[27]}}, {2 {_GEN_24[26]}}, {2 {_GEN_24[25]}}, {2 {_GEN_24[24]}}, {2 {_GEN_24[23]}}, {2 {_GEN_24[22]}}, {2 {_GEN_24[21]}}, {2 {_GEN_24[20]}}, {2 {_GEN_24[19]}}, {2 {_GEN_24[18]}}, {2 {_GEN_24[17]}}, {2 {_GEN_24[16]}}, {2 {_GEN_24[15]}}, {2 {_GEN_24[14]}}, {2 {_GEN_24[13]}}, {2 {_GEN_24[12]}}, {2 {_GEN_24[11]}}, {2 {_GEN_24[10]}}, {2 {_GEN_24[9]}}, {2 {_GEN_24[8]}}, {2 {_GEN_24[7]}}, {2 {_GEN_24[6]}}, {2 {_GEN_24[5]}}, {2 {_GEN_24[4]}}, {2 {_GEN_24[3]}}, {2 {_GEN_24[2]}}, {2 {_GEN_24[1]}}, {2 {_GEN_24[0]}}} : 64'h0000000000000000);
		end
		else
			rvd_mask <= rvd_mask & ~_rvd_mask_T_67;
		if (~_GEN_27 | ({7'h00, next_eidx[8:7]} == {8'h00, eidx[7]})) begin
			if (_GEN)
				rvm_mask <= {2 {io_dis_bits_renvm}};
		end
		else
			rvm_mask <= ~_rvm_mask_T_2[1:0] & rvm_mask;
		if (_GEN & dis_slide) begin
			slide_up <= ~io_dis_bits_bits[26];
			slide_offset <= dis_slide_offset;
		end
		if ((_GEN_27 & uses_perm) & slide) begin
			slide_head <= (slide_up ? (next_eidx < slide_offset ? _slide_head_T_4[3:0] : 4'h0) : _slide_head_T_7[3:0]);
			slide_tail <= (slide_up ? (next_next_eidx == eff_vl ? _slide_tail_T_11[3:0] : 4'h0) : _slide_tail_T_35[3:0]);
		end
		else if (_GEN) begin
			slide_head <= (io_dis_bits_bits[26] ? 4'h0 : _slide_head_T[3:0]);
			slide_tail <= (io_dis_bits_bits[26] ? _slide_tail_T_8[3:0] : (dis_next_eidx == io_dis_bits_vconfig_vl ? _slide_tail_T[3:0] : 4'h0));
		end
		acc_fold <= (_GEN_27 & eidx_tail) | (~_GEN & acc_fold);
		if (_GEN_27 & acc_fold)
			acc_fold_id <= _acc_fold_id_T;
		else if (_GEN)
			acc_fold_id <= 4'h0;
		if (_GEN_27 & ~rgather_ix)
			rvs2_eg <= {inst_bits[24:20], 1'h0} + rvs2_eg_off_2[5:0];
		else if (_GEN)
			rvs2_eg <= (dis_rgather_ix ? _GEN_17 + rvs2_eg_off[5:0] : _GEN_17 + {5'h00, rvs2_eg_off_1[0]});
	end
	PipeScheduler exu_scheduler(
		.clock(clock),
		.reset(reset),
		.io_reqs_0_request(exu_scheduler_io_reqs_0_request),
		.io_reqs_0_available(_exu_scheduler_io_reqs_0_available),
		.io_reqs_0_fire(io_pipe_write_req_fire_0),
		.io_reqs_0_depth(pipe_stages)
	);
	assign io_dis_ready = io_dis_ready_0;
	assign io_seq_hazard_valid = valid;
	assign io_seq_hazard_bits_vat = inst_vat;
	assign io_seq_hazard_bits_rintent = {_io_seq_hazard_bits_rintent_T_1[63:2], _io_seq_hazard_bits_rintent_T_1[1:0] | rvm_mask};
	assign io_seq_hazard_bits_wintent = wvd_mask;
	assign io_vat = inst_vat;
	assign io_busy = valid;
	assign io_iss_valid = iss_valid;
	assign io_iss_bits_fu_sel = fu_sel;
	assign io_iss_bits_eidx = eidx;
	assign io_iss_bits_vl = inst_vconfig_vl;
	assign io_iss_bits_rvs1_eew = vs1_eew;
	assign io_iss_bits_rvs2_eew = vs2_eew;
	assign io_iss_bits_rvd_eew = vs3_eew;
	assign io_iss_bits_vd_eew = vd_eew;
	assign io_iss_bits_sew = inst_vconfig_vtype_vsew[1:0];
	assign io_iss_bits_scalar = (read_eidx_buffer ? rgather_eidx : (zext_imm5 ? uscalar : sscalar));
	assign io_iss_bits_use_scalar_rvs1 = (((((inst_bits[14:12] == 3'h3) | (inst_bits[14:12] == 3'h4)) | (inst_bits[14:12] == 3'h6)) | (inst_bits[14:12] == 3'h5)) | rgather_v) | rgatherei16;
	assign io_iss_bits_use_zero_rvs2 = (rgather_eidx >= {55'h00000000000000, 9'h100 >> (_GEN_1 + _GEN_2)}) & (rgather | rgatherei16);
	assign io_iss_bits_use_slide_rvs2 = slide;
	assign io_iss_bits_slide_data = io_vgu_slide_data & {{8 {slide_down_byte_mask[15]}}, {8 {slide_down_byte_mask[14]}}, {8 {slide_down_byte_mask[13]}}, {8 {slide_down_byte_mask[12]}}, {8 {slide_down_byte_mask[11]}}, {8 {slide_down_byte_mask[10]}}, {8 {slide_down_byte_mask[9]}}, {8 {slide_down_byte_mask[8]}}, {8 {slide_down_byte_mask[7]}}, {8 {slide_down_byte_mask[6]}}, {8 {slide_down_byte_mask[5]}}, {8 {slide_down_byte_mask[4]}}, {8 {slide_down_byte_mask[3]}}, {8 {slide_down_byte_mask[2]}}, {8 {slide_down_byte_mask[1]}}, {8 {slide_down_byte_mask[0]}}};
	assign io_iss_bits_use_wmask = ~inst_bits[25] & sets_wmask;
	assign io_iss_bits_eidx_mask = (((slide & slide_up) & ({1'h0, eidx} < slide_offset) ? {_slideup_mask_T_7[15:8], _slideup_mask_T_7[7:0] | (head & ~(((inst_bits[14:12] == 3'h0) | (inst_bits[14:12] == 3'h3)) | (inst_bits[14:12] == 3'h4)) ? {4'h0, {2'h0, {1'h0, vs2_eew == 2'h0} | {2 {vs2_eew == 2'h1}}} | {4 {vs2_eew == 2'h2}}} | {8 {&vs2_eew}} : 8'h00)} : 16'hffff) & head_mask[15:0]) & (16'hffff >> (4'h0 - _tail_mask_T[3:0]));
	assign io_iss_bits_full_tail_mask = (tail ? 128'hffffffffffffffffffffffffffffffff >> (7'h00 - eff_vl[6:0]) : 128'hffffffffffffffffffffffffffffffff);
	assign io_iss_bits_rm = inst_rm;
	assign io_iss_bits_acc = renacc;
	assign io_iss_bits_acc_copy = elementwise;
	assign io_iss_bits_acc_fold = acc_fold;
	assign io_iss_bits_acc_fold_id = acc_fold_id;
	assign io_iss_bits_acc_ew = elementwise;
	assign io_iss_bits_pipe_depth = pipe_stages;
	assign io_iss_bits_wvd_eg = wvd_eg_r;
	assign io_iss_bits_funct3 = inst_bits[14:12];
	assign io_iss_bits_funct6 = inst_bits[31:26];
	assign io_iss_bits_rs1 = inst_bits[19:15];
	assign io_iss_bits_rs2 = inst_bits[24:20];
	assign io_iss_bits_rd = inst_bits[11:7];
	assign io_iss_bits_vm = inst_bits[25];
	assign io_iss_bits_head = head;
	assign io_iss_bits_tail = tail;
	assign io_iss_bits_vat = inst_vat;
	assign io_rvs1_valid = valid & renv1;
	assign io_rvs1_bits_eg = rvs1_eg;
	assign io_rvs1_bits_oldest = oldest;
	assign io_rvs2_valid = valid & renv2;
	assign io_rvs2_bits_eg = io_rvs2_bits_eg_0;
	assign io_rvs2_bits_oldest = oldest;
	assign io_rvd_valid = valid & renvd;
	assign io_rvd_bits_eg = rvd_eg;
	assign io_rvd_bits_oldest = oldest;
	assign io_rvm_valid = valid & inst_renvm;
	assign io_rvm_bits_eg = rvm_eg;
	assign io_rvm_bits_oldest = oldest;
	assign io_pipe_write_req_request = exu_scheduler_io_reqs_0_request & _exu_scheduler_io_reqs_0_available;
	assign io_pipe_write_req_fire = io_pipe_write_req_fire_0;
	assign io_pipe_write_req_bank_sel = (compress ? 2'h3 : 2'h1 << wvd_eg_r[0]);
	assign io_pipe_write_req_pipe_depth = pipe_stages + 3'h1;
	assign io_pipe_write_req_oldest = oldest;
	assign io_vgu_slide_req_valid = (iss_valid & read_slide_buffer) & io_iss_ready;
	assign io_vgu_slide_req_bits_head = slide_head;
	assign io_vgu_slide_req_bits_tail = slide_tail;
	assign io_vgu_gather_eidx_ready = (iss_valid & read_eidx_buffer) & io_iss_ready;
	assign io_acc_ready = iss_valid & renacc;
endmodule
module ExecutionUnitfp_int (
	clock,
	reset,
	io_iss_ready,
	io_iss_valid,
	io_iss_bits_fu_sel,
	io_iss_bits_eidx,
	io_iss_bits_vl,
	io_iss_bits_rvs1_eew,
	io_iss_bits_rvs2_eew,
	io_iss_bits_rvd_eew,
	io_iss_bits_vd_eew,
	io_iss_bits_sew,
	io_iss_bits_full_tail_mask,
	io_iss_bits_rm,
	io_iss_bits_acc,
	io_iss_bits_pipe_depth,
	io_iss_bits_wvd_eg,
	io_iss_bits_funct3,
	io_iss_bits_funct6,
	io_iss_bits_rs1,
	io_iss_bits_rs2,
	io_iss_bits_rd,
	io_iss_bits_vm,
	io_iss_bits_head,
	io_iss_bits_tail,
	io_iss_bits_vat,
	io_iss_bits_rmask,
	io_iss_bits_wmask,
	io_iss_bits_rvs1_data,
	io_iss_bits_rvs2_data,
	io_iss_bits_rvm_data,
	io_iss_bits_rvs1_elem,
	io_iss_bits_rvs2_elem,
	io_iss_bits_rvd_elem,
	io_iter_hazards_0_valid,
	io_iter_hazards_0_bits_eg,
	io_iter_hazards_1_valid,
	io_iter_hazards_1_bits_eg,
	io_iter_write_ready,
	io_iter_write_valid,
	io_iter_write_bits_eg,
	io_iter_write_bits_data,
	io_iter_write_bits_mask,
	io_pipe_write_valid,
	io_pipe_write_bits_eg,
	io_pipe_write_bits_data,
	io_pipe_write_bits_mask,
	io_acc_write_valid,
	io_acc_write_bits_data,
	io_acc_write_bits_mask,
	io_scalar_write_ready,
	io_scalar_write_valid,
	io_scalar_write_bits_data,
	io_scalar_write_bits_fp,
	io_scalar_write_bits_size,
	io_scalar_write_bits_rd,
	io_pipe_hazards_0_valid,
	io_pipe_hazards_0_bits_eg,
	io_pipe_hazards_0_bits_vat,
	io_pipe_hazards_1_valid,
	io_pipe_hazards_1_bits_eg,
	io_pipe_hazards_1_bits_vat,
	io_pipe_hazards_2_valid,
	io_pipe_hazards_2_bits_eg,
	io_pipe_hazards_2_bits_vat,
	io_pipe_hazards_3_valid,
	io_pipe_hazards_3_bits_eg,
	io_pipe_hazards_3_bits_vat,
	io_pipe_hazards_4_valid,
	io_pipe_hazards_4_bits_eg,
	io_pipe_hazards_4_bits_vat,
	io_pipe_hazards_5_valid,
	io_pipe_hazards_5_bits_eg,
	io_pipe_hazards_5_bits_vat,
	io_pipe_hazards_6_valid,
	io_pipe_hazards_6_bits_eg,
	io_pipe_hazards_6_bits_vat,
	io_shared_fp_req_ready,
	io_shared_fp_req_valid,
	io_shared_fp_req_bits_ren3,
	io_shared_fp_req_bits_swap23,
	io_shared_fp_req_bits_typeTagIn,
	io_shared_fp_req_bits_typeTagOut,
	io_shared_fp_req_bits_rm,
	io_shared_fp_req_bits_fmaCmd,
	io_shared_fp_req_bits_in1,
	io_shared_fp_req_bits_in2,
	io_shared_fp_req_bits_in3,
	io_shared_fp_resp_valid,
	io_shared_fp_resp_bits_data,
	io_set_vxsat,
	io_set_fflags_valid,
	io_set_fflags_bits,
	io_busy
);
	input clock;
	input reset;
	output wire io_iss_ready;
	input io_iss_valid;
	input [11:0] io_iss_bits_fu_sel;
	input [7:0] io_iss_bits_eidx;
	input [8:0] io_iss_bits_vl;
	input [1:0] io_iss_bits_rvs1_eew;
	input [1:0] io_iss_bits_rvs2_eew;
	input [1:0] io_iss_bits_rvd_eew;
	input [1:0] io_iss_bits_vd_eew;
	input [1:0] io_iss_bits_sew;
	input [127:0] io_iss_bits_full_tail_mask;
	input [2:0] io_iss_bits_rm;
	input io_iss_bits_acc;
	input [2:0] io_iss_bits_pipe_depth;
	input [5:0] io_iss_bits_wvd_eg;
	input [2:0] io_iss_bits_funct3;
	input [5:0] io_iss_bits_funct6;
	input [4:0] io_iss_bits_rs1;
	input [4:0] io_iss_bits_rs2;
	input [4:0] io_iss_bits_rd;
	input io_iss_bits_vm;
	input io_iss_bits_head;
	input io_iss_bits_tail;
	input [2:0] io_iss_bits_vat;
	input [15:0] io_iss_bits_rmask;
	input [15:0] io_iss_bits_wmask;
	input [127:0] io_iss_bits_rvs1_data;
	input [127:0] io_iss_bits_rvs2_data;
	input [127:0] io_iss_bits_rvm_data;
	input [63:0] io_iss_bits_rvs1_elem;
	input [63:0] io_iss_bits_rvs2_elem;
	input [63:0] io_iss_bits_rvd_elem;
	output wire io_iter_hazards_0_valid;
	output wire [5:0] io_iter_hazards_0_bits_eg;
	output wire io_iter_hazards_1_valid;
	output wire [5:0] io_iter_hazards_1_bits_eg;
	input io_iter_write_ready;
	output wire io_iter_write_valid;
	output wire [5:0] io_iter_write_bits_eg;
	output wire [127:0] io_iter_write_bits_data;
	output wire [127:0] io_iter_write_bits_mask;
	output wire io_pipe_write_valid;
	output wire [5:0] io_pipe_write_bits_eg;
	output wire [127:0] io_pipe_write_bits_data;
	output wire [127:0] io_pipe_write_bits_mask;
	output wire io_acc_write_valid;
	output wire [127:0] io_acc_write_bits_data;
	output wire [127:0] io_acc_write_bits_mask;
	input io_scalar_write_ready;
	output wire io_scalar_write_valid;
	output wire [63:0] io_scalar_write_bits_data;
	output wire io_scalar_write_bits_fp;
	output wire [1:0] io_scalar_write_bits_size;
	output wire [4:0] io_scalar_write_bits_rd;
	output wire io_pipe_hazards_0_valid;
	output wire [5:0] io_pipe_hazards_0_bits_eg;
	output wire [2:0] io_pipe_hazards_0_bits_vat;
	output wire io_pipe_hazards_1_valid;
	output wire [5:0] io_pipe_hazards_1_bits_eg;
	output wire [2:0] io_pipe_hazards_1_bits_vat;
	output wire io_pipe_hazards_2_valid;
	output wire [5:0] io_pipe_hazards_2_bits_eg;
	output wire [2:0] io_pipe_hazards_2_bits_vat;
	output wire io_pipe_hazards_3_valid;
	output wire [5:0] io_pipe_hazards_3_bits_eg;
	output wire [2:0] io_pipe_hazards_3_bits_vat;
	output wire io_pipe_hazards_4_valid;
	output wire [5:0] io_pipe_hazards_4_bits_eg;
	output wire [2:0] io_pipe_hazards_4_bits_vat;
	output wire io_pipe_hazards_5_valid;
	output wire [5:0] io_pipe_hazards_5_bits_eg;
	output wire [2:0] io_pipe_hazards_5_bits_vat;
	output wire io_pipe_hazards_6_valid;
	output wire [5:0] io_pipe_hazards_6_bits_eg;
	output wire [2:0] io_pipe_hazards_6_bits_vat;
	input io_shared_fp_req_ready;
	output wire io_shared_fp_req_valid;
	output wire io_shared_fp_req_bits_ren3;
	output wire io_shared_fp_req_bits_swap23;
	output wire [1:0] io_shared_fp_req_bits_typeTagIn;
	output wire [1:0] io_shared_fp_req_bits_typeTagOut;
	output wire [2:0] io_shared_fp_req_bits_rm;
	output wire [1:0] io_shared_fp_req_bits_fmaCmd;
	output wire [64:0] io_shared_fp_req_bits_in1;
	output wire [64:0] io_shared_fp_req_bits_in2;
	output wire [64:0] io_shared_fp_req_bits_in3;
	input io_shared_fp_resp_valid;
	input [64:0] io_shared_fp_resp_bits_data;
	output wire io_set_vxsat;
	output wire io_set_fflags_valid;
	output wire [4:0] io_set_fflags_bits;
	output wire io_busy;
	wire _iter_write_arb_io_in_0_ready;
	wire _iter_write_arb_io_in_1_ready;
	wire _iter_write_arb_io_out_valid;
	wire _scalar_write_arb_io_in_3_ready;
	wire _fus_11_io_set_fflags_valid;
	wire [4:0] _fus_11_io_set_fflags_bits;
	wire _fus_11_io_write_valid;
	wire [5:0] _fus_11_io_write_bits_eg;
	wire [127:0] _fus_11_io_write_bits_data;
	wire [127:0] _fus_11_io_write_bits_mask;
	wire _fus_10_io_set_fflags_valid;
	wire [4:0] _fus_10_io_set_fflags_bits;
	wire _fus_10_io_write_valid;
	wire [5:0] _fus_10_io_write_bits_eg;
	wire [127:0] _fus_10_io_write_bits_data;
	wire [127:0] _fus_10_io_write_bits_mask;
	wire _fus_9_io_stall;
	wire _fus_9_io_set_fflags_valid;
	wire [4:0] _fus_9_io_set_fflags_bits;
	wire _fus_9_io_write_valid;
	wire [5:0] _fus_9_io_write_bits_eg;
	wire [127:0] _fus_9_io_write_bits_data;
	wire [127:0] _fus_9_io_write_bits_mask;
	wire _fus_9_io_busy;
	wire _fus_8_io_stall;
	wire _fus_8_io_write_valid;
	wire [5:0] _fus_8_io_write_bits_eg;
	wire [127:0] _fus_8_io_write_bits_data;
	wire [127:0] _fus_8_io_write_bits_mask;
	wire _fus_7_io_set_vxsat;
	wire _fus_7_io_write_valid;
	wire [5:0] _fus_7_io_write_bits_eg;
	wire [127:0] _fus_7_io_write_bits_data;
	wire [127:0] _fus_7_io_write_bits_mask;
	wire _fus_6_io_write_valid;
	wire [5:0] _fus_6_io_write_bits_eg;
	wire [127:0] _fus_6_io_write_bits_data;
	wire [127:0] _fus_6_io_write_bits_mask;
	wire _fus_5_io_stall;
	wire _fus_5_io_write_valid;
	wire [5:0] _fus_5_io_write_bits_eg;
	wire [127:0] _fus_5_io_write_bits_data;
	wire [127:0] _fus_5_io_write_bits_mask;
	wire _fus_5_io_busy;
	wire _fus_4_io_write_valid;
	wire [5:0] _fus_4_io_write_bits_eg;
	wire [127:0] _fus_4_io_write_bits_data;
	wire [127:0] _fus_4_io_write_bits_mask;
	wire _fus_3_io_stall;
	wire _fus_3_io_scalar_write_valid;
	wire [63:0] _fus_3_io_scalar_write_bits_data;
	wire _fus_3_io_scalar_write_bits_fp;
	wire [1:0] _fus_3_io_scalar_write_bits_size;
	wire [4:0] _fus_3_io_scalar_write_bits_rd;
	wire _fus_3_io_write_valid;
	wire [5:0] _fus_3_io_write_bits_eg;
	wire [127:0] _fus_3_io_write_bits_data;
	wire [127:0] _fus_3_io_write_bits_mask;
	wire _fus_2_io_write_valid;
	wire [5:0] _fus_2_io_write_bits_eg;
	wire [127:0] _fus_2_io_write_bits_data;
	wire [127:0] _fus_2_io_write_bits_mask;
	wire _fus_1_io_set_vxsat;
	wire _fus_1_io_write_valid;
	wire [5:0] _fus_1_io_write_bits_eg;
	wire [127:0] _fus_1_io_write_bits_data;
	wire [127:0] _fus_1_io_write_bits_mask;
	wire _fus_0_io_set_vxsat;
	wire _fus_0_io_write_valid;
	wire [5:0] _fus_0_io_write_bits_eg;
	wire [127:0] _fus_0_io_write_bits_data;
	wire [127:0] _fus_0_io_write_bits_mask;
	wire _io_iss_ready_T_32 = (((io_iss_bits_fu_sel[3] & _fus_3_io_stall) | (io_iss_bits_fu_sel[5] & _fus_5_io_stall)) | (io_iss_bits_fu_sel[8] & _fus_8_io_stall)) | (io_iss_bits_fu_sel[9] & _fus_9_io_stall);
	reg pipe_valids_0;
	reg pipe_valids_1;
	reg pipe_valids_2;
	reg pipe_valids_3;
	reg pipe_valids_4;
	reg pipe_valids_5;
	reg [11:0] pipe_bits_0_fu_sel;
	reg [7:0] pipe_bits_0_eidx;
	reg [8:0] pipe_bits_0_vl;
	reg [1:0] pipe_bits_0_rvs1_eew;
	reg [1:0] pipe_bits_0_rvs2_eew;
	reg [1:0] pipe_bits_0_rvd_eew;
	reg [1:0] pipe_bits_0_vd_eew;
	reg [1:0] pipe_bits_0_sew;
	reg [127:0] pipe_bits_0_full_tail_mask;
	reg [2:0] pipe_bits_0_rm;
	reg pipe_bits_0_acc;
	reg [2:0] pipe_bits_0_pipe_depth;
	reg [5:0] pipe_bits_0_wvd_eg;
	reg [2:0] pipe_bits_0_funct3;
	reg [5:0] pipe_bits_0_funct6;
	reg [4:0] pipe_bits_0_rs1;
	reg [4:0] pipe_bits_0_rs2;
	reg [4:0] pipe_bits_0_rd;
	reg pipe_bits_0_vm;
	reg pipe_bits_0_head;
	reg pipe_bits_0_tail;
	reg [2:0] pipe_bits_0_vat;
	reg [15:0] pipe_bits_0_rmask;
	reg [15:0] pipe_bits_0_wmask;
	reg [127:0] pipe_bits_0_rvs1_data;
	reg [127:0] pipe_bits_0_rvs2_data;
	reg [127:0] pipe_bits_0_rvm_data;
	reg [63:0] pipe_bits_0_rvs1_elem;
	reg [63:0] pipe_bits_0_rvs2_elem;
	reg [63:0] pipe_bits_0_rvd_elem;
	reg [11:0] pipe_bits_1_fu_sel;
	reg [7:0] pipe_bits_1_eidx;
	reg [1:0] pipe_bits_1_rvs1_eew;
	reg [1:0] pipe_bits_1_rvd_eew;
	reg [1:0] pipe_bits_1_vd_eew;
	reg [1:0] pipe_bits_1_sew;
	reg [2:0] pipe_bits_1_rm;
	reg pipe_bits_1_acc;
	reg [2:0] pipe_bits_1_pipe_depth;
	reg [5:0] pipe_bits_1_wvd_eg;
	reg [2:0] pipe_bits_1_funct3;
	reg [5:0] pipe_bits_1_funct6;
	reg [4:0] pipe_bits_1_rs1;
	reg [4:0] pipe_bits_1_rs2;
	reg pipe_bits_1_tail;
	reg [2:0] pipe_bits_1_vat;
	reg [15:0] pipe_bits_1_wmask;
	reg [127:0] pipe_bits_1_rvs1_data;
	reg [127:0] pipe_bits_1_rvs2_data;
	reg [11:0] pipe_bits_2_fu_sel;
	reg [7:0] pipe_bits_2_eidx;
	reg [1:0] pipe_bits_2_rvs1_eew;
	reg [1:0] pipe_bits_2_rvd_eew;
	reg [1:0] pipe_bits_2_vd_eew;
	reg [2:0] pipe_bits_2_rm;
	reg pipe_bits_2_acc;
	reg [2:0] pipe_bits_2_pipe_depth;
	reg [5:0] pipe_bits_2_wvd_eg;
	reg [2:0] pipe_bits_2_funct3;
	reg [4:0] pipe_bits_2_rs1;
	reg pipe_bits_2_tail;
	reg [2:0] pipe_bits_2_vat;
	reg [15:0] pipe_bits_2_wmask;
	reg [11:0] pipe_bits_3_fu_sel;
	reg [1:0] pipe_bits_3_vd_eew;
	reg [2:0] pipe_bits_3_rm;
	reg pipe_bits_3_acc;
	reg [2:0] pipe_bits_3_pipe_depth;
	reg [5:0] pipe_bits_3_wvd_eg;
	reg [2:0] pipe_bits_3_funct3;
	reg pipe_bits_3_tail;
	reg [2:0] pipe_bits_3_vat;
	reg [15:0] pipe_bits_3_wmask;
	reg [11:0] pipe_bits_4_fu_sel;
	reg [1:0] pipe_bits_4_vd_eew;
	reg pipe_bits_4_acc;
	reg [2:0] pipe_bits_4_pipe_depth;
	reg [5:0] pipe_bits_4_wvd_eg;
	reg pipe_bits_4_tail;
	reg [2:0] pipe_bits_4_vat;
	reg [15:0] pipe_bits_4_wmask;
	reg [11:0] pipe_bits_5_fu_sel;
	reg [1:0] pipe_bits_5_vd_eew;
	reg pipe_bits_5_acc;
	reg [2:0] pipe_bits_5_pipe_depth;
	reg [5:0] pipe_bits_5_wvd_eg;
	reg pipe_bits_5_tail;
	reg [2:0] pipe_bits_5_vat;
	reg [15:0] pipe_bits_5_wmask;
	wire fus_6_io_pipe_0_valid = pipe_valids_0 & pipe_bits_0_fu_sel[6];
	wire write_pipe_sel_0 = pipe_valids_0 & (pipe_bits_0_pipe_depth == 3'h0);
	wire write_pipe_sel_1 = pipe_valids_1 & (pipe_bits_1_pipe_depth == 3'h1);
	wire write_pipe_sel_2 = pipe_valids_2 & (pipe_bits_2_pipe_depth == 3'h2);
	wire write_pipe_sel_3 = pipe_valids_3 & (pipe_bits_3_pipe_depth == 3'h3);
	wire write_pipe_sel_4 = pipe_valids_4 & (pipe_bits_4_pipe_depth == 3'h4);
	wire write_pipe_sel_5 = pipe_valids_5 & (pipe_bits_5_pipe_depth == 3'h5);
	wire [11:0] _write_fu_sel_T_99 = (write_pipe_sel_0 ? pipe_bits_0_fu_sel : 12'h000);
	wire [11:0] _write_fu_sel_T_100 = (write_pipe_sel_1 ? pipe_bits_1_fu_sel : 12'h000);
	wire [11:0] _write_fu_sel_T_101 = (write_pipe_sel_2 ? pipe_bits_2_fu_sel : 12'h000);
	wire [11:0] _write_fu_sel_T_102 = (write_pipe_sel_3 ? pipe_bits_3_fu_sel : 12'h000);
	wire [11:0] _write_fu_sel_T_103 = (write_pipe_sel_4 ? pipe_bits_4_fu_sel : 12'h000);
	wire [11:0] _write_fu_sel_T_104 = (write_pipe_sel_5 ? pipe_bits_5_fu_sel : 12'h000);
	wire _write_fu_sel_T_10 = ((((_write_fu_sel_T_99[0] | _write_fu_sel_T_100[0]) | _write_fu_sel_T_101[0]) | _write_fu_sel_T_102[0]) | _write_fu_sel_T_103[0]) | _write_fu_sel_T_104[0];
	wire _write_fu_sel_T_21 = ((((_write_fu_sel_T_99[1] | _write_fu_sel_T_100[1]) | _write_fu_sel_T_101[1]) | _write_fu_sel_T_102[1]) | _write_fu_sel_T_103[1]) | _write_fu_sel_T_104[1];
	wire _write_fu_sel_T_32 = ((((_write_fu_sel_T_99[2] | _write_fu_sel_T_100[2]) | _write_fu_sel_T_101[2]) | _write_fu_sel_T_102[2]) | _write_fu_sel_T_103[2]) | _write_fu_sel_T_104[2];
	wire _write_fu_sel_T_43 = ((((_write_fu_sel_T_99[3] | _write_fu_sel_T_100[3]) | _write_fu_sel_T_101[3]) | _write_fu_sel_T_102[3]) | _write_fu_sel_T_103[3]) | _write_fu_sel_T_104[3];
	wire _write_fu_sel_T_54 = ((((_write_fu_sel_T_99[4] | _write_fu_sel_T_100[4]) | _write_fu_sel_T_101[4]) | _write_fu_sel_T_102[4]) | _write_fu_sel_T_103[4]) | _write_fu_sel_T_104[4];
	wire _write_fu_sel_T_65 = ((((_write_fu_sel_T_99[6] | _write_fu_sel_T_100[6]) | _write_fu_sel_T_101[6]) | _write_fu_sel_T_102[6]) | _write_fu_sel_T_103[6]) | _write_fu_sel_T_104[6];
	wire _write_fu_sel_T_76 = ((((_write_fu_sel_T_99[7] | _write_fu_sel_T_100[7]) | _write_fu_sel_T_101[7]) | _write_fu_sel_T_102[7]) | _write_fu_sel_T_103[7]) | _write_fu_sel_T_104[7];
	wire _write_fu_sel_T_87 = ((((_write_fu_sel_T_99[8] | _write_fu_sel_T_100[8]) | _write_fu_sel_T_101[8]) | _write_fu_sel_T_102[8]) | _write_fu_sel_T_103[8]) | _write_fu_sel_T_104[8];
	wire _write_fu_sel_T_98 = ((((_write_fu_sel_T_99[10] | _write_fu_sel_T_100[10]) | _write_fu_sel_T_101[10]) | _write_fu_sel_T_102[10]) | _write_fu_sel_T_103[10]) | _write_fu_sel_T_104[10];
	wire _write_fu_sel_T_109 = ((((_write_fu_sel_T_99[11] | _write_fu_sel_T_100[11]) | _write_fu_sel_T_101[11]) | _write_fu_sel_T_102[11]) | _write_fu_sel_T_103[11]) | _write_fu_sel_T_104[11];
	wire _wb_valid_T = write_pipe_sel_0 | write_pipe_sel_1;
	reg fu_writes_0_valid;
	reg [5:0] fu_writes_0_bits_eg;
	reg [127:0] fu_writes_0_bits_data;
	reg [127:0] fu_writes_0_bits_mask;
	reg fu_writes_1_valid;
	reg [5:0] fu_writes_1_bits_eg;
	reg [127:0] fu_writes_1_bits_data;
	reg [127:0] fu_writes_1_bits_mask;
	reg fu_writes_2_valid;
	reg [5:0] fu_writes_2_bits_eg;
	reg [127:0] fu_writes_2_bits_data;
	reg [127:0] fu_writes_2_bits_mask;
	reg fu_writes_3_valid;
	reg [5:0] fu_writes_3_bits_eg;
	reg [127:0] fu_writes_3_bits_data;
	reg [127:0] fu_writes_3_bits_mask;
	reg fu_writes_4_valid;
	reg [5:0] fu_writes_4_bits_eg;
	reg [127:0] fu_writes_4_bits_data;
	reg [127:0] fu_writes_4_bits_mask;
	reg fu_writes_5_valid;
	reg [5:0] fu_writes_5_bits_eg;
	reg [127:0] fu_writes_5_bits_data;
	reg [127:0] fu_writes_5_bits_mask;
	reg fu_writes_6_valid;
	reg [5:0] fu_writes_6_bits_eg;
	reg [127:0] fu_writes_6_bits_data;
	reg [127:0] fu_writes_6_bits_mask;
	reg fu_writes_7_valid;
	reg [5:0] fu_writes_7_bits_eg;
	reg [127:0] fu_writes_7_bits_data;
	reg [127:0] fu_writes_7_bits_mask;
	reg fu_writes_8_valid;
	reg [5:0] fu_writes_8_bits_eg;
	reg [127:0] fu_writes_8_bits_data;
	reg [127:0] fu_writes_8_bits_mask;
	reg fu_writes_9_valid;
	reg [5:0] fu_writes_9_bits_eg;
	reg [127:0] fu_writes_9_bits_data;
	reg [127:0] fu_writes_9_bits_mask;
	reg wb_valid;
	reg wb_fu_sel_0;
	reg wb_fu_sel_1;
	reg wb_fu_sel_2;
	reg wb_fu_sel_3;
	reg wb_fu_sel_4;
	reg wb_fu_sel_5;
	reg wb_fu_sel_6;
	reg wb_fu_sel_7;
	reg wb_fu_sel_8;
	reg wb_fu_sel_9;
	reg wb_acc;
	reg wb_tail;
	reg [2:0] wb_vat;
	wire [127:0] _io_acc_write_bits_T = (wb_fu_sel_0 ? fu_writes_0_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_1 = (wb_fu_sel_1 ? fu_writes_1_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_2 = (wb_fu_sel_2 ? fu_writes_2_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_3 = (wb_fu_sel_3 ? fu_writes_3_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_4 = (wb_fu_sel_4 ? fu_writes_4_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_5 = (wb_fu_sel_5 ? fu_writes_5_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_6 = (wb_fu_sel_6 ? fu_writes_6_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_7 = (wb_fu_sel_7 ? fu_writes_7_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_8 = (wb_fu_sel_8 ? fu_writes_8_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_9 = (wb_fu_sel_9 ? fu_writes_9_bits_mask : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_19 = (wb_fu_sel_0 ? fu_writes_0_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_20 = (wb_fu_sel_1 ? fu_writes_1_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_21 = (wb_fu_sel_2 ? fu_writes_2_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_22 = (wb_fu_sel_3 ? fu_writes_3_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_23 = (wb_fu_sel_4 ? fu_writes_4_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_24 = (wb_fu_sel_5 ? fu_writes_5_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_25 = (wb_fu_sel_6 ? fu_writes_6_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_26 = (wb_fu_sel_7 ? fu_writes_7_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_27 = (wb_fu_sel_8 ? fu_writes_8_bits_data : 128'h00000000000000000000000000000000);
	wire [127:0] _io_acc_write_bits_T_28 = (wb_fu_sel_9 ? fu_writes_9_bits_data : 128'h00000000000000000000000000000000);
	wire _io_acc_write_bits_mask_T = _iter_write_arb_io_in_0_ready & _fus_5_io_write_valid;
	wire _io_acc_write_bits_mask_T_1 = _iter_write_arb_io_in_1_ready & _fus_9_io_write_valid;
	wire pipe_iss = (~_io_iss_ready_T_32 & io_iss_valid) & (((((((((io_iss_bits_fu_sel[0] | io_iss_bits_fu_sel[1]) | io_iss_bits_fu_sel[2]) | io_iss_bits_fu_sel[3]) | io_iss_bits_fu_sel[4]) | io_iss_bits_fu_sel[6]) | io_iss_bits_fu_sel[7]) | io_iss_bits_fu_sel[8]) | io_iss_bits_fu_sel[10]) | io_iss_bits_fu_sel[11]);
	always @(posedge clock) begin
		if (reset) begin
			pipe_valids_0 <= 1'h0;
			pipe_valids_1 <= 1'h0;
			pipe_valids_2 <= 1'h0;
			pipe_valids_3 <= 1'h0;
			pipe_valids_4 <= 1'h0;
			pipe_valids_5 <= 1'h0;
			wb_valid <= 1'h0;
			wb_fu_sel_0 <= 1'h0;
			wb_fu_sel_1 <= 1'h0;
			wb_fu_sel_2 <= 1'h0;
			wb_fu_sel_3 <= 1'h0;
			wb_fu_sel_4 <= 1'h0;
			wb_fu_sel_5 <= 1'h0;
			wb_fu_sel_6 <= 1'h0;
			wb_fu_sel_7 <= 1'h0;
			wb_fu_sel_8 <= 1'h0;
			wb_fu_sel_9 <= 1'h0;
		end
		else begin
			pipe_valids_0 <= pipe_iss;
			pipe_valids_1 <= pipe_valids_0 & |pipe_bits_0_pipe_depth;
			pipe_valids_2 <= pipe_valids_1 & (pipe_bits_1_pipe_depth != 3'h1);
			pipe_valids_3 <= pipe_valids_2 & (pipe_bits_2_pipe_depth != 3'h2);
			pipe_valids_4 <= pipe_valids_3 & (pipe_bits_3_pipe_depth != 3'h3);
			pipe_valids_5 <= pipe_valids_4 & (pipe_bits_4_pipe_depth != 3'h4);
			wb_valid <= (((_wb_valid_T | write_pipe_sel_2) | write_pipe_sel_3) | write_pipe_sel_4) | write_pipe_sel_5;
			wb_fu_sel_0 <= _write_fu_sel_T_10;
			wb_fu_sel_1 <= _write_fu_sel_T_21;
			wb_fu_sel_2 <= _write_fu_sel_T_32;
			wb_fu_sel_3 <= _write_fu_sel_T_43;
			wb_fu_sel_4 <= _write_fu_sel_T_54;
			wb_fu_sel_5 <= _write_fu_sel_T_65;
			wb_fu_sel_6 <= _write_fu_sel_T_76;
			wb_fu_sel_7 <= _write_fu_sel_T_87;
			wb_fu_sel_8 <= _write_fu_sel_T_98;
			wb_fu_sel_9 <= _write_fu_sel_T_109;
		end
		if (pipe_iss) begin
			pipe_bits_0_fu_sel <= io_iss_bits_fu_sel;
			pipe_bits_0_eidx <= io_iss_bits_eidx;
			pipe_bits_0_vl <= io_iss_bits_vl;
			pipe_bits_0_rvs1_eew <= io_iss_bits_rvs1_eew;
			pipe_bits_0_rvs2_eew <= io_iss_bits_rvs2_eew;
			pipe_bits_0_rvd_eew <= io_iss_bits_rvd_eew;
			pipe_bits_0_vd_eew <= io_iss_bits_vd_eew;
			pipe_bits_0_sew <= io_iss_bits_sew;
			pipe_bits_0_full_tail_mask <= io_iss_bits_full_tail_mask;
			pipe_bits_0_rm <= io_iss_bits_rm;
			pipe_bits_0_acc <= io_iss_bits_acc;
			pipe_bits_0_pipe_depth <= io_iss_bits_pipe_depth;
			pipe_bits_0_wvd_eg <= io_iss_bits_wvd_eg;
			pipe_bits_0_funct3 <= io_iss_bits_funct3;
			pipe_bits_0_funct6 <= io_iss_bits_funct6;
			pipe_bits_0_rs1 <= io_iss_bits_rs1;
			pipe_bits_0_rs2 <= io_iss_bits_rs2;
			pipe_bits_0_rd <= io_iss_bits_rd;
			pipe_bits_0_vm <= io_iss_bits_vm;
			pipe_bits_0_head <= io_iss_bits_head;
			pipe_bits_0_tail <= io_iss_bits_tail;
			pipe_bits_0_vat <= io_iss_bits_vat;
			pipe_bits_0_rmask <= io_iss_bits_rmask;
			pipe_bits_0_wmask <= io_iss_bits_wmask;
			pipe_bits_0_rvs1_data <= io_iss_bits_rvs1_data;
			pipe_bits_0_rvs2_data <= io_iss_bits_rvs2_data;
			pipe_bits_0_rvm_data <= io_iss_bits_rvm_data;
			pipe_bits_0_rvs1_elem <= io_iss_bits_rvs1_elem;
			pipe_bits_0_rvs2_elem <= io_iss_bits_rvs2_elem;
			pipe_bits_0_rvd_elem <= io_iss_bits_rvd_elem;
		end
		if (pipe_valids_0) begin
			pipe_bits_1_fu_sel <= pipe_bits_0_fu_sel;
			pipe_bits_1_eidx <= pipe_bits_0_eidx;
			pipe_bits_1_rvs1_eew <= pipe_bits_0_rvs1_eew;
			pipe_bits_1_rvd_eew <= pipe_bits_0_rvd_eew;
			pipe_bits_1_vd_eew <= pipe_bits_0_vd_eew;
			pipe_bits_1_sew <= pipe_bits_0_sew;
			pipe_bits_1_rm <= pipe_bits_0_rm;
			pipe_bits_1_acc <= pipe_bits_0_acc;
			pipe_bits_1_pipe_depth <= pipe_bits_0_pipe_depth;
			pipe_bits_1_wvd_eg <= pipe_bits_0_wvd_eg;
			pipe_bits_1_funct3 <= pipe_bits_0_funct3;
			pipe_bits_1_funct6 <= pipe_bits_0_funct6;
			pipe_bits_1_rs1 <= pipe_bits_0_rs1;
			pipe_bits_1_rs2 <= pipe_bits_0_rs2;
			pipe_bits_1_tail <= pipe_bits_0_tail;
			pipe_bits_1_vat <= pipe_bits_0_vat;
			pipe_bits_1_wmask <= pipe_bits_0_wmask;
			pipe_bits_1_rvs1_data <= pipe_bits_0_rvs1_data;
			pipe_bits_1_rvs2_data <= pipe_bits_0_rvs2_data;
		end
		if (pipe_valids_1) begin
			pipe_bits_2_fu_sel <= pipe_bits_1_fu_sel;
			pipe_bits_2_eidx <= pipe_bits_1_eidx;
			pipe_bits_2_rvs1_eew <= pipe_bits_1_rvs1_eew;
			pipe_bits_2_rvd_eew <= pipe_bits_1_rvd_eew;
			pipe_bits_2_vd_eew <= pipe_bits_1_vd_eew;
			pipe_bits_2_rm <= pipe_bits_1_rm;
			pipe_bits_2_acc <= pipe_bits_1_acc;
			pipe_bits_2_pipe_depth <= pipe_bits_1_pipe_depth;
			pipe_bits_2_wvd_eg <= pipe_bits_1_wvd_eg;
			pipe_bits_2_funct3 <= pipe_bits_1_funct3;
			pipe_bits_2_rs1 <= pipe_bits_1_rs1;
			pipe_bits_2_tail <= pipe_bits_1_tail;
			pipe_bits_2_vat <= pipe_bits_1_vat;
			pipe_bits_2_wmask <= pipe_bits_1_wmask;
		end
		if (pipe_valids_2) begin
			pipe_bits_3_fu_sel <= pipe_bits_2_fu_sel;
			pipe_bits_3_vd_eew <= pipe_bits_2_vd_eew;
			pipe_bits_3_rm <= pipe_bits_2_rm;
			pipe_bits_3_acc <= pipe_bits_2_acc;
			pipe_bits_3_pipe_depth <= pipe_bits_2_pipe_depth;
			pipe_bits_3_wvd_eg <= pipe_bits_2_wvd_eg;
			pipe_bits_3_funct3 <= pipe_bits_2_funct3;
			pipe_bits_3_tail <= pipe_bits_2_tail;
			pipe_bits_3_vat <= pipe_bits_2_vat;
			pipe_bits_3_wmask <= pipe_bits_2_wmask;
		end
		if (pipe_valids_3) begin
			pipe_bits_4_fu_sel <= pipe_bits_3_fu_sel;
			pipe_bits_4_vd_eew <= pipe_bits_3_vd_eew;
			pipe_bits_4_acc <= pipe_bits_3_acc;
			pipe_bits_4_pipe_depth <= pipe_bits_3_pipe_depth;
			pipe_bits_4_wvd_eg <= pipe_bits_3_wvd_eg;
			pipe_bits_4_tail <= pipe_bits_3_tail;
			pipe_bits_4_vat <= pipe_bits_3_vat;
			pipe_bits_4_wmask <= pipe_bits_3_wmask;
		end
		if (pipe_valids_4) begin
			pipe_bits_5_fu_sel <= pipe_bits_4_fu_sel;
			pipe_bits_5_vd_eew <= pipe_bits_4_vd_eew;
			pipe_bits_5_acc <= pipe_bits_4_acc;
			pipe_bits_5_pipe_depth <= pipe_bits_4_pipe_depth;
			pipe_bits_5_wvd_eg <= pipe_bits_4_wvd_eg;
			pipe_bits_5_tail <= pipe_bits_4_tail;
			pipe_bits_5_vat <= pipe_bits_4_vat;
			pipe_bits_5_wmask <= pipe_bits_4_wmask;
		end
		fu_writes_0_valid <= _fus_0_io_write_valid;
		fu_writes_0_bits_eg <= _fus_0_io_write_bits_eg;
		fu_writes_0_bits_data <= _fus_0_io_write_bits_data;
		fu_writes_0_bits_mask <= _fus_0_io_write_bits_mask;
		fu_writes_1_valid <= _fus_1_io_write_valid;
		fu_writes_1_bits_eg <= _fus_1_io_write_bits_eg;
		fu_writes_1_bits_data <= _fus_1_io_write_bits_data;
		fu_writes_1_bits_mask <= _fus_1_io_write_bits_mask;
		fu_writes_2_valid <= _fus_2_io_write_valid;
		fu_writes_2_bits_eg <= _fus_2_io_write_bits_eg;
		fu_writes_2_bits_data <= _fus_2_io_write_bits_data;
		fu_writes_2_bits_mask <= _fus_2_io_write_bits_mask;
		fu_writes_3_valid <= _fus_3_io_write_valid;
		fu_writes_3_bits_eg <= _fus_3_io_write_bits_eg;
		fu_writes_3_bits_data <= _fus_3_io_write_bits_data;
		fu_writes_3_bits_mask <= _fus_3_io_write_bits_mask;
		fu_writes_4_valid <= _fus_4_io_write_valid;
		fu_writes_4_bits_eg <= _fus_4_io_write_bits_eg;
		fu_writes_4_bits_data <= _fus_4_io_write_bits_data;
		fu_writes_4_bits_mask <= _fus_4_io_write_bits_mask;
		fu_writes_5_valid <= _fus_6_io_write_valid;
		fu_writes_5_bits_eg <= _fus_6_io_write_bits_eg;
		fu_writes_5_bits_data <= _fus_6_io_write_bits_data;
		fu_writes_5_bits_mask <= _fus_6_io_write_bits_mask;
		fu_writes_6_valid <= _fus_7_io_write_valid;
		fu_writes_6_bits_eg <= _fus_7_io_write_bits_eg;
		fu_writes_6_bits_data <= _fus_7_io_write_bits_data;
		fu_writes_6_bits_mask <= _fus_7_io_write_bits_mask;
		fu_writes_7_valid <= _fus_8_io_write_valid;
		fu_writes_7_bits_eg <= _fus_8_io_write_bits_eg;
		fu_writes_7_bits_data <= _fus_8_io_write_bits_data;
		fu_writes_7_bits_mask <= _fus_8_io_write_bits_mask;
		fu_writes_8_valid <= _fus_10_io_write_valid;
		fu_writes_8_bits_eg <= _fus_10_io_write_bits_eg;
		fu_writes_8_bits_data <= _fus_10_io_write_bits_data;
		fu_writes_8_bits_mask <= _fus_10_io_write_bits_mask;
		fu_writes_9_valid <= _fus_11_io_write_valid;
		fu_writes_9_bits_eg <= _fus_11_io_write_bits_eg;
		fu_writes_9_bits_data <= _fus_11_io_write_bits_data;
		fu_writes_9_bits_mask <= _fus_11_io_write_bits_mask;
		wb_acc <= (((((write_pipe_sel_0 & pipe_bits_0_acc) | (write_pipe_sel_1 & pipe_bits_1_acc)) | (write_pipe_sel_2 & pipe_bits_2_acc)) | (write_pipe_sel_3 & pipe_bits_3_acc)) | (write_pipe_sel_4 & pipe_bits_4_acc)) | (write_pipe_sel_5 & pipe_bits_5_acc);
		wb_tail <= (((((write_pipe_sel_0 & pipe_bits_0_tail) | (write_pipe_sel_1 & pipe_bits_1_tail)) | (write_pipe_sel_2 & pipe_bits_2_tail)) | (write_pipe_sel_3 & pipe_bits_3_tail)) | (write_pipe_sel_4 & pipe_bits_4_tail)) | (write_pipe_sel_5 & pipe_bits_5_tail);
		wb_vat <= (((((write_pipe_sel_0 ? pipe_bits_0_vat : 3'h0) | (write_pipe_sel_1 ? pipe_bits_1_vat : 3'h0)) | (write_pipe_sel_2 ? pipe_bits_2_vat : 3'h0)) | (write_pipe_sel_3 ? pipe_bits_3_vat : 3'h0)) | (write_pipe_sel_4 ? pipe_bits_4_vat : 3'h0)) | (write_pipe_sel_5 ? pipe_bits_5_vat : 3'h0);
	end
	IntegerPipe fus_0(
		.clock(clock),
		.reset(reset),
		.io_iss_op_eidx(io_iss_bits_eidx),
		.io_iss_op_rvs1_eew(io_iss_bits_rvs1_eew),
		.io_iss_op_rvs2_eew(io_iss_bits_rvs2_eew),
		.io_iss_op_vd_eew(io_iss_bits_vd_eew),
		.io_iss_op_sew(io_iss_bits_sew),
		.io_iss_op_funct3(io_iss_bits_funct3),
		.io_iss_op_funct6(io_iss_bits_funct6),
		.io_iss_op_rs1(io_iss_bits_rs1),
		.io_iss_op_rs2(io_iss_bits_rs2),
		.io_iss_op_rvs1_data(io_iss_bits_rvs1_data),
		.io_iss_op_rvs2_data(io_iss_bits_rvs2_data),
		.io_set_vxsat(_fus_0_io_set_vxsat),
		.io_write_valid(_fus_0_io_write_valid),
		.io_write_bits_eg(_fus_0_io_write_bits_eg),
		.io_write_bits_data(_fus_0_io_write_bits_data),
		.io_write_bits_mask(_fus_0_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[0]),
		.io_pipe_0_bits_eidx(pipe_bits_0_eidx),
		.io_pipe_0_bits_rvs1_eew(pipe_bits_0_rvs1_eew),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_rm(pipe_bits_0_rm),
		.io_pipe_0_bits_wvd_eg(pipe_bits_0_wvd_eg),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_vm(pipe_bits_0_vm),
		.io_pipe_0_bits_rmask(pipe_bits_0_rmask),
		.io_pipe_0_bits_wmask(pipe_bits_0_wmask),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[0]),
		.io_pipe_1_bits_vd_eew(pipe_bits_1_vd_eew),
		.io_pipe_1_bits_wvd_eg(pipe_bits_1_wvd_eg),
		.io_pipe_1_bits_funct6(pipe_bits_1_funct6),
		.io_pipe_1_bits_wmask(pipe_bits_1_wmask),
		.io_pipe_1_bits_rvs1_data(pipe_bits_1_rvs1_data),
		.io_pipe_1_bits_rvs2_data(pipe_bits_1_rvs2_data)
	);
	ShiftPipe fus_1(
		.clock(clock),
		.io_set_vxsat(_fus_1_io_set_vxsat),
		.io_write_valid(_fus_1_io_write_valid),
		.io_write_bits_eg(_fus_1_io_write_bits_eg),
		.io_write_bits_data(_fus_1_io_write_bits_data),
		.io_write_bits_mask(_fus_1_io_write_bits_mask),
		.io_pipe_0_bits_eidx(pipe_bits_0_eidx),
		.io_pipe_0_bits_rvs1_eew(pipe_bits_0_rvs1_eew),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_sew(pipe_bits_0_sew),
		.io_pipe_0_bits_rm(pipe_bits_0_rm),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rs2(pipe_bits_0_rs2),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[1]),
		.io_pipe_1_bits_wvd_eg(pipe_bits_1_wvd_eg),
		.io_pipe_1_bits_wmask(pipe_bits_1_wmask)
	);
	BitwisePipe fus_2(
		.io_write_valid(_fus_2_io_write_valid),
		.io_write_bits_eg(_fus_2_io_write_bits_eg),
		.io_write_bits_data(_fus_2_io_write_bits_data),
		.io_write_bits_mask(_fus_2_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[2]),
		.io_pipe_0_bits_sew(pipe_bits_0_sew),
		.io_pipe_0_bits_full_tail_mask(pipe_bits_0_full_tail_mask),
		.io_pipe_0_bits_acc(pipe_bits_0_acc),
		.io_pipe_0_bits_wvd_eg(pipe_bits_0_wvd_eg),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rs2(pipe_bits_0_rs2),
		.io_pipe_0_bits_wmask(pipe_bits_0_wmask),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data)
	);
	MaskUnit fus_3(
		.clock(clock),
		.reset(reset),
		.io_stall(_fus_3_io_stall),
		.io_scalar_write_ready(_scalar_write_arb_io_in_3_ready),
		.io_scalar_write_valid(_fus_3_io_scalar_write_valid),
		.io_scalar_write_bits_data(_fus_3_io_scalar_write_bits_data),
		.io_scalar_write_bits_fp(_fus_3_io_scalar_write_bits_fp),
		.io_scalar_write_bits_size(_fus_3_io_scalar_write_bits_size),
		.io_scalar_write_bits_rd(_fus_3_io_scalar_write_bits_rd),
		.io_write_valid(_fus_3_io_write_valid),
		.io_write_bits_eg(_fus_3_io_write_bits_eg),
		.io_write_bits_data(_fus_3_io_write_bits_data),
		.io_write_bits_mask(_fus_3_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[3]),
		.io_pipe_0_bits_eidx(pipe_bits_0_eidx),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_rvd_eew(pipe_bits_0_rvd_eew),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_full_tail_mask(pipe_bits_0_full_tail_mask),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rd(pipe_bits_0_rd),
		.io_pipe_0_bits_head(pipe_bits_0_head),
		.io_pipe_0_bits_tail(pipe_bits_0_tail),
		.io_pipe_0_bits_wmask(pipe_bits_0_wmask),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_0_bits_rvm_data(pipe_bits_0_rvm_data),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[3]),
		.io_pipe_1_bits_wvd_eg(pipe_bits_1_wvd_eg)
	);
	BitmanipPipe fus_4(
		.clock(clock),
		.io_write_valid(_fus_4_io_write_valid),
		.io_write_bits_eg(_fus_4_io_write_bits_eg),
		.io_write_bits_data(_fus_4_io_write_bits_data),
		.io_write_bits_mask(_fus_4_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[4]),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_sew(pipe_bits_0_sew),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rs2(pipe_bits_0_rs2),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[4]),
		.io_pipe_1_bits_wvd_eg(pipe_bits_1_wvd_eg),
		.io_pipe_1_bits_wmask(pipe_bits_1_wmask)
	);
	IterativeIntegerDivider fus_5(
		.clock(clock),
		.reset(reset),
		.io_stall(_fus_5_io_stall),
		.io_iss_valid((io_iss_valid & io_iss_bits_fu_sel[5]) & ~_fus_5_io_stall),
		.io_iss_op_rvs1_eew(io_iss_bits_rvs1_eew),
		.io_iss_op_rvs2_eew(io_iss_bits_rvs2_eew),
		.io_iss_op_rvd_eew(io_iss_bits_rvd_eew),
		.io_iss_op_wvd_eg(io_iss_bits_wvd_eg),
		.io_iss_op_funct6(io_iss_bits_funct6),
		.io_iss_op_wmask(io_iss_bits_wmask),
		.io_iss_op_rvs1_elem(io_iss_bits_rvs1_elem),
		.io_iss_op_rvs2_elem(io_iss_bits_rvs2_elem),
		.io_write_ready(_iter_write_arb_io_in_0_ready),
		.io_write_valid(_fus_5_io_write_valid),
		.io_write_bits_eg(_fus_5_io_write_bits_eg),
		.io_write_bits_data(_fus_5_io_write_bits_data),
		.io_write_bits_mask(_fus_5_io_write_bits_mask),
		.io_hazard_valid(io_iter_hazards_0_valid),
		.io_hazard_bits_eg(io_iter_hazards_0_bits_eg),
		.io_busy(_fus_5_io_busy)
	);
	PermuteUnit fus_6(
		.clock(clock),
		.io_write_valid(_fus_6_io_write_valid),
		.io_write_bits_eg(_fus_6_io_write_bits_eg),
		.io_write_bits_data(_fus_6_io_write_bits_data),
		.io_write_bits_mask(_fus_6_io_write_bits_mask),
		.io_pipe_0_valid(fus_6_io_pipe_0_valid),
		.io_pipe_0_bits_eidx(pipe_bits_0_eidx),
		.io_pipe_0_bits_vl(pipe_bits_0_vl),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_wvd_eg(pipe_bits_0_wvd_eg),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_head(pipe_bits_0_head),
		.io_pipe_0_bits_tail(pipe_bits_0_tail),
		.io_pipe_0_bits_wmask(pipe_bits_0_wmask),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data)
	);
	ElementwiseMultiplyPipe fus_7(
		.clock(clock),
		.reset(reset),
		.io_set_vxsat(_fus_7_io_set_vxsat),
		.io_write_valid(_fus_7_io_write_valid),
		.io_write_bits_eg(_fus_7_io_write_bits_eg),
		.io_write_bits_data(_fus_7_io_write_bits_data),
		.io_write_bits_mask(_fus_7_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[7]),
		.io_pipe_0_bits_rvs1_eew(pipe_bits_0_rvs1_eew),
		.io_pipe_0_bits_sew(pipe_bits_0_sew),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rs2(pipe_bits_0_rs2),
		.io_pipe_0_bits_rvs1_elem(pipe_bits_0_rvs1_elem),
		.io_pipe_0_bits_rvs2_elem(pipe_bits_0_rvs2_elem),
		.io_pipe_0_bits_rvd_elem(pipe_bits_0_rvd_elem),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[7]),
		.io_pipe_2_valid(pipe_valids_2 & pipe_bits_2_fu_sel[7]),
		.io_pipe_3_valid(pipe_valids_3 & pipe_bits_3_fu_sel[7]),
		.io_pipe_3_bits_vd_eew(pipe_bits_3_vd_eew),
		.io_pipe_3_bits_rm(pipe_bits_3_rm),
		.io_pipe_3_bits_wvd_eg(pipe_bits_3_wvd_eg),
		.io_pipe_3_bits_funct3(pipe_bits_3_funct3),
		.io_pipe_3_bits_wmask(pipe_bits_3_wmask)
	);
	SharedScalarElementwiseFPFMA fus_8(
		.clock(clock),
		.reset(reset),
		.io_stall(_fus_8_io_stall),
		.io_write_valid(_fus_8_io_write_valid),
		.io_write_bits_eg(_fus_8_io_write_bits_eg),
		.io_write_bits_data(_fus_8_io_write_bits_data),
		.io_write_bits_mask(_fus_8_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[8]),
		.io_pipe_0_bits_rvs1_eew(pipe_bits_0_rvs1_eew),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_sew(pipe_bits_0_sew),
		.io_pipe_0_bits_rm(pipe_bits_0_rm),
		.io_pipe_0_bits_acc(pipe_bits_0_acc),
		.io_pipe_0_bits_funct3(pipe_bits_0_funct3),
		.io_pipe_0_bits_funct6(pipe_bits_0_funct6),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rs2(pipe_bits_0_rs2),
		.io_pipe_0_bits_rvs1_elem(pipe_bits_0_rvs1_elem),
		.io_pipe_0_bits_rvs2_elem(pipe_bits_0_rvs2_elem),
		.io_pipe_0_bits_rvd_elem(pipe_bits_0_rvd_elem),
		.io_pipe_5_valid(pipe_valids_5 & pipe_bits_5_fu_sel[8]),
		.io_pipe_5_bits_vd_eew(pipe_bits_5_vd_eew),
		.io_pipe_5_bits_wvd_eg(pipe_bits_5_wvd_eg),
		.io_pipe_5_bits_wmask(pipe_bits_5_wmask),
		.io_fp_req_ready(io_shared_fp_req_ready),
		.io_fp_req_valid(io_shared_fp_req_valid),
		.io_fp_req_bits_ren3(io_shared_fp_req_bits_ren3),
		.io_fp_req_bits_swap23(io_shared_fp_req_bits_swap23),
		.io_fp_req_bits_typeTagIn(io_shared_fp_req_bits_typeTagIn),
		.io_fp_req_bits_typeTagOut(io_shared_fp_req_bits_typeTagOut),
		.io_fp_req_bits_rm(io_shared_fp_req_bits_rm),
		.io_fp_req_bits_fmaCmd(io_shared_fp_req_bits_fmaCmd),
		.io_fp_req_bits_in1(io_shared_fp_req_bits_in1),
		.io_fp_req_bits_in2(io_shared_fp_req_bits_in2),
		.io_fp_req_bits_in3(io_shared_fp_req_bits_in3),
		.io_fp_resp_valid(io_shared_fp_resp_valid),
		.io_fp_resp_bits_data(io_shared_fp_resp_bits_data)
	);
	FPDivSqrt fus_9(
		.clock(clock),
		.reset(reset),
		.io_stall(_fus_9_io_stall),
		.io_iss_valid((io_iss_valid & io_iss_bits_fu_sel[9]) & ~_fus_9_io_stall),
		.io_iss_op_rvs2_eew(io_iss_bits_rvs2_eew),
		.io_iss_op_rvd_eew(io_iss_bits_rvd_eew),
		.io_iss_op_sew(io_iss_bits_sew),
		.io_iss_op_rm(io_iss_bits_rm),
		.io_iss_op_wvd_eg(io_iss_bits_wvd_eg),
		.io_iss_op_funct3(io_iss_bits_funct3),
		.io_iss_op_funct6(io_iss_bits_funct6),
		.io_iss_op_rs1(io_iss_bits_rs1),
		.io_iss_op_rs2(io_iss_bits_rs2),
		.io_iss_op_wmask(io_iss_bits_wmask),
		.io_iss_op_rvs1_elem(io_iss_bits_rvs1_elem),
		.io_iss_op_rvs2_elem(io_iss_bits_rvs2_elem),
		.io_set_fflags_valid(_fus_9_io_set_fflags_valid),
		.io_set_fflags_bits(_fus_9_io_set_fflags_bits),
		.io_write_ready(_iter_write_arb_io_in_1_ready),
		.io_write_valid(_fus_9_io_write_valid),
		.io_write_bits_eg(_fus_9_io_write_bits_eg),
		.io_write_bits_data(_fus_9_io_write_bits_data),
		.io_write_bits_mask(_fus_9_io_write_bits_mask),
		.io_hazard_valid(io_iter_hazards_1_valid),
		.io_hazard_bits_eg(io_iter_hazards_1_bits_eg),
		.io_busy(_fus_9_io_busy)
	);
	FPCompPipe fus_10(
		.clock(clock),
		.io_set_fflags_valid(_fus_10_io_set_fflags_valid),
		.io_set_fflags_bits(_fus_10_io_set_fflags_bits),
		.io_write_valid(_fus_10_io_write_valid),
		.io_write_bits_eg(_fus_10_io_write_bits_eg),
		.io_write_bits_data(_fus_10_io_write_bits_data),
		.io_write_bits_mask(_fus_10_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[10]),
		.io_pipe_0_bits_rvs1_data(pipe_bits_0_rvs1_data),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_1_valid(pipe_valids_1 & pipe_bits_1_fu_sel[10]),
		.io_pipe_1_bits_rvs1_eew(pipe_bits_1_rvs1_eew),
		.io_pipe_1_bits_rvd_eew(pipe_bits_1_rvd_eew),
		.io_pipe_1_bits_sew(pipe_bits_1_sew),
		.io_pipe_1_bits_funct3(pipe_bits_1_funct3),
		.io_pipe_1_bits_funct6(pipe_bits_1_funct6),
		.io_pipe_1_bits_rs1(pipe_bits_1_rs1),
		.io_pipe_1_bits_rs2(pipe_bits_1_rs2),
		.io_pipe_1_bits_rvs1_data(pipe_bits_1_rvs1_data),
		.io_pipe_1_bits_rvs2_data(pipe_bits_1_rvs2_data),
		.io_pipe_2_valid(pipe_valids_2 & pipe_bits_2_fu_sel[10]),
		.io_pipe_2_bits_eidx(pipe_bits_2_eidx),
		.io_pipe_2_bits_rvs1_eew(pipe_bits_2_rvs1_eew),
		.io_pipe_2_bits_rvd_eew(pipe_bits_2_rvd_eew),
		.io_pipe_2_bits_wvd_eg(pipe_bits_2_wvd_eg),
		.io_pipe_2_bits_wmask(pipe_bits_2_wmask)
	);
	FPConvPipe fus_11(
		.clock(clock),
		.reset(reset),
		.io_set_fflags_valid(_fus_11_io_set_fflags_valid),
		.io_set_fflags_bits(_fus_11_io_set_fflags_bits),
		.io_write_valid(_fus_11_io_write_valid),
		.io_write_bits_eg(_fus_11_io_write_bits_eg),
		.io_write_bits_data(_fus_11_io_write_bits_data),
		.io_write_bits_mask(_fus_11_io_write_bits_mask),
		.io_pipe_0_valid(pipe_valids_0 & pipe_bits_0_fu_sel[11]),
		.io_pipe_0_bits_eidx(pipe_bits_0_eidx),
		.io_pipe_0_bits_rvs2_eew(pipe_bits_0_rvs2_eew),
		.io_pipe_0_bits_vd_eew(pipe_bits_0_vd_eew),
		.io_pipe_0_bits_rm(pipe_bits_0_rm),
		.io_pipe_0_bits_rs1(pipe_bits_0_rs1),
		.io_pipe_0_bits_rvs2_data(pipe_bits_0_rvs2_data),
		.io_pipe_2_valid(pipe_valids_2 & pipe_bits_2_fu_sel[11]),
		.io_pipe_2_bits_vd_eew(pipe_bits_2_vd_eew),
		.io_pipe_2_bits_wvd_eg(pipe_bits_2_wvd_eg),
		.io_pipe_2_bits_rs1(pipe_bits_2_rs1),
		.io_pipe_2_bits_wmask(pipe_bits_2_wmask)
	);
	Arbiter12_ScalarWrite scalar_write_arb(
		.io_in_3_ready(_scalar_write_arb_io_in_3_ready),
		.io_in_3_valid(_fus_3_io_scalar_write_valid),
		.io_in_3_bits_data(_fus_3_io_scalar_write_bits_data),
		.io_in_3_bits_fp(_fus_3_io_scalar_write_bits_fp),
		.io_in_3_bits_size(_fus_3_io_scalar_write_bits_size),
		.io_in_3_bits_rd(_fus_3_io_scalar_write_bits_rd),
		.io_out_ready(io_scalar_write_ready),
		.io_out_valid(io_scalar_write_valid),
		.io_out_bits_data(io_scalar_write_bits_data),
		.io_out_bits_fp(io_scalar_write_bits_fp),
		.io_out_bits_size(io_scalar_write_bits_size),
		.io_out_bits_rd(io_scalar_write_bits_rd)
	);
	Arbiter2_VectorWrite iter_write_arb(
		.io_in_0_ready(_iter_write_arb_io_in_0_ready),
		.io_in_0_valid(_fus_5_io_write_valid),
		.io_in_0_bits_eg(_fus_5_io_write_bits_eg),
		.io_in_0_bits_data(_fus_5_io_write_bits_data),
		.io_in_0_bits_mask(_fus_5_io_write_bits_mask),
		.io_in_1_ready(_iter_write_arb_io_in_1_ready),
		.io_in_1_valid(_fus_9_io_write_valid),
		.io_in_1_bits_eg(_fus_9_io_write_bits_eg),
		.io_in_1_bits_data(_fus_9_io_write_bits_data),
		.io_in_1_bits_mask(_fus_9_io_write_bits_mask),
		.io_out_ready(~wb_valid & io_iter_write_ready),
		.io_out_valid(_iter_write_arb_io_out_valid),
		.io_out_bits_eg(io_iter_write_bits_eg),
		.io_out_bits_data(io_iter_write_bits_data),
		.io_out_bits_mask(io_iter_write_bits_mask)
	);
	assign io_iss_ready = ~_io_iss_ready_T_32;
	assign io_iter_write_valid = _iter_write_arb_io_out_valid & ~wb_valid;
	assign io_pipe_write_valid = (wb_valid & ((((((((((wb_fu_sel_0 & fu_writes_0_valid) | (wb_fu_sel_1 & fu_writes_1_valid)) | (wb_fu_sel_2 & fu_writes_2_valid)) | (wb_fu_sel_3 & fu_writes_3_valid)) | (wb_fu_sel_4 & fu_writes_4_valid)) | (wb_fu_sel_5 & fu_writes_5_valid)) | (wb_fu_sel_6 & fu_writes_6_valid)) | (wb_fu_sel_7 & fu_writes_7_valid)) | (wb_fu_sel_8 & fu_writes_8_valid)) | (wb_fu_sel_9 & fu_writes_9_valid))) & (~wb_acc | wb_tail);
	assign io_pipe_write_bits_eg = (((((((((wb_fu_sel_0 ? fu_writes_0_bits_eg : 6'h00) | (wb_fu_sel_1 ? fu_writes_1_bits_eg : 6'h00)) | (wb_fu_sel_2 ? fu_writes_2_bits_eg : 6'h00)) | (wb_fu_sel_3 ? fu_writes_3_bits_eg : 6'h00)) | (wb_fu_sel_4 ? fu_writes_4_bits_eg : 6'h00)) | (wb_fu_sel_5 ? fu_writes_5_bits_eg : 6'h00)) | (wb_fu_sel_6 ? fu_writes_6_bits_eg : 6'h00)) | (wb_fu_sel_7 ? fu_writes_7_bits_eg : 6'h00)) | (wb_fu_sel_8 ? fu_writes_8_bits_eg : 6'h00)) | (wb_fu_sel_9 ? fu_writes_9_bits_eg : 6'h00);
	assign io_pipe_write_bits_data = ((((((((_io_acc_write_bits_T_19 | _io_acc_write_bits_T_20) | _io_acc_write_bits_T_21) | _io_acc_write_bits_T_22) | _io_acc_write_bits_T_23) | _io_acc_write_bits_T_24) | _io_acc_write_bits_T_25) | _io_acc_write_bits_T_26) | _io_acc_write_bits_T_27) | _io_acc_write_bits_T_28;
	assign io_pipe_write_bits_mask = ((((((((_io_acc_write_bits_T | _io_acc_write_bits_T_1) | _io_acc_write_bits_T_2) | _io_acc_write_bits_T_3) | _io_acc_write_bits_T_4) | _io_acc_write_bits_T_5) | _io_acc_write_bits_T_6) | _io_acc_write_bits_T_7) | _io_acc_write_bits_T_8) | _io_acc_write_bits_T_9;
	assign io_acc_write_valid = (wb_valid & wb_acc) & ~wb_tail;
	assign io_acc_write_bits_data = (wb_valid ? ((((((((_io_acc_write_bits_T_19 | _io_acc_write_bits_T_20) | _io_acc_write_bits_T_21) | _io_acc_write_bits_T_22) | _io_acc_write_bits_T_23) | _io_acc_write_bits_T_24) | _io_acc_write_bits_T_25) | _io_acc_write_bits_T_26) | _io_acc_write_bits_T_27) | _io_acc_write_bits_T_28 : (_io_acc_write_bits_mask_T ? _fus_5_io_write_bits_data : 128'h00000000000000000000000000000000) | (_io_acc_write_bits_mask_T_1 ? _fus_9_io_write_bits_data : 128'h00000000000000000000000000000000));
	assign io_acc_write_bits_mask = (wb_valid ? ((((((((_io_acc_write_bits_T | _io_acc_write_bits_T_1) | _io_acc_write_bits_T_2) | _io_acc_write_bits_T_3) | _io_acc_write_bits_T_4) | _io_acc_write_bits_T_5) | _io_acc_write_bits_T_6) | _io_acc_write_bits_T_7) | _io_acc_write_bits_T_8) | _io_acc_write_bits_T_9 : (_io_acc_write_bits_mask_T ? _fus_5_io_write_bits_mask : 128'h00000000000000000000000000000000) | (_io_acc_write_bits_mask_T_1 ? _fus_9_io_write_bits_mask : 128'h00000000000000000000000000000000));
	assign io_pipe_hazards_0_valid = pipe_valids_0;
	assign io_pipe_hazards_0_bits_eg = (fus_6_io_pipe_0_valid ? _fus_6_io_write_bits_eg : pipe_bits_0_wvd_eg);
	assign io_pipe_hazards_0_bits_vat = pipe_bits_0_vat;
	assign io_pipe_hazards_1_valid = pipe_valids_1;
	assign io_pipe_hazards_1_bits_eg = pipe_bits_1_wvd_eg;
	assign io_pipe_hazards_1_bits_vat = pipe_bits_1_vat;
	assign io_pipe_hazards_2_valid = pipe_valids_2;
	assign io_pipe_hazards_2_bits_eg = pipe_bits_2_wvd_eg;
	assign io_pipe_hazards_2_bits_vat = pipe_bits_2_vat;
	assign io_pipe_hazards_3_valid = pipe_valids_3;
	assign io_pipe_hazards_3_bits_eg = pipe_bits_3_wvd_eg;
	assign io_pipe_hazards_3_bits_vat = pipe_bits_3_vat;
	assign io_pipe_hazards_4_valid = pipe_valids_4;
	assign io_pipe_hazards_4_bits_eg = pipe_bits_4_wvd_eg;
	assign io_pipe_hazards_4_bits_vat = pipe_bits_4_vat;
	assign io_pipe_hazards_5_valid = pipe_valids_5;
	assign io_pipe_hazards_5_bits_eg = pipe_bits_5_wvd_eg;
	assign io_pipe_hazards_5_bits_vat = pipe_bits_5_vat;
	assign io_pipe_hazards_6_valid = wb_valid;
	assign io_pipe_hazards_6_bits_eg = (((((((((wb_fu_sel_0 ? fu_writes_0_bits_eg : 6'h00) | (wb_fu_sel_1 ? fu_writes_1_bits_eg : 6'h00)) | (wb_fu_sel_2 ? fu_writes_2_bits_eg : 6'h00)) | (wb_fu_sel_3 ? fu_writes_3_bits_eg : 6'h00)) | (wb_fu_sel_4 ? fu_writes_4_bits_eg : 6'h00)) | (wb_fu_sel_5 ? fu_writes_5_bits_eg : 6'h00)) | (wb_fu_sel_6 ? fu_writes_6_bits_eg : 6'h00)) | (wb_fu_sel_7 ? fu_writes_7_bits_eg : 6'h00)) | (wb_fu_sel_8 ? fu_writes_8_bits_eg : 6'h00)) | (wb_fu_sel_9 ? fu_writes_9_bits_eg : 6'h00);
	assign io_pipe_hazards_6_bits_vat = wb_vat;
	assign io_set_vxsat = (_fus_0_io_set_vxsat | _fus_1_io_set_vxsat) | _fus_7_io_set_vxsat;
	assign io_set_fflags_valid = (_fus_9_io_set_fflags_valid | _fus_10_io_set_fflags_valid) | _fus_11_io_set_fflags_valid;
	assign io_set_fflags_bits = ((_fus_9_io_set_fflags_valid ? _fus_9_io_set_fflags_bits : 5'h00) | (_fus_10_io_set_fflags_valid ? _fus_10_io_set_fflags_bits : 5'h00)) | (_fus_11_io_set_fflags_valid ? _fus_11_io_set_fflags_bits : 5'h00);
	assign io_busy = (((((((_fus_5_io_busy | _fus_9_io_busy) | pipe_valids_0) | pipe_valids_1) | pipe_valids_2) | pipe_valids_3) | pipe_valids_4) | pipe_valids_5) | wb_valid;
endmodule
module FPCompPipe (
	clock,
	io_set_fflags_valid,
	io_set_fflags_bits,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data,
	io_pipe_1_valid,
	io_pipe_1_bits_rvs1_eew,
	io_pipe_1_bits_rvd_eew,
	io_pipe_1_bits_sew,
	io_pipe_1_bits_funct3,
	io_pipe_1_bits_funct6,
	io_pipe_1_bits_rs1,
	io_pipe_1_bits_rs2,
	io_pipe_1_bits_rvs1_data,
	io_pipe_1_bits_rvs2_data,
	io_pipe_2_valid,
	io_pipe_2_bits_eidx,
	io_pipe_2_bits_rvs1_eew,
	io_pipe_2_bits_rvd_eew,
	io_pipe_2_bits_wvd_eg,
	io_pipe_2_bits_wmask
);
	input clock;
	output wire io_set_fflags_valid;
	output wire [4:0] io_set_fflags_bits;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input io_pipe_1_valid;
	input [1:0] io_pipe_1_bits_rvs1_eew;
	input [1:0] io_pipe_1_bits_rvd_eew;
	input [1:0] io_pipe_1_bits_sew;
	input [2:0] io_pipe_1_bits_funct3;
	input [5:0] io_pipe_1_bits_funct6;
	input [4:0] io_pipe_1_bits_rs1;
	input [4:0] io_pipe_1_bits_rs2;
	input [127:0] io_pipe_1_bits_rvs1_data;
	input [127:0] io_pipe_1_bits_rvs2_data;
	input io_pipe_2_valid;
	input [7:0] io_pipe_2_bits_eidx;
	input [1:0] io_pipe_2_bits_rvs1_eew;
	input [1:0] io_pipe_2_bits_rvd_eew;
	input [5:0] io_pipe_2_bits_wvd_eg;
	input [15:0] io_pipe_2_bits_wmask;
	wire _compare_modules_1_2_io_lt;
	wire _compare_modules_1_2_io_eq;
	wire _compare_modules_1_2_io_gt;
	wire _compare_modules_0_2_io_lt;
	wire _compare_modules_0_2_io_eq;
	wire _compare_modules_0_2_io_gt;
	wire _compare_modules_3_1_io_lt;
	wire _compare_modules_3_1_io_eq;
	wire _compare_modules_3_1_io_gt;
	wire [4:0] _compare_modules_3_1_io_exceptionFlags;
	wire _compare_modules_2_1_io_lt;
	wire _compare_modules_2_1_io_eq;
	wire _compare_modules_2_1_io_gt;
	wire [4:0] _compare_modules_2_1_io_exceptionFlags;
	wire _compare_modules_1_1_io_lt;
	wire _compare_modules_1_1_io_eq;
	wire _compare_modules_1_1_io_gt;
	wire [4:0] _compare_modules_1_1_io_exceptionFlags;
	wire _compare_modules_0_1_io_lt;
	wire _compare_modules_0_1_io_eq;
	wire _compare_modules_0_1_io_gt;
	wire [4:0] _compare_modules_0_1_io_exceptionFlags;
	wire _compare_modules_7_io_lt;
	wire _compare_modules_7_io_eq;
	wire _compare_modules_7_io_gt;
	wire [4:0] _compare_modules_7_io_exceptionFlags;
	wire _compare_modules_6_io_lt;
	wire _compare_modules_6_io_eq;
	wire _compare_modules_6_io_gt;
	wire [4:0] _compare_modules_6_io_exceptionFlags;
	wire _compare_modules_5_io_lt;
	wire _compare_modules_5_io_eq;
	wire _compare_modules_5_io_gt;
	wire [4:0] _compare_modules_5_io_exceptionFlags;
	wire _compare_modules_4_io_lt;
	wire _compare_modules_4_io_eq;
	wire _compare_modules_4_io_gt;
	wire [4:0] _compare_modules_4_io_exceptionFlags;
	wire _compare_modules_3_io_lt;
	wire _compare_modules_3_io_eq;
	wire _compare_modules_3_io_gt;
	wire [4:0] _compare_modules_3_io_exceptionFlags;
	wire _compare_modules_2_io_lt;
	wire _compare_modules_2_io_eq;
	wire _compare_modules_2_io_gt;
	wire [4:0] _compare_modules_2_io_exceptionFlags;
	wire _compare_modules_1_io_lt;
	wire _compare_modules_1_io_eq;
	wire _compare_modules_1_io_gt;
	wire [4:0] _compare_modules_1_io_exceptionFlags;
	wire _compare_modules_0_io_lt;
	wire _compare_modules_0_io_eq;
	wire _compare_modules_0_io_gt;
	wire [4:0] _compare_modules_0_io_exceptionFlags;
	wire [3:0] decode_invInputs = ~io_pipe_1_bits_funct6[3:0];
	wire [2:0] _decode_andMatrixOutputs_T_2 = {decode_invInputs[0], io_pipe_1_bits_funct6[2], io_pipe_1_bits_funct6[3]};
	wire [2:0] _decode_andMatrixOutputs_T_3 = {io_pipe_1_bits_funct6[0], io_pipe_1_bits_funct6[2], io_pipe_1_bits_funct6[3]};
	wire [2:0] _decode_andMatrixOutputs_T_4 = {decode_invInputs[1], decode_invInputs[2], io_pipe_1_bits_funct6[4]};
	wire [2:0] _decode_andMatrixOutputs_T_5 = {io_pipe_1_bits_funct6[0], decode_invInputs[2], io_pipe_1_bits_funct6[4]};
	wire [1:0] _decode_orMatrixOutputs_T_6 = {&{io_pipe_1_bits_funct6[1], io_pipe_1_bits_funct6[2]}, &_decode_andMatrixOutputs_T_4};
	reg [16:0] s1_recs_0_1;
	reg [16:0] s1_recs_0_2;
	reg [16:0] s1_recs_1_1;
	reg [16:0] s1_recs_1_2;
	reg [16:0] s1_recs_2_1;
	reg [16:0] s1_recs_2_2;
	reg [16:0] s1_recs_3_1;
	reg [16:0] s1_recs_3_2;
	reg [16:0] s1_recs_4_1;
	reg [16:0] s1_recs_4_2;
	reg [16:0] s1_recs_5_1;
	reg [16:0] s1_recs_5_2;
	reg [16:0] s1_recs_6_1;
	reg [16:0] s1_recs_6_2;
	reg [16:0] s1_recs_7_1;
	reg [16:0] s1_recs_7_2;
	wire comparisons_0 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_0_1[15:13] | &s1_recs_0_2[15:13]) | ~_compare_modules_0_io_eq : ~(&s1_recs_0_1[15:13] | &s1_recs_0_2[15:13]) & (((_compare_modules_0_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_0_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_0_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_1 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_1_1[15:13] | &s1_recs_1_2[15:13]) | ~_compare_modules_1_io_eq : ~(&s1_recs_1_1[15:13] | &s1_recs_1_2[15:13]) & (((_compare_modules_1_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_1_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_1_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_2 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_2_1[15:13] | &s1_recs_2_2[15:13]) | ~_compare_modules_2_io_eq : ~(&s1_recs_2_1[15:13] | &s1_recs_2_2[15:13]) & (((_compare_modules_2_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_2_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_2_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_3 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_3_1[15:13] | &s1_recs_3_2[15:13]) | ~_compare_modules_3_io_eq : ~(&s1_recs_3_1[15:13] | &s1_recs_3_2[15:13]) & (((_compare_modules_3_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_3_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_3_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_4 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_4_1[15:13] | &s1_recs_4_2[15:13]) | ~_compare_modules_4_io_eq : ~(&s1_recs_4_1[15:13] | &s1_recs_4_2[15:13]) & (((_compare_modules_4_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_4_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_4_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_5 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_5_1[15:13] | &s1_recs_5_2[15:13]) | ~_compare_modules_5_io_eq : ~(&s1_recs_5_1[15:13] | &s1_recs_5_2[15:13]) & (((_compare_modules_5_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_5_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_5_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_6 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_6_1[15:13] | &s1_recs_6_2[15:13]) | ~_compare_modules_6_io_eq : ~(&s1_recs_6_1[15:13] | &s1_recs_6_2[15:13]) & (((_compare_modules_6_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_6_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_6_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_7 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_7_1[15:13] | &s1_recs_7_2[15:13]) | ~_compare_modules_7_io_eq : ~(&s1_recs_7_1[15:13] | &s1_recs_7_2[15:13]) & (((_compare_modules_7_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_7_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_7_io_gt & (&_decode_andMatrixOutputs_T_3))));
	reg [32:0] s1_recs_0_1_1;
	reg [32:0] s1_recs_0_2_1;
	reg [32:0] s1_recs_1_1_1;
	reg [32:0] s1_recs_1_2_1;
	reg [32:0] s1_recs_2_1_1;
	reg [32:0] s1_recs_2_2_1;
	reg [32:0] s1_recs_3_1_1;
	reg [32:0] s1_recs_3_2_1;
	wire comparisons_0_1 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_0_1_1[31:29] | &s1_recs_0_2_1[31:29]) | ~_compare_modules_0_1_io_eq : ~(&s1_recs_0_1_1[31:29] | &s1_recs_0_2_1[31:29]) & (((_compare_modules_0_1_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_0_1_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_0_1_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_1_1 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_1_1_1[31:29] | &s1_recs_1_2_1[31:29]) | ~_compare_modules_1_1_io_eq : ~(&s1_recs_1_1_1[31:29] | &s1_recs_1_2_1[31:29]) & (((_compare_modules_1_1_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_1_1_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_1_1_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_2_1 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_2_1_1[31:29] | &s1_recs_2_2_1[31:29]) | ~_compare_modules_2_1_io_eq : ~(&s1_recs_2_1_1[31:29] | &s1_recs_2_2_1[31:29]) & (((_compare_modules_2_1_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_2_1_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_2_1_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_3_1 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_3_1_1[31:29] | &s1_recs_3_2_1[31:29]) | ~_compare_modules_3_1_io_eq : ~(&s1_recs_3_1_1[31:29] | &s1_recs_3_2_1[31:29]) & (((_compare_modules_3_1_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_3_1_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_3_1_io_gt & (&_decode_andMatrixOutputs_T_3))));
	reg [64:0] s1_recs_0_1_2;
	reg [64:0] s1_recs_0_2_2;
	reg [64:0] s1_recs_1_1_2;
	reg [64:0] s1_recs_1_2_2;
	wire comparisons_0_2 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_0_1_2[63:61] | &s1_recs_0_2_2[63:61]) | ~_compare_modules_0_2_io_eq : ~(&s1_recs_0_1_2[63:61] | &s1_recs_0_2_2[63:61]) & (((_compare_modules_0_2_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_0_2_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_0_2_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire comparisons_1_2 = (&_decode_andMatrixOutputs_T_2 ? (&s1_recs_1_1_2[63:61] | &s1_recs_1_2_2[63:61]) | ~_compare_modules_1_2_io_eq : ~(&s1_recs_1_1_2[63:61] | &s1_recs_1_2_2[63:61]) & (((_compare_modules_1_2_io_eq & |_decode_orMatrixOutputs_T_6) | (_compare_modules_1_2_io_lt & (&_decode_andMatrixOutputs_T_5))) | (_compare_modules_1_2_io_gt & (&_decode_andMatrixOutputs_T_3))));
	wire [63:0] _GEN = {14'h0000, io_pipe_2_bits_wmask[8], io_pipe_2_bits_wmask[0], 12'h000, io_pipe_2_bits_wmask[12], io_pipe_2_bits_wmask[8], io_pipe_2_bits_wmask[4], io_pipe_2_bits_wmask[0], 8'h00, io_pipe_2_bits_wmask[14], io_pipe_2_bits_wmask[12], io_pipe_2_bits_wmask[10], io_pipe_2_bits_wmask[8], io_pipe_2_bits_wmask[6], io_pipe_2_bits_wmask[4], io_pipe_2_bits_wmask[2], io_pipe_2_bits_wmask[0], io_pipe_2_bits_wmask};
	wire [27:0] _GEN_0 = {io_pipe_2_bits_eidx[6:1], 1'h0, io_pipe_2_bits_eidx[6:2], 2'h0, io_pipe_2_bits_eidx[6:3], 3'h0, io_pipe_2_bits_eidx[6:4], 4'h0};
	wire [142:0] _mask_write_mask_T_68 = {127'h00000000000000000000000000000000, _GEN[io_pipe_2_bits_rvs1_eew * 16+:16]} << _GEN_0[io_pipe_2_bits_rvs1_eew * 7+:7];
	reg s2_writes_as_mask;
	reg [4:0] s2_exceptions_0;
	reg [4:0] s2_exceptions_1;
	reg [127:0] io_write_bits_data_r;
	wire s1_recs_rawIn_isZeroExpIn = io_pipe_0_bits_rvs2_data[14:10] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist = (io_pipe_0_bits_rvs2_data[9] ? 4'h0 : (io_pipe_0_bits_rvs2_data[8] ? 4'h1 : (io_pipe_0_bits_rvs2_data[7] ? 4'h2 : (io_pipe_0_bits_rvs2_data[6] ? 4'h3 : (io_pipe_0_bits_rvs2_data[5] ? 4'h4 : (io_pipe_0_bits_rvs2_data[4] ? 4'h5 : (io_pipe_0_bits_rvs2_data[3] ? 4'h6 : (io_pipe_0_bits_rvs2_data[2] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[1]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_4 = (s1_recs_rawIn_isZeroExpIn ? {2'h3, ~s1_recs_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs2_data[14:10]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_1 = (s1_recs_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs2_data[9:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_4[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_1 = io_pipe_0_bits_rvs1_data[14:10] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_1 = (io_pipe_0_bits_rvs1_data[9] ? 4'h0 : (io_pipe_0_bits_rvs1_data[8] ? 4'h1 : (io_pipe_0_bits_rvs1_data[7] ? 4'h2 : (io_pipe_0_bits_rvs1_data[6] ? 4'h3 : (io_pipe_0_bits_rvs1_data[5] ? 4'h4 : (io_pipe_0_bits_rvs1_data[4] ? 4'h5 : (io_pipe_0_bits_rvs1_data[3] ? 4'h6 : (io_pipe_0_bits_rvs1_data[2] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[1]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_9 = (s1_recs_rawIn_isZeroExpIn_1 ? {2'h3, ~s1_recs_rawIn_normDist_1} : {1'h0, io_pipe_0_bits_rvs1_data[14:10]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_10 = (s1_recs_rawIn_isZeroExpIn_1 & ~(|io_pipe_0_bits_rvs1_data[9:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_9[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_2 = io_pipe_0_bits_rvs2_data[30:26] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_2 = (io_pipe_0_bits_rvs2_data[25] ? 4'h0 : (io_pipe_0_bits_rvs2_data[24] ? 4'h1 : (io_pipe_0_bits_rvs2_data[23] ? 4'h2 : (io_pipe_0_bits_rvs2_data[22] ? 4'h3 : (io_pipe_0_bits_rvs2_data[21] ? 4'h4 : (io_pipe_0_bits_rvs2_data[20] ? 4'h5 : (io_pipe_0_bits_rvs2_data[19] ? 4'h6 : (io_pipe_0_bits_rvs2_data[18] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[17]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_14 = (s1_recs_rawIn_isZeroExpIn_2 ? {2'h3, ~s1_recs_rawIn_normDist_2} : {1'h0, io_pipe_0_bits_rvs2_data[30:26]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_19 = (s1_recs_rawIn_isZeroExpIn_2 & ~(|io_pipe_0_bits_rvs2_data[25:16]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_14[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_3 = io_pipe_0_bits_rvs1_data[30:26] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_3 = (io_pipe_0_bits_rvs1_data[25] ? 4'h0 : (io_pipe_0_bits_rvs1_data[24] ? 4'h1 : (io_pipe_0_bits_rvs1_data[23] ? 4'h2 : (io_pipe_0_bits_rvs1_data[22] ? 4'h3 : (io_pipe_0_bits_rvs1_data[21] ? 4'h4 : (io_pipe_0_bits_rvs1_data[20] ? 4'h5 : (io_pipe_0_bits_rvs1_data[19] ? 4'h6 : (io_pipe_0_bits_rvs1_data[18] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[17]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_19 = (s1_recs_rawIn_isZeroExpIn_3 ? {2'h3, ~s1_recs_rawIn_normDist_3} : {1'h0, io_pipe_0_bits_rvs1_data[30:26]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_3 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_28 = (s1_recs_rawIn_isZeroExpIn_3 & ~(|io_pipe_0_bits_rvs1_data[25:16]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_19[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_4 = io_pipe_0_bits_rvs2_data[46:42] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_4 = (io_pipe_0_bits_rvs2_data[41] ? 4'h0 : (io_pipe_0_bits_rvs2_data[40] ? 4'h1 : (io_pipe_0_bits_rvs2_data[39] ? 4'h2 : (io_pipe_0_bits_rvs2_data[38] ? 4'h3 : (io_pipe_0_bits_rvs2_data[37] ? 4'h4 : (io_pipe_0_bits_rvs2_data[36] ? 4'h5 : (io_pipe_0_bits_rvs2_data[35] ? 4'h6 : (io_pipe_0_bits_rvs2_data[34] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[33]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_24 = (s1_recs_rawIn_isZeroExpIn_4 ? {2'h3, ~s1_recs_rawIn_normDist_4} : {1'h0, io_pipe_0_bits_rvs2_data[46:42]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_4 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_37 = (s1_recs_rawIn_isZeroExpIn_4 & ~(|io_pipe_0_bits_rvs2_data[41:32]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_24[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_5 = io_pipe_0_bits_rvs1_data[46:42] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_5 = (io_pipe_0_bits_rvs1_data[41] ? 4'h0 : (io_pipe_0_bits_rvs1_data[40] ? 4'h1 : (io_pipe_0_bits_rvs1_data[39] ? 4'h2 : (io_pipe_0_bits_rvs1_data[38] ? 4'h3 : (io_pipe_0_bits_rvs1_data[37] ? 4'h4 : (io_pipe_0_bits_rvs1_data[36] ? 4'h5 : (io_pipe_0_bits_rvs1_data[35] ? 4'h6 : (io_pipe_0_bits_rvs1_data[34] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[33]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_29 = (s1_recs_rawIn_isZeroExpIn_5 ? {2'h3, ~s1_recs_rawIn_normDist_5} : {1'h0, io_pipe_0_bits_rvs1_data[46:42]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_5 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_46 = (s1_recs_rawIn_isZeroExpIn_5 & ~(|io_pipe_0_bits_rvs1_data[41:32]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_29[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_6 = io_pipe_0_bits_rvs2_data[62:58] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_6 = (io_pipe_0_bits_rvs2_data[57] ? 4'h0 : (io_pipe_0_bits_rvs2_data[56] ? 4'h1 : (io_pipe_0_bits_rvs2_data[55] ? 4'h2 : (io_pipe_0_bits_rvs2_data[54] ? 4'h3 : (io_pipe_0_bits_rvs2_data[53] ? 4'h4 : (io_pipe_0_bits_rvs2_data[52] ? 4'h5 : (io_pipe_0_bits_rvs2_data[51] ? 4'h6 : (io_pipe_0_bits_rvs2_data[50] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[49]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_34 = (s1_recs_rawIn_isZeroExpIn_6 ? {2'h3, ~s1_recs_rawIn_normDist_6} : {1'h0, io_pipe_0_bits_rvs2_data[62:58]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_6 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_55 = (s1_recs_rawIn_isZeroExpIn_6 & ~(|io_pipe_0_bits_rvs2_data[57:48]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_34[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_7 = io_pipe_0_bits_rvs1_data[62:58] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_7 = (io_pipe_0_bits_rvs1_data[57] ? 4'h0 : (io_pipe_0_bits_rvs1_data[56] ? 4'h1 : (io_pipe_0_bits_rvs1_data[55] ? 4'h2 : (io_pipe_0_bits_rvs1_data[54] ? 4'h3 : (io_pipe_0_bits_rvs1_data[53] ? 4'h4 : (io_pipe_0_bits_rvs1_data[52] ? 4'h5 : (io_pipe_0_bits_rvs1_data[51] ? 4'h6 : (io_pipe_0_bits_rvs1_data[50] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[49]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_39 = (s1_recs_rawIn_isZeroExpIn_7 ? {2'h3, ~s1_recs_rawIn_normDist_7} : {1'h0, io_pipe_0_bits_rvs1_data[62:58]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_7 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_64 = (s1_recs_rawIn_isZeroExpIn_7 & ~(|io_pipe_0_bits_rvs1_data[57:48]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_39[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_8 = io_pipe_0_bits_rvs2_data[78:74] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_8 = (io_pipe_0_bits_rvs2_data[73] ? 4'h0 : (io_pipe_0_bits_rvs2_data[72] ? 4'h1 : (io_pipe_0_bits_rvs2_data[71] ? 4'h2 : (io_pipe_0_bits_rvs2_data[70] ? 4'h3 : (io_pipe_0_bits_rvs2_data[69] ? 4'h4 : (io_pipe_0_bits_rvs2_data[68] ? 4'h5 : (io_pipe_0_bits_rvs2_data[67] ? 4'h6 : (io_pipe_0_bits_rvs2_data[66] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[65]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_44 = (s1_recs_rawIn_isZeroExpIn_8 ? {2'h3, ~s1_recs_rawIn_normDist_8} : {1'h0, io_pipe_0_bits_rvs2_data[78:74]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_8 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_73 = (s1_recs_rawIn_isZeroExpIn_8 & ~(|io_pipe_0_bits_rvs2_data[73:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_44[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_9 = io_pipe_0_bits_rvs1_data[78:74] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_9 = (io_pipe_0_bits_rvs1_data[73] ? 4'h0 : (io_pipe_0_bits_rvs1_data[72] ? 4'h1 : (io_pipe_0_bits_rvs1_data[71] ? 4'h2 : (io_pipe_0_bits_rvs1_data[70] ? 4'h3 : (io_pipe_0_bits_rvs1_data[69] ? 4'h4 : (io_pipe_0_bits_rvs1_data[68] ? 4'h5 : (io_pipe_0_bits_rvs1_data[67] ? 4'h6 : (io_pipe_0_bits_rvs1_data[66] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[65]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_49 = (s1_recs_rawIn_isZeroExpIn_9 ? {2'h3, ~s1_recs_rawIn_normDist_9} : {1'h0, io_pipe_0_bits_rvs1_data[78:74]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_9 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_82 = (s1_recs_rawIn_isZeroExpIn_9 & ~(|io_pipe_0_bits_rvs1_data[73:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_49[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_10 = io_pipe_0_bits_rvs2_data[94:90] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_10 = (io_pipe_0_bits_rvs2_data[89] ? 4'h0 : (io_pipe_0_bits_rvs2_data[88] ? 4'h1 : (io_pipe_0_bits_rvs2_data[87] ? 4'h2 : (io_pipe_0_bits_rvs2_data[86] ? 4'h3 : (io_pipe_0_bits_rvs2_data[85] ? 4'h4 : (io_pipe_0_bits_rvs2_data[84] ? 4'h5 : (io_pipe_0_bits_rvs2_data[83] ? 4'h6 : (io_pipe_0_bits_rvs2_data[82] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[81]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_54 = (s1_recs_rawIn_isZeroExpIn_10 ? {2'h3, ~s1_recs_rawIn_normDist_10} : {1'h0, io_pipe_0_bits_rvs2_data[94:90]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_10 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_91 = (s1_recs_rawIn_isZeroExpIn_10 & ~(|io_pipe_0_bits_rvs2_data[89:80]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_54[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_11 = io_pipe_0_bits_rvs1_data[94:90] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_11 = (io_pipe_0_bits_rvs1_data[89] ? 4'h0 : (io_pipe_0_bits_rvs1_data[88] ? 4'h1 : (io_pipe_0_bits_rvs1_data[87] ? 4'h2 : (io_pipe_0_bits_rvs1_data[86] ? 4'h3 : (io_pipe_0_bits_rvs1_data[85] ? 4'h4 : (io_pipe_0_bits_rvs1_data[84] ? 4'h5 : (io_pipe_0_bits_rvs1_data[83] ? 4'h6 : (io_pipe_0_bits_rvs1_data[82] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[81]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_59 = (s1_recs_rawIn_isZeroExpIn_11 ? {2'h3, ~s1_recs_rawIn_normDist_11} : {1'h0, io_pipe_0_bits_rvs1_data[94:90]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_11 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_100 = (s1_recs_rawIn_isZeroExpIn_11 & ~(|io_pipe_0_bits_rvs1_data[89:80]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_59[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_12 = io_pipe_0_bits_rvs2_data[110:106] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_12 = (io_pipe_0_bits_rvs2_data[105] ? 4'h0 : (io_pipe_0_bits_rvs2_data[104] ? 4'h1 : (io_pipe_0_bits_rvs2_data[103] ? 4'h2 : (io_pipe_0_bits_rvs2_data[102] ? 4'h3 : (io_pipe_0_bits_rvs2_data[101] ? 4'h4 : (io_pipe_0_bits_rvs2_data[100] ? 4'h5 : (io_pipe_0_bits_rvs2_data[99] ? 4'h6 : (io_pipe_0_bits_rvs2_data[98] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[97]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_64 = (s1_recs_rawIn_isZeroExpIn_12 ? {2'h3, ~s1_recs_rawIn_normDist_12} : {1'h0, io_pipe_0_bits_rvs2_data[110:106]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_12 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_109 = (s1_recs_rawIn_isZeroExpIn_12 & ~(|io_pipe_0_bits_rvs2_data[105:96]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_64[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_13 = io_pipe_0_bits_rvs1_data[110:106] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_13 = (io_pipe_0_bits_rvs1_data[105] ? 4'h0 : (io_pipe_0_bits_rvs1_data[104] ? 4'h1 : (io_pipe_0_bits_rvs1_data[103] ? 4'h2 : (io_pipe_0_bits_rvs1_data[102] ? 4'h3 : (io_pipe_0_bits_rvs1_data[101] ? 4'h4 : (io_pipe_0_bits_rvs1_data[100] ? 4'h5 : (io_pipe_0_bits_rvs1_data[99] ? 4'h6 : (io_pipe_0_bits_rvs1_data[98] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[97]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_69 = (s1_recs_rawIn_isZeroExpIn_13 ? {2'h3, ~s1_recs_rawIn_normDist_13} : {1'h0, io_pipe_0_bits_rvs1_data[110:106]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_13 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_118 = (s1_recs_rawIn_isZeroExpIn_13 & ~(|io_pipe_0_bits_rvs1_data[105:96]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_69[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_14 = io_pipe_0_bits_rvs2_data[126:122] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_14 = (io_pipe_0_bits_rvs2_data[121] ? 4'h0 : (io_pipe_0_bits_rvs2_data[120] ? 4'h1 : (io_pipe_0_bits_rvs2_data[119] ? 4'h2 : (io_pipe_0_bits_rvs2_data[118] ? 4'h3 : (io_pipe_0_bits_rvs2_data[117] ? 4'h4 : (io_pipe_0_bits_rvs2_data[116] ? 4'h5 : (io_pipe_0_bits_rvs2_data[115] ? 4'h6 : (io_pipe_0_bits_rvs2_data[114] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_data[113]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_74 = (s1_recs_rawIn_isZeroExpIn_14 ? {2'h3, ~s1_recs_rawIn_normDist_14} : {1'h0, io_pipe_0_bits_rvs2_data[126:122]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_14 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_127 = (s1_recs_rawIn_isZeroExpIn_14 & ~(|io_pipe_0_bits_rvs2_data[121:112]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_74[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_15 = io_pipe_0_bits_rvs1_data[126:122] == 5'h00;
	wire [3:0] s1_recs_rawIn_normDist_15 = (io_pipe_0_bits_rvs1_data[121] ? 4'h0 : (io_pipe_0_bits_rvs1_data[120] ? 4'h1 : (io_pipe_0_bits_rvs1_data[119] ? 4'h2 : (io_pipe_0_bits_rvs1_data[118] ? 4'h3 : (io_pipe_0_bits_rvs1_data[117] ? 4'h4 : (io_pipe_0_bits_rvs1_data[116] ? 4'h5 : (io_pipe_0_bits_rvs1_data[115] ? 4'h6 : (io_pipe_0_bits_rvs1_data[114] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_data[113]}))))))));
	wire [5:0] _s1_recs_rawIn_adjustedExp_T_79 = (s1_recs_rawIn_isZeroExpIn_15 ? {2'h3, ~s1_recs_rawIn_normDist_15} : {1'h0, io_pipe_0_bits_rvs1_data[126:122]}) + {4'h4, (s1_recs_rawIn_isZeroExpIn_15 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_136 = (s1_recs_rawIn_isZeroExpIn_15 & ~(|io_pipe_0_bits_rvs1_data[121:112]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_79[5:3]);
	wire s1_recs_rawIn_isZeroExpIn_16 = io_pipe_0_bits_rvs2_data[30:23] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_16 = (io_pipe_0_bits_rvs2_data[22] ? 5'h00 : (io_pipe_0_bits_rvs2_data[21] ? 5'h01 : (io_pipe_0_bits_rvs2_data[20] ? 5'h02 : (io_pipe_0_bits_rvs2_data[19] ? 5'h03 : (io_pipe_0_bits_rvs2_data[18] ? 5'h04 : (io_pipe_0_bits_rvs2_data[17] ? 5'h05 : (io_pipe_0_bits_rvs2_data[16] ? 5'h06 : (io_pipe_0_bits_rvs2_data[15] ? 5'h07 : (io_pipe_0_bits_rvs2_data[14] ? 5'h08 : (io_pipe_0_bits_rvs2_data[13] ? 5'h09 : (io_pipe_0_bits_rvs2_data[12] ? 5'h0a : (io_pipe_0_bits_rvs2_data[11] ? 5'h0b : (io_pipe_0_bits_rvs2_data[10] ? 5'h0c : (io_pipe_0_bits_rvs2_data[9] ? 5'h0d : (io_pipe_0_bits_rvs2_data[8] ? 5'h0e : (io_pipe_0_bits_rvs2_data[7] ? 5'h0f : (io_pipe_0_bits_rvs2_data[6] ? 5'h10 : (io_pipe_0_bits_rvs2_data[5] ? 5'h11 : (io_pipe_0_bits_rvs2_data[4] ? 5'h12 : (io_pipe_0_bits_rvs2_data[3] ? 5'h13 : (io_pipe_0_bits_rvs2_data[2] ? 5'h14 : (io_pipe_0_bits_rvs2_data[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_84 = (s1_recs_rawIn_isZeroExpIn_16 ? {4'hf, ~s1_recs_rawIn_normDist_16} : {1'h0, io_pipe_0_bits_rvs2_data[30:23]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_16 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_145 = (s1_recs_rawIn_isZeroExpIn_16 & ~(|io_pipe_0_bits_rvs2_data[22:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_84[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_17 = io_pipe_0_bits_rvs1_data[30:23] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_17 = (io_pipe_0_bits_rvs1_data[22] ? 5'h00 : (io_pipe_0_bits_rvs1_data[21] ? 5'h01 : (io_pipe_0_bits_rvs1_data[20] ? 5'h02 : (io_pipe_0_bits_rvs1_data[19] ? 5'h03 : (io_pipe_0_bits_rvs1_data[18] ? 5'h04 : (io_pipe_0_bits_rvs1_data[17] ? 5'h05 : (io_pipe_0_bits_rvs1_data[16] ? 5'h06 : (io_pipe_0_bits_rvs1_data[15] ? 5'h07 : (io_pipe_0_bits_rvs1_data[14] ? 5'h08 : (io_pipe_0_bits_rvs1_data[13] ? 5'h09 : (io_pipe_0_bits_rvs1_data[12] ? 5'h0a : (io_pipe_0_bits_rvs1_data[11] ? 5'h0b : (io_pipe_0_bits_rvs1_data[10] ? 5'h0c : (io_pipe_0_bits_rvs1_data[9] ? 5'h0d : (io_pipe_0_bits_rvs1_data[8] ? 5'h0e : (io_pipe_0_bits_rvs1_data[7] ? 5'h0f : (io_pipe_0_bits_rvs1_data[6] ? 5'h10 : (io_pipe_0_bits_rvs1_data[5] ? 5'h11 : (io_pipe_0_bits_rvs1_data[4] ? 5'h12 : (io_pipe_0_bits_rvs1_data[3] ? 5'h13 : (io_pipe_0_bits_rvs1_data[2] ? 5'h14 : (io_pipe_0_bits_rvs1_data[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_89 = (s1_recs_rawIn_isZeroExpIn_17 ? {4'hf, ~s1_recs_rawIn_normDist_17} : {1'h0, io_pipe_0_bits_rvs1_data[30:23]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_17 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_154 = (s1_recs_rawIn_isZeroExpIn_17 & ~(|io_pipe_0_bits_rvs1_data[22:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_89[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_18 = io_pipe_0_bits_rvs2_data[62:55] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_18 = (io_pipe_0_bits_rvs2_data[54] ? 5'h00 : (io_pipe_0_bits_rvs2_data[53] ? 5'h01 : (io_pipe_0_bits_rvs2_data[52] ? 5'h02 : (io_pipe_0_bits_rvs2_data[51] ? 5'h03 : (io_pipe_0_bits_rvs2_data[50] ? 5'h04 : (io_pipe_0_bits_rvs2_data[49] ? 5'h05 : (io_pipe_0_bits_rvs2_data[48] ? 5'h06 : (io_pipe_0_bits_rvs2_data[47] ? 5'h07 : (io_pipe_0_bits_rvs2_data[46] ? 5'h08 : (io_pipe_0_bits_rvs2_data[45] ? 5'h09 : (io_pipe_0_bits_rvs2_data[44] ? 5'h0a : (io_pipe_0_bits_rvs2_data[43] ? 5'h0b : (io_pipe_0_bits_rvs2_data[42] ? 5'h0c : (io_pipe_0_bits_rvs2_data[41] ? 5'h0d : (io_pipe_0_bits_rvs2_data[40] ? 5'h0e : (io_pipe_0_bits_rvs2_data[39] ? 5'h0f : (io_pipe_0_bits_rvs2_data[38] ? 5'h10 : (io_pipe_0_bits_rvs2_data[37] ? 5'h11 : (io_pipe_0_bits_rvs2_data[36] ? 5'h12 : (io_pipe_0_bits_rvs2_data[35] ? 5'h13 : (io_pipe_0_bits_rvs2_data[34] ? 5'h14 : (io_pipe_0_bits_rvs2_data[33] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_94 = (s1_recs_rawIn_isZeroExpIn_18 ? {4'hf, ~s1_recs_rawIn_normDist_18} : {1'h0, io_pipe_0_bits_rvs2_data[62:55]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_18 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_163 = (s1_recs_rawIn_isZeroExpIn_18 & ~(|io_pipe_0_bits_rvs2_data[54:32]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_94[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_19 = io_pipe_0_bits_rvs1_data[62:55] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_19 = (io_pipe_0_bits_rvs1_data[54] ? 5'h00 : (io_pipe_0_bits_rvs1_data[53] ? 5'h01 : (io_pipe_0_bits_rvs1_data[52] ? 5'h02 : (io_pipe_0_bits_rvs1_data[51] ? 5'h03 : (io_pipe_0_bits_rvs1_data[50] ? 5'h04 : (io_pipe_0_bits_rvs1_data[49] ? 5'h05 : (io_pipe_0_bits_rvs1_data[48] ? 5'h06 : (io_pipe_0_bits_rvs1_data[47] ? 5'h07 : (io_pipe_0_bits_rvs1_data[46] ? 5'h08 : (io_pipe_0_bits_rvs1_data[45] ? 5'h09 : (io_pipe_0_bits_rvs1_data[44] ? 5'h0a : (io_pipe_0_bits_rvs1_data[43] ? 5'h0b : (io_pipe_0_bits_rvs1_data[42] ? 5'h0c : (io_pipe_0_bits_rvs1_data[41] ? 5'h0d : (io_pipe_0_bits_rvs1_data[40] ? 5'h0e : (io_pipe_0_bits_rvs1_data[39] ? 5'h0f : (io_pipe_0_bits_rvs1_data[38] ? 5'h10 : (io_pipe_0_bits_rvs1_data[37] ? 5'h11 : (io_pipe_0_bits_rvs1_data[36] ? 5'h12 : (io_pipe_0_bits_rvs1_data[35] ? 5'h13 : (io_pipe_0_bits_rvs1_data[34] ? 5'h14 : (io_pipe_0_bits_rvs1_data[33] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_99 = (s1_recs_rawIn_isZeroExpIn_19 ? {4'hf, ~s1_recs_rawIn_normDist_19} : {1'h0, io_pipe_0_bits_rvs1_data[62:55]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_19 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_172 = (s1_recs_rawIn_isZeroExpIn_19 & ~(|io_pipe_0_bits_rvs1_data[54:32]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_99[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_20 = io_pipe_0_bits_rvs2_data[94:87] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_20 = (io_pipe_0_bits_rvs2_data[86] ? 5'h00 : (io_pipe_0_bits_rvs2_data[85] ? 5'h01 : (io_pipe_0_bits_rvs2_data[84] ? 5'h02 : (io_pipe_0_bits_rvs2_data[83] ? 5'h03 : (io_pipe_0_bits_rvs2_data[82] ? 5'h04 : (io_pipe_0_bits_rvs2_data[81] ? 5'h05 : (io_pipe_0_bits_rvs2_data[80] ? 5'h06 : (io_pipe_0_bits_rvs2_data[79] ? 5'h07 : (io_pipe_0_bits_rvs2_data[78] ? 5'h08 : (io_pipe_0_bits_rvs2_data[77] ? 5'h09 : (io_pipe_0_bits_rvs2_data[76] ? 5'h0a : (io_pipe_0_bits_rvs2_data[75] ? 5'h0b : (io_pipe_0_bits_rvs2_data[74] ? 5'h0c : (io_pipe_0_bits_rvs2_data[73] ? 5'h0d : (io_pipe_0_bits_rvs2_data[72] ? 5'h0e : (io_pipe_0_bits_rvs2_data[71] ? 5'h0f : (io_pipe_0_bits_rvs2_data[70] ? 5'h10 : (io_pipe_0_bits_rvs2_data[69] ? 5'h11 : (io_pipe_0_bits_rvs2_data[68] ? 5'h12 : (io_pipe_0_bits_rvs2_data[67] ? 5'h13 : (io_pipe_0_bits_rvs2_data[66] ? 5'h14 : (io_pipe_0_bits_rvs2_data[65] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_104 = (s1_recs_rawIn_isZeroExpIn_20 ? {4'hf, ~s1_recs_rawIn_normDist_20} : {1'h0, io_pipe_0_bits_rvs2_data[94:87]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_20 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_181 = (s1_recs_rawIn_isZeroExpIn_20 & ~(|io_pipe_0_bits_rvs2_data[86:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_104[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_21 = io_pipe_0_bits_rvs1_data[94:87] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_21 = (io_pipe_0_bits_rvs1_data[86] ? 5'h00 : (io_pipe_0_bits_rvs1_data[85] ? 5'h01 : (io_pipe_0_bits_rvs1_data[84] ? 5'h02 : (io_pipe_0_bits_rvs1_data[83] ? 5'h03 : (io_pipe_0_bits_rvs1_data[82] ? 5'h04 : (io_pipe_0_bits_rvs1_data[81] ? 5'h05 : (io_pipe_0_bits_rvs1_data[80] ? 5'h06 : (io_pipe_0_bits_rvs1_data[79] ? 5'h07 : (io_pipe_0_bits_rvs1_data[78] ? 5'h08 : (io_pipe_0_bits_rvs1_data[77] ? 5'h09 : (io_pipe_0_bits_rvs1_data[76] ? 5'h0a : (io_pipe_0_bits_rvs1_data[75] ? 5'h0b : (io_pipe_0_bits_rvs1_data[74] ? 5'h0c : (io_pipe_0_bits_rvs1_data[73] ? 5'h0d : (io_pipe_0_bits_rvs1_data[72] ? 5'h0e : (io_pipe_0_bits_rvs1_data[71] ? 5'h0f : (io_pipe_0_bits_rvs1_data[70] ? 5'h10 : (io_pipe_0_bits_rvs1_data[69] ? 5'h11 : (io_pipe_0_bits_rvs1_data[68] ? 5'h12 : (io_pipe_0_bits_rvs1_data[67] ? 5'h13 : (io_pipe_0_bits_rvs1_data[66] ? 5'h14 : (io_pipe_0_bits_rvs1_data[65] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_109 = (s1_recs_rawIn_isZeroExpIn_21 ? {4'hf, ~s1_recs_rawIn_normDist_21} : {1'h0, io_pipe_0_bits_rvs1_data[94:87]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_21 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_190 = (s1_recs_rawIn_isZeroExpIn_21 & ~(|io_pipe_0_bits_rvs1_data[86:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_109[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_22 = io_pipe_0_bits_rvs2_data[126:119] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_22 = (io_pipe_0_bits_rvs2_data[118] ? 5'h00 : (io_pipe_0_bits_rvs2_data[117] ? 5'h01 : (io_pipe_0_bits_rvs2_data[116] ? 5'h02 : (io_pipe_0_bits_rvs2_data[115] ? 5'h03 : (io_pipe_0_bits_rvs2_data[114] ? 5'h04 : (io_pipe_0_bits_rvs2_data[113] ? 5'h05 : (io_pipe_0_bits_rvs2_data[112] ? 5'h06 : (io_pipe_0_bits_rvs2_data[111] ? 5'h07 : (io_pipe_0_bits_rvs2_data[110] ? 5'h08 : (io_pipe_0_bits_rvs2_data[109] ? 5'h09 : (io_pipe_0_bits_rvs2_data[108] ? 5'h0a : (io_pipe_0_bits_rvs2_data[107] ? 5'h0b : (io_pipe_0_bits_rvs2_data[106] ? 5'h0c : (io_pipe_0_bits_rvs2_data[105] ? 5'h0d : (io_pipe_0_bits_rvs2_data[104] ? 5'h0e : (io_pipe_0_bits_rvs2_data[103] ? 5'h0f : (io_pipe_0_bits_rvs2_data[102] ? 5'h10 : (io_pipe_0_bits_rvs2_data[101] ? 5'h11 : (io_pipe_0_bits_rvs2_data[100] ? 5'h12 : (io_pipe_0_bits_rvs2_data[99] ? 5'h13 : (io_pipe_0_bits_rvs2_data[98] ? 5'h14 : (io_pipe_0_bits_rvs2_data[97] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_114 = (s1_recs_rawIn_isZeroExpIn_22 ? {4'hf, ~s1_recs_rawIn_normDist_22} : {1'h0, io_pipe_0_bits_rvs2_data[126:119]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_22 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_199 = (s1_recs_rawIn_isZeroExpIn_22 & ~(|io_pipe_0_bits_rvs2_data[118:96]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_114[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_23 = io_pipe_0_bits_rvs1_data[126:119] == 8'h00;
	wire [4:0] s1_recs_rawIn_normDist_23 = (io_pipe_0_bits_rvs1_data[118] ? 5'h00 : (io_pipe_0_bits_rvs1_data[117] ? 5'h01 : (io_pipe_0_bits_rvs1_data[116] ? 5'h02 : (io_pipe_0_bits_rvs1_data[115] ? 5'h03 : (io_pipe_0_bits_rvs1_data[114] ? 5'h04 : (io_pipe_0_bits_rvs1_data[113] ? 5'h05 : (io_pipe_0_bits_rvs1_data[112] ? 5'h06 : (io_pipe_0_bits_rvs1_data[111] ? 5'h07 : (io_pipe_0_bits_rvs1_data[110] ? 5'h08 : (io_pipe_0_bits_rvs1_data[109] ? 5'h09 : (io_pipe_0_bits_rvs1_data[108] ? 5'h0a : (io_pipe_0_bits_rvs1_data[107] ? 5'h0b : (io_pipe_0_bits_rvs1_data[106] ? 5'h0c : (io_pipe_0_bits_rvs1_data[105] ? 5'h0d : (io_pipe_0_bits_rvs1_data[104] ? 5'h0e : (io_pipe_0_bits_rvs1_data[103] ? 5'h0f : (io_pipe_0_bits_rvs1_data[102] ? 5'h10 : (io_pipe_0_bits_rvs1_data[101] ? 5'h11 : (io_pipe_0_bits_rvs1_data[100] ? 5'h12 : (io_pipe_0_bits_rvs1_data[99] ? 5'h13 : (io_pipe_0_bits_rvs1_data[98] ? 5'h14 : (io_pipe_0_bits_rvs1_data[97] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _s1_recs_rawIn_adjustedExp_T_119 = (s1_recs_rawIn_isZeroExpIn_23 ? {4'hf, ~s1_recs_rawIn_normDist_23} : {1'h0, io_pipe_0_bits_rvs1_data[126:119]}) + {7'h20, (s1_recs_rawIn_isZeroExpIn_23 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_208 = (s1_recs_rawIn_isZeroExpIn_23 & ~(|io_pipe_0_bits_rvs1_data[118:96]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_119[8:6]);
	wire s1_recs_rawIn_isZeroExpIn_24 = io_pipe_0_bits_rvs2_data[62:52] == 11'h000;
	wire [5:0] s1_recs_rawIn_normDist_24 = (io_pipe_0_bits_rvs2_data[51] ? 6'h00 : (io_pipe_0_bits_rvs2_data[50] ? 6'h01 : (io_pipe_0_bits_rvs2_data[49] ? 6'h02 : (io_pipe_0_bits_rvs2_data[48] ? 6'h03 : (io_pipe_0_bits_rvs2_data[47] ? 6'h04 : (io_pipe_0_bits_rvs2_data[46] ? 6'h05 : (io_pipe_0_bits_rvs2_data[45] ? 6'h06 : (io_pipe_0_bits_rvs2_data[44] ? 6'h07 : (io_pipe_0_bits_rvs2_data[43] ? 6'h08 : (io_pipe_0_bits_rvs2_data[42] ? 6'h09 : (io_pipe_0_bits_rvs2_data[41] ? 6'h0a : (io_pipe_0_bits_rvs2_data[40] ? 6'h0b : (io_pipe_0_bits_rvs2_data[39] ? 6'h0c : (io_pipe_0_bits_rvs2_data[38] ? 6'h0d : (io_pipe_0_bits_rvs2_data[37] ? 6'h0e : (io_pipe_0_bits_rvs2_data[36] ? 6'h0f : (io_pipe_0_bits_rvs2_data[35] ? 6'h10 : (io_pipe_0_bits_rvs2_data[34] ? 6'h11 : (io_pipe_0_bits_rvs2_data[33] ? 6'h12 : (io_pipe_0_bits_rvs2_data[32] ? 6'h13 : (io_pipe_0_bits_rvs2_data[31] ? 6'h14 : (io_pipe_0_bits_rvs2_data[30] ? 6'h15 : (io_pipe_0_bits_rvs2_data[29] ? 6'h16 : (io_pipe_0_bits_rvs2_data[28] ? 6'h17 : (io_pipe_0_bits_rvs2_data[27] ? 6'h18 : (io_pipe_0_bits_rvs2_data[26] ? 6'h19 : (io_pipe_0_bits_rvs2_data[25] ? 6'h1a : (io_pipe_0_bits_rvs2_data[24] ? 6'h1b : (io_pipe_0_bits_rvs2_data[23] ? 6'h1c : (io_pipe_0_bits_rvs2_data[22] ? 6'h1d : (io_pipe_0_bits_rvs2_data[21] ? 6'h1e : (io_pipe_0_bits_rvs2_data[20] ? 6'h1f : (io_pipe_0_bits_rvs2_data[19] ? 6'h20 : (io_pipe_0_bits_rvs2_data[18] ? 6'h21 : (io_pipe_0_bits_rvs2_data[17] ? 6'h22 : (io_pipe_0_bits_rvs2_data[16] ? 6'h23 : (io_pipe_0_bits_rvs2_data[15] ? 6'h24 : (io_pipe_0_bits_rvs2_data[14] ? 6'h25 : (io_pipe_0_bits_rvs2_data[13] ? 6'h26 : (io_pipe_0_bits_rvs2_data[12] ? 6'h27 : (io_pipe_0_bits_rvs2_data[11] ? 6'h28 : (io_pipe_0_bits_rvs2_data[10] ? 6'h29 : (io_pipe_0_bits_rvs2_data[9] ? 6'h2a : (io_pipe_0_bits_rvs2_data[8] ? 6'h2b : (io_pipe_0_bits_rvs2_data[7] ? 6'h2c : (io_pipe_0_bits_rvs2_data[6] ? 6'h2d : (io_pipe_0_bits_rvs2_data[5] ? 6'h2e : (io_pipe_0_bits_rvs2_data[4] ? 6'h2f : (io_pipe_0_bits_rvs2_data[3] ? 6'h30 : (io_pipe_0_bits_rvs2_data[2] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs2_data[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _s1_recs_rawIn_adjustedExp_T_124 = (s1_recs_rawIn_isZeroExpIn_24 ? {6'h3f, ~s1_recs_rawIn_normDist_24} : {1'h0, io_pipe_0_bits_rvs2_data[62:52]}) + {10'h100, (s1_recs_rawIn_isZeroExpIn_24 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_217 = (s1_recs_rawIn_isZeroExpIn_24 & ~(|io_pipe_0_bits_rvs2_data[51:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_124[11:9]);
	wire s1_recs_rawIn_isZeroExpIn_25 = io_pipe_0_bits_rvs1_data[62:52] == 11'h000;
	wire [5:0] s1_recs_rawIn_normDist_25 = (io_pipe_0_bits_rvs1_data[51] ? 6'h00 : (io_pipe_0_bits_rvs1_data[50] ? 6'h01 : (io_pipe_0_bits_rvs1_data[49] ? 6'h02 : (io_pipe_0_bits_rvs1_data[48] ? 6'h03 : (io_pipe_0_bits_rvs1_data[47] ? 6'h04 : (io_pipe_0_bits_rvs1_data[46] ? 6'h05 : (io_pipe_0_bits_rvs1_data[45] ? 6'h06 : (io_pipe_0_bits_rvs1_data[44] ? 6'h07 : (io_pipe_0_bits_rvs1_data[43] ? 6'h08 : (io_pipe_0_bits_rvs1_data[42] ? 6'h09 : (io_pipe_0_bits_rvs1_data[41] ? 6'h0a : (io_pipe_0_bits_rvs1_data[40] ? 6'h0b : (io_pipe_0_bits_rvs1_data[39] ? 6'h0c : (io_pipe_0_bits_rvs1_data[38] ? 6'h0d : (io_pipe_0_bits_rvs1_data[37] ? 6'h0e : (io_pipe_0_bits_rvs1_data[36] ? 6'h0f : (io_pipe_0_bits_rvs1_data[35] ? 6'h10 : (io_pipe_0_bits_rvs1_data[34] ? 6'h11 : (io_pipe_0_bits_rvs1_data[33] ? 6'h12 : (io_pipe_0_bits_rvs1_data[32] ? 6'h13 : (io_pipe_0_bits_rvs1_data[31] ? 6'h14 : (io_pipe_0_bits_rvs1_data[30] ? 6'h15 : (io_pipe_0_bits_rvs1_data[29] ? 6'h16 : (io_pipe_0_bits_rvs1_data[28] ? 6'h17 : (io_pipe_0_bits_rvs1_data[27] ? 6'h18 : (io_pipe_0_bits_rvs1_data[26] ? 6'h19 : (io_pipe_0_bits_rvs1_data[25] ? 6'h1a : (io_pipe_0_bits_rvs1_data[24] ? 6'h1b : (io_pipe_0_bits_rvs1_data[23] ? 6'h1c : (io_pipe_0_bits_rvs1_data[22] ? 6'h1d : (io_pipe_0_bits_rvs1_data[21] ? 6'h1e : (io_pipe_0_bits_rvs1_data[20] ? 6'h1f : (io_pipe_0_bits_rvs1_data[19] ? 6'h20 : (io_pipe_0_bits_rvs1_data[18] ? 6'h21 : (io_pipe_0_bits_rvs1_data[17] ? 6'h22 : (io_pipe_0_bits_rvs1_data[16] ? 6'h23 : (io_pipe_0_bits_rvs1_data[15] ? 6'h24 : (io_pipe_0_bits_rvs1_data[14] ? 6'h25 : (io_pipe_0_bits_rvs1_data[13] ? 6'h26 : (io_pipe_0_bits_rvs1_data[12] ? 6'h27 : (io_pipe_0_bits_rvs1_data[11] ? 6'h28 : (io_pipe_0_bits_rvs1_data[10] ? 6'h29 : (io_pipe_0_bits_rvs1_data[9] ? 6'h2a : (io_pipe_0_bits_rvs1_data[8] ? 6'h2b : (io_pipe_0_bits_rvs1_data[7] ? 6'h2c : (io_pipe_0_bits_rvs1_data[6] ? 6'h2d : (io_pipe_0_bits_rvs1_data[5] ? 6'h2e : (io_pipe_0_bits_rvs1_data[4] ? 6'h2f : (io_pipe_0_bits_rvs1_data[3] ? 6'h30 : (io_pipe_0_bits_rvs1_data[2] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs1_data[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _s1_recs_rawIn_adjustedExp_T_129 = (s1_recs_rawIn_isZeroExpIn_25 ? {6'h3f, ~s1_recs_rawIn_normDist_25} : {1'h0, io_pipe_0_bits_rvs1_data[62:52]}) + {10'h100, (s1_recs_rawIn_isZeroExpIn_25 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_226 = (s1_recs_rawIn_isZeroExpIn_25 & ~(|io_pipe_0_bits_rvs1_data[51:0]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_129[11:9]);
	wire s1_recs_rawIn_isZeroExpIn_26 = io_pipe_0_bits_rvs2_data[126:116] == 11'h000;
	wire [5:0] s1_recs_rawIn_normDist_26 = (io_pipe_0_bits_rvs2_data[115] ? 6'h00 : (io_pipe_0_bits_rvs2_data[114] ? 6'h01 : (io_pipe_0_bits_rvs2_data[113] ? 6'h02 : (io_pipe_0_bits_rvs2_data[112] ? 6'h03 : (io_pipe_0_bits_rvs2_data[111] ? 6'h04 : (io_pipe_0_bits_rvs2_data[110] ? 6'h05 : (io_pipe_0_bits_rvs2_data[109] ? 6'h06 : (io_pipe_0_bits_rvs2_data[108] ? 6'h07 : (io_pipe_0_bits_rvs2_data[107] ? 6'h08 : (io_pipe_0_bits_rvs2_data[106] ? 6'h09 : (io_pipe_0_bits_rvs2_data[105] ? 6'h0a : (io_pipe_0_bits_rvs2_data[104] ? 6'h0b : (io_pipe_0_bits_rvs2_data[103] ? 6'h0c : (io_pipe_0_bits_rvs2_data[102] ? 6'h0d : (io_pipe_0_bits_rvs2_data[101] ? 6'h0e : (io_pipe_0_bits_rvs2_data[100] ? 6'h0f : (io_pipe_0_bits_rvs2_data[99] ? 6'h10 : (io_pipe_0_bits_rvs2_data[98] ? 6'h11 : (io_pipe_0_bits_rvs2_data[97] ? 6'h12 : (io_pipe_0_bits_rvs2_data[96] ? 6'h13 : (io_pipe_0_bits_rvs2_data[95] ? 6'h14 : (io_pipe_0_bits_rvs2_data[94] ? 6'h15 : (io_pipe_0_bits_rvs2_data[93] ? 6'h16 : (io_pipe_0_bits_rvs2_data[92] ? 6'h17 : (io_pipe_0_bits_rvs2_data[91] ? 6'h18 : (io_pipe_0_bits_rvs2_data[90] ? 6'h19 : (io_pipe_0_bits_rvs2_data[89] ? 6'h1a : (io_pipe_0_bits_rvs2_data[88] ? 6'h1b : (io_pipe_0_bits_rvs2_data[87] ? 6'h1c : (io_pipe_0_bits_rvs2_data[86] ? 6'h1d : (io_pipe_0_bits_rvs2_data[85] ? 6'h1e : (io_pipe_0_bits_rvs2_data[84] ? 6'h1f : (io_pipe_0_bits_rvs2_data[83] ? 6'h20 : (io_pipe_0_bits_rvs2_data[82] ? 6'h21 : (io_pipe_0_bits_rvs2_data[81] ? 6'h22 : (io_pipe_0_bits_rvs2_data[80] ? 6'h23 : (io_pipe_0_bits_rvs2_data[79] ? 6'h24 : (io_pipe_0_bits_rvs2_data[78] ? 6'h25 : (io_pipe_0_bits_rvs2_data[77] ? 6'h26 : (io_pipe_0_bits_rvs2_data[76] ? 6'h27 : (io_pipe_0_bits_rvs2_data[75] ? 6'h28 : (io_pipe_0_bits_rvs2_data[74] ? 6'h29 : (io_pipe_0_bits_rvs2_data[73] ? 6'h2a : (io_pipe_0_bits_rvs2_data[72] ? 6'h2b : (io_pipe_0_bits_rvs2_data[71] ? 6'h2c : (io_pipe_0_bits_rvs2_data[70] ? 6'h2d : (io_pipe_0_bits_rvs2_data[69] ? 6'h2e : (io_pipe_0_bits_rvs2_data[68] ? 6'h2f : (io_pipe_0_bits_rvs2_data[67] ? 6'h30 : (io_pipe_0_bits_rvs2_data[66] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs2_data[65]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _s1_recs_rawIn_adjustedExp_T_134 = (s1_recs_rawIn_isZeroExpIn_26 ? {6'h3f, ~s1_recs_rawIn_normDist_26} : {1'h0, io_pipe_0_bits_rvs2_data[126:116]}) + {10'h100, (s1_recs_rawIn_isZeroExpIn_26 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_235 = (s1_recs_rawIn_isZeroExpIn_26 & ~(|io_pipe_0_bits_rvs2_data[115:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_134[11:9]);
	wire s1_recs_rawIn_isZeroExpIn_27 = io_pipe_0_bits_rvs1_data[126:116] == 11'h000;
	wire [5:0] s1_recs_rawIn_normDist_27 = (io_pipe_0_bits_rvs1_data[115] ? 6'h00 : (io_pipe_0_bits_rvs1_data[114] ? 6'h01 : (io_pipe_0_bits_rvs1_data[113] ? 6'h02 : (io_pipe_0_bits_rvs1_data[112] ? 6'h03 : (io_pipe_0_bits_rvs1_data[111] ? 6'h04 : (io_pipe_0_bits_rvs1_data[110] ? 6'h05 : (io_pipe_0_bits_rvs1_data[109] ? 6'h06 : (io_pipe_0_bits_rvs1_data[108] ? 6'h07 : (io_pipe_0_bits_rvs1_data[107] ? 6'h08 : (io_pipe_0_bits_rvs1_data[106] ? 6'h09 : (io_pipe_0_bits_rvs1_data[105] ? 6'h0a : (io_pipe_0_bits_rvs1_data[104] ? 6'h0b : (io_pipe_0_bits_rvs1_data[103] ? 6'h0c : (io_pipe_0_bits_rvs1_data[102] ? 6'h0d : (io_pipe_0_bits_rvs1_data[101] ? 6'h0e : (io_pipe_0_bits_rvs1_data[100] ? 6'h0f : (io_pipe_0_bits_rvs1_data[99] ? 6'h10 : (io_pipe_0_bits_rvs1_data[98] ? 6'h11 : (io_pipe_0_bits_rvs1_data[97] ? 6'h12 : (io_pipe_0_bits_rvs1_data[96] ? 6'h13 : (io_pipe_0_bits_rvs1_data[95] ? 6'h14 : (io_pipe_0_bits_rvs1_data[94] ? 6'h15 : (io_pipe_0_bits_rvs1_data[93] ? 6'h16 : (io_pipe_0_bits_rvs1_data[92] ? 6'h17 : (io_pipe_0_bits_rvs1_data[91] ? 6'h18 : (io_pipe_0_bits_rvs1_data[90] ? 6'h19 : (io_pipe_0_bits_rvs1_data[89] ? 6'h1a : (io_pipe_0_bits_rvs1_data[88] ? 6'h1b : (io_pipe_0_bits_rvs1_data[87] ? 6'h1c : (io_pipe_0_bits_rvs1_data[86] ? 6'h1d : (io_pipe_0_bits_rvs1_data[85] ? 6'h1e : (io_pipe_0_bits_rvs1_data[84] ? 6'h1f : (io_pipe_0_bits_rvs1_data[83] ? 6'h20 : (io_pipe_0_bits_rvs1_data[82] ? 6'h21 : (io_pipe_0_bits_rvs1_data[81] ? 6'h22 : (io_pipe_0_bits_rvs1_data[80] ? 6'h23 : (io_pipe_0_bits_rvs1_data[79] ? 6'h24 : (io_pipe_0_bits_rvs1_data[78] ? 6'h25 : (io_pipe_0_bits_rvs1_data[77] ? 6'h26 : (io_pipe_0_bits_rvs1_data[76] ? 6'h27 : (io_pipe_0_bits_rvs1_data[75] ? 6'h28 : (io_pipe_0_bits_rvs1_data[74] ? 6'h29 : (io_pipe_0_bits_rvs1_data[73] ? 6'h2a : (io_pipe_0_bits_rvs1_data[72] ? 6'h2b : (io_pipe_0_bits_rvs1_data[71] ? 6'h2c : (io_pipe_0_bits_rvs1_data[70] ? 6'h2d : (io_pipe_0_bits_rvs1_data[69] ? 6'h2e : (io_pipe_0_bits_rvs1_data[68] ? 6'h2f : (io_pipe_0_bits_rvs1_data[67] ? 6'h30 : (io_pipe_0_bits_rvs1_data[66] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs1_data[65]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _s1_recs_rawIn_adjustedExp_T_139 = (s1_recs_rawIn_isZeroExpIn_27 ? {6'h3f, ~s1_recs_rawIn_normDist_27} : {1'h0, io_pipe_0_bits_rvs1_data[126:116]}) + {10'h100, (s1_recs_rawIn_isZeroExpIn_27 ? 2'h2 : 2'h1)};
	wire [2:0] _s1_recs_T_244 = (s1_recs_rawIn_isZeroExpIn_27 & ~(|io_pipe_0_bits_rvs1_data[115:64]) ? 3'h0 : _s1_recs_rawIn_adjustedExp_T_139[11:9]);
	wire [24:0] _s1_recs_rawIn_subnormFract_T = {15'h0000, io_pipe_0_bits_rvs2_data[9:0]} << s1_recs_rawIn_normDist;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_2 = {15'h0000, io_pipe_0_bits_rvs1_data[9:0]} << s1_recs_rawIn_normDist_1;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_4 = {15'h0000, io_pipe_0_bits_rvs2_data[25:16]} << s1_recs_rawIn_normDist_2;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_6 = {15'h0000, io_pipe_0_bits_rvs1_data[25:16]} << s1_recs_rawIn_normDist_3;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_8 = {15'h0000, io_pipe_0_bits_rvs2_data[41:32]} << s1_recs_rawIn_normDist_4;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_10 = {15'h0000, io_pipe_0_bits_rvs1_data[41:32]} << s1_recs_rawIn_normDist_5;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_12 = {15'h0000, io_pipe_0_bits_rvs2_data[57:48]} << s1_recs_rawIn_normDist_6;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_14 = {15'h0000, io_pipe_0_bits_rvs1_data[57:48]} << s1_recs_rawIn_normDist_7;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_16 = {15'h0000, io_pipe_0_bits_rvs2_data[73:64]} << s1_recs_rawIn_normDist_8;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_18 = {15'h0000, io_pipe_0_bits_rvs1_data[73:64]} << s1_recs_rawIn_normDist_9;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_20 = {15'h0000, io_pipe_0_bits_rvs2_data[89:80]} << s1_recs_rawIn_normDist_10;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_22 = {15'h0000, io_pipe_0_bits_rvs1_data[89:80]} << s1_recs_rawIn_normDist_11;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_24 = {15'h0000, io_pipe_0_bits_rvs2_data[105:96]} << s1_recs_rawIn_normDist_12;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_26 = {15'h0000, io_pipe_0_bits_rvs1_data[105:96]} << s1_recs_rawIn_normDist_13;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_28 = {15'h0000, io_pipe_0_bits_rvs2_data[121:112]} << s1_recs_rawIn_normDist_14;
	wire [24:0] _s1_recs_rawIn_subnormFract_T_30 = {15'h0000, io_pipe_0_bits_rvs1_data[121:112]} << s1_recs_rawIn_normDist_15;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_32 = {31'h00000000, io_pipe_0_bits_rvs2_data[22:0]} << s1_recs_rawIn_normDist_16;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_34 = {31'h00000000, io_pipe_0_bits_rvs1_data[22:0]} << s1_recs_rawIn_normDist_17;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_36 = {31'h00000000, io_pipe_0_bits_rvs2_data[54:32]} << s1_recs_rawIn_normDist_18;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_38 = {31'h00000000, io_pipe_0_bits_rvs1_data[54:32]} << s1_recs_rawIn_normDist_19;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_40 = {31'h00000000, io_pipe_0_bits_rvs2_data[86:64]} << s1_recs_rawIn_normDist_20;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_42 = {31'h00000000, io_pipe_0_bits_rvs1_data[86:64]} << s1_recs_rawIn_normDist_21;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_44 = {31'h00000000, io_pipe_0_bits_rvs2_data[118:96]} << s1_recs_rawIn_normDist_22;
	wire [53:0] _s1_recs_rawIn_subnormFract_T_46 = {31'h00000000, io_pipe_0_bits_rvs1_data[118:96]} << s1_recs_rawIn_normDist_23;
	wire [114:0] _s1_recs_rawIn_subnormFract_T_48 = {63'h0000000000000000, io_pipe_0_bits_rvs2_data[51:0]} << s1_recs_rawIn_normDist_24;
	wire [114:0] _s1_recs_rawIn_subnormFract_T_50 = {63'h0000000000000000, io_pipe_0_bits_rvs1_data[51:0]} << s1_recs_rawIn_normDist_25;
	wire [114:0] _s1_recs_rawIn_subnormFract_T_52 = {63'h0000000000000000, io_pipe_0_bits_rvs2_data[115:64]} << s1_recs_rawIn_normDist_26;
	wire [114:0] _s1_recs_rawIn_subnormFract_T_54 = {63'h0000000000000000, io_pipe_0_bits_rvs1_data[115:64]} << s1_recs_rawIn_normDist_27;
	wire [3:0] _decode_orMatrixOutputs_T_10 = {&_decode_andMatrixOutputs_T_2, &_decode_andMatrixOutputs_T_3, &_decode_andMatrixOutputs_T_4, &_decode_andMatrixOutputs_T_5};
	wire _sgnj_h_bits_T_52 = io_pipe_1_bits_rvd_eew == 2'h1;
	wire [1:0] sgnj_h_bits = (io_pipe_1_bits_funct6[0] ? (_sgnj_h_bits_T_52 ? {~io_pipe_1_bits_rvs1_data[47], ~io_pipe_1_bits_rvs1_data[15]} : {io_pipe_1_bits_rvs2_data[47], io_pipe_1_bits_rvs2_data[15]}) : (io_pipe_1_bits_funct6[1] ? (_sgnj_h_bits_T_52 ? {io_pipe_1_bits_rvs1_data[47] ^ io_pipe_1_bits_rvs2_data[47], io_pipe_1_bits_rvs1_data[15] ^ io_pipe_1_bits_rvs2_data[15]} : {io_pipe_1_bits_rvs2_data[47], io_pipe_1_bits_rvs2_data[15]}) : (_sgnj_h_bits_T_52 ? {io_pipe_1_bits_rvs1_data[47], io_pipe_1_bits_rvs1_data[15]} : {io_pipe_1_bits_rvs2_data[47], io_pipe_1_bits_rvs2_data[15]})));
	wire [1:0] sgnj_h_bits_1 = (io_pipe_1_bits_funct6[0] ? (_sgnj_h_bits_T_52 ? {~io_pipe_1_bits_rvs1_data[111], ~io_pipe_1_bits_rvs1_data[79]} : {io_pipe_1_bits_rvs2_data[111], io_pipe_1_bits_rvs2_data[79]}) : (io_pipe_1_bits_funct6[1] ? (_sgnj_h_bits_T_52 ? {io_pipe_1_bits_rvs1_data[111] ^ io_pipe_1_bits_rvs2_data[111], io_pipe_1_bits_rvs1_data[79] ^ io_pipe_1_bits_rvs2_data[79]} : {io_pipe_1_bits_rvs2_data[111], io_pipe_1_bits_rvs2_data[79]}) : (_sgnj_h_bits_T_52 ? {io_pipe_1_bits_rvs1_data[111], io_pipe_1_bits_rvs1_data[79]} : {io_pipe_1_bits_rvs2_data[111], io_pipe_1_bits_rvs2_data[79]})));
	wire [127:0] out = (decode_invInputs[3] ? ((&io_pipe_1_bits_rvs1_eew ? {(&s1_recs_1_1_2[63:61] & (&s1_recs_1_2_2[63:61]) ? 64'h7ff8000000000000 : (&s1_recs_1_1_2[63:61] | ~((&s1_recs_1_2_2[63:61] | (~decode_invInputs[1] & _compare_modules_1_2_io_gt)) | (decode_invInputs[1] & _compare_modules_1_2_io_lt)) ? io_pipe_1_bits_rvs1_data[127:64] : io_pipe_1_bits_rvs2_data[127:64])), (&s1_recs_0_1_2[63:61] & (&s1_recs_0_2_2[63:61]) ? 64'h7ff8000000000000 : (&s1_recs_0_1_2[63:61] | ~((&s1_recs_0_2_2[63:61] | (~decode_invInputs[1] & _compare_modules_0_2_io_gt)) | (decode_invInputs[1] & _compare_modules_0_2_io_lt)) ? io_pipe_1_bits_rvs1_data[63:0] : io_pipe_1_bits_rvs2_data[63:0]))} : 128'h00000000000000000000000000000000) | (io_pipe_1_bits_rvs1_eew == 2'h2 ? {(&s1_recs_3_1_1[31:29] & (&s1_recs_3_2_1[31:29]) ? 32'h7fc00000 : (&s1_recs_3_1_1[31:29] | ~((&s1_recs_3_2_1[31:29] | (~decode_invInputs[1] & _compare_modules_3_1_io_gt)) | (decode_invInputs[1] & _compare_modules_3_1_io_lt)) ? io_pipe_1_bits_rvs1_data[127:96] : io_pipe_1_bits_rvs2_data[127:96])), (&s1_recs_2_1_1[31:29] & (&s1_recs_2_2_1[31:29]) ? 32'h7fc00000 : (&s1_recs_2_1_1[31:29] | ~((&s1_recs_2_2_1[31:29] | (~decode_invInputs[1] & _compare_modules_2_1_io_gt)) | (decode_invInputs[1] & _compare_modules_2_1_io_lt)) ? io_pipe_1_bits_rvs1_data[95:64] : io_pipe_1_bits_rvs2_data[95:64])), (&s1_recs_1_1_1[31:29] & (&s1_recs_1_2_1[31:29]) ? 32'h7fc00000 : (&s1_recs_1_1_1[31:29] | ~((&s1_recs_1_2_1[31:29] | (~decode_invInputs[1] & _compare_modules_1_1_io_gt)) | (decode_invInputs[1] & _compare_modules_1_1_io_lt)) ? io_pipe_1_bits_rvs1_data[63:32] : io_pipe_1_bits_rvs2_data[63:32])), (&s1_recs_0_1_1[31:29] & (&s1_recs_0_2_1[31:29]) ? 32'h7fc00000 : (&s1_recs_0_1_1[31:29] | ~((&s1_recs_0_2_1[31:29] | (~decode_invInputs[1] & _compare_modules_0_1_io_gt)) | (decode_invInputs[1] & _compare_modules_0_1_io_lt)) ? io_pipe_1_bits_rvs1_data[31:0] : io_pipe_1_bits_rvs2_data[31:0]))} : 128'h00000000000000000000000000000000)) | (io_pipe_1_bits_rvs1_eew == 2'h1 ? {(&s1_recs_7_1[15:13] & (&s1_recs_7_2[15:13]) ? 16'h7e00 : (&s1_recs_7_1[15:13] | ~((&s1_recs_7_2[15:13] | (~decode_invInputs[1] & _compare_modules_7_io_gt)) | (decode_invInputs[1] & _compare_modules_7_io_lt)) ? io_pipe_1_bits_rvs1_data[127:112] : io_pipe_1_bits_rvs2_data[127:112])), (&s1_recs_6_1[15:13] & (&s1_recs_6_2[15:13]) ? 16'h7e00 : (&s1_recs_6_1[15:13] | ~((&s1_recs_6_2[15:13] | (~decode_invInputs[1] & _compare_modules_6_io_gt)) | (decode_invInputs[1] & _compare_modules_6_io_lt)) ? io_pipe_1_bits_rvs1_data[111:96] : io_pipe_1_bits_rvs2_data[111:96])), (&s1_recs_5_1[15:13] & (&s1_recs_5_2[15:13]) ? 16'h7e00 : (&s1_recs_5_1[15:13] | ~((&s1_recs_5_2[15:13] | (~decode_invInputs[1] & _compare_modules_5_io_gt)) | (decode_invInputs[1] & _compare_modules_5_io_lt)) ? io_pipe_1_bits_rvs1_data[95:80] : io_pipe_1_bits_rvs2_data[95:80])), (&s1_recs_4_1[15:13] & (&s1_recs_4_2[15:13]) ? 16'h7e00 : (&s1_recs_4_1[15:13] | ~((&s1_recs_4_2[15:13] | (~decode_invInputs[1] & _compare_modules_4_io_gt)) | (decode_invInputs[1] & _compare_modules_4_io_lt)) ? io_pipe_1_bits_rvs1_data[79:64] : io_pipe_1_bits_rvs2_data[79:64])), (&s1_recs_3_1[15:13] & (&s1_recs_3_2[15:13]) ? 16'h7e00 : (&s1_recs_3_1[15:13] | ~((&s1_recs_3_2[15:13] | (~decode_invInputs[1] & _compare_modules_3_io_gt)) | (decode_invInputs[1] & _compare_modules_3_io_lt)) ? io_pipe_1_bits_rvs1_data[63:48] : io_pipe_1_bits_rvs2_data[63:48])), (&s1_recs_2_1[15:13] & (&s1_recs_2_2[15:13]) ? 16'h7e00 : (&s1_recs_2_1[15:13] | ~((&s1_recs_2_2[15:13] | (~decode_invInputs[1] & _compare_modules_2_io_gt)) | (decode_invInputs[1] & _compare_modules_2_io_lt)) ? io_pipe_1_bits_rvs1_data[47:32] : io_pipe_1_bits_rvs2_data[47:32])), (&s1_recs_1_1[15:13] & (&s1_recs_1_2[15:13]) ? 16'h7e00 : (&s1_recs_1_1[15:13] | ~((&s1_recs_1_2[15:13] | (~decode_invInputs[1] & _compare_modules_1_io_gt)) | (decode_invInputs[1] & _compare_modules_1_io_lt)) ? io_pipe_1_bits_rvs1_data[31:16] : io_pipe_1_bits_rvs2_data[31:16])), (&s1_recs_0_1[15:13] & (&s1_recs_0_2[15:13]) ? 16'h7e00 : (&s1_recs_0_1[15:13] | ~((&s1_recs_0_2[15:13] | (~decode_invInputs[1] & _compare_modules_0_io_gt)) | (decode_invInputs[1] & _compare_modules_0_io_lt)) ? io_pipe_1_bits_rvs1_data[15:0] : io_pipe_1_bits_rvs2_data[15:0]))} : 128'h00000000000000000000000000000000) : (|_decode_orMatrixOutputs_T_10 ? {2 {{2 {{2 {((_sgnj_h_bits_T_52 ? {comparisons_7, comparisons_6, comparisons_5, comparisons_4, comparisons_3, comparisons_2, comparisons_1, comparisons_0, comparisons_7, comparisons_6, comparisons_5, comparisons_4, comparisons_3, comparisons_2, comparisons_1, comparisons_0} : 16'h0000) | (io_pipe_1_bits_rvd_eew == 2'h2 ? {comparisons_3_1, comparisons_2_1, comparisons_1_1, comparisons_0_1, comparisons_3_1, comparisons_2_1, comparisons_1_1, comparisons_0_1, comparisons_3_1, comparisons_2_1, comparisons_1_1, comparisons_0_1, comparisons_3_1, comparisons_2_1, comparisons_1_1, comparisons_0_1} : 16'h0000)) | (&io_pipe_1_bits_rvd_eew ? {comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2, comparisons_1_2, comparisons_0_2} : 16'h0000)}}}}}} : {(io_pipe_1_bits_funct6[0] ? ~io_pipe_1_bits_rvs1_data[127] : (io_pipe_1_bits_funct6[1] ? io_pipe_1_bits_rvs1_data[127] ^ io_pipe_1_bits_rvs2_data[127] : io_pipe_1_bits_rvs1_data[127])), io_pipe_1_bits_rvs2_data[126:112], sgnj_h_bits_1[1], io_pipe_1_bits_rvs2_data[110:96], (io_pipe_1_bits_funct6[0] ? (io_pipe_1_bits_rvd_eew != 2'h3 ? ~io_pipe_1_bits_rvs1_data[95] : io_pipe_1_bits_rvs2_data[95]) : (io_pipe_1_bits_funct6[1] ? ((io_pipe_1_bits_rvd_eew != 2'h3) & io_pipe_1_bits_rvs1_data[95]) ^ io_pipe_1_bits_rvs2_data[95] : (io_pipe_1_bits_rvd_eew != 2'h3 ? io_pipe_1_bits_rvs1_data[95] : io_pipe_1_bits_rvs2_data[95]))), io_pipe_1_bits_rvs2_data[94:80], sgnj_h_bits_1[0], io_pipe_1_bits_rvs2_data[78:64], (io_pipe_1_bits_funct6[0] ? ~io_pipe_1_bits_rvs1_data[63] : (io_pipe_1_bits_funct6[1] ? io_pipe_1_bits_rvs1_data[63] ^ io_pipe_1_bits_rvs2_data[63] : io_pipe_1_bits_rvs1_data[63])), io_pipe_1_bits_rvs2_data[62:48], sgnj_h_bits[1], io_pipe_1_bits_rvs2_data[46:32], (io_pipe_1_bits_funct6[0] ? (io_pipe_1_bits_rvd_eew != 2'h3 ? ~io_pipe_1_bits_rvs1_data[31] : io_pipe_1_bits_rvs2_data[31]) : (io_pipe_1_bits_funct6[1] ? ((io_pipe_1_bits_rvd_eew != 2'h3) & io_pipe_1_bits_rvs1_data[31]) ^ io_pipe_1_bits_rvs2_data[31] : (io_pipe_1_bits_rvd_eew != 2'h3 ? io_pipe_1_bits_rvs1_data[31] : io_pipe_1_bits_rvs2_data[31]))), io_pipe_1_bits_rvs2_data[30:16], sgnj_h_bits[0], io_pipe_1_bits_rvs2_data[14:0]}));
	always @(posedge clock) begin
		if (io_pipe_0_valid) begin
			s1_recs_0_1 <= {io_pipe_0_bits_rvs2_data[15], _s1_recs_T_1[2:1], _s1_recs_T_1[0] | (&_s1_recs_rawIn_adjustedExp_T_4[5:4] & |io_pipe_0_bits_rvs2_data[9:0]), _s1_recs_rawIn_adjustedExp_T_4[2:0], (s1_recs_rawIn_isZeroExpIn ? {_s1_recs_rawIn_subnormFract_T[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[9:0])};
			s1_recs_0_2 <= {io_pipe_0_bits_rvs1_data[15], _s1_recs_T_10[2:1], _s1_recs_T_10[0] | (&_s1_recs_rawIn_adjustedExp_T_9[5:4] & |io_pipe_0_bits_rvs1_data[9:0]), _s1_recs_rawIn_adjustedExp_T_9[2:0], (s1_recs_rawIn_isZeroExpIn_1 ? {_s1_recs_rawIn_subnormFract_T_2[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[9:0])};
			s1_recs_1_1 <= {io_pipe_0_bits_rvs2_data[31], _s1_recs_T_19[2:1], _s1_recs_T_19[0] | (&_s1_recs_rawIn_adjustedExp_T_14[5:4] & |io_pipe_0_bits_rvs2_data[25:16]), _s1_recs_rawIn_adjustedExp_T_14[2:0], (s1_recs_rawIn_isZeroExpIn_2 ? {_s1_recs_rawIn_subnormFract_T_4[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[25:16])};
			s1_recs_1_2 <= {io_pipe_0_bits_rvs1_data[31], _s1_recs_T_28[2:1], _s1_recs_T_28[0] | (&_s1_recs_rawIn_adjustedExp_T_19[5:4] & |io_pipe_0_bits_rvs1_data[25:16]), _s1_recs_rawIn_adjustedExp_T_19[2:0], (s1_recs_rawIn_isZeroExpIn_3 ? {_s1_recs_rawIn_subnormFract_T_6[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[25:16])};
			s1_recs_2_1 <= {io_pipe_0_bits_rvs2_data[47], _s1_recs_T_37[2:1], _s1_recs_T_37[0] | (&_s1_recs_rawIn_adjustedExp_T_24[5:4] & |io_pipe_0_bits_rvs2_data[41:32]), _s1_recs_rawIn_adjustedExp_T_24[2:0], (s1_recs_rawIn_isZeroExpIn_4 ? {_s1_recs_rawIn_subnormFract_T_8[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[41:32])};
			s1_recs_2_2 <= {io_pipe_0_bits_rvs1_data[47], _s1_recs_T_46[2:1], _s1_recs_T_46[0] | (&_s1_recs_rawIn_adjustedExp_T_29[5:4] & |io_pipe_0_bits_rvs1_data[41:32]), _s1_recs_rawIn_adjustedExp_T_29[2:0], (s1_recs_rawIn_isZeroExpIn_5 ? {_s1_recs_rawIn_subnormFract_T_10[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[41:32])};
			s1_recs_3_1 <= {io_pipe_0_bits_rvs2_data[63], _s1_recs_T_55[2:1], _s1_recs_T_55[0] | (&_s1_recs_rawIn_adjustedExp_T_34[5:4] & |io_pipe_0_bits_rvs2_data[57:48]), _s1_recs_rawIn_adjustedExp_T_34[2:0], (s1_recs_rawIn_isZeroExpIn_6 ? {_s1_recs_rawIn_subnormFract_T_12[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[57:48])};
			s1_recs_3_2 <= {io_pipe_0_bits_rvs1_data[63], _s1_recs_T_64[2:1], _s1_recs_T_64[0] | (&_s1_recs_rawIn_adjustedExp_T_39[5:4] & |io_pipe_0_bits_rvs1_data[57:48]), _s1_recs_rawIn_adjustedExp_T_39[2:0], (s1_recs_rawIn_isZeroExpIn_7 ? {_s1_recs_rawIn_subnormFract_T_14[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[57:48])};
			s1_recs_4_1 <= {io_pipe_0_bits_rvs2_data[79], _s1_recs_T_73[2:1], _s1_recs_T_73[0] | (&_s1_recs_rawIn_adjustedExp_T_44[5:4] & |io_pipe_0_bits_rvs2_data[73:64]), _s1_recs_rawIn_adjustedExp_T_44[2:0], (s1_recs_rawIn_isZeroExpIn_8 ? {_s1_recs_rawIn_subnormFract_T_16[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[73:64])};
			s1_recs_4_2 <= {io_pipe_0_bits_rvs1_data[79], _s1_recs_T_82[2:1], _s1_recs_T_82[0] | (&_s1_recs_rawIn_adjustedExp_T_49[5:4] & |io_pipe_0_bits_rvs1_data[73:64]), _s1_recs_rawIn_adjustedExp_T_49[2:0], (s1_recs_rawIn_isZeroExpIn_9 ? {_s1_recs_rawIn_subnormFract_T_18[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[73:64])};
			s1_recs_5_1 <= {io_pipe_0_bits_rvs2_data[95], _s1_recs_T_91[2:1], _s1_recs_T_91[0] | (&_s1_recs_rawIn_adjustedExp_T_54[5:4] & |io_pipe_0_bits_rvs2_data[89:80]), _s1_recs_rawIn_adjustedExp_T_54[2:0], (s1_recs_rawIn_isZeroExpIn_10 ? {_s1_recs_rawIn_subnormFract_T_20[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[89:80])};
			s1_recs_5_2 <= {io_pipe_0_bits_rvs1_data[95], _s1_recs_T_100[2:1], _s1_recs_T_100[0] | (&_s1_recs_rawIn_adjustedExp_T_59[5:4] & |io_pipe_0_bits_rvs1_data[89:80]), _s1_recs_rawIn_adjustedExp_T_59[2:0], (s1_recs_rawIn_isZeroExpIn_11 ? {_s1_recs_rawIn_subnormFract_T_22[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[89:80])};
			s1_recs_6_1 <= {io_pipe_0_bits_rvs2_data[111], _s1_recs_T_109[2:1], _s1_recs_T_109[0] | (&_s1_recs_rawIn_adjustedExp_T_64[5:4] & |io_pipe_0_bits_rvs2_data[105:96]), _s1_recs_rawIn_adjustedExp_T_64[2:0], (s1_recs_rawIn_isZeroExpIn_12 ? {_s1_recs_rawIn_subnormFract_T_24[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[105:96])};
			s1_recs_6_2 <= {io_pipe_0_bits_rvs1_data[111], _s1_recs_T_118[2:1], _s1_recs_T_118[0] | (&_s1_recs_rawIn_adjustedExp_T_69[5:4] & |io_pipe_0_bits_rvs1_data[105:96]), _s1_recs_rawIn_adjustedExp_T_69[2:0], (s1_recs_rawIn_isZeroExpIn_13 ? {_s1_recs_rawIn_subnormFract_T_26[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[105:96])};
			s1_recs_7_1 <= {io_pipe_0_bits_rvs2_data[127], _s1_recs_T_127[2:1], _s1_recs_T_127[0] | (&_s1_recs_rawIn_adjustedExp_T_74[5:4] & |io_pipe_0_bits_rvs2_data[121:112]), _s1_recs_rawIn_adjustedExp_T_74[2:0], (s1_recs_rawIn_isZeroExpIn_14 ? {_s1_recs_rawIn_subnormFract_T_28[8:0], 1'h0} : io_pipe_0_bits_rvs2_data[121:112])};
			s1_recs_7_2 <= {io_pipe_0_bits_rvs1_data[127], _s1_recs_T_136[2:1], _s1_recs_T_136[0] | (&_s1_recs_rawIn_adjustedExp_T_79[5:4] & |io_pipe_0_bits_rvs1_data[121:112]), _s1_recs_rawIn_adjustedExp_T_79[2:0], (s1_recs_rawIn_isZeroExpIn_15 ? {_s1_recs_rawIn_subnormFract_T_30[8:0], 1'h0} : io_pipe_0_bits_rvs1_data[121:112])};
			s1_recs_0_1_1 <= {io_pipe_0_bits_rvs2_data[31], _s1_recs_T_145[2:1], _s1_recs_T_145[0] | (&_s1_recs_rawIn_adjustedExp_T_84[8:7] & |io_pipe_0_bits_rvs2_data[22:0]), _s1_recs_rawIn_adjustedExp_T_84[5:0], (s1_recs_rawIn_isZeroExpIn_16 ? {_s1_recs_rawIn_subnormFract_T_32[21:0], 1'h0} : io_pipe_0_bits_rvs2_data[22:0])};
			s1_recs_0_2_1 <= {io_pipe_0_bits_rvs1_data[31], _s1_recs_T_154[2:1], _s1_recs_T_154[0] | (&_s1_recs_rawIn_adjustedExp_T_89[8:7] & |io_pipe_0_bits_rvs1_data[22:0]), _s1_recs_rawIn_adjustedExp_T_89[5:0], (s1_recs_rawIn_isZeroExpIn_17 ? {_s1_recs_rawIn_subnormFract_T_34[21:0], 1'h0} : io_pipe_0_bits_rvs1_data[22:0])};
			s1_recs_1_1_1 <= {io_pipe_0_bits_rvs2_data[63], _s1_recs_T_163[2:1], _s1_recs_T_163[0] | (&_s1_recs_rawIn_adjustedExp_T_94[8:7] & |io_pipe_0_bits_rvs2_data[54:32]), _s1_recs_rawIn_adjustedExp_T_94[5:0], (s1_recs_rawIn_isZeroExpIn_18 ? {_s1_recs_rawIn_subnormFract_T_36[21:0], 1'h0} : io_pipe_0_bits_rvs2_data[54:32])};
			s1_recs_1_2_1 <= {io_pipe_0_bits_rvs1_data[63], _s1_recs_T_172[2:1], _s1_recs_T_172[0] | (&_s1_recs_rawIn_adjustedExp_T_99[8:7] & |io_pipe_0_bits_rvs1_data[54:32]), _s1_recs_rawIn_adjustedExp_T_99[5:0], (s1_recs_rawIn_isZeroExpIn_19 ? {_s1_recs_rawIn_subnormFract_T_38[21:0], 1'h0} : io_pipe_0_bits_rvs1_data[54:32])};
			s1_recs_2_1_1 <= {io_pipe_0_bits_rvs2_data[95], _s1_recs_T_181[2:1], _s1_recs_T_181[0] | (&_s1_recs_rawIn_adjustedExp_T_104[8:7] & |io_pipe_0_bits_rvs2_data[86:64]), _s1_recs_rawIn_adjustedExp_T_104[5:0], (s1_recs_rawIn_isZeroExpIn_20 ? {_s1_recs_rawIn_subnormFract_T_40[21:0], 1'h0} : io_pipe_0_bits_rvs2_data[86:64])};
			s1_recs_2_2_1 <= {io_pipe_0_bits_rvs1_data[95], _s1_recs_T_190[2:1], _s1_recs_T_190[0] | (&_s1_recs_rawIn_adjustedExp_T_109[8:7] & |io_pipe_0_bits_rvs1_data[86:64]), _s1_recs_rawIn_adjustedExp_T_109[5:0], (s1_recs_rawIn_isZeroExpIn_21 ? {_s1_recs_rawIn_subnormFract_T_42[21:0], 1'h0} : io_pipe_0_bits_rvs1_data[86:64])};
			s1_recs_3_1_1 <= {io_pipe_0_bits_rvs2_data[127], _s1_recs_T_199[2:1], _s1_recs_T_199[0] | (&_s1_recs_rawIn_adjustedExp_T_114[8:7] & |io_pipe_0_bits_rvs2_data[118:96]), _s1_recs_rawIn_adjustedExp_T_114[5:0], (s1_recs_rawIn_isZeroExpIn_22 ? {_s1_recs_rawIn_subnormFract_T_44[21:0], 1'h0} : io_pipe_0_bits_rvs2_data[118:96])};
			s1_recs_3_2_1 <= {io_pipe_0_bits_rvs1_data[127], _s1_recs_T_208[2:1], _s1_recs_T_208[0] | (&_s1_recs_rawIn_adjustedExp_T_119[8:7] & |io_pipe_0_bits_rvs1_data[118:96]), _s1_recs_rawIn_adjustedExp_T_119[5:0], (s1_recs_rawIn_isZeroExpIn_23 ? {_s1_recs_rawIn_subnormFract_T_46[21:0], 1'h0} : io_pipe_0_bits_rvs1_data[118:96])};
			s1_recs_0_1_2 <= {io_pipe_0_bits_rvs2_data[63], _s1_recs_T_217[2:1], _s1_recs_T_217[0] | (&_s1_recs_rawIn_adjustedExp_T_124[11:10] & |io_pipe_0_bits_rvs2_data[51:0]), _s1_recs_rawIn_adjustedExp_T_124[8:0], (s1_recs_rawIn_isZeroExpIn_24 ? {_s1_recs_rawIn_subnormFract_T_48[50:0], 1'h0} : io_pipe_0_bits_rvs2_data[51:0])};
			s1_recs_0_2_2 <= {io_pipe_0_bits_rvs1_data[63], _s1_recs_T_226[2:1], _s1_recs_T_226[0] | (&_s1_recs_rawIn_adjustedExp_T_129[11:10] & |io_pipe_0_bits_rvs1_data[51:0]), _s1_recs_rawIn_adjustedExp_T_129[8:0], (s1_recs_rawIn_isZeroExpIn_25 ? {_s1_recs_rawIn_subnormFract_T_50[50:0], 1'h0} : io_pipe_0_bits_rvs1_data[51:0])};
			s1_recs_1_1_2 <= {io_pipe_0_bits_rvs2_data[127], _s1_recs_T_235[2:1], _s1_recs_T_235[0] | (&_s1_recs_rawIn_adjustedExp_T_134[11:10] & |io_pipe_0_bits_rvs2_data[115:64]), _s1_recs_rawIn_adjustedExp_T_134[8:0], (s1_recs_rawIn_isZeroExpIn_26 ? {_s1_recs_rawIn_subnormFract_T_52[50:0], 1'h0} : io_pipe_0_bits_rvs2_data[115:64])};
			s1_recs_1_2_2 <= {io_pipe_0_bits_rvs1_data[127], _s1_recs_T_244[2:1], _s1_recs_T_244[0] | (&_s1_recs_rawIn_adjustedExp_T_139[11:10] & |io_pipe_0_bits_rvs1_data[115:64]), _s1_recs_rawIn_adjustedExp_T_139[8:0], (s1_recs_rawIn_isZeroExpIn_27 ? {_s1_recs_rawIn_subnormFract_T_54[50:0], 1'h0} : io_pipe_0_bits_rvs1_data[115:64])};
		end
		if (io_pipe_1_valid) begin
			s2_writes_as_mask <= |_decode_orMatrixOutputs_T_10;
			s2_exceptions_0 <= ((((((_compare_modules_0_io_exceptionFlags | _compare_modules_1_io_exceptionFlags) | _compare_modules_2_io_exceptionFlags) | _compare_modules_3_io_exceptionFlags) | _compare_modules_4_io_exceptionFlags) | _compare_modules_5_io_exceptionFlags) | _compare_modules_6_io_exceptionFlags) | _compare_modules_7_io_exceptionFlags;
			s2_exceptions_1 <= ((_compare_modules_0_1_io_exceptionFlags | _compare_modules_1_1_io_exceptionFlags) | _compare_modules_2_1_io_exceptionFlags) | _compare_modules_3_1_io_exceptionFlags;
			io_write_bits_data_r <= out;
		end
	end
	CompareRecFN_128 compare_modules_0(
		.io_a(s1_recs_0_1),
		.io_b(s1_recs_0_2),
		.io_lt(_compare_modules_0_io_lt),
		.io_eq(_compare_modules_0_io_eq),
		.io_gt(_compare_modules_0_io_gt),
		.io_exceptionFlags(_compare_modules_0_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_1(
		.io_a(s1_recs_1_1),
		.io_b(s1_recs_1_2),
		.io_lt(_compare_modules_1_io_lt),
		.io_eq(_compare_modules_1_io_eq),
		.io_gt(_compare_modules_1_io_gt),
		.io_exceptionFlags(_compare_modules_1_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_2(
		.io_a(s1_recs_2_1),
		.io_b(s1_recs_2_2),
		.io_lt(_compare_modules_2_io_lt),
		.io_eq(_compare_modules_2_io_eq),
		.io_gt(_compare_modules_2_io_gt),
		.io_exceptionFlags(_compare_modules_2_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_3(
		.io_a(s1_recs_3_1),
		.io_b(s1_recs_3_2),
		.io_lt(_compare_modules_3_io_lt),
		.io_eq(_compare_modules_3_io_eq),
		.io_gt(_compare_modules_3_io_gt),
		.io_exceptionFlags(_compare_modules_3_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_4(
		.io_a(s1_recs_4_1),
		.io_b(s1_recs_4_2),
		.io_lt(_compare_modules_4_io_lt),
		.io_eq(_compare_modules_4_io_eq),
		.io_gt(_compare_modules_4_io_gt),
		.io_exceptionFlags(_compare_modules_4_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_5(
		.io_a(s1_recs_5_1),
		.io_b(s1_recs_5_2),
		.io_lt(_compare_modules_5_io_lt),
		.io_eq(_compare_modules_5_io_eq),
		.io_gt(_compare_modules_5_io_gt),
		.io_exceptionFlags(_compare_modules_5_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_6(
		.io_a(s1_recs_6_1),
		.io_b(s1_recs_6_2),
		.io_lt(_compare_modules_6_io_lt),
		.io_eq(_compare_modules_6_io_eq),
		.io_gt(_compare_modules_6_io_gt),
		.io_exceptionFlags(_compare_modules_6_io_exceptionFlags)
	);
	CompareRecFN_128 compare_modules_7(
		.io_a(s1_recs_7_1),
		.io_b(s1_recs_7_2),
		.io_lt(_compare_modules_7_io_lt),
		.io_eq(_compare_modules_7_io_eq),
		.io_gt(_compare_modules_7_io_gt),
		.io_exceptionFlags(_compare_modules_7_io_exceptionFlags)
	);
	CompareRecFN_136 compare_modules_0_1(
		.io_a(s1_recs_0_1_1),
		.io_b(s1_recs_0_2_1),
		.io_lt(_compare_modules_0_1_io_lt),
		.io_eq(_compare_modules_0_1_io_eq),
		.io_gt(_compare_modules_0_1_io_gt),
		.io_exceptionFlags(_compare_modules_0_1_io_exceptionFlags)
	);
	CompareRecFN_136 compare_modules_1_1(
		.io_a(s1_recs_1_1_1),
		.io_b(s1_recs_1_2_1),
		.io_lt(_compare_modules_1_1_io_lt),
		.io_eq(_compare_modules_1_1_io_eq),
		.io_gt(_compare_modules_1_1_io_gt),
		.io_exceptionFlags(_compare_modules_1_1_io_exceptionFlags)
	);
	CompareRecFN_136 compare_modules_2_1(
		.io_a(s1_recs_2_1_1),
		.io_b(s1_recs_2_2_1),
		.io_lt(_compare_modules_2_1_io_lt),
		.io_eq(_compare_modules_2_1_io_eq),
		.io_gt(_compare_modules_2_1_io_gt),
		.io_exceptionFlags(_compare_modules_2_1_io_exceptionFlags)
	);
	CompareRecFN_136 compare_modules_3_1(
		.io_a(s1_recs_3_1_1),
		.io_b(s1_recs_3_2_1),
		.io_lt(_compare_modules_3_1_io_lt),
		.io_eq(_compare_modules_3_1_io_eq),
		.io_gt(_compare_modules_3_1_io_gt),
		.io_exceptionFlags(_compare_modules_3_1_io_exceptionFlags)
	);
	CompareRecFN_140 compare_modules_0_2(
		.io_a(s1_recs_0_1_2),
		.io_b(s1_recs_0_2_2),
		.io_signaling(1'h1),
		.io_lt(_compare_modules_0_2_io_lt),
		.io_eq(_compare_modules_0_2_io_eq),
		.io_gt(_compare_modules_0_2_io_gt),
		.io_exceptionFlags()
	);
	CompareRecFN_140 compare_modules_1_2(
		.io_a(s1_recs_1_1_2),
		.io_b(s1_recs_1_2_2),
		.io_signaling(1'h1),
		.io_lt(_compare_modules_1_2_io_lt),
		.io_eq(_compare_modules_1_2_io_eq),
		.io_gt(_compare_modules_1_2_io_gt),
		.io_exceptionFlags()
	);
	assign io_set_fflags_valid = io_pipe_2_valid;
	assign io_set_fflags_bits = (&io_pipe_2_bits_rvd_eew ? s2_exceptions_1 : s2_exceptions_0);
	assign io_write_valid = io_pipe_2_valid;
	assign io_write_bits_eg = io_pipe_2_bits_wvd_eg;
	assign io_write_bits_data = io_write_bits_data_r;
	assign io_write_bits_mask = (s2_writes_as_mask ? _mask_write_mask_T_68[127:0] : {{8 {io_pipe_2_bits_wmask[15]}}, {8 {io_pipe_2_bits_wmask[14]}}, {8 {io_pipe_2_bits_wmask[13]}}, {8 {io_pipe_2_bits_wmask[12]}}, {8 {io_pipe_2_bits_wmask[11]}}, {8 {io_pipe_2_bits_wmask[10]}}, {8 {io_pipe_2_bits_wmask[9]}}, {8 {io_pipe_2_bits_wmask[8]}}, {8 {io_pipe_2_bits_wmask[7]}}, {8 {io_pipe_2_bits_wmask[6]}}, {8 {io_pipe_2_bits_wmask[5]}}, {8 {io_pipe_2_bits_wmask[4]}}, {8 {io_pipe_2_bits_wmask[3]}}, {8 {io_pipe_2_bits_wmask[2]}}, {8 {io_pipe_2_bits_wmask[1]}}, {8 {io_pipe_2_bits_wmask[0]}}});
endmodule
module FPConvBlock (
	clock,
	reset,
	io_valid,
	io_in,
	io_in_eew,
	io_widen,
	io_narrow,
	io_signed,
	io_frm,
	io_i2f,
	io_f2i,
	io_truncating,
	io_rto,
	io_out,
	io_exc_0,
	io_exc_1,
	io_exc_2,
	io_exc_3,
	io_exc_4,
	io_exc_5,
	io_exc_6,
	io_exc_7
);
	input clock;
	input reset;
	input io_valid;
	input [63:0] io_in;
	input [1:0] io_in_eew;
	input io_widen;
	input io_narrow;
	input io_signed;
	input [1:0] io_frm;
	input io_i2f;
	input io_f2i;
	input io_truncating;
	input io_rto;
	output wire [63:0] io_out;
	output wire [4:0] io_exc_0;
	output wire [4:0] io_exc_1;
	output wire [4:0] io_exc_2;
	output wire [4:0] io_exc_3;
	output wire [4:0] io_exc_4;
	output wire [4:0] io_exc_5;
	output wire [4:0] io_exc_6;
	output wire [4:0] io_exc_7;
	wire [32:0] _d2s_0_io_out;
	wire [4:0] _d2s_0_io_exceptionFlags;
	wire [16:0] _s2h_1_io_out;
	wire [4:0] _s2h_1_io_exceptionFlags;
	wire [16:0] _s2h_0_io_out;
	wire [4:0] _s2h_0_io_exceptionFlags;
	wire [64:0] _s2d_0_io_out;
	wire [4:0] _s2d_0_io_exceptionFlags;
	wire [32:0] _h2s_1_io_out;
	wire [4:0] _h2s_1_io_exceptionFlags;
	wire [32:0] _h2s_0_io_out;
	wire [4:0] _h2s_0_io_exceptionFlags;
	wire [16:0] _i2h_3_io_out;
	wire [4:0] _i2h_3_io_exceptionFlags;
	wire [16:0] _i2h_2_io_out;
	wire [4:0] _i2h_2_io_exceptionFlags;
	wire [16:0] _i2h_1_io_out;
	wire [4:0] _i2h_1_io_exceptionFlags;
	wire [16:0] _i2h_0_io_out;
	wire [4:0] _i2h_0_io_exceptionFlags;
	wire [32:0] _i2s_1_io_out;
	wire [4:0] _i2s_1_io_exceptionFlags;
	wire [32:0] _i2s_0_io_out;
	wire [4:0] _i2s_0_io_exceptionFlags;
	wire [64:0] _i2d_0_io_out;
	wire [4:0] _i2d_0_io_exceptionFlags;
	wire [15:0] _h2i_1_io_out;
	wire [2:0] _h2i_1_io_intExceptionFlags;
	wire [15:0] _h2i_0_io_out;
	wire [2:0] _h2i_0_io_intExceptionFlags;
	wire [31:0] _s2i_0_io_out;
	wire [2:0] _s2i_0_io_intExceptionFlags;
	wire [63:0] _d2i_0_io_out;
	wire [2:0] _d2i_0_io_intExceptionFlags;
	reg [64:0] d2i_0_io_in_r;
	reg [32:0] s2i_0_io_in_r;
	reg [16:0] h2i_0_io_in_r;
	reg [16:0] h2i_1_io_in_r;
	reg [1:0] s1_out_eew;
	reg s1_signed;
	reg [1:0] s1_frm;
	reg s1_truncating;
	reg s1_rto;
	reg s1_i2f;
	reg s1_f2i;
	reg s1_widen;
	reg s1_narrow;
	reg s1_valid;
	wire _s2i_0_io_outW_T = s1_out_eew == 2'h2;
	wire _s2i_0_io_outW_T_1 = s1_out_eew == 2'h1;
	wire [2:0] h2i_1_io_roundingMode = {1'h0, (s1_truncating ? 2'h1 : s1_frm)};
	reg [63:0] i2d_0_io_in_r;
	reg [63:0] i2s_0_io_in_r;
	reg [31:0] i2s_1_io_in_r;
	reg [31:0] i2h_0_io_in_r;
	reg [15:0] i2h_1_io_in_r;
	reg [31:0] i2h_2_io_in_r;
	reg [15:0] i2h_3_io_in_r;
	wire [2:0] i2h_3_io_roundingMode = {1'h0, s1_frm};
	reg [16:0] h2s_0_io_in_r;
	reg [16:0] h2s_1_io_in_r;
	reg [32:0] s2d_0_io_in_r;
	reg [32:0] s2h_0_io_in_r;
	reg [32:0] s2h_1_io_in_r;
	reg [64:0] d2s_0_io_in_r;
	wire [2:0] d2s_0_io_roundingMode = (s1_rto ? 3'h6 : i2h_3_io_roundingMode);
	reg [63:0] i2d_out_0;
	reg [31:0] i2s_out_0;
	reg [31:0] i2s_out_1;
	reg [15:0] i2h_out_0;
	reg [15:0] i2h_out_1;
	reg [15:0] i2h_out_2;
	reg [15:0] i2h_out_3;
	reg [4:0] i2d_exc_0;
	reg [4:0] i2s_exc_0;
	reg [4:0] i2s_exc_1;
	reg [4:0] i2h_exc_0;
	reg [4:0] i2h_exc_1;
	reg [4:0] i2h_exc_2;
	reg [4:0] i2h_exc_3;
	reg [63:0] d2i_out_0;
	reg [31:0] s2i_out_0;
	reg [15:0] h2i_out_0;
	reg [15:0] h2i_out_1;
	reg [4:0] d2i_exc_0;
	reg [4:0] s2i_exc_0;
	reg [4:0] h2i_exc_0;
	reg [4:0] h2i_exc_1;
	reg [63:0] s2d_out_0;
	reg [31:0] h2s_out_0;
	reg [31:0] h2s_out_1;
	reg [31:0] d2s_out_0;
	reg [15:0] s2h_out_0;
	reg [15:0] s2h_out_1;
	reg [4:0] s2d_exc_0;
	reg [4:0] h2s_exc_0;
	reg [4:0] h2s_exc_1;
	reg [4:0] d2s_exc_0;
	reg [4:0] s2h_exc_0;
	reg [4:0] s2h_exc_1;
	reg s2_i2f;
	reg s2_f2i;
	reg s2_widen;
	reg s2_narrow;
	reg [1:0] s2_out_eew;
	wire _GEN = s2_out_eew == 2'h2;
	wire _GEN_0 = s2_out_eew == 2'h1;
	wire [255:0] _GEN_1 = {i2d_out_0, i2s_out_1, i2s_out_0, i2h_out_3, i2h_out_2, i2h_out_1, i2h_out_0, 64'h0000000000000000};
	wire [19:0] _GEN_2 = {i2d_exc_0, i2s_exc_0, i2h_exc_0, 5'h00};
	wire [4:0] _GEN_3 = _GEN_2[s2_out_eew * 5+:5];
	wire [19:0] _GEN_4 = {i2d_exc_0, i2s_exc_0, i2h_exc_1, 5'h00};
	wire [4:0] _GEN_5 = _GEN_4[s2_out_eew * 5+:5];
	wire [19:0] _GEN_6 = {i2d_exc_0, i2s_exc_1, i2h_exc_2, 5'h00};
	wire [4:0] _GEN_7 = _GEN_6[s2_out_eew * 5+:5];
	wire [19:0] _GEN_8 = {i2d_exc_0, i2s_exc_1, i2h_exc_3, 5'h00};
	wire [4:0] _GEN_9 = _GEN_8[s2_out_eew * 5+:5];
	wire [255:0] _GEN_10 = {d2i_out_0, s2i_out_0, d2i_out_0[31:0], h2i_out_1, s2i_out_0[15:0], h2i_out_0, d2i_out_0[15:0], 64'h0000000000000000};
	wire [19:0] _GEN_11 = {d2i_exc_0, d2i_exc_0, d2i_exc_0, 5'h00};
	wire [19:0] _GEN_12 = {d2i_exc_0, d2i_exc_0, h2i_exc_0, 5'h00};
	wire [19:0] _GEN_13 = {d2i_exc_0, s2i_exc_0, s2i_exc_0, 5'h00};
	wire [19:0] _GEN_14 = {d2i_exc_0, s2i_exc_0, h2i_exc_1, 5'h00};
	wire [4:0] _GEN_15 = (&s2_out_eew ? s2d_exc_0 : 5'h00);
	wire _GEN_16 = s2_widen & _GEN;
	wire _GEN_17 = s2_narrow & _GEN;
	wire [4:0] _GEN_18 = (_GEN_0 ? s2h_exc_0 : (_GEN_17 ? d2s_exc_0 : (_GEN_16 ? h2s_exc_0 : _GEN_15)));
	wire [4:0] _GEN_19 = (s2_f2i ? _GEN_11[s2_out_eew * 5+:5] : _GEN_18);
	wire [4:0] _GEN_20 = (s2_f2i ? _GEN_12[s2_out_eew * 5+:5] : _GEN_18);
	wire [4:0] _GEN_21 = (_GEN_0 ? s2h_exc_1 : (_GEN_17 ? d2s_exc_0 : (_GEN_16 ? h2s_exc_1 : _GEN_15)));
	wire [4:0] _GEN_22 = (s2_f2i ? _GEN_13[s2_out_eew * 5+:5] : _GEN_21);
	wire [4:0] _GEN_23 = (s2_f2i ? _GEN_14[s2_out_eew * 5+:5] : _GEN_21);
	wire raw64_isZeroExpIn = io_in[62:52] == 11'h000;
	wire [5:0] raw64_normDist = (io_in[51] ? 6'h00 : (io_in[50] ? 6'h01 : (io_in[49] ? 6'h02 : (io_in[48] ? 6'h03 : (io_in[47] ? 6'h04 : (io_in[46] ? 6'h05 : (io_in[45] ? 6'h06 : (io_in[44] ? 6'h07 : (io_in[43] ? 6'h08 : (io_in[42] ? 6'h09 : (io_in[41] ? 6'h0a : (io_in[40] ? 6'h0b : (io_in[39] ? 6'h0c : (io_in[38] ? 6'h0d : (io_in[37] ? 6'h0e : (io_in[36] ? 6'h0f : (io_in[35] ? 6'h10 : (io_in[34] ? 6'h11 : (io_in[33] ? 6'h12 : (io_in[32] ? 6'h13 : (io_in[31] ? 6'h14 : (io_in[30] ? 6'h15 : (io_in[29] ? 6'h16 : (io_in[28] ? 6'h17 : (io_in[27] ? 6'h18 : (io_in[26] ? 6'h19 : (io_in[25] ? 6'h1a : (io_in[24] ? 6'h1b : (io_in[23] ? 6'h1c : (io_in[22] ? 6'h1d : (io_in[21] ? 6'h1e : (io_in[20] ? 6'h1f : (io_in[19] ? 6'h20 : (io_in[18] ? 6'h21 : (io_in[17] ? 6'h22 : (io_in[16] ? 6'h23 : (io_in[15] ? 6'h24 : (io_in[14] ? 6'h25 : (io_in[13] ? 6'h26 : (io_in[12] ? 6'h27 : (io_in[11] ? 6'h28 : (io_in[10] ? 6'h29 : (io_in[9] ? 6'h2a : (io_in[8] ? 6'h2b : (io_in[7] ? 6'h2c : (io_in[6] ? 6'h2d : (io_in[5] ? 6'h2e : (io_in[4] ? 6'h2f : (io_in[3] ? 6'h30 : (io_in[2] ? 6'h31 : {5'h19, ~io_in[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _raw64_adjustedExp_T_4 = (raw64_isZeroExpIn ? {6'h3f, ~raw64_normDist} : {1'h0, io_in[62:52]}) + {10'h100, (raw64_isZeroExpIn ? 2'h2 : 2'h1)};
	wire raw64_isZero = raw64_isZeroExpIn & ~(|io_in[51:0]);
	wire raw64_0_isNaN = &_raw64_adjustedExp_T_4[11:10] & |io_in[51:0];
	wire [114:0] _raw64_subnormFract_T = {63'h0000000000000000, io_in[51:0]} << raw64_normDist;
	wire [51:0] _raw64_out_sig_T_2 = (raw64_isZeroExpIn ? {_raw64_subnormFract_T[50:0], 1'h0} : io_in[51:0]);
	wire raw32_isZeroExpIn = io_in[30:23] == 8'h00;
	wire [4:0] raw32_normDist = (io_in[22] ? 5'h00 : (io_in[21] ? 5'h01 : (io_in[20] ? 5'h02 : (io_in[19] ? 5'h03 : (io_in[18] ? 5'h04 : (io_in[17] ? 5'h05 : (io_in[16] ? 5'h06 : (io_in[15] ? 5'h07 : (io_in[14] ? 5'h08 : (io_in[13] ? 5'h09 : (io_in[12] ? 5'h0a : (io_in[11] ? 5'h0b : (io_in[10] ? 5'h0c : (io_in[9] ? 5'h0d : (io_in[8] ? 5'h0e : (io_in[7] ? 5'h0f : (io_in[6] ? 5'h10 : (io_in[5] ? 5'h11 : (io_in[4] ? 5'h12 : (io_in[3] ? 5'h13 : (io_in[2] ? 5'h14 : (io_in[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _raw32_adjustedExp_T_4 = (raw32_isZeroExpIn ? {4'hf, ~raw32_normDist} : {1'h0, io_in[30:23]}) + {7'h20, (raw32_isZeroExpIn ? 2'h2 : 2'h1)};
	wire raw32_isZero = raw32_isZeroExpIn & ~(|io_in[22:0]);
	wire raw32_0_isNaN = &_raw32_adjustedExp_T_4[8:7] & |io_in[22:0];
	wire [53:0] _raw32_subnormFract_T = {31'h00000000, io_in[22:0]} << raw32_normDist;
	wire [22:0] _raw32_out_sig_T_2 = (raw32_isZeroExpIn ? {_raw32_subnormFract_T[21:0], 1'h0} : io_in[22:0]);
	wire raw32_isZeroExpIn_1 = io_in[62:55] == 8'h00;
	wire [4:0] raw32_normDist_1 = (io_in[54] ? 5'h00 : (io_in[53] ? 5'h01 : (io_in[52] ? 5'h02 : (io_in[51] ? 5'h03 : (io_in[50] ? 5'h04 : (io_in[49] ? 5'h05 : (io_in[48] ? 5'h06 : (io_in[47] ? 5'h07 : (io_in[46] ? 5'h08 : (io_in[45] ? 5'h09 : (io_in[44] ? 5'h0a : (io_in[43] ? 5'h0b : (io_in[42] ? 5'h0c : (io_in[41] ? 5'h0d : (io_in[40] ? 5'h0e : (io_in[39] ? 5'h0f : (io_in[38] ? 5'h10 : (io_in[37] ? 5'h11 : (io_in[36] ? 5'h12 : (io_in[35] ? 5'h13 : (io_in[34] ? 5'h14 : (io_in[33] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _raw32_adjustedExp_T_9 = (raw32_isZeroExpIn_1 ? {4'hf, ~raw32_normDist_1} : {1'h0, io_in[62:55]}) + {7'h20, (raw32_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire raw32_1_isZero = raw32_isZeroExpIn_1 & ~(|io_in[54:32]);
	wire raw32_1_isNaN = &_raw32_adjustedExp_T_9[8:7] & |io_in[54:32];
	wire [53:0] _raw32_subnormFract_T_2 = {31'h00000000, io_in[54:32]} << raw32_normDist_1;
	wire [22:0] _raw32_out_sig_T_6 = (raw32_isZeroExpIn_1 ? {_raw32_subnormFract_T_2[21:0], 1'h0} : io_in[54:32]);
	wire raw16_isZeroExpIn = io_in[14:10] == 5'h00;
	wire [3:0] raw16_normDist = (io_in[9] ? 4'h0 : (io_in[8] ? 4'h1 : (io_in[7] ? 4'h2 : (io_in[6] ? 4'h3 : (io_in[5] ? 4'h4 : (io_in[4] ? 4'h5 : (io_in[3] ? 4'h6 : (io_in[2] ? 4'h7 : {3'h4, ~io_in[1]}))))))));
	wire [5:0] _raw16_adjustedExp_T_4 = (raw16_isZeroExpIn ? {2'h3, ~raw16_normDist} : {1'h0, io_in[14:10]}) + {4'h4, (raw16_isZeroExpIn ? 2'h2 : 2'h1)};
	wire raw16_isZero = raw16_isZeroExpIn & ~(|io_in[9:0]);
	wire raw16_0_isNaN = &_raw16_adjustedExp_T_4[5:4] & |io_in[9:0];
	wire [24:0] _raw16_subnormFract_T = {15'h0000, io_in[9:0]} << raw16_normDist;
	wire [9:0] _raw16_out_sig_T_2 = (raw16_isZeroExpIn ? {_raw16_subnormFract_T[8:0], 1'h0} : io_in[9:0]);
	wire raw16_isZeroExpIn_1 = io_in[30:26] == 5'h00;
	wire [3:0] raw16_normDist_1 = (io_in[25] ? 4'h0 : (io_in[24] ? 4'h1 : (io_in[23] ? 4'h2 : (io_in[22] ? 4'h3 : (io_in[21] ? 4'h4 : (io_in[20] ? 4'h5 : (io_in[19] ? 4'h6 : (io_in[18] ? 4'h7 : {3'h4, ~io_in[17]}))))))));
	wire [5:0] _raw16_adjustedExp_T_9 = (raw16_isZeroExpIn_1 ? {2'h3, ~raw16_normDist_1} : {1'h0, io_in[30:26]}) + {4'h4, (raw16_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire raw16_isZeroExpIn_2 = io_in[46:42] == 5'h00;
	wire [3:0] raw16_normDist_2 = (io_in[41] ? 4'h0 : (io_in[40] ? 4'h1 : (io_in[39] ? 4'h2 : (io_in[38] ? 4'h3 : (io_in[37] ? 4'h4 : (io_in[36] ? 4'h5 : (io_in[35] ? 4'h6 : (io_in[34] ? 4'h7 : {3'h4, ~io_in[33]}))))))));
	wire [5:0] _raw16_adjustedExp_T_14 = (raw16_isZeroExpIn_2 ? {2'h3, ~raw16_normDist_2} : {1'h0, io_in[46:42]}) + {4'h4, (raw16_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire raw16_2_isZero = raw16_isZeroExpIn_2 & ~(|io_in[41:32]);
	wire raw16_2_isNaN = &_raw16_adjustedExp_T_14[5:4] & |io_in[41:32];
	wire [24:0] _raw16_subnormFract_T_4 = {15'h0000, io_in[41:32]} << raw16_normDist_2;
	wire [9:0] _raw16_out_sig_T_10 = (raw16_isZeroExpIn_2 ? {_raw16_subnormFract_T_4[8:0], 1'h0} : io_in[41:32]);
	wire raw16_isZeroExpIn_3 = io_in[62:58] == 5'h00;
	wire [3:0] raw16_normDist_3 = (io_in[57] ? 4'h0 : (io_in[56] ? 4'h1 : (io_in[55] ? 4'h2 : (io_in[54] ? 4'h3 : (io_in[53] ? 4'h4 : (io_in[52] ? 4'h5 : (io_in[51] ? 4'h6 : (io_in[50] ? 4'h7 : {3'h4, ~io_in[49]}))))))));
	wire [5:0] _raw16_adjustedExp_T_19 = (raw16_isZeroExpIn_3 ? {2'h3, ~raw16_normDist_3} : {1'h0, io_in[62:58]}) + {4'h4, (raw16_isZeroExpIn_3 ? 2'h2 : 2'h1)};
	wire _s2i_0_io_in_T = io_in_eew == 2'h2;
	wire [11:0] _d2i_0_io_in_T_3_sExp = (&io_in_eew ? _raw64_adjustedExp_T_4 : (_s2i_0_io_in_T ? (raw32_0_isNaN | (&_raw32_adjustedExp_T_4[8:7] & ~(|io_in[22:0])) ? 12'hc00 : {3'h0, _raw32_adjustedExp_T_4} + 12'h700) : (raw16_0_isNaN | (&_raw16_adjustedExp_T_4[5:4] & ~(|io_in[9:0])) ? 12'hc00 : {6'h00, _raw16_adjustedExp_T_4} + 12'h7e0)));
	wire [2:0] _d2i_0_io_in_T_5 = ((&io_in_eew ? raw64_isZero : (_s2i_0_io_in_T ? raw32_isZero : raw16_isZero)) ? 3'h0 : _d2i_0_io_in_T_3_sExp[11:9]);
	wire [8:0] _s2i_0_io_in_T_1_sExp = (_s2i_0_io_in_T ? _raw32_adjustedExp_T_9 : (raw16_2_isNaN | (&_raw16_adjustedExp_T_14[5:4] & ~(|io_in[41:32])) ? 9'h180 : {3'h0, _raw16_adjustedExp_T_14} + 9'h0e0));
	wire [2:0] _s2i_0_io_in_T_3 = ((_s2i_0_io_in_T ? raw32_1_isZero : raw16_2_isZero) ? 3'h0 : _s2i_0_io_in_T_1_sExp[8:6]);
	wire [2:0] _h2i_0_io_in_T_1 = (raw16_isZeroExpIn_1 & ~(|io_in[25:16]) ? 3'h0 : _raw16_adjustedExp_T_9[5:3]);
	wire [2:0] _h2i_1_io_in_T_1 = (raw16_isZeroExpIn_3 & ~(|io_in[57:48]) ? 3'h0 : _raw16_adjustedExp_T_19[5:3]);
	wire [2:0] _h2s_0_io_in_T_1 = (raw16_isZero ? 3'h0 : _raw16_adjustedExp_T_4[5:3]);
	wire [2:0] _h2s_1_io_in_T_1 = (raw16_2_isZero ? 3'h0 : _raw16_adjustedExp_T_14[5:3]);
	wire [2:0] _s2d_0_io_in_T_1 = (raw32_isZero ? 3'h0 : _raw32_adjustedExp_T_4[8:6]);
	wire [2:0] _s2h_0_io_in_T_1 = (raw32_isZero ? 3'h0 : _raw32_adjustedExp_T_4[8:6]);
	wire [2:0] _s2h_1_io_in_T_1 = (raw32_1_isZero ? 3'h0 : _raw32_adjustedExp_T_9[8:6]);
	wire [2:0] _d2s_0_io_in_T_1 = (raw64_isZero ? 3'h0 : _raw64_adjustedExp_T_4[11:9]);
	wire [24:0] _raw16_subnormFract_T_2 = {15'h0000, io_in[25:16]} << raw16_normDist_1;
	wire [24:0] _raw16_subnormFract_T_6 = {15'h0000, io_in[57:48]} << raw16_normDist_3;
	wire i2d_out_rawIn_isInf = &_i2d_0_io_out[63:62] & ~_i2d_0_io_out[61];
	wire i2d_out_isSubnormal = $signed({1'h0, _i2d_0_io_out[63:52]}) < 13'sh0402;
	wire i2s_out_rawIn_isInf = &_i2s_0_io_out[31:30] & ~_i2s_0_io_out[29];
	wire i2s_out_isSubnormal = $signed({1'h0, _i2s_0_io_out[31:23]}) < 10'sh082;
	wire i2s_out_rawIn_1_isInf = &_i2s_1_io_out[31:30] & ~_i2s_1_io_out[29];
	wire i2s_out_isSubnormal_1 = $signed({1'h0, _i2s_1_io_out[31:23]}) < 10'sh082;
	wire i2h_out_rawIn_isInf = &_i2h_0_io_out[15:14] & ~_i2h_0_io_out[13];
	wire i2h_out_isSubnormal = $signed({1'h0, _i2h_0_io_out[15:10]}) < 7'sh12;
	wire i2h_out_rawIn_1_isInf = &_i2h_1_io_out[15:14] & ~_i2h_1_io_out[13];
	wire i2h_out_isSubnormal_1 = $signed({1'h0, _i2h_1_io_out[15:10]}) < 7'sh12;
	wire i2h_out_rawIn_2_isInf = &_i2h_2_io_out[15:14] & ~_i2h_2_io_out[13];
	wire i2h_out_isSubnormal_2 = $signed({1'h0, _i2h_2_io_out[15:10]}) < 7'sh12;
	wire i2h_out_rawIn_3_isInf = &_i2h_3_io_out[15:14] & ~_i2h_3_io_out[13];
	wire i2h_out_isSubnormal_3 = $signed({1'h0, _i2h_3_io_out[15:10]}) < 7'sh12;
	wire s2d_out_rawIn_isInf = &_s2d_0_io_out[63:62] & ~_s2d_0_io_out[61];
	wire s2d_out_isSubnormal = $signed({1'h0, _s2d_0_io_out[63:52]}) < 13'sh0402;
	wire h2s_out_rawIn_isInf = &_h2s_0_io_out[31:30] & ~_h2s_0_io_out[29];
	wire h2s_out_isSubnormal = $signed({1'h0, _h2s_0_io_out[31:23]}) < 10'sh082;
	wire h2s_out_rawIn_1_isInf = &_h2s_1_io_out[31:30] & ~_h2s_1_io_out[29];
	wire h2s_out_isSubnormal_1 = $signed({1'h0, _h2s_1_io_out[31:23]}) < 10'sh082;
	wire d2s_out_rawIn_isInf = &_d2s_0_io_out[31:30] & ~_d2s_0_io_out[29];
	wire d2s_out_isSubnormal = $signed({1'h0, _d2s_0_io_out[31:23]}) < 10'sh082;
	wire s2h_out_rawIn_isInf = &_s2h_0_io_out[15:14] & ~_s2h_0_io_out[13];
	wire s2h_out_isSubnormal = $signed({1'h0, _s2h_0_io_out[15:10]}) < 7'sh12;
	wire s2h_out_rawIn_1_isInf = &_s2h_1_io_out[15:14] & ~_s2h_1_io_out[13];
	wire s2h_out_isSubnormal_1 = $signed({1'h0, _s2h_1_io_out[15:10]}) < 7'sh12;
	wire [52:0] _i2d_out_denormFract_T_1 = {1'h0, |_i2d_0_io_out[63:61], _i2d_0_io_out[51:1]} >> (6'h01 - _i2d_0_io_out[57:52]);
	wire [23:0] _i2s_out_denormFract_T_1 = {1'h0, |_i2s_0_io_out[31:29], _i2s_0_io_out[22:1]} >> (5'h01 - _i2s_0_io_out[27:23]);
	wire [23:0] _i2s_out_denormFract_T_3 = {1'h0, |_i2s_1_io_out[31:29], _i2s_1_io_out[22:1]} >> (5'h01 - _i2s_1_io_out[27:23]);
	wire [10:0] _i2h_out_denormFract_T_1 = {1'h0, |_i2h_0_io_out[15:13], _i2h_0_io_out[9:1]} >> (4'h1 - _i2h_0_io_out[13:10]);
	wire [10:0] _i2h_out_denormFract_T_3 = {1'h0, |_i2h_1_io_out[15:13], _i2h_1_io_out[9:1]} >> (4'h1 - _i2h_1_io_out[13:10]);
	wire [10:0] _i2h_out_denormFract_T_5 = {1'h0, |_i2h_2_io_out[15:13], _i2h_2_io_out[9:1]} >> (4'h1 - _i2h_2_io_out[13:10]);
	wire [10:0] _i2h_out_denormFract_T_7 = {1'h0, |_i2h_3_io_out[15:13], _i2h_3_io_out[9:1]} >> (4'h1 - _i2h_3_io_out[13:10]);
	wire [52:0] _s2d_out_denormFract_T_1 = {1'h0, |_s2d_0_io_out[63:61], _s2d_0_io_out[51:1]} >> (6'h01 - _s2d_0_io_out[57:52]);
	wire [23:0] _h2s_out_denormFract_T_1 = {1'h0, |_h2s_0_io_out[31:29], _h2s_0_io_out[22:1]} >> (5'h01 - _h2s_0_io_out[27:23]);
	wire [23:0] _h2s_out_denormFract_T_3 = {1'h0, |_h2s_1_io_out[31:29], _h2s_1_io_out[22:1]} >> (5'h01 - _h2s_1_io_out[27:23]);
	wire [23:0] _d2s_out_denormFract_T_1 = {1'h0, |_d2s_0_io_out[31:29], _d2s_0_io_out[22:1]} >> (5'h01 - _d2s_0_io_out[27:23]);
	wire [10:0] _s2h_out_denormFract_T_1 = {1'h0, |_s2h_0_io_out[15:13], _s2h_0_io_out[9:1]} >> (4'h1 - _s2h_0_io_out[13:10]);
	wire [10:0] _s2h_out_denormFract_T_3 = {1'h0, |_s2h_1_io_out[15:13], _s2h_1_io_out[9:1]} >> (4'h1 - _s2h_1_io_out[13:10]);
	always @(posedge clock) begin
		if (io_valid) begin
			d2i_0_io_in_r <= {(&io_in_eew ? io_in[63] : (_s2i_0_io_in_T ? io_in[31] : io_in[15])), _d2i_0_io_in_T_5[2:1], _d2i_0_io_in_T_5[0] | (&io_in_eew ? raw64_0_isNaN : (_s2i_0_io_in_T ? raw32_0_isNaN : raw16_0_isNaN)), _d2i_0_io_in_T_3_sExp[8:0], (&io_in_eew ? _raw64_out_sig_T_2 : (_s2i_0_io_in_T ? {_raw32_out_sig_T_2, 29'h00000000} : {_raw16_out_sig_T_2, 42'h00000000000}))};
			s2i_0_io_in_r <= {(_s2i_0_io_in_T ? io_in[63] : io_in[47]), _s2i_0_io_in_T_3[2:1], _s2i_0_io_in_T_3[0] | (_s2i_0_io_in_T ? raw32_1_isNaN : raw16_2_isNaN), _s2i_0_io_in_T_1_sExp[5:0], (_s2i_0_io_in_T ? _raw32_out_sig_T_6 : {_raw16_out_sig_T_10, 13'h0000})};
			h2i_0_io_in_r <= {io_in[31], _h2i_0_io_in_T_1[2:1], _h2i_0_io_in_T_1[0] | (&_raw16_adjustedExp_T_9[5:4] & |io_in[25:16]), _raw16_adjustedExp_T_9[2:0], (raw16_isZeroExpIn_1 ? {_raw16_subnormFract_T_2[8:0], 1'h0} : io_in[25:16])};
			h2i_1_io_in_r <= {io_in[63], _h2i_1_io_in_T_1[2:1], _h2i_1_io_in_T_1[0] | (&_raw16_adjustedExp_T_19[5:4] & |io_in[57:48]), _raw16_adjustedExp_T_19[2:0], (raw16_isZeroExpIn_3 ? {_raw16_subnormFract_T_6[8:0], 1'h0} : io_in[57:48])};
			s1_out_eew <= (io_widen ? io_in_eew + 2'h1 : (io_narrow ? io_in_eew - 2'h1 : io_in_eew));
			s1_signed <= io_signed;
			s1_frm <= io_frm;
			s1_truncating <= io_truncating;
			s1_rto <= io_rto;
			s1_i2f <= io_i2f;
			s1_f2i <= io_f2i;
			s1_widen <= io_widen;
			s1_narrow <= io_narrow;
			i2d_0_io_in_r <= (io_widen ? {{32 {io_signed & io_in[31]}}, io_in[31:0]} : io_in);
			i2s_0_io_in_r <= (io_widen ? {{48 {io_signed & io_in[15]}}, io_in[15:0]} : (io_narrow ? io_in : {{32 {io_signed & io_in[31]}}, io_in[31:0]}));
			i2s_1_io_in_r <= (io_widen ? {{16 {io_signed & io_in[47]}}, io_in[47:32]} : io_in[63:32]);
			i2h_0_io_in_r <= (io_narrow ? io_in[31:0] : {{16 {io_signed & io_in[15]}}, io_in[15:0]});
			i2h_1_io_in_r <= io_in[31:16];
			i2h_2_io_in_r <= (io_narrow ? io_in[63:32] : {{16 {io_signed & io_in[47]}}, io_in[47:32]});
			i2h_3_io_in_r <= io_in[63:48];
			h2s_0_io_in_r <= {io_in[15], _h2s_0_io_in_T_1[2:1], _h2s_0_io_in_T_1[0] | raw16_0_isNaN, _raw16_adjustedExp_T_4[2:0], _raw16_out_sig_T_2};
			h2s_1_io_in_r <= {io_in[47], _h2s_1_io_in_T_1[2:1], _h2s_1_io_in_T_1[0] | raw16_2_isNaN, _raw16_adjustedExp_T_14[2:0], _raw16_out_sig_T_10};
			s2d_0_io_in_r <= {io_in[31], _s2d_0_io_in_T_1[2:1], _s2d_0_io_in_T_1[0] | raw32_0_isNaN, _raw32_adjustedExp_T_4[5:0], _raw32_out_sig_T_2};
			s2h_0_io_in_r <= {io_in[31], _s2h_0_io_in_T_1[2:1], _s2h_0_io_in_T_1[0] | raw32_0_isNaN, _raw32_adjustedExp_T_4[5:0], _raw32_out_sig_T_2};
			s2h_1_io_in_r <= {io_in[63], _s2h_1_io_in_T_1[2:1], _s2h_1_io_in_T_1[0] | raw32_1_isNaN, _raw32_adjustedExp_T_9[5:0], _raw32_out_sig_T_6};
			d2s_0_io_in_r <= {io_in[63], _d2s_0_io_in_T_1[2:1], _d2s_0_io_in_T_1[0] | raw64_0_isNaN, _raw64_adjustedExp_T_4[8:0], _raw64_out_sig_T_2};
		end
		if (s1_valid) begin
			i2d_out_0 <= {_i2d_0_io_out[64], (i2d_out_isSubnormal ? 11'h000 : _i2d_0_io_out[62:52] + 11'h3ff) | {11 {(&_i2d_0_io_out[63:62] & _i2d_0_io_out[61]) | i2d_out_rawIn_isInf}}, (i2d_out_isSubnormal ? _i2d_out_denormFract_T_1[51:0] : (i2d_out_rawIn_isInf ? 52'h0000000000000 : _i2d_0_io_out[51:0]))};
			i2s_out_0 <= {_i2s_0_io_out[32], (i2s_out_isSubnormal ? 8'h00 : _i2s_0_io_out[30:23] + 8'h7f) | {8 {(&_i2s_0_io_out[31:30] & _i2s_0_io_out[29]) | i2s_out_rawIn_isInf}}, (i2s_out_isSubnormal ? _i2s_out_denormFract_T_1[22:0] : (i2s_out_rawIn_isInf ? 23'h000000 : _i2s_0_io_out[22:0]))};
			i2s_out_1 <= {_i2s_1_io_out[32], (i2s_out_isSubnormal_1 ? 8'h00 : _i2s_1_io_out[30:23] + 8'h7f) | {8 {(&_i2s_1_io_out[31:30] & _i2s_1_io_out[29]) | i2s_out_rawIn_1_isInf}}, (i2s_out_isSubnormal_1 ? _i2s_out_denormFract_T_3[22:0] : (i2s_out_rawIn_1_isInf ? 23'h000000 : _i2s_1_io_out[22:0]))};
			i2h_out_0 <= {_i2h_0_io_out[16], (i2h_out_isSubnormal ? 5'h00 : _i2h_0_io_out[14:10] + 5'h0f) | {5 {(&_i2h_0_io_out[15:14] & _i2h_0_io_out[13]) | i2h_out_rawIn_isInf}}, (i2h_out_isSubnormal ? _i2h_out_denormFract_T_1[9:0] : (i2h_out_rawIn_isInf ? 10'h000 : _i2h_0_io_out[9:0]))};
			i2h_out_1 <= {_i2h_1_io_out[16], (i2h_out_isSubnormal_1 ? 5'h00 : _i2h_1_io_out[14:10] + 5'h0f) | {5 {(&_i2h_1_io_out[15:14] & _i2h_1_io_out[13]) | i2h_out_rawIn_1_isInf}}, (i2h_out_isSubnormal_1 ? _i2h_out_denormFract_T_3[9:0] : (i2h_out_rawIn_1_isInf ? 10'h000 : _i2h_1_io_out[9:0]))};
			i2h_out_2 <= {_i2h_2_io_out[16], (i2h_out_isSubnormal_2 ? 5'h00 : _i2h_2_io_out[14:10] + 5'h0f) | {5 {(&_i2h_2_io_out[15:14] & _i2h_2_io_out[13]) | i2h_out_rawIn_2_isInf}}, (i2h_out_isSubnormal_2 ? _i2h_out_denormFract_T_5[9:0] : (i2h_out_rawIn_2_isInf ? 10'h000 : _i2h_2_io_out[9:0]))};
			i2h_out_3 <= {_i2h_3_io_out[16], (i2h_out_isSubnormal_3 ? 5'h00 : _i2h_3_io_out[14:10] + 5'h0f) | {5 {(&_i2h_3_io_out[15:14] & _i2h_3_io_out[13]) | i2h_out_rawIn_3_isInf}}, (i2h_out_isSubnormal_3 ? _i2h_out_denormFract_T_7[9:0] : (i2h_out_rawIn_3_isInf ? 10'h000 : _i2h_3_io_out[9:0]))};
			i2d_exc_0 <= _i2d_0_io_exceptionFlags;
			i2s_exc_0 <= _i2s_0_io_exceptionFlags;
			i2s_exc_1 <= _i2s_1_io_exceptionFlags;
			i2h_exc_0 <= _i2h_0_io_exceptionFlags;
			i2h_exc_1 <= _i2h_1_io_exceptionFlags;
			i2h_exc_2 <= _i2h_2_io_exceptionFlags;
			i2h_exc_3 <= _i2h_3_io_exceptionFlags;
			d2i_out_0 <= _d2i_0_io_out;
			s2i_out_0 <= _s2i_0_io_out;
			h2i_out_0 <= _h2i_0_io_out;
			h2i_out_1 <= _h2i_1_io_out;
			d2i_exc_0 <= {|_d2i_0_io_intExceptionFlags[2:1], 3'h0, _d2i_0_io_intExceptionFlags[0]};
			s2i_exc_0 <= {|_s2i_0_io_intExceptionFlags[2:1], 3'h0, _s2i_0_io_intExceptionFlags[0]};
			h2i_exc_0 <= {|_h2i_0_io_intExceptionFlags[2:1], 3'h0, _h2i_0_io_intExceptionFlags[0]};
			h2i_exc_1 <= {|_h2i_1_io_intExceptionFlags[2:1], 3'h0, _h2i_1_io_intExceptionFlags[0]};
			s2d_out_0 <= {_s2d_0_io_out[64], (s2d_out_isSubnormal ? 11'h000 : _s2d_0_io_out[62:52] + 11'h3ff) | {11 {(&_s2d_0_io_out[63:62] & _s2d_0_io_out[61]) | s2d_out_rawIn_isInf}}, (s2d_out_isSubnormal ? _s2d_out_denormFract_T_1[51:0] : (s2d_out_rawIn_isInf ? 52'h0000000000000 : _s2d_0_io_out[51:0]))};
			h2s_out_0 <= {_h2s_0_io_out[32], (h2s_out_isSubnormal ? 8'h00 : _h2s_0_io_out[30:23] + 8'h7f) | {8 {(&_h2s_0_io_out[31:30] & _h2s_0_io_out[29]) | h2s_out_rawIn_isInf}}, (h2s_out_isSubnormal ? _h2s_out_denormFract_T_1[22:0] : (h2s_out_rawIn_isInf ? 23'h000000 : _h2s_0_io_out[22:0]))};
			h2s_out_1 <= {_h2s_1_io_out[32], (h2s_out_isSubnormal_1 ? 8'h00 : _h2s_1_io_out[30:23] + 8'h7f) | {8 {(&_h2s_1_io_out[31:30] & _h2s_1_io_out[29]) | h2s_out_rawIn_1_isInf}}, (h2s_out_isSubnormal_1 ? _h2s_out_denormFract_T_3[22:0] : (h2s_out_rawIn_1_isInf ? 23'h000000 : _h2s_1_io_out[22:0]))};
			d2s_out_0 <= {_d2s_0_io_out[32], (d2s_out_isSubnormal ? 8'h00 : _d2s_0_io_out[30:23] + 8'h7f) | {8 {(&_d2s_0_io_out[31:30] & _d2s_0_io_out[29]) | d2s_out_rawIn_isInf}}, (d2s_out_isSubnormal ? _d2s_out_denormFract_T_1[22:0] : (d2s_out_rawIn_isInf ? 23'h000000 : _d2s_0_io_out[22:0]))};
			s2h_out_0 <= {_s2h_0_io_out[16], (s2h_out_isSubnormal ? 5'h00 : _s2h_0_io_out[14:10] + 5'h0f) | {5 {(&_s2h_0_io_out[15:14] & _s2h_0_io_out[13]) | s2h_out_rawIn_isInf}}, (s2h_out_isSubnormal ? _s2h_out_denormFract_T_1[9:0] : (s2h_out_rawIn_isInf ? 10'h000 : _s2h_0_io_out[9:0]))};
			s2h_out_1 <= {_s2h_1_io_out[16], (s2h_out_isSubnormal_1 ? 5'h00 : _s2h_1_io_out[14:10] + 5'h0f) | {5 {(&_s2h_1_io_out[15:14] & _s2h_1_io_out[13]) | s2h_out_rawIn_1_isInf}}, (s2h_out_isSubnormal_1 ? _s2h_out_denormFract_T_3[9:0] : (s2h_out_rawIn_1_isInf ? 10'h000 : _s2h_1_io_out[9:0]))};
			s2d_exc_0 <= _s2d_0_io_exceptionFlags;
			h2s_exc_0 <= _h2s_0_io_exceptionFlags;
			h2s_exc_1 <= _h2s_1_io_exceptionFlags;
			d2s_exc_0 <= _d2s_0_io_exceptionFlags;
			s2h_exc_0 <= _s2h_0_io_exceptionFlags;
			s2h_exc_1 <= _s2h_1_io_exceptionFlags;
			s2_i2f <= s1_i2f;
			s2_f2i <= s1_f2i;
			s2_widen <= s1_widen;
			s2_narrow <= s1_narrow;
			s2_out_eew <= s1_out_eew;
		end
		if (reset)
			s1_valid <= 1'h0;
		else
			s1_valid <= io_valid;
	end
	RecFNToINDynamic_e11_s53 d2i_0(
		.io_in(d2i_0_io_in_r),
		.io_outW({&s1_out_eew, _s2i_0_io_outW_T, _s2i_0_io_outW_T_1}),
		.io_roundingMode(h2i_1_io_roundingMode),
		.io_signedOut(s1_signed),
		.io_out(_d2i_0_io_out),
		.io_intExceptionFlags(_d2i_0_io_intExceptionFlags)
	);
	RecFNToINDynamic_e8_s24 s2i_0(
		.io_in(s2i_0_io_in_r),
		.io_outW({_s2i_0_io_outW_T, _s2i_0_io_outW_T_1}),
		.io_roundingMode(h2i_1_io_roundingMode),
		.io_signedOut(s1_signed),
		.io_out(_s2i_0_io_out),
		.io_intExceptionFlags(_s2i_0_io_intExceptionFlags)
	);
	RecFNToINDynamic_e5_s11 h2i_0(
		.io_in(h2i_0_io_in_r),
		.io_roundingMode(h2i_1_io_roundingMode),
		.io_signedOut(s1_signed),
		.io_out(_h2i_0_io_out),
		.io_intExceptionFlags(_h2i_0_io_intExceptionFlags)
	);
	RecFNToINDynamic_e5_s11 h2i_1(
		.io_in(h2i_1_io_in_r),
		.io_roundingMode(h2i_1_io_roundingMode),
		.io_signedOut(s1_signed),
		.io_out(_h2i_1_io_out),
		.io_intExceptionFlags(_h2i_1_io_intExceptionFlags)
	);
	INToRecFN_i64_e11_s53 i2d_0(
		.io_signedIn(s1_signed),
		.io_in(i2d_0_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2d_0_io_out),
		.io_exceptionFlags(_i2d_0_io_exceptionFlags)
	);
	INToRecFN_i64_e8_s24 i2s_0(
		.io_signedIn(s1_signed),
		.io_in(i2s_0_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2s_0_io_out),
		.io_exceptionFlags(_i2s_0_io_exceptionFlags)
	);
	INToRecFN_i32_e8_s24 i2s_1(
		.io_signedIn(s1_signed),
		.io_in(i2s_1_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2s_1_io_out),
		.io_exceptionFlags(_i2s_1_io_exceptionFlags)
	);
	INToRecFN_i32_e5_s11 i2h_0(
		.io_signedIn(s1_signed),
		.io_in(i2h_0_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2h_0_io_out),
		.io_exceptionFlags(_i2h_0_io_exceptionFlags)
	);
	INToRecFN_i16_e5_s11 i2h_1(
		.io_signedIn(s1_signed),
		.io_in(i2h_1_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2h_1_io_out),
		.io_exceptionFlags(_i2h_1_io_exceptionFlags)
	);
	INToRecFN_i32_e5_s11 i2h_2(
		.io_signedIn(s1_signed),
		.io_in(i2h_2_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2h_2_io_out),
		.io_exceptionFlags(_i2h_2_io_exceptionFlags)
	);
	INToRecFN_i16_e5_s11 i2h_3(
		.io_signedIn(s1_signed),
		.io_in(i2h_3_io_in_r),
		.io_roundingMode(i2h_3_io_roundingMode),
		.io_out(_i2h_3_io_out),
		.io_exceptionFlags(_i2h_3_io_exceptionFlags)
	);
	RecFNToRecFN_8064 h2s_0(
		.io_in(h2s_0_io_in_r),
		.io_out(_h2s_0_io_out),
		.io_exceptionFlags(_h2s_0_io_exceptionFlags)
	);
	RecFNToRecFN_8064 h2s_1(
		.io_in(h2s_1_io_in_r),
		.io_out(_h2s_1_io_out),
		.io_exceptionFlags(_h2s_1_io_exceptionFlags)
	);
	RecFNToRecFN_8066 s2d_0(
		.io_in(s2d_0_io_in_r),
		.io_out(_s2d_0_io_out),
		.io_exceptionFlags(_s2d_0_io_exceptionFlags)
	);
	RecFNToRecFN_384 s2h_0(
		.io_in(s2h_0_io_in_r),
		.io_roundingMode(d2s_0_io_roundingMode),
		.io_out(_s2h_0_io_out),
		.io_exceptionFlags(_s2h_0_io_exceptionFlags)
	);
	RecFNToRecFN_384 s2h_1(
		.io_in(s2h_1_io_in_r),
		.io_roundingMode(d2s_0_io_roundingMode),
		.io_out(_s2h_1_io_out),
		.io_exceptionFlags(_s2h_1_io_exceptionFlags)
	);
	RecFNToRecFN_8073 d2s_0(
		.io_in(d2s_0_io_in_r),
		.io_roundingMode(d2s_0_io_roundingMode),
		.io_out(_d2s_0_io_out),
		.io_exceptionFlags(_d2s_0_io_exceptionFlags)
	);
	assign io_out = (s2_i2f ? _GEN_1[s2_out_eew * 64+:64] : (s2_f2i ? _GEN_10[s2_out_eew * 64+:64] : (_GEN_0 ? {16'h0000, s2h_out_1, 16'h0000, s2h_out_0} : (_GEN_17 ? {32'h00000000, d2s_out_0} : (_GEN_16 ? {h2s_out_1, h2s_out_0} : (&s2_out_eew ? s2d_out_0 : 64'h0000000000000000))))));
	assign io_exc_0 = (s2_i2f ? _GEN_3 : _GEN_19);
	assign io_exc_1 = (s2_i2f ? _GEN_3 : _GEN_19);
	assign io_exc_2 = (s2_i2f ? _GEN_5 : _GEN_20);
	assign io_exc_3 = (s2_i2f ? _GEN_5 : _GEN_20);
	assign io_exc_4 = (s2_i2f ? _GEN_7 : _GEN_22);
	assign io_exc_5 = (s2_i2f ? _GEN_7 : _GEN_22);
	assign io_exc_6 = (s2_i2f ? _GEN_9 : _GEN_23);
	assign io_exc_7 = (s2_i2f ? _GEN_9 : _GEN_23);
endmodule
module FPConvPipe (
	clock,
	reset,
	io_set_fflags_valid,
	io_set_fflags_bits,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_eidx,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_rm,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rvs2_data,
	io_pipe_2_valid,
	io_pipe_2_bits_vd_eew,
	io_pipe_2_bits_wvd_eg,
	io_pipe_2_bits_rs1,
	io_pipe_2_bits_wmask
);
	input clock;
	input reset;
	output wire io_set_fflags_valid;
	output wire [4:0] io_set_fflags_bits;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [7:0] io_pipe_0_bits_eidx;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [2:0] io_pipe_0_bits_rm;
	input [4:0] io_pipe_0_bits_rs1;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input io_pipe_2_valid;
	input [1:0] io_pipe_2_bits_vd_eew;
	input [5:0] io_pipe_2_bits_wvd_eg;
	input [4:0] io_pipe_2_bits_rs1;
	input [15:0] io_pipe_2_bits_wmask;
	wire [63:0] _conv_blocks_1_io_out;
	wire [4:0] _conv_blocks_1_io_exc_0;
	wire [4:0] _conv_blocks_1_io_exc_1;
	wire [4:0] _conv_blocks_1_io_exc_2;
	wire [4:0] _conv_blocks_1_io_exc_3;
	wire [4:0] _conv_blocks_1_io_exc_4;
	wire [4:0] _conv_blocks_1_io_exc_5;
	wire [4:0] _conv_blocks_1_io_exc_6;
	wire [4:0] _conv_blocks_1_io_exc_7;
	wire [63:0] _conv_blocks_0_io_out;
	wire [4:0] _conv_blocks_0_io_exc_0;
	wire [4:0] _conv_blocks_0_io_exc_1;
	wire [4:0] _conv_blocks_0_io_exc_2;
	wire [4:0] _conv_blocks_0_io_exc_3;
	wire [4:0] _conv_blocks_0_io_exc_4;
	wire [4:0] _conv_blocks_0_io_exc_5;
	wire [4:0] _conv_blocks_0_io_exc_6;
	wire [4:0] _conv_blocks_0_io_exc_7;
	wire ctrl_i2f = ~io_pipe_0_bits_rs1[2] & io_pipe_0_bits_rs1[1];
	wire ctrl_f2i = (~io_pipe_0_bits_rs1[2] & ~io_pipe_0_bits_rs1[1]) | (io_pipe_0_bits_rs1[2] & io_pipe_0_bits_rs1[1]);
	wire ctrl_truncating = io_pipe_0_bits_rs1[2] & io_pipe_0_bits_rs1[1];
	wire [7:0] _hi_T_2 = io_pipe_0_bits_eidx >> (3'h4 - {1'h0, io_pipe_0_bits_vd_eew});
	wire [127:0] _expanded_rvs2_data_T_16 = {8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[127:120] : io_pipe_0_bits_rvs2_data[63:56]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[119:112] : io_pipe_0_bits_rvs2_data[55:48]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[111:104] : io_pipe_0_bits_rvs2_data[47:40]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[103:96] : io_pipe_0_bits_rvs2_data[39:32]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[95:88] : io_pipe_0_bits_rvs2_data[31:24]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[87:80] : io_pipe_0_bits_rvs2_data[23:16]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[79:72] : io_pipe_0_bits_rvs2_data[15:8]), 8'h00, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[71:64] : io_pipe_0_bits_rvs2_data[7:0])};
	wire [511:0] _GEN = {_expanded_rvs2_data_T_16, 32'h00000000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[127:96] : io_pipe_0_bits_rvs2_data[63:32]), 32'h00000000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[95:64] : io_pipe_0_bits_rvs2_data[31:0]), 16'h0000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[127:112] : io_pipe_0_bits_rvs2_data[63:48]), 16'h0000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[111:96] : io_pipe_0_bits_rvs2_data[47:32]), 16'h0000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[95:80] : io_pipe_0_bits_rvs2_data[31:16]), 16'h0000, (_hi_T_2[0] ? io_pipe_0_bits_rvs2_data[79:64] : io_pipe_0_bits_rvs2_data[15:0]), _expanded_rvs2_data_T_16};
	wire [127:0] _conv_blocks_1_io_in_T = (io_pipe_0_bits_rs1[3] ? _GEN[io_pipe_0_bits_rvs2_eew * 128+:128] : io_pipe_0_bits_rvs2_data);
	wire _exc_out_T = io_pipe_2_bits_vd_eew == 2'h0;
	wire _exc_out_T_1 = io_pipe_2_bits_vd_eew == 2'h1;
	wire _exc_out_T_2 = io_pipe_2_bits_vd_eew == 2'h2;
	wire _GEN_0 = (_exc_out_T | _exc_out_T_1) | _exc_out_T_2;
	wire [4:0] _exc_out_T_12 = ((_exc_out_T ? _conv_blocks_0_io_exc_2 : 5'h00) | (_exc_out_T_1 ? _conv_blocks_0_io_exc_1 : 5'h00)) | (_exc_out_T_2 ? _conv_blocks_0_io_exc_1 : 5'h00);
	wire _GEN_1 = _exc_out_T | _exc_out_T_1;
	wire [4:0] _exc_out_T_17 = (_GEN_1 ? _conv_blocks_0_io_exc_4 : 5'h00) | (_exc_out_T_2 ? _conv_blocks_0_io_exc_2 : 5'h00);
	wire [4:0] _exc_out_T_22 = ((_exc_out_T ? _conv_blocks_0_io_exc_6 : 5'h00) | (_exc_out_T_1 ? _conv_blocks_0_io_exc_5 : 5'h00)) | (_exc_out_T_2 ? _conv_blocks_0_io_exc_3 : 5'h00);
	wire [4:0] _exc_out_T_27 = (_GEN_0 ? _conv_blocks_1_io_exc_0 : 5'h00);
	wire [4:0] _exc_out_T_32 = ((_exc_out_T ? _conv_blocks_1_io_exc_2 : 5'h00) | (_exc_out_T_1 ? _conv_blocks_1_io_exc_1 : 5'h00)) | (_exc_out_T_2 ? _conv_blocks_1_io_exc_1 : 5'h00);
	wire [4:0] _exc_out_T_37 = (_GEN_1 ? _conv_blocks_1_io_exc_4 : 5'h00) | (_exc_out_T_2 ? _conv_blocks_1_io_exc_2 : 5'h00);
	wire [4:0] _exc_out_T_42 = ((_exc_out_T ? _conv_blocks_1_io_exc_6 : 5'h00) | (_exc_out_T_1 ? _conv_blocks_1_io_exc_5 : 5'h00)) | (_exc_out_T_2 ? _conv_blocks_1_io_exc_3 : 5'h00);
	FPConvBlock conv_blocks_0(
		.clock(clock),
		.reset(reset),
		.io_valid(io_pipe_0_valid),
		.io_in(_conv_blocks_1_io_in_T[63:0]),
		.io_in_eew(io_pipe_0_bits_rvs2_eew),
		.io_widen(io_pipe_0_bits_rs1[3]),
		.io_narrow(io_pipe_0_bits_rs1[4]),
		.io_signed(io_pipe_0_bits_rs1[0]),
		.io_frm(io_pipe_0_bits_rm[1:0]),
		.io_i2f(ctrl_i2f),
		.io_f2i(ctrl_f2i),
		.io_truncating(ctrl_truncating),
		.io_rto(io_pipe_0_bits_rs1[0]),
		.io_out(_conv_blocks_0_io_out),
		.io_exc_0(_conv_blocks_0_io_exc_0),
		.io_exc_1(_conv_blocks_0_io_exc_1),
		.io_exc_2(_conv_blocks_0_io_exc_2),
		.io_exc_3(_conv_blocks_0_io_exc_3),
		.io_exc_4(_conv_blocks_0_io_exc_4),
		.io_exc_5(_conv_blocks_0_io_exc_5),
		.io_exc_6(_conv_blocks_0_io_exc_6),
		.io_exc_7(_conv_blocks_0_io_exc_7)
	);
	FPConvBlock conv_blocks_1(
		.clock(clock),
		.reset(reset),
		.io_valid(io_pipe_0_valid),
		.io_in(_conv_blocks_1_io_in_T[127:64]),
		.io_in_eew(io_pipe_0_bits_rvs2_eew),
		.io_widen(io_pipe_0_bits_rs1[3]),
		.io_narrow(io_pipe_0_bits_rs1[4]),
		.io_signed(io_pipe_0_bits_rs1[0]),
		.io_frm(io_pipe_0_bits_rm[1:0]),
		.io_i2f(ctrl_i2f),
		.io_f2i(ctrl_f2i),
		.io_truncating(ctrl_truncating),
		.io_rto(io_pipe_0_bits_rs1[0]),
		.io_out(_conv_blocks_1_io_out),
		.io_exc_0(_conv_blocks_1_io_exc_0),
		.io_exc_1(_conv_blocks_1_io_exc_1),
		.io_exc_2(_conv_blocks_1_io_exc_2),
		.io_exc_3(_conv_blocks_1_io_exc_3),
		.io_exc_4(_conv_blocks_1_io_exc_4),
		.io_exc_5(_conv_blocks_1_io_exc_5),
		.io_exc_6(_conv_blocks_1_io_exc_6),
		.io_exc_7(_conv_blocks_1_io_exc_7)
	);
	assign io_set_fflags_valid = io_pipe_2_valid;
	assign io_set_fflags_bits = (((((((((((((((io_pipe_2_bits_wmask[0] & (~io_pipe_2_bits_rs1[4] | _GEN_0) ? _conv_blocks_0_io_exc_0 : 5'h00) | (io_pipe_2_bits_wmask[1] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_12 : _conv_blocks_0_io_exc_1) : 5'h00)) | (io_pipe_2_bits_wmask[2] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_17 : _conv_blocks_0_io_exc_2) : 5'h00)) | (io_pipe_2_bits_wmask[3] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_22 : _conv_blocks_0_io_exc_3) : 5'h00)) | (io_pipe_2_bits_wmask[4] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_27 : _conv_blocks_0_io_exc_4) : 5'h00)) | (io_pipe_2_bits_wmask[5] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_32 : _conv_blocks_0_io_exc_5) : 5'h00)) | (io_pipe_2_bits_wmask[6] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_37 : _conv_blocks_0_io_exc_6) : 5'h00)) | (io_pipe_2_bits_wmask[7] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_42 : _conv_blocks_0_io_exc_7) : 5'h00)) | (io_pipe_2_bits_wmask[8] ? (io_pipe_2_bits_rs1[4] ? (_GEN_0 ? _conv_blocks_0_io_exc_0 : 5'h00) : _conv_blocks_1_io_exc_0) : 5'h00)) | (io_pipe_2_bits_wmask[9] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_12 : _conv_blocks_1_io_exc_1) : 5'h00)) | (io_pipe_2_bits_wmask[10] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_17 : _conv_blocks_1_io_exc_2) : 5'h00)) | (io_pipe_2_bits_wmask[11] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_22 : _conv_blocks_1_io_exc_3) : 5'h00)) | (io_pipe_2_bits_wmask[12] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_27 : _conv_blocks_1_io_exc_4) : 5'h00)) | (io_pipe_2_bits_wmask[13] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_32 : _conv_blocks_1_io_exc_5) : 5'h00)) | (io_pipe_2_bits_wmask[14] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_37 : _conv_blocks_1_io_exc_6) : 5'h00)) | (io_pipe_2_bits_wmask[15] ? (io_pipe_2_bits_rs1[4] ? _exc_out_T_42 : _conv_blocks_1_io_exc_7) : 5'h00);
	assign io_write_valid = io_pipe_2_valid;
	assign io_write_bits_eg = io_pipe_2_bits_wvd_eg;
	assign io_write_bits_data = (io_pipe_2_bits_rs1[4] ? {2 {((_exc_out_T ? {_conv_blocks_1_io_out[55:48], _conv_blocks_1_io_out[39:32], _conv_blocks_1_io_out[23:16], _conv_blocks_1_io_out[7:0], _conv_blocks_0_io_out[55:48], _conv_blocks_0_io_out[39:32], _conv_blocks_0_io_out[23:16], _conv_blocks_0_io_out[7:0]} : 64'h0000000000000000) | (_exc_out_T_1 ? {_conv_blocks_1_io_out[47:32], _conv_blocks_1_io_out[15:0], _conv_blocks_0_io_out[47:32], _conv_blocks_0_io_out[15:0]} : 64'h0000000000000000)) | (_exc_out_T_2 ? {_conv_blocks_1_io_out[31:0], _conv_blocks_0_io_out[31:0]} : 64'h0000000000000000)}} : {_conv_blocks_1_io_out, _conv_blocks_0_io_out});
	assign io_write_bits_mask = {{8 {io_pipe_2_bits_wmask[15]}}, {8 {io_pipe_2_bits_wmask[14]}}, {8 {io_pipe_2_bits_wmask[13]}}, {8 {io_pipe_2_bits_wmask[12]}}, {8 {io_pipe_2_bits_wmask[11]}}, {8 {io_pipe_2_bits_wmask[10]}}, {8 {io_pipe_2_bits_wmask[9]}}, {8 {io_pipe_2_bits_wmask[8]}}, {8 {io_pipe_2_bits_wmask[7]}}, {8 {io_pipe_2_bits_wmask[6]}}, {8 {io_pipe_2_bits_wmask[5]}}, {8 {io_pipe_2_bits_wmask[4]}}, {8 {io_pipe_2_bits_wmask[3]}}, {8 {io_pipe_2_bits_wmask[2]}}, {8 {io_pipe_2_bits_wmask[1]}}, {8 {io_pipe_2_bits_wmask[0]}}};
endmodule
module FPDivSqrt (
	clock,
	reset,
	io_stall,
	io_iss_valid,
	io_iss_op_rvs2_eew,
	io_iss_op_rvd_eew,
	io_iss_op_sew,
	io_iss_op_rm,
	io_iss_op_wvd_eg,
	io_iss_op_funct3,
	io_iss_op_funct6,
	io_iss_op_rs1,
	io_iss_op_rs2,
	io_iss_op_wmask,
	io_iss_op_rvs1_elem,
	io_iss_op_rvs2_elem,
	io_set_fflags_valid,
	io_set_fflags_bits,
	io_write_ready,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_hazard_valid,
	io_hazard_bits_eg,
	io_busy
);
	input clock;
	input reset;
	output wire io_stall;
	input io_iss_valid;
	input [1:0] io_iss_op_rvs2_eew;
	input [1:0] io_iss_op_rvd_eew;
	input [1:0] io_iss_op_sew;
	input [2:0] io_iss_op_rm;
	input [5:0] io_iss_op_wvd_eg;
	input [2:0] io_iss_op_funct3;
	input [5:0] io_iss_op_funct6;
	input [4:0] io_iss_op_rs1;
	input [4:0] io_iss_op_rs2;
	input [15:0] io_iss_op_wmask;
	input [63:0] io_iss_op_rvs1_elem;
	input [63:0] io_iss_op_rvs2_elem;
	output wire io_set_fflags_valid;
	output wire [4:0] io_set_fflags_bits;
	input io_write_ready;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	output wire io_hazard_valid;
	output wire [5:0] io_hazard_bits_eg;
	output wire io_busy;
	wire io_write_valid_0;
	wire last;
	wire [1:0] _div_op_T_6;
	wire [63:0] _rec7_io_out;
	wire [4:0] _rec7_io_exc;
	wire [63:0] _recSqrt7_io_out;
	wire [4:0] _recSqrt7_io_exc;
	wire _divSqrts_2_io_outValid_div;
	wire _divSqrts_2_io_outValid_sqrt;
	wire [16:0] _divSqrts_2_io_out;
	wire [4:0] _divSqrts_2_io_exceptionFlags;
	wire _divSqrts_1_io_outValid_div;
	wire _divSqrts_1_io_outValid_sqrt;
	wire [32:0] _divSqrts_1_io_out;
	wire [4:0] _divSqrts_1_io_exceptionFlags;
	wire _divSqrts_0_io_outValid_div;
	wire _divSqrts_0_io_outValid_sqrt;
	wire [64:0] _divSqrts_0_io_out;
	wire [4:0] _divSqrts_0_io_exceptionFlags;
	reg valid;
	reg [1:0] op_rvs2_eew;
	reg [1:0] op_rvd_eew;
	reg [1:0] op_sew;
	reg [2:0] op_rm;
	reg [5:0] op_wvd_eg;
	reg [2:0] op_funct3;
	reg [5:0] op_funct6;
	reg [4:0] op_rs1;
	reg [4:0] op_rs2;
	reg [15:0] op_wmask;
	reg [63:0] op_rvs1_elem;
	reg [63:0] op_rvs2_elem;
	wire _vfrec7_inst_T = op_funct3 == 3'h1;
	wire _vfrec7_inst_T_1 = op_funct3 == 3'h5;
	wire [6:0] _div_op_WIRE = {1'h0, op_funct6};
	wire [6:0] _div_op_T_3 = (_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40);
	assign _div_op_T_6 = {_div_op_T_3 == 7'h21, _div_op_T_3 == 7'h20};
	reg iss_fire_pipe;
	reg iss_fire_pipe2;
	reg iss_fire_pipe3;
	reg divSqrt_outs_divSqrts_0_io_inValid_REG;
	reg divSqrt_outs_divSqrts_0_io_inValid_REG_1;
	reg [64:0] divSqrt_outs_recvs1;
	reg [64:0] divSqrt_outs_recvs2;
	reg divSqrt_outs_divSqrts_0_io_a_REG;
	reg [64:0] divSqrt_outs_divSqrts_0_io_a_REG_1;
	reg divSqrt_outs_divSqrts_0_io_b_REG;
	reg [64:0] divSqrt_outs_divSqrts_0_io_b_REG_1;
	reg divSqrt_outs_divSqrts_1_io_inValid_REG;
	reg divSqrt_outs_divSqrts_1_io_inValid_REG_1;
	reg [32:0] divSqrt_outs_recvs1_1;
	reg [32:0] divSqrt_outs_recvs2_1;
	reg divSqrt_outs_divSqrts_1_io_a_REG;
	reg [32:0] divSqrt_outs_divSqrts_1_io_a_REG_1;
	reg divSqrt_outs_divSqrts_1_io_b_REG;
	reg [32:0] divSqrt_outs_divSqrts_1_io_b_REG_1;
	reg divSqrt_outs_divSqrts_2_io_inValid_REG;
	reg divSqrt_outs_divSqrts_2_io_inValid_REG_1;
	reg [16:0] divSqrt_outs_recvs1_2;
	reg [16:0] divSqrt_outs_recvs2_2;
	reg divSqrt_outs_divSqrts_2_io_a_REG;
	reg [16:0] divSqrt_outs_divSqrts_2_io_a_REG_1;
	reg divSqrt_outs_divSqrts_2_io_b_REG;
	reg [16:0] divSqrt_outs_divSqrts_2_io_b_REG_1;
	reg [4:0] divsqrt_exc;
	reg [63:0] divsqrt_reg;
	reg divsqrt_valid;
	assign last = io_write_ready & io_write_valid_0;
	wire vfclass_inst = ((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & (op_rs1 == 5'h10);
	wire vfrsqrt7_inst = ((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & (op_rs1 == 5'h04);
	wire vfrec7_inst = ((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & (op_rs1 == 5'h05);
	reg est_valid;
	reg est_wait;
	reg [63:0] est_data;
	reg [4:0] est_exc;
	wire _io_write_valid_T = valid & ((vfclass_inst | vfrsqrt7_inst) | vfrec7_inst);
	assign io_write_valid_0 = (_io_write_valid_T & est_valid) | divsqrt_valid;
	wire divSqrt_outs_rawIn_isInf = &_divSqrts_0_io_out[63:62] & ~_divSqrts_0_io_out[61];
	wire divSqrt_outs_isSubnormal = $signed({1'h0, _divSqrts_0_io_out[63:52]}) < 13'sh0402;
	wire divSqrt_outs_rawIn_1_isInf = &_divSqrts_1_io_out[31:30] & ~_divSqrts_1_io_out[29];
	wire divSqrt_outs_isSubnormal_1 = $signed({1'h0, _divSqrts_1_io_out[31:23]}) < 10'sh082;
	wire [7:0] divSqrt_outs_expOut_1 = (divSqrt_outs_isSubnormal_1 ? 8'h00 : _divSqrts_1_io_out[30:23] + 8'h7f) | {8 {(&_divSqrts_1_io_out[31:30] & _divSqrts_1_io_out[29]) | divSqrt_outs_rawIn_1_isInf}};
	wire [23:0] _divSqrt_outs_denormFract_T_3 = {1'h0, |_divSqrts_1_io_out[31:29], _divSqrts_1_io_out[22:1]} >> (5'h01 - _divSqrts_1_io_out[27:23]);
	wire [22:0] divSqrt_outs_fractOut_1 = (divSqrt_outs_isSubnormal_1 ? _divSqrt_outs_denormFract_T_3[22:0] : (divSqrt_outs_rawIn_1_isInf ? 23'h000000 : _divSqrts_1_io_out[22:0]));
	wire divSqrt_outs_rawIn_2_isInf = &_divSqrts_2_io_out[15:14] & ~_divSqrts_2_io_out[13];
	wire divSqrt_outs_isSubnormal_2 = $signed({1'h0, _divSqrts_2_io_out[15:10]}) < 7'sh12;
	wire [4:0] divSqrt_outs_expOut_2 = (divSqrt_outs_isSubnormal_2 ? 5'h00 : _divSqrts_2_io_out[14:10] + 5'h0f) | {5 {(&_divSqrts_2_io_out[15:14] & _divSqrts_2_io_out[13]) | divSqrt_outs_rawIn_2_isInf}};
	wire [10:0] _divSqrt_outs_denormFract_T_5 = {1'h0, |_divSqrts_2_io_out[15:13], _divSqrts_2_io_out[9:1]} >> (4'h1 - _divSqrts_2_io_out[13:10]);
	wire [9:0] divSqrt_outs_fractOut_2 = (divSqrt_outs_isSubnormal_2 ? _divSqrt_outs_denormFract_T_5[9:0] : (divSqrt_outs_rawIn_2_isInf ? 10'h000 : _divSqrts_2_io_out[9:0]));
	wire [52:0] _divSqrt_outs_denormFract_T_1 = {1'h0, |_divSqrts_0_io_out[63:61], _divSqrts_0_io_out[51:1]} >> (6'h01 - _divSqrts_0_io_out[57:52]);
	wire gen_vfclass_rawIn_isZeroExpIn = op_rvs2_elem[14:10] == 5'h00;
	wire [3:0] gen_vfclass_rawIn_normDist = (op_rvs2_elem[9] ? 4'h0 : (op_rvs2_elem[8] ? 4'h1 : (op_rvs2_elem[7] ? 4'h2 : (op_rvs2_elem[6] ? 4'h3 : (op_rvs2_elem[5] ? 4'h4 : (op_rvs2_elem[4] ? 4'h5 : (op_rvs2_elem[3] ? 4'h6 : (op_rvs2_elem[2] ? 4'h7 : {3'h4, ~op_rvs2_elem[1]}))))))));
	wire [5:0] _gen_vfclass_rawIn_adjustedExp_T_4 = (gen_vfclass_rawIn_isZeroExpIn ? {2'h3, ~gen_vfclass_rawIn_normDist} : {1'h0, op_rvs2_elem[14:10]}) + {4'h4, (gen_vfclass_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [24:0] _gen_vfclass_rawIn_subnormFract_T = {15'h0000, op_rvs2_elem[9:0]} << gen_vfclass_rawIn_normDist;
	wire _gen_vfclass_rawIn_out_sig_T_2 = (gen_vfclass_rawIn_isZeroExpIn ? _gen_vfclass_rawIn_subnormFract_T[8] : op_rvs2_elem[9]);
	wire [2:0] _gen_vfclass_T_3 = (gen_vfclass_rawIn_isZeroExpIn & ~(|op_rvs2_elem[9:0]) ? 3'h0 : _gen_vfclass_rawIn_adjustedExp_T_4[5:3]);
	wire _gen_vfclass_isInf_T = _gen_vfclass_T_3[0] | (&_gen_vfclass_rawIn_adjustedExp_T_4[5:4] & |op_rvs2_elem[9:0]);
	wire [2:0] gen_vfclass_code = {_gen_vfclass_T_3[2:1], _gen_vfclass_isInf_T};
	wire _gen_vfclass_isNormal_T = _gen_vfclass_T_3[2:1] == 2'h1;
	wire gen_vfclass_isSubnormal = (gen_vfclass_code == 3'h1) | (_gen_vfclass_isNormal_T & ({_gen_vfclass_isInf_T, _gen_vfclass_rawIn_adjustedExp_T_4[2:0]} < 4'h2));
	wire gen_vfclass_isNormal = (_gen_vfclass_isNormal_T & |{_gen_vfclass_isInf_T, _gen_vfclass_rawIn_adjustedExp_T_4[2:1]}) | (_gen_vfclass_T_3[2:1] == 2'h2);
	wire gen_vfclass_isZero = gen_vfclass_code == 3'h0;
	wire gen_vfclass_isInf = &_gen_vfclass_T_3[2:1] & ~_gen_vfclass_isInf_T;
	wire gen_vfclass_isSNaN = &gen_vfclass_code & ~_gen_vfclass_rawIn_out_sig_T_2;
	wire gen_vfclass_isQNaN = &gen_vfclass_code & _gen_vfclass_rawIn_out_sig_T_2;
	wire _gen_vfclass_T_12 = gen_vfclass_isInf & ~op_rvs2_elem[15];
	wire _gen_vfclass_T_14 = gen_vfclass_isNormal & ~op_rvs2_elem[15];
	wire _gen_vfclass_T_16 = gen_vfclass_isSubnormal & ~op_rvs2_elem[15];
	wire _gen_vfclass_T_18 = gen_vfclass_isZero & ~op_rvs2_elem[15];
	wire _gen_vfclass_T_19 = gen_vfclass_isZero & op_rvs2_elem[15];
	wire _gen_vfclass_T_20 = gen_vfclass_isSubnormal & op_rvs2_elem[15];
	wire _gen_vfclass_T_21 = gen_vfclass_isNormal & op_rvs2_elem[15];
	wire _gen_vfclass_T_22 = gen_vfclass_isInf & op_rvs2_elem[15];
	wire gen_vfclass_rawIn_isZeroExpIn_1 = op_rvs2_elem[30:23] == 8'h00;
	wire [4:0] gen_vfclass_rawIn_normDist_1 = (op_rvs2_elem[22] ? 5'h00 : (op_rvs2_elem[21] ? 5'h01 : (op_rvs2_elem[20] ? 5'h02 : (op_rvs2_elem[19] ? 5'h03 : (op_rvs2_elem[18] ? 5'h04 : (op_rvs2_elem[17] ? 5'h05 : (op_rvs2_elem[16] ? 5'h06 : (op_rvs2_elem[15] ? 5'h07 : (op_rvs2_elem[14] ? 5'h08 : (op_rvs2_elem[13] ? 5'h09 : (op_rvs2_elem[12] ? 5'h0a : (op_rvs2_elem[11] ? 5'h0b : (op_rvs2_elem[10] ? 5'h0c : (op_rvs2_elem[9] ? 5'h0d : (op_rvs2_elem[8] ? 5'h0e : (op_rvs2_elem[7] ? 5'h0f : (op_rvs2_elem[6] ? 5'h10 : (op_rvs2_elem[5] ? 5'h11 : (op_rvs2_elem[4] ? 5'h12 : (op_rvs2_elem[3] ? 5'h13 : (op_rvs2_elem[2] ? 5'h14 : (op_rvs2_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _gen_vfclass_rawIn_adjustedExp_T_9 = (gen_vfclass_rawIn_isZeroExpIn_1 ? {4'hf, ~gen_vfclass_rawIn_normDist_1} : {1'h0, op_rvs2_elem[30:23]}) + {7'h20, (gen_vfclass_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire [53:0] _gen_vfclass_rawIn_subnormFract_T_2 = {31'h00000000, op_rvs2_elem[22:0]} << gen_vfclass_rawIn_normDist_1;
	wire _gen_vfclass_rawIn_out_sig_T_6 = (gen_vfclass_rawIn_isZeroExpIn_1 ? _gen_vfclass_rawIn_subnormFract_T_2[21] : op_rvs2_elem[22]);
	wire [2:0] _gen_vfclass_T_30 = (gen_vfclass_rawIn_isZeroExpIn_1 & ~(|op_rvs2_elem[22:0]) ? 3'h0 : _gen_vfclass_rawIn_adjustedExp_T_9[8:6]);
	wire _gen_vfclass_isInf_T_2 = _gen_vfclass_T_30[0] | (&_gen_vfclass_rawIn_adjustedExp_T_9[8:7] & |op_rvs2_elem[22:0]);
	wire [2:0] gen_vfclass_code_1 = {_gen_vfclass_T_30[2:1], _gen_vfclass_isInf_T_2};
	wire _gen_vfclass_isNormal_T_4 = _gen_vfclass_T_30[2:1] == 2'h1;
	wire gen_vfclass_isSubnormal_1 = (gen_vfclass_code_1 == 3'h1) | (_gen_vfclass_isNormal_T_4 & ({_gen_vfclass_isInf_T_2, _gen_vfclass_rawIn_adjustedExp_T_9[5:0]} < 7'h02));
	wire gen_vfclass_isNormal_1 = (_gen_vfclass_isNormal_T_4 & |{_gen_vfclass_isInf_T_2, _gen_vfclass_rawIn_adjustedExp_T_9[5:1]}) | (_gen_vfclass_T_30[2:1] == 2'h2);
	wire gen_vfclass_isZero_1 = gen_vfclass_code_1 == 3'h0;
	wire gen_vfclass_isInf_1 = &_gen_vfclass_T_30[2:1] & ~_gen_vfclass_isInf_T_2;
	wire gen_vfclass_isSNaN_1 = &gen_vfclass_code_1 & ~_gen_vfclass_rawIn_out_sig_T_6;
	wire gen_vfclass_isQNaN_1 = &gen_vfclass_code_1 & _gen_vfclass_rawIn_out_sig_T_6;
	wire _gen_vfclass_T_39 = gen_vfclass_isInf_1 & ~op_rvs2_elem[31];
	wire _gen_vfclass_T_41 = gen_vfclass_isNormal_1 & ~op_rvs2_elem[31];
	wire _gen_vfclass_T_43 = gen_vfclass_isSubnormal_1 & ~op_rvs2_elem[31];
	wire _gen_vfclass_T_45 = gen_vfclass_isZero_1 & ~op_rvs2_elem[31];
	wire _gen_vfclass_T_46 = gen_vfclass_isZero_1 & op_rvs2_elem[31];
	wire _gen_vfclass_T_47 = gen_vfclass_isSubnormal_1 & op_rvs2_elem[31];
	wire _gen_vfclass_T_48 = gen_vfclass_isNormal_1 & op_rvs2_elem[31];
	wire _gen_vfclass_T_49 = gen_vfclass_isInf_1 & op_rvs2_elem[31];
	wire gen_vfclass_rawIn_isZeroExpIn_2 = op_rvs2_elem[62:52] == 11'h000;
	wire [5:0] gen_vfclass_rawIn_normDist_2 = (op_rvs2_elem[51] ? 6'h00 : (op_rvs2_elem[50] ? 6'h01 : (op_rvs2_elem[49] ? 6'h02 : (op_rvs2_elem[48] ? 6'h03 : (op_rvs2_elem[47] ? 6'h04 : (op_rvs2_elem[46] ? 6'h05 : (op_rvs2_elem[45] ? 6'h06 : (op_rvs2_elem[44] ? 6'h07 : (op_rvs2_elem[43] ? 6'h08 : (op_rvs2_elem[42] ? 6'h09 : (op_rvs2_elem[41] ? 6'h0a : (op_rvs2_elem[40] ? 6'h0b : (op_rvs2_elem[39] ? 6'h0c : (op_rvs2_elem[38] ? 6'h0d : (op_rvs2_elem[37] ? 6'h0e : (op_rvs2_elem[36] ? 6'h0f : (op_rvs2_elem[35] ? 6'h10 : (op_rvs2_elem[34] ? 6'h11 : (op_rvs2_elem[33] ? 6'h12 : (op_rvs2_elem[32] ? 6'h13 : (op_rvs2_elem[31] ? 6'h14 : (op_rvs2_elem[30] ? 6'h15 : (op_rvs2_elem[29] ? 6'h16 : (op_rvs2_elem[28] ? 6'h17 : (op_rvs2_elem[27] ? 6'h18 : (op_rvs2_elem[26] ? 6'h19 : (op_rvs2_elem[25] ? 6'h1a : (op_rvs2_elem[24] ? 6'h1b : (op_rvs2_elem[23] ? 6'h1c : (op_rvs2_elem[22] ? 6'h1d : (op_rvs2_elem[21] ? 6'h1e : (op_rvs2_elem[20] ? 6'h1f : (op_rvs2_elem[19] ? 6'h20 : (op_rvs2_elem[18] ? 6'h21 : (op_rvs2_elem[17] ? 6'h22 : (op_rvs2_elem[16] ? 6'h23 : (op_rvs2_elem[15] ? 6'h24 : (op_rvs2_elem[14] ? 6'h25 : (op_rvs2_elem[13] ? 6'h26 : (op_rvs2_elem[12] ? 6'h27 : (op_rvs2_elem[11] ? 6'h28 : (op_rvs2_elem[10] ? 6'h29 : (op_rvs2_elem[9] ? 6'h2a : (op_rvs2_elem[8] ? 6'h2b : (op_rvs2_elem[7] ? 6'h2c : (op_rvs2_elem[6] ? 6'h2d : (op_rvs2_elem[5] ? 6'h2e : (op_rvs2_elem[4] ? 6'h2f : (op_rvs2_elem[3] ? 6'h30 : (op_rvs2_elem[2] ? 6'h31 : {5'h19, ~op_rvs2_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _gen_vfclass_rawIn_adjustedExp_T_14 = (gen_vfclass_rawIn_isZeroExpIn_2 ? {6'h3f, ~gen_vfclass_rawIn_normDist_2} : {1'h0, op_rvs2_elem[62:52]}) + {10'h100, (gen_vfclass_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire [114:0] _gen_vfclass_rawIn_subnormFract_T_4 = {63'h0000000000000000, op_rvs2_elem[51:0]} << gen_vfclass_rawIn_normDist_2;
	wire _gen_vfclass_rawIn_out_sig_T_10 = (gen_vfclass_rawIn_isZeroExpIn_2 ? _gen_vfclass_rawIn_subnormFract_T_4[50] : op_rvs2_elem[51]);
	wire [2:0] _gen_vfclass_T_56 = (gen_vfclass_rawIn_isZeroExpIn_2 & ~(|op_rvs2_elem[51:0]) ? 3'h0 : _gen_vfclass_rawIn_adjustedExp_T_14[11:9]);
	wire _gen_vfclass_isInf_T_4 = _gen_vfclass_T_56[0] | (&_gen_vfclass_rawIn_adjustedExp_T_14[11:10] & |op_rvs2_elem[51:0]);
	wire [2:0] gen_vfclass_code_2 = {_gen_vfclass_T_56[2:1], _gen_vfclass_isInf_T_4};
	wire _gen_vfclass_isNormal_T_8 = _gen_vfclass_T_56[2:1] == 2'h1;
	wire gen_vfclass_isSubnormal_2 = (gen_vfclass_code_2 == 3'h1) | (_gen_vfclass_isNormal_T_8 & ({_gen_vfclass_isInf_T_4, _gen_vfclass_rawIn_adjustedExp_T_14[8:0]} < 10'h002));
	wire gen_vfclass_isNormal_2 = (_gen_vfclass_isNormal_T_8 & |{_gen_vfclass_isInf_T_4, _gen_vfclass_rawIn_adjustedExp_T_14[8:1]}) | (_gen_vfclass_T_56[2:1] == 2'h2);
	wire gen_vfclass_isZero_2 = gen_vfclass_code_2 == 3'h0;
	wire gen_vfclass_isInf_2 = &_gen_vfclass_T_56[2:1] & ~_gen_vfclass_isInf_T_4;
	wire [1:0] _decode_andMatrixOutputs_T_9 = {op_funct6[0], ~op_funct6[1]};
	wire _divSqrt_outs_divSqrts_2_io_inValid_T_6 = op_rs1 == 5'h00;
	wire divSqrt_outs_recvs1_rawIn_isZeroExpIn = op_rvs1_elem[62:52] == 11'h000;
	wire [5:0] divSqrt_outs_recvs1_rawIn_normDist = (op_rvs1_elem[51] ? 6'h00 : (op_rvs1_elem[50] ? 6'h01 : (op_rvs1_elem[49] ? 6'h02 : (op_rvs1_elem[48] ? 6'h03 : (op_rvs1_elem[47] ? 6'h04 : (op_rvs1_elem[46] ? 6'h05 : (op_rvs1_elem[45] ? 6'h06 : (op_rvs1_elem[44] ? 6'h07 : (op_rvs1_elem[43] ? 6'h08 : (op_rvs1_elem[42] ? 6'h09 : (op_rvs1_elem[41] ? 6'h0a : (op_rvs1_elem[40] ? 6'h0b : (op_rvs1_elem[39] ? 6'h0c : (op_rvs1_elem[38] ? 6'h0d : (op_rvs1_elem[37] ? 6'h0e : (op_rvs1_elem[36] ? 6'h0f : (op_rvs1_elem[35] ? 6'h10 : (op_rvs1_elem[34] ? 6'h11 : (op_rvs1_elem[33] ? 6'h12 : (op_rvs1_elem[32] ? 6'h13 : (op_rvs1_elem[31] ? 6'h14 : (op_rvs1_elem[30] ? 6'h15 : (op_rvs1_elem[29] ? 6'h16 : (op_rvs1_elem[28] ? 6'h17 : (op_rvs1_elem[27] ? 6'h18 : (op_rvs1_elem[26] ? 6'h19 : (op_rvs1_elem[25] ? 6'h1a : (op_rvs1_elem[24] ? 6'h1b : (op_rvs1_elem[23] ? 6'h1c : (op_rvs1_elem[22] ? 6'h1d : (op_rvs1_elem[21] ? 6'h1e : (op_rvs1_elem[20] ? 6'h1f : (op_rvs1_elem[19] ? 6'h20 : (op_rvs1_elem[18] ? 6'h21 : (op_rvs1_elem[17] ? 6'h22 : (op_rvs1_elem[16] ? 6'h23 : (op_rvs1_elem[15] ? 6'h24 : (op_rvs1_elem[14] ? 6'h25 : (op_rvs1_elem[13] ? 6'h26 : (op_rvs1_elem[12] ? 6'h27 : (op_rvs1_elem[11] ? 6'h28 : (op_rvs1_elem[10] ? 6'h29 : (op_rvs1_elem[9] ? 6'h2a : (op_rvs1_elem[8] ? 6'h2b : (op_rvs1_elem[7] ? 6'h2c : (op_rvs1_elem[6] ? 6'h2d : (op_rvs1_elem[5] ? 6'h2e : (op_rvs1_elem[4] ? 6'h2f : (op_rvs1_elem[3] ? 6'h30 : (op_rvs1_elem[2] ? 6'h31 : {5'h19, ~op_rvs1_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _divSqrt_outs_recvs1_rawIn_adjustedExp_T_4 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn ? {6'h3f, ~divSqrt_outs_recvs1_rawIn_normDist} : {1'h0, op_rvs1_elem[62:52]}) + {10'h100, (divSqrt_outs_recvs1_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs1_T_1 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn & ~(|op_rvs1_elem[51:0]) ? 3'h0 : _divSqrt_outs_recvs1_rawIn_adjustedExp_T_4[11:9]);
	wire divSqrt_outs_recvs2_rawIn_isZeroExpIn = op_rvs2_elem[62:52] == 11'h000;
	wire [5:0] divSqrt_outs_recvs2_rawIn_normDist = (op_rvs2_elem[51] ? 6'h00 : (op_rvs2_elem[50] ? 6'h01 : (op_rvs2_elem[49] ? 6'h02 : (op_rvs2_elem[48] ? 6'h03 : (op_rvs2_elem[47] ? 6'h04 : (op_rvs2_elem[46] ? 6'h05 : (op_rvs2_elem[45] ? 6'h06 : (op_rvs2_elem[44] ? 6'h07 : (op_rvs2_elem[43] ? 6'h08 : (op_rvs2_elem[42] ? 6'h09 : (op_rvs2_elem[41] ? 6'h0a : (op_rvs2_elem[40] ? 6'h0b : (op_rvs2_elem[39] ? 6'h0c : (op_rvs2_elem[38] ? 6'h0d : (op_rvs2_elem[37] ? 6'h0e : (op_rvs2_elem[36] ? 6'h0f : (op_rvs2_elem[35] ? 6'h10 : (op_rvs2_elem[34] ? 6'h11 : (op_rvs2_elem[33] ? 6'h12 : (op_rvs2_elem[32] ? 6'h13 : (op_rvs2_elem[31] ? 6'h14 : (op_rvs2_elem[30] ? 6'h15 : (op_rvs2_elem[29] ? 6'h16 : (op_rvs2_elem[28] ? 6'h17 : (op_rvs2_elem[27] ? 6'h18 : (op_rvs2_elem[26] ? 6'h19 : (op_rvs2_elem[25] ? 6'h1a : (op_rvs2_elem[24] ? 6'h1b : (op_rvs2_elem[23] ? 6'h1c : (op_rvs2_elem[22] ? 6'h1d : (op_rvs2_elem[21] ? 6'h1e : (op_rvs2_elem[20] ? 6'h1f : (op_rvs2_elem[19] ? 6'h20 : (op_rvs2_elem[18] ? 6'h21 : (op_rvs2_elem[17] ? 6'h22 : (op_rvs2_elem[16] ? 6'h23 : (op_rvs2_elem[15] ? 6'h24 : (op_rvs2_elem[14] ? 6'h25 : (op_rvs2_elem[13] ? 6'h26 : (op_rvs2_elem[12] ? 6'h27 : (op_rvs2_elem[11] ? 6'h28 : (op_rvs2_elem[10] ? 6'h29 : (op_rvs2_elem[9] ? 6'h2a : (op_rvs2_elem[8] ? 6'h2b : (op_rvs2_elem[7] ? 6'h2c : (op_rvs2_elem[6] ? 6'h2d : (op_rvs2_elem[5] ? 6'h2e : (op_rvs2_elem[4] ? 6'h2f : (op_rvs2_elem[3] ? 6'h30 : (op_rvs2_elem[2] ? 6'h31 : {5'h19, ~op_rvs2_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [11:0] _divSqrt_outs_recvs2_rawIn_adjustedExp_T_4 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn ? {6'h3f, ~divSqrt_outs_recvs2_rawIn_normDist} : {1'h0, op_rvs2_elem[62:52]}) + {10'h100, (divSqrt_outs_recvs2_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs2_T_1 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn & ~(|op_rvs2_elem[51:0]) ? 3'h0 : _divSqrt_outs_recvs2_rawIn_adjustedExp_T_4[11:9]);
	wire divSqrt_outs_recvs1_rawIn_isZeroExpIn_1 = op_rvs1_elem[30:23] == 8'h00;
	wire [4:0] divSqrt_outs_recvs1_rawIn_normDist_1 = (op_rvs1_elem[22] ? 5'h00 : (op_rvs1_elem[21] ? 5'h01 : (op_rvs1_elem[20] ? 5'h02 : (op_rvs1_elem[19] ? 5'h03 : (op_rvs1_elem[18] ? 5'h04 : (op_rvs1_elem[17] ? 5'h05 : (op_rvs1_elem[16] ? 5'h06 : (op_rvs1_elem[15] ? 5'h07 : (op_rvs1_elem[14] ? 5'h08 : (op_rvs1_elem[13] ? 5'h09 : (op_rvs1_elem[12] ? 5'h0a : (op_rvs1_elem[11] ? 5'h0b : (op_rvs1_elem[10] ? 5'h0c : (op_rvs1_elem[9] ? 5'h0d : (op_rvs1_elem[8] ? 5'h0e : (op_rvs1_elem[7] ? 5'h0f : (op_rvs1_elem[6] ? 5'h10 : (op_rvs1_elem[5] ? 5'h11 : (op_rvs1_elem[4] ? 5'h12 : (op_rvs1_elem[3] ? 5'h13 : (op_rvs1_elem[2] ? 5'h14 : (op_rvs1_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _divSqrt_outs_recvs1_rawIn_adjustedExp_T_9 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn_1 ? {4'hf, ~divSqrt_outs_recvs1_rawIn_normDist_1} : {1'h0, op_rvs1_elem[30:23]}) + {7'h20, (divSqrt_outs_recvs1_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs1_T_10 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn_1 & ~(|op_rvs1_elem[22:0]) ? 3'h0 : _divSqrt_outs_recvs1_rawIn_adjustedExp_T_9[8:6]);
	wire divSqrt_outs_recvs2_rawIn_isZeroExpIn_1 = op_rvs2_elem[30:23] == 8'h00;
	wire [4:0] divSqrt_outs_recvs2_rawIn_normDist_1 = (op_rvs2_elem[22] ? 5'h00 : (op_rvs2_elem[21] ? 5'h01 : (op_rvs2_elem[20] ? 5'h02 : (op_rvs2_elem[19] ? 5'h03 : (op_rvs2_elem[18] ? 5'h04 : (op_rvs2_elem[17] ? 5'h05 : (op_rvs2_elem[16] ? 5'h06 : (op_rvs2_elem[15] ? 5'h07 : (op_rvs2_elem[14] ? 5'h08 : (op_rvs2_elem[13] ? 5'h09 : (op_rvs2_elem[12] ? 5'h0a : (op_rvs2_elem[11] ? 5'h0b : (op_rvs2_elem[10] ? 5'h0c : (op_rvs2_elem[9] ? 5'h0d : (op_rvs2_elem[8] ? 5'h0e : (op_rvs2_elem[7] ? 5'h0f : (op_rvs2_elem[6] ? 5'h10 : (op_rvs2_elem[5] ? 5'h11 : (op_rvs2_elem[4] ? 5'h12 : (op_rvs2_elem[3] ? 5'h13 : (op_rvs2_elem[2] ? 5'h14 : (op_rvs2_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [8:0] _divSqrt_outs_recvs2_rawIn_adjustedExp_T_9 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn_1 ? {4'hf, ~divSqrt_outs_recvs2_rawIn_normDist_1} : {1'h0, op_rvs2_elem[30:23]}) + {7'h20, (divSqrt_outs_recvs2_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs2_T_10 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn_1 & ~(|op_rvs2_elem[22:0]) ? 3'h0 : _divSqrt_outs_recvs2_rawIn_adjustedExp_T_9[8:6]);
	wire divSqrt_outs_recvs1_rawIn_isZeroExpIn_2 = op_rvs1_elem[14:10] == 5'h00;
	wire [3:0] divSqrt_outs_recvs1_rawIn_normDist_2 = (op_rvs1_elem[9] ? 4'h0 : (op_rvs1_elem[8] ? 4'h1 : (op_rvs1_elem[7] ? 4'h2 : (op_rvs1_elem[6] ? 4'h3 : (op_rvs1_elem[5] ? 4'h4 : (op_rvs1_elem[4] ? 4'h5 : (op_rvs1_elem[3] ? 4'h6 : (op_rvs1_elem[2] ? 4'h7 : {3'h4, ~op_rvs1_elem[1]}))))))));
	wire [5:0] _divSqrt_outs_recvs1_rawIn_adjustedExp_T_14 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn_2 ? {2'h3, ~divSqrt_outs_recvs1_rawIn_normDist_2} : {1'h0, op_rvs1_elem[14:10]}) + {4'h4, (divSqrt_outs_recvs1_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs1_T_19 = (divSqrt_outs_recvs1_rawIn_isZeroExpIn_2 & ~(|op_rvs1_elem[9:0]) ? 3'h0 : _divSqrt_outs_recvs1_rawIn_adjustedExp_T_14[5:3]);
	wire divSqrt_outs_recvs2_rawIn_isZeroExpIn_2 = op_rvs2_elem[14:10] == 5'h00;
	wire [3:0] divSqrt_outs_recvs2_rawIn_normDist_2 = (op_rvs2_elem[9] ? 4'h0 : (op_rvs2_elem[8] ? 4'h1 : (op_rvs2_elem[7] ? 4'h2 : (op_rvs2_elem[6] ? 4'h3 : (op_rvs2_elem[5] ? 4'h4 : (op_rvs2_elem[4] ? 4'h5 : (op_rvs2_elem[3] ? 4'h6 : (op_rvs2_elem[2] ? 4'h7 : {3'h4, ~op_rvs2_elem[1]}))))))));
	wire [5:0] _divSqrt_outs_recvs2_rawIn_adjustedExp_T_14 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn_2 ? {2'h3, ~divSqrt_outs_recvs2_rawIn_normDist_2} : {1'h0, op_rvs2_elem[14:10]}) + {4'h4, (divSqrt_outs_recvs2_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire [2:0] _divSqrt_outs_recvs2_T_19 = (divSqrt_outs_recvs2_rawIn_isZeroExpIn_2 & ~(|op_rvs2_elem[9:0]) ? 3'h0 : _divSqrt_outs_recvs2_rawIn_adjustedExp_T_14[5:3]);
	wire divSqrt_out_valid_0 = _divSqrts_0_io_outValid_div | _divSqrts_0_io_outValid_sqrt;
	wire divSqrt_out_valid_1 = _divSqrts_1_io_outValid_div | _divSqrts_1_io_outValid_sqrt;
	wire divSqrt_out_valid_2 = _divSqrts_2_io_outValid_div | _divSqrts_2_io_outValid_sqrt;
	wire _GEN = (divSqrt_out_valid_0 | divSqrt_out_valid_1) | divSqrt_out_valid_2;
	wire _GEN_0 = _io_write_valid_T & ~est_valid;
	wire _GEN_1 = _GEN_0 & est_wait;
	wire [114:0] _divSqrt_outs_recvs1_rawIn_subnormFract_T = {63'h0000000000000000, op_rvs1_elem[51:0]} << divSqrt_outs_recvs1_rawIn_normDist;
	wire [114:0] _divSqrt_outs_recvs2_rawIn_subnormFract_T = {63'h0000000000000000, op_rvs2_elem[51:0]} << divSqrt_outs_recvs2_rawIn_normDist;
	wire [53:0] _divSqrt_outs_recvs1_rawIn_subnormFract_T_2 = {31'h00000000, op_rvs1_elem[22:0]} << divSqrt_outs_recvs1_rawIn_normDist_1;
	wire [53:0] _divSqrt_outs_recvs2_rawIn_subnormFract_T_2 = {31'h00000000, op_rvs2_elem[22:0]} << divSqrt_outs_recvs2_rawIn_normDist_1;
	wire [24:0] _divSqrt_outs_recvs1_rawIn_subnormFract_T_4 = {15'h0000, op_rvs1_elem[9:0]} << divSqrt_outs_recvs1_rawIn_normDist_2;
	wire [24:0] _divSqrt_outs_recvs2_rawIn_subnormFract_T_4 = {15'h0000, op_rvs2_elem[9:0]} << divSqrt_outs_recvs2_rawIn_normDist_2;
	always @(posedge clock) begin
		if (reset) begin
			valid <= 1'h0;
			iss_fire_pipe2 <= 1'h0;
			iss_fire_pipe3 <= 1'h0;
			divsqrt_valid <= 1'h0;
			est_valid <= 1'h0;
			est_wait <= 1'h0;
		end
		else begin
			valid <= io_iss_valid | (~last & valid);
			iss_fire_pipe2 <= iss_fire_pipe;
			iss_fire_pipe3 <= iss_fire_pipe2;
			divsqrt_valid <= ~last & (_GEN | divsqrt_valid);
			est_valid <= ~last & (_GEN_1 | est_valid);
			est_wait <= _GEN_0 ^ est_wait;
		end
		if (valid)
			;
		else begin
			op_rvs2_eew <= io_iss_op_rvs2_eew;
			op_rvd_eew <= io_iss_op_rvd_eew;
			op_sew <= io_iss_op_sew;
			op_rm <= io_iss_op_rm;
			op_wvd_eg <= io_iss_op_wvd_eg;
			op_funct3 <= io_iss_op_funct3;
			op_funct6 <= io_iss_op_funct6;
			op_rs1 <= io_iss_op_rs1;
			op_rs2 <= io_iss_op_rs2;
			op_wmask <= io_iss_op_wmask;
			op_rvs1_elem <= io_iss_op_rvs1_elem;
			op_rvs2_elem <= io_iss_op_rvs2_elem;
		end
		iss_fire_pipe <= io_iss_valid;
		divSqrt_outs_divSqrts_0_io_inValid_REG <= &op_rvd_eew & (|_div_op_T_6 | (((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & _divSqrt_outs_divSqrts_2_io_inValid_T_6));
		divSqrt_outs_divSqrts_0_io_inValid_REG_1 <= divSqrt_outs_divSqrts_0_io_inValid_REG;
		divSqrt_outs_recvs1 <= {op_rvs1_elem[63], _divSqrt_outs_recvs1_T_1[2:1], _divSqrt_outs_recvs1_T_1[0] | (&_divSqrt_outs_recvs1_rawIn_adjustedExp_T_4[11:10] & |op_rvs1_elem[51:0]), _divSqrt_outs_recvs1_rawIn_adjustedExp_T_4[8:0], (divSqrt_outs_recvs1_rawIn_isZeroExpIn ? {_divSqrt_outs_recvs1_rawIn_subnormFract_T[50:0], 1'h0} : op_rvs1_elem[51:0])};
		divSqrt_outs_recvs2 <= {op_rvs2_elem[63], _divSqrt_outs_recvs2_T_1[2:1], _divSqrt_outs_recvs2_T_1[0] | (&_divSqrt_outs_recvs2_rawIn_adjustedExp_T_4[11:10] & |op_rvs2_elem[51:0]), _divSqrt_outs_recvs2_rawIn_adjustedExp_T_4[8:0], (divSqrt_outs_recvs2_rawIn_isZeroExpIn ? {_divSqrt_outs_recvs2_rawIn_subnormFract_T[50:0], 1'h0} : op_rvs2_elem[51:0])};
		divSqrt_outs_divSqrts_0_io_a_REG <= &_decode_andMatrixOutputs_T_9 & |_div_op_T_6;
		divSqrt_outs_divSqrts_0_io_a_REG_1 <= (divSqrt_outs_divSqrts_0_io_a_REG ? divSqrt_outs_recvs1 : divSqrt_outs_recvs2);
		divSqrt_outs_divSqrts_0_io_b_REG <= &_decode_andMatrixOutputs_T_9 | ~(|_div_op_T_6);
		divSqrt_outs_divSqrts_0_io_b_REG_1 <= (divSqrt_outs_divSqrts_0_io_b_REG ? divSqrt_outs_recvs2 : divSqrt_outs_recvs1);
		divSqrt_outs_divSqrts_1_io_inValid_REG <= (op_rvd_eew == 2'h2) & (|_div_op_T_6 | (((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & _divSqrt_outs_divSqrts_2_io_inValid_T_6));
		divSqrt_outs_divSqrts_1_io_inValid_REG_1 <= divSqrt_outs_divSqrts_1_io_inValid_REG;
		divSqrt_outs_recvs1_1 <= {op_rvs1_elem[31], _divSqrt_outs_recvs1_T_10[2:1], _divSqrt_outs_recvs1_T_10[0] | (&_divSqrt_outs_recvs1_rawIn_adjustedExp_T_9[8:7] & |op_rvs1_elem[22:0]), _divSqrt_outs_recvs1_rawIn_adjustedExp_T_9[5:0], (divSqrt_outs_recvs1_rawIn_isZeroExpIn_1 ? {_divSqrt_outs_recvs1_rawIn_subnormFract_T_2[21:0], 1'h0} : op_rvs1_elem[22:0])};
		divSqrt_outs_recvs2_1 <= {op_rvs2_elem[31], _divSqrt_outs_recvs2_T_10[2:1], _divSqrt_outs_recvs2_T_10[0] | (&_divSqrt_outs_recvs2_rawIn_adjustedExp_T_9[8:7] & |op_rvs2_elem[22:0]), _divSqrt_outs_recvs2_rawIn_adjustedExp_T_9[5:0], (divSqrt_outs_recvs2_rawIn_isZeroExpIn_1 ? {_divSqrt_outs_recvs2_rawIn_subnormFract_T_2[21:0], 1'h0} : op_rvs2_elem[22:0])};
		divSqrt_outs_divSqrts_1_io_a_REG <= &_decode_andMatrixOutputs_T_9 & |_div_op_T_6;
		divSqrt_outs_divSqrts_1_io_a_REG_1 <= (divSqrt_outs_divSqrts_1_io_a_REG ? divSqrt_outs_recvs1_1 : divSqrt_outs_recvs2_1);
		divSqrt_outs_divSqrts_1_io_b_REG <= &_decode_andMatrixOutputs_T_9 | ~(|_div_op_T_6);
		divSqrt_outs_divSqrts_1_io_b_REG_1 <= (divSqrt_outs_divSqrts_1_io_b_REG ? divSqrt_outs_recvs2_1 : divSqrt_outs_recvs1_1);
		divSqrt_outs_divSqrts_2_io_inValid_REG <= (op_rvd_eew == 2'h1) & (|_div_op_T_6 | (((_vfrec7_inst_T | _vfrec7_inst_T_1 ? _div_op_WIRE : 7'h40) == 7'h13) & _divSqrt_outs_divSqrts_2_io_inValid_T_6));
		divSqrt_outs_divSqrts_2_io_inValid_REG_1 <= divSqrt_outs_divSqrts_2_io_inValid_REG;
		divSqrt_outs_recvs1_2 <= {op_rvs1_elem[15], _divSqrt_outs_recvs1_T_19[2:1], _divSqrt_outs_recvs1_T_19[0] | (&_divSqrt_outs_recvs1_rawIn_adjustedExp_T_14[5:4] & |op_rvs1_elem[9:0]), _divSqrt_outs_recvs1_rawIn_adjustedExp_T_14[2:0], (divSqrt_outs_recvs1_rawIn_isZeroExpIn_2 ? {_divSqrt_outs_recvs1_rawIn_subnormFract_T_4[8:0], 1'h0} : op_rvs1_elem[9:0])};
		divSqrt_outs_recvs2_2 <= {op_rvs2_elem[15], _divSqrt_outs_recvs2_T_19[2:1], _divSqrt_outs_recvs2_T_19[0] | (&_divSqrt_outs_recvs2_rawIn_adjustedExp_T_14[5:4] & |op_rvs2_elem[9:0]), _divSqrt_outs_recvs2_rawIn_adjustedExp_T_14[2:0], (divSqrt_outs_recvs2_rawIn_isZeroExpIn_2 ? {_divSqrt_outs_recvs2_rawIn_subnormFract_T_4[8:0], 1'h0} : op_rvs2_elem[9:0])};
		divSqrt_outs_divSqrts_2_io_a_REG <= &_decode_andMatrixOutputs_T_9 & |_div_op_T_6;
		divSqrt_outs_divSqrts_2_io_a_REG_1 <= (divSqrt_outs_divSqrts_2_io_a_REG ? divSqrt_outs_recvs1_2 : divSqrt_outs_recvs2_2);
		divSqrt_outs_divSqrts_2_io_b_REG <= &_decode_andMatrixOutputs_T_9 | ~(|_div_op_T_6);
		divSqrt_outs_divSqrts_2_io_b_REG_1 <= (divSqrt_outs_divSqrts_2_io_b_REG ? divSqrt_outs_recvs2_2 : divSqrt_outs_recvs1_2);
		if (_GEN) begin
			divsqrt_exc <= ((divSqrt_out_valid_0 ? _divSqrts_0_io_exceptionFlags : 5'h00) | (divSqrt_out_valid_1 ? _divSqrts_1_io_exceptionFlags : 5'h00)) | (divSqrt_out_valid_2 ? _divSqrts_2_io_exceptionFlags : 5'h00);
			divsqrt_reg <= ((divSqrt_out_valid_0 ? {_divSqrts_0_io_out[64], (divSqrt_outs_isSubnormal ? 11'h000 : _divSqrts_0_io_out[62:52] + 11'h3ff) | {11 {(&_divSqrts_0_io_out[63:62] & _divSqrts_0_io_out[61]) | divSqrt_outs_rawIn_isInf}}, (divSqrt_outs_isSubnormal ? _divSqrt_outs_denormFract_T_1[51:0] : (divSqrt_outs_rawIn_isInf ? 52'h0000000000000 : _divSqrts_0_io_out[51:0]))} : 64'h0000000000000000) | (divSqrt_out_valid_1 ? {_divSqrts_1_io_out[32], divSqrt_outs_expOut_1, divSqrt_outs_fractOut_1, _divSqrts_1_io_out[32], divSqrt_outs_expOut_1, divSqrt_outs_fractOut_1} : 64'h0000000000000000)) | (divSqrt_out_valid_2 ? {_divSqrts_2_io_out[16], divSqrt_outs_expOut_2, divSqrt_outs_fractOut_2, _divSqrts_2_io_out[16], divSqrt_outs_expOut_2, divSqrt_outs_fractOut_2, _divSqrts_2_io_out[16], divSqrt_outs_expOut_2, divSqrt_outs_fractOut_2, _divSqrts_2_io_out[16], divSqrt_outs_expOut_2, divSqrt_outs_fractOut_2} : 64'h0000000000000000);
		end
		if (_GEN_1) begin
			est_data <= ((vfclass_inst ? ((op_rvs2_eew == 2'h1 ? {6'h00, gen_vfclass_isQNaN, gen_vfclass_isSNaN, _gen_vfclass_T_12, _gen_vfclass_T_14, _gen_vfclass_T_16, _gen_vfclass_T_18, _gen_vfclass_T_19, _gen_vfclass_T_20, _gen_vfclass_T_21, _gen_vfclass_T_22, 6'h00, gen_vfclass_isQNaN, gen_vfclass_isSNaN, _gen_vfclass_T_12, _gen_vfclass_T_14, _gen_vfclass_T_16, _gen_vfclass_T_18, _gen_vfclass_T_19, _gen_vfclass_T_20, _gen_vfclass_T_21, _gen_vfclass_T_22, 6'h00, gen_vfclass_isQNaN, gen_vfclass_isSNaN, _gen_vfclass_T_12, _gen_vfclass_T_14, _gen_vfclass_T_16, _gen_vfclass_T_18, _gen_vfclass_T_19, _gen_vfclass_T_20, _gen_vfclass_T_21, _gen_vfclass_T_22, 6'h00, gen_vfclass_isQNaN, gen_vfclass_isSNaN, _gen_vfclass_T_12, _gen_vfclass_T_14, _gen_vfclass_T_16, _gen_vfclass_T_18, _gen_vfclass_T_19, _gen_vfclass_T_20, _gen_vfclass_T_21, _gen_vfclass_T_22} : 64'h0000000000000000) | (op_rvs2_eew == 2'h2 ? {22'h000000, gen_vfclass_isQNaN_1, gen_vfclass_isSNaN_1, _gen_vfclass_T_39, _gen_vfclass_T_41, _gen_vfclass_T_43, _gen_vfclass_T_45, _gen_vfclass_T_46, _gen_vfclass_T_47, _gen_vfclass_T_48, _gen_vfclass_T_49, 22'h000000, gen_vfclass_isQNaN_1, gen_vfclass_isSNaN_1, _gen_vfclass_T_39, _gen_vfclass_T_41, _gen_vfclass_T_43, _gen_vfclass_T_45, _gen_vfclass_T_46, _gen_vfclass_T_47, _gen_vfclass_T_48, _gen_vfclass_T_49} : 64'h0000000000000000)) | (&op_rvs2_eew ? {54'h00000000000000, &gen_vfclass_code_2 & _gen_vfclass_rawIn_out_sig_T_10, &gen_vfclass_code_2 & ~_gen_vfclass_rawIn_out_sig_T_10, gen_vfclass_isInf_2 & ~op_rvs2_elem[63], gen_vfclass_isNormal_2 & ~op_rvs2_elem[63], gen_vfclass_isSubnormal_2 & ~op_rvs2_elem[63], gen_vfclass_isZero_2 & ~op_rvs2_elem[63], gen_vfclass_isZero_2 & op_rvs2_elem[63], gen_vfclass_isSubnormal_2 & op_rvs2_elem[63], gen_vfclass_isNormal_2 & op_rvs2_elem[63], gen_vfclass_isInf_2 & op_rvs2_elem[63]} : 64'h0000000000000000) : 64'h0000000000000000) | (vfrsqrt7_inst ? _recSqrt7_io_out : 64'h0000000000000000)) | (vfrec7_inst ? _rec7_io_out : 64'h0000000000000000);
			est_exc <= (_recSqrt7_io_exc & {5 {vfrsqrt7_inst}}) | (_rec7_io_exc & {5 {vfrec7_inst}});
		end
	end
	DivSqrtRecFM_small_e11_s53 divSqrts_0(
		.clock(clock),
		.reset(reset),
		.io_inReady(),
		.io_inValid(iss_fire_pipe3 & divSqrt_outs_divSqrts_0_io_inValid_REG_1),
		.io_sqrtOp(~(|_div_op_T_6)),
		.io_a(divSqrt_outs_divSqrts_0_io_a_REG_1),
		.io_b(divSqrt_outs_divSqrts_0_io_b_REG_1),
		.io_roundingMode(op_rm),
		.io_outValid_div(_divSqrts_0_io_outValid_div),
		.io_outValid_sqrt(_divSqrts_0_io_outValid_sqrt),
		.io_out(_divSqrts_0_io_out),
		.io_exceptionFlags(_divSqrts_0_io_exceptionFlags)
	);
	DivSqrtRecFM_small_e8_s24 divSqrts_1(
		.clock(clock),
		.reset(reset),
		.io_inReady(),
		.io_inValid(iss_fire_pipe3 & divSqrt_outs_divSqrts_1_io_inValid_REG_1),
		.io_sqrtOp(~(|_div_op_T_6)),
		.io_a(divSqrt_outs_divSqrts_1_io_a_REG_1),
		.io_b(divSqrt_outs_divSqrts_1_io_b_REG_1),
		.io_roundingMode(op_rm),
		.io_outValid_div(_divSqrts_1_io_outValid_div),
		.io_outValid_sqrt(_divSqrts_1_io_outValid_sqrt),
		.io_out(_divSqrts_1_io_out),
		.io_exceptionFlags(_divSqrts_1_io_exceptionFlags)
	);
	DivSqrtRecFM_small_e5_s11 divSqrts_2(
		.clock(clock),
		.reset(reset),
		.io_inReady(),
		.io_inValid(iss_fire_pipe3 & divSqrt_outs_divSqrts_2_io_inValid_REG_1),
		.io_sqrtOp(~(|_div_op_T_6)),
		.io_a(divSqrt_outs_divSqrts_2_io_a_REG_1),
		.io_b(divSqrt_outs_divSqrts_2_io_b_REG_1),
		.io_roundingMode(op_rm),
		.io_outValid_div(_divSqrts_2_io_outValid_div),
		.io_outValid_sqrt(_divSqrts_2_io_outValid_sqrt),
		.io_out(_divSqrts_2_io_out),
		.io_exceptionFlags(_divSqrts_2_io_exceptionFlags)
	);
	VFRSQRT7 recSqrt7(
		.io_rvs2_input((valid & vfrsqrt7_inst ? op_rvs2_elem : 64'h0000000000000000)),
		.io_eew(op_rvs2_eew),
		.io_out(_recSqrt7_io_out),
		.io_exc(_recSqrt7_io_exc)
	);
	VFREC7 rec7(
		.io_rvs2_input((valid & vfrec7_inst ? op_rvs2_elem : 64'h0000000000000000)),
		.io_eew(op_rvs2_eew),
		.io_frm(op_rm),
		.io_out(_rec7_io_out),
		.io_exc(_rec7_io_exc)
	);
	assign io_stall = valid;
	assign io_set_fflags_valid = divsqrt_valid | ((vfrsqrt7_inst | vfrec7_inst) & last);
	assign io_set_fflags_bits = (divsqrt_valid ? divsqrt_exc : est_exc);
	assign io_write_valid = io_write_valid_0;
	assign io_write_bits_eg = op_wvd_eg;
	assign io_write_bits_data = {2 {(divsqrt_valid ? divsqrt_reg : est_data)}};
	assign io_write_bits_mask = {{8 {op_wmask[15]}}, {8 {op_wmask[14]}}, {8 {op_wmask[13]}}, {8 {op_wmask[12]}}, {8 {op_wmask[11]}}, {8 {op_wmask[10]}}, {8 {op_wmask[9]}}, {8 {op_wmask[8]}}, {8 {op_wmask[7]}}, {8 {op_wmask[6]}}, {8 {op_wmask[5]}}, {8 {op_wmask[4]}}, {8 {op_wmask[3]}}, {8 {op_wmask[2]}}, {8 {op_wmask[1]}}, {8 {op_wmask[0]}}};
	assign io_hazard_valid = valid;
	assign io_hazard_bits_eg = op_wvd_eg;
	assign io_busy = valid;
endmodule
module GatherUnit (
	clock,
	reset,
	io_vxs_slide_req_ready,
	io_vxs_slide_req_valid,
	io_vxs_slide_req_bits_head,
	io_vxs_slide_req_bits_tail,
	io_vxs_slide_data,
	io_vxs_gather_eidx_ready,
	io_vxs_gather_eidx_valid,
	io_vxs_gather_eidx_bits_eidx,
	io_vxs_gather_eidx_bits_eg,
	io_vps_ready,
	io_vps_valid,
	io_vps_bits_slide,
	io_vps_bits_eidx,
	io_vps_bits_rvs2_eew,
	io_vps_bits_sew,
	io_vps_bits_vmu,
	io_vps_bits_vl,
	io_vps_bits_tail,
	io_vps_bits_gather_vreg,
	io_vps_bits_rvs2_data
);
	input clock;
	input reset;
	output wire io_vxs_slide_req_ready;
	input io_vxs_slide_req_valid;
	input [3:0] io_vxs_slide_req_bits_head;
	input [3:0] io_vxs_slide_req_bits_tail;
	output wire [127:0] io_vxs_slide_data;
	input io_vxs_gather_eidx_ready;
	output wire io_vxs_gather_eidx_valid;
	output wire [63:0] io_vxs_gather_eidx_bits_eidx;
	output wire [5:0] io_vxs_gather_eidx_bits_eg;
	output wire io_vps_ready;
	input io_vps_valid;
	input io_vps_bits_slide;
	input [7:0] io_vps_bits_eidx;
	input [1:0] io_vps_bits_rvs2_eew;
	input [1:0] io_vps_bits_sew;
	input io_vps_bits_vmu;
	input [8:0] io_vps_bits_vl;
	input io_vps_bits_tail;
	input [4:0] io_vps_bits_gather_vreg;
	input [127:0] io_vps_bits_rvs2_data;
	wire _eidx_buffer_io_enq_ready;
	wire _slide_buffer_io_push_ready;
	wire [7:0] _slide_buffer_io_pop_data_0;
	wire [7:0] _slide_buffer_io_pop_data_1;
	wire [7:0] _slide_buffer_io_pop_data_2;
	wire [7:0] _slide_buffer_io_pop_data_3;
	wire [7:0] _slide_buffer_io_pop_data_4;
	wire [7:0] _slide_buffer_io_pop_data_5;
	wire [7:0] _slide_buffer_io_pop_data_6;
	wire [7:0] _slide_buffer_io_pop_data_7;
	wire [7:0] _slide_buffer_io_pop_data_8;
	wire [7:0] _slide_buffer_io_pop_data_9;
	wire [7:0] _slide_buffer_io_pop_data_10;
	wire [7:0] _slide_buffer_io_pop_data_11;
	wire [7:0] _slide_buffer_io_pop_data_12;
	wire [7:0] _slide_buffer_io_pop_data_13;
	wire [7:0] _slide_buffer_io_pop_data_14;
	wire [7:0] _slide_buffer_io_pop_data_15;
	wire _q_io_deq_valid;
	wire _q_io_deq_bits_slide;
	wire [7:0] _q_io_deq_bits_eidx;
	wire [1:0] _q_io_deq_bits_rvs2_eew;
	wire [1:0] _q_io_deq_bits_sew;
	wire [8:0] _q_io_deq_bits_vl;
	wire _q_io_deq_bits_tail;
	wire [4:0] _q_io_deq_bits_gather_vreg;
	wire [127:0] _q_io_deq_bits_rvs2_data;
	wire [10:0] _slide_buffer_io_push_bits_head_T = {3'h0, _q_io_deq_bits_eidx} << _q_io_deq_bits_rvs2_eew;
	wire [11:0] _slide_buffer_io_push_bits_tail_T = {3'h0, _q_io_deq_bits_vl} << _q_io_deq_bits_rvs2_eew;
	wire [127:0] _GEN = {_q_io_deq_bits_rvs2_data[127:120], _q_io_deq_bits_rvs2_data[119:112], _q_io_deq_bits_rvs2_data[111:104], _q_io_deq_bits_rvs2_data[103:96], _q_io_deq_bits_rvs2_data[95:88], _q_io_deq_bits_rvs2_data[87:80], _q_io_deq_bits_rvs2_data[79:72], _q_io_deq_bits_rvs2_data[71:64], _q_io_deq_bits_rvs2_data[63:56], _q_io_deq_bits_rvs2_data[55:48], _q_io_deq_bits_rvs2_data[47:40], _q_io_deq_bits_rvs2_data[39:32], _q_io_deq_bits_rvs2_data[31:24], _q_io_deq_bits_rvs2_data[23:16], _q_io_deq_bits_rvs2_data[15:8], _q_io_deq_bits_rvs2_data[7:0]};
	wire [127:0] _GEN_0 = {_q_io_deq_bits_rvs2_data[127:112], _q_io_deq_bits_rvs2_data[111:96], _q_io_deq_bits_rvs2_data[95:80], _q_io_deq_bits_rvs2_data[79:64], _q_io_deq_bits_rvs2_data[63:48], _q_io_deq_bits_rvs2_data[47:32], _q_io_deq_bits_rvs2_data[31:16], _q_io_deq_bits_rvs2_data[15:0]};
	wire [127:0] _GEN_1 = {_q_io_deq_bits_rvs2_data[127:96], _q_io_deq_bits_rvs2_data[95:64], _q_io_deq_bits_rvs2_data[63:32], _q_io_deq_bits_rvs2_data[31:0]};
	wire [255:0] _GEN_2 = {(_q_io_deq_bits_eidx[0] ? _q_io_deq_bits_rvs2_data[127:64] : _q_io_deq_bits_rvs2_data[63:0]), 32'h00000000, _GEN_1[_q_io_deq_bits_eidx[1:0] * 32+:32], 48'h000000000000, _GEN_0[_q_io_deq_bits_eidx[2:0] * 16+:16], 56'h00000000000000, _GEN[_q_io_deq_bits_eidx[3:0] * 8+:8]};
	wire [63:0] eidx_buffer_io_enq_bits_eidx = _GEN_2[_q_io_deq_bits_rvs2_eew * 64+:64];
	wire [63:0] eidx_buffer_io_enq_bits_eg_off = eidx_buffer_io_enq_bits_eidx >> (3'h4 - {1'h0, _q_io_deq_bits_sew});
	DCEQueue_3 q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_vps_ready),
		.io_enq_valid(io_vps_valid & ~io_vps_bits_vmu),
		.io_enq_bits_slide(io_vps_bits_slide),
		.io_enq_bits_eidx(io_vps_bits_eidx),
		.io_enq_bits_rvs2_eew(io_vps_bits_rvs2_eew),
		.io_enq_bits_sew(io_vps_bits_sew),
		.io_enq_bits_vl(io_vps_bits_vl),
		.io_enq_bits_tail(io_vps_bits_tail),
		.io_enq_bits_gather_vreg(io_vps_bits_gather_vreg),
		.io_enq_bits_rvs2_data(io_vps_bits_rvs2_data),
		.io_deq_ready((_q_io_deq_bits_slide ? _slide_buffer_io_push_ready : _eidx_buffer_io_enq_ready)),
		.io_deq_valid(_q_io_deq_valid),
		.io_deq_bits_slide(_q_io_deq_bits_slide),
		.io_deq_bits_eidx(_q_io_deq_bits_eidx),
		.io_deq_bits_rvs2_eew(_q_io_deq_bits_rvs2_eew),
		.io_deq_bits_sew(_q_io_deq_bits_sew),
		.io_deq_bits_vl(_q_io_deq_bits_vl),
		.io_deq_bits_tail(_q_io_deq_bits_tail),
		.io_deq_bits_gather_vreg(_q_io_deq_bits_gather_vreg),
		.io_deq_bits_rvs2_data(_q_io_deq_bits_rvs2_data)
	);
	Compactor slide_buffer(
		.clock(clock),
		.reset(reset),
		.io_push_ready(_slide_buffer_io_push_ready),
		.io_push_valid(_q_io_deq_valid & _q_io_deq_bits_slide),
		.io_push_bits_head(_slide_buffer_io_push_bits_head_T[3:0]),
		.io_push_bits_tail((_q_io_deq_bits_tail ? _slide_buffer_io_push_bits_tail_T[3:0] : 4'h0)),
		.io_push_data_0(_q_io_deq_bits_rvs2_data[7:0]),
		.io_push_data_1(_q_io_deq_bits_rvs2_data[15:8]),
		.io_push_data_2(_q_io_deq_bits_rvs2_data[23:16]),
		.io_push_data_3(_q_io_deq_bits_rvs2_data[31:24]),
		.io_push_data_4(_q_io_deq_bits_rvs2_data[39:32]),
		.io_push_data_5(_q_io_deq_bits_rvs2_data[47:40]),
		.io_push_data_6(_q_io_deq_bits_rvs2_data[55:48]),
		.io_push_data_7(_q_io_deq_bits_rvs2_data[63:56]),
		.io_push_data_8(_q_io_deq_bits_rvs2_data[71:64]),
		.io_push_data_9(_q_io_deq_bits_rvs2_data[79:72]),
		.io_push_data_10(_q_io_deq_bits_rvs2_data[87:80]),
		.io_push_data_11(_q_io_deq_bits_rvs2_data[95:88]),
		.io_push_data_12(_q_io_deq_bits_rvs2_data[103:96]),
		.io_push_data_13(_q_io_deq_bits_rvs2_data[111:104]),
		.io_push_data_14(_q_io_deq_bits_rvs2_data[119:112]),
		.io_push_data_15(_q_io_deq_bits_rvs2_data[127:120]),
		.io_pop_ready(io_vxs_slide_req_ready),
		.io_pop_valid(io_vxs_slide_req_valid),
		.io_pop_bits_head(io_vxs_slide_req_bits_head),
		.io_pop_bits_tail(io_vxs_slide_req_bits_tail),
		.io_pop_data_0(_slide_buffer_io_pop_data_0),
		.io_pop_data_1(_slide_buffer_io_pop_data_1),
		.io_pop_data_2(_slide_buffer_io_pop_data_2),
		.io_pop_data_3(_slide_buffer_io_pop_data_3),
		.io_pop_data_4(_slide_buffer_io_pop_data_4),
		.io_pop_data_5(_slide_buffer_io_pop_data_5),
		.io_pop_data_6(_slide_buffer_io_pop_data_6),
		.io_pop_data_7(_slide_buffer_io_pop_data_7),
		.io_pop_data_8(_slide_buffer_io_pop_data_8),
		.io_pop_data_9(_slide_buffer_io_pop_data_9),
		.io_pop_data_10(_slide_buffer_io_pop_data_10),
		.io_pop_data_11(_slide_buffer_io_pop_data_11),
		.io_pop_data_12(_slide_buffer_io_pop_data_12),
		.io_pop_data_13(_slide_buffer_io_pop_data_13),
		.io_pop_data_14(_slide_buffer_io_pop_data_14),
		.io_pop_data_15(_slide_buffer_io_pop_data_15)
	);
	Queue2_GatherIndex eidx_buffer(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_eidx_buffer_io_enq_ready),
		.io_enq_valid(_q_io_deq_valid & ~_q_io_deq_bits_slide),
		.io_enq_bits_eidx(eidx_buffer_io_enq_bits_eidx),
		.io_enq_bits_eg({_q_io_deq_bits_gather_vreg, 1'h0} + eidx_buffer_io_enq_bits_eg_off[5:0]),
		.io_deq_ready(io_vxs_gather_eidx_ready),
		.io_deq_valid(io_vxs_gather_eidx_valid),
		.io_deq_bits_eidx(io_vxs_gather_eidx_bits_eidx),
		.io_deq_bits_eg(io_vxs_gather_eidx_bits_eg)
	);
	assign io_vxs_slide_data = {_slide_buffer_io_pop_data_15, _slide_buffer_io_pop_data_14, _slide_buffer_io_pop_data_13, _slide_buffer_io_pop_data_12, _slide_buffer_io_pop_data_11, _slide_buffer_io_pop_data_10, _slide_buffer_io_pop_data_9, _slide_buffer_io_pop_data_8, _slide_buffer_io_pop_data_7, _slide_buffer_io_pop_data_6, _slide_buffer_io_pop_data_5, _slide_buffer_io_pop_data_4, _slide_buffer_io_pop_data_3, _slide_buffer_io_pop_data_2, _slide_buffer_io_pop_data_1, _slide_buffer_io_pop_data_0};
endmodule
module INToRecFN_i16_e5_s11 (
	io_signedIn,
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_signedIn;
	input [15:0] io_in;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire intAsRawFloat_sign = io_signedIn & io_in[15];
	wire [15:0] intAsRawFloat_absIn = (intAsRawFloat_sign ? 16'h0000 - io_in : io_in);
	wire [3:0] intAsRawFloat_adjustedNormDist = (intAsRawFloat_absIn[15] ? 4'h0 : (intAsRawFloat_absIn[14] ? 4'h1 : (intAsRawFloat_absIn[13] ? 4'h2 : (intAsRawFloat_absIn[12] ? 4'h3 : (intAsRawFloat_absIn[11] ? 4'h4 : (intAsRawFloat_absIn[10] ? 4'h5 : (intAsRawFloat_absIn[9] ? 4'h6 : (intAsRawFloat_absIn[8] ? 4'h7 : (intAsRawFloat_absIn[7] ? 4'h8 : (intAsRawFloat_absIn[6] ? 4'h9 : (intAsRawFloat_absIn[5] ? 4'ha : (intAsRawFloat_absIn[4] ? 4'hb : (intAsRawFloat_absIn[3] ? 4'hc : (intAsRawFloat_absIn[2] ? 4'hd : {3'h7, ~intAsRawFloat_absIn[1]}))))))))))))));
	wire [30:0] _intAsRawFloat_sig_T = {15'h0000, intAsRawFloat_absIn} << intAsRawFloat_adjustedNormDist;
	RoundAnyRawFNToRecFN_ie5_is16_oe5_os11 roundAnyRawFNToRecFN(
		.io_in_isZero(~_intAsRawFloat_sig_T[15]),
		.io_in_sign(intAsRawFloat_sign),
		.io_in_sExp({3'h2, ~intAsRawFloat_adjustedNormDist}),
		.io_in_sig({1'h0, _intAsRawFloat_sig_T[15:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module INToRecFN_i32_e5_s11 (
	io_signedIn,
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_signedIn;
	input [31:0] io_in;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire intAsRawFloat_sign = io_signedIn & io_in[31];
	wire [31:0] intAsRawFloat_absIn = (intAsRawFloat_sign ? 32'h00000000 - io_in : io_in);
	wire [4:0] intAsRawFloat_adjustedNormDist = (intAsRawFloat_absIn[31] ? 5'h00 : (intAsRawFloat_absIn[30] ? 5'h01 : (intAsRawFloat_absIn[29] ? 5'h02 : (intAsRawFloat_absIn[28] ? 5'h03 : (intAsRawFloat_absIn[27] ? 5'h04 : (intAsRawFloat_absIn[26] ? 5'h05 : (intAsRawFloat_absIn[25] ? 5'h06 : (intAsRawFloat_absIn[24] ? 5'h07 : (intAsRawFloat_absIn[23] ? 5'h08 : (intAsRawFloat_absIn[22] ? 5'h09 : (intAsRawFloat_absIn[21] ? 5'h0a : (intAsRawFloat_absIn[20] ? 5'h0b : (intAsRawFloat_absIn[19] ? 5'h0c : (intAsRawFloat_absIn[18] ? 5'h0d : (intAsRawFloat_absIn[17] ? 5'h0e : (intAsRawFloat_absIn[16] ? 5'h0f : (intAsRawFloat_absIn[15] ? 5'h10 : (intAsRawFloat_absIn[14] ? 5'h11 : (intAsRawFloat_absIn[13] ? 5'h12 : (intAsRawFloat_absIn[12] ? 5'h13 : (intAsRawFloat_absIn[11] ? 5'h14 : (intAsRawFloat_absIn[10] ? 5'h15 : (intAsRawFloat_absIn[9] ? 5'h16 : (intAsRawFloat_absIn[8] ? 5'h17 : (intAsRawFloat_absIn[7] ? 5'h18 : (intAsRawFloat_absIn[6] ? 5'h19 : (intAsRawFloat_absIn[5] ? 5'h1a : (intAsRawFloat_absIn[4] ? 5'h1b : (intAsRawFloat_absIn[3] ? 5'h1c : (intAsRawFloat_absIn[2] ? 5'h1d : {4'hf, ~intAsRawFloat_absIn[1]}))))))))))))))))))))))))))))));
	wire [62:0] _intAsRawFloat_sig_T = {31'h00000000, intAsRawFloat_absIn} << intAsRawFloat_adjustedNormDist;
	RoundAnyRawFNToRecFN_ie6_is32_oe5_os11 roundAnyRawFNToRecFN(
		.io_in_isZero(~_intAsRawFloat_sig_T[31]),
		.io_in_sign(intAsRawFloat_sign),
		.io_in_sExp({3'h2, ~intAsRawFloat_adjustedNormDist}),
		.io_in_sig({1'h0, _intAsRawFloat_sig_T[31:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module INToRecFN_i32_e8_s24 (
	io_signedIn,
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_signedIn;
	input [31:0] io_in;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire intAsRawFloat_sign = io_signedIn & io_in[31];
	wire [31:0] intAsRawFloat_absIn = (intAsRawFloat_sign ? 32'h00000000 - io_in : io_in);
	wire [4:0] intAsRawFloat_adjustedNormDist = (intAsRawFloat_absIn[31] ? 5'h00 : (intAsRawFloat_absIn[30] ? 5'h01 : (intAsRawFloat_absIn[29] ? 5'h02 : (intAsRawFloat_absIn[28] ? 5'h03 : (intAsRawFloat_absIn[27] ? 5'h04 : (intAsRawFloat_absIn[26] ? 5'h05 : (intAsRawFloat_absIn[25] ? 5'h06 : (intAsRawFloat_absIn[24] ? 5'h07 : (intAsRawFloat_absIn[23] ? 5'h08 : (intAsRawFloat_absIn[22] ? 5'h09 : (intAsRawFloat_absIn[21] ? 5'h0a : (intAsRawFloat_absIn[20] ? 5'h0b : (intAsRawFloat_absIn[19] ? 5'h0c : (intAsRawFloat_absIn[18] ? 5'h0d : (intAsRawFloat_absIn[17] ? 5'h0e : (intAsRawFloat_absIn[16] ? 5'h0f : (intAsRawFloat_absIn[15] ? 5'h10 : (intAsRawFloat_absIn[14] ? 5'h11 : (intAsRawFloat_absIn[13] ? 5'h12 : (intAsRawFloat_absIn[12] ? 5'h13 : (intAsRawFloat_absIn[11] ? 5'h14 : (intAsRawFloat_absIn[10] ? 5'h15 : (intAsRawFloat_absIn[9] ? 5'h16 : (intAsRawFloat_absIn[8] ? 5'h17 : (intAsRawFloat_absIn[7] ? 5'h18 : (intAsRawFloat_absIn[6] ? 5'h19 : (intAsRawFloat_absIn[5] ? 5'h1a : (intAsRawFloat_absIn[4] ? 5'h1b : (intAsRawFloat_absIn[3] ? 5'h1c : (intAsRawFloat_absIn[2] ? 5'h1d : {4'hf, ~intAsRawFloat_absIn[1]}))))))))))))))))))))))))))))));
	wire [62:0] _intAsRawFloat_sig_T = {31'h00000000, intAsRawFloat_absIn} << intAsRawFloat_adjustedNormDist;
	RoundAnyRawFNToRecFN_ie6_is32_oe8_os24 roundAnyRawFNToRecFN(
		.io_in_isZero(~_intAsRawFloat_sig_T[31]),
		.io_in_sign(intAsRawFloat_sign),
		.io_in_sExp({3'h2, ~intAsRawFloat_adjustedNormDist}),
		.io_in_sig({1'h0, _intAsRawFloat_sig_T[31:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module INToRecFN_i64_e11_s53 (
	io_signedIn,
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_signedIn;
	input [63:0] io_in;
	input [2:0] io_roundingMode;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire intAsRawFloat_sign = io_signedIn & io_in[63];
	wire [63:0] intAsRawFloat_absIn = (intAsRawFloat_sign ? 64'h0000000000000000 - io_in : io_in);
	wire [5:0] intAsRawFloat_adjustedNormDist = (intAsRawFloat_absIn[63] ? 6'h00 : (intAsRawFloat_absIn[62] ? 6'h01 : (intAsRawFloat_absIn[61] ? 6'h02 : (intAsRawFloat_absIn[60] ? 6'h03 : (intAsRawFloat_absIn[59] ? 6'h04 : (intAsRawFloat_absIn[58] ? 6'h05 : (intAsRawFloat_absIn[57] ? 6'h06 : (intAsRawFloat_absIn[56] ? 6'h07 : (intAsRawFloat_absIn[55] ? 6'h08 : (intAsRawFloat_absIn[54] ? 6'h09 : (intAsRawFloat_absIn[53] ? 6'h0a : (intAsRawFloat_absIn[52] ? 6'h0b : (intAsRawFloat_absIn[51] ? 6'h0c : (intAsRawFloat_absIn[50] ? 6'h0d : (intAsRawFloat_absIn[49] ? 6'h0e : (intAsRawFloat_absIn[48] ? 6'h0f : (intAsRawFloat_absIn[47] ? 6'h10 : (intAsRawFloat_absIn[46] ? 6'h11 : (intAsRawFloat_absIn[45] ? 6'h12 : (intAsRawFloat_absIn[44] ? 6'h13 : (intAsRawFloat_absIn[43] ? 6'h14 : (intAsRawFloat_absIn[42] ? 6'h15 : (intAsRawFloat_absIn[41] ? 6'h16 : (intAsRawFloat_absIn[40] ? 6'h17 : (intAsRawFloat_absIn[39] ? 6'h18 : (intAsRawFloat_absIn[38] ? 6'h19 : (intAsRawFloat_absIn[37] ? 6'h1a : (intAsRawFloat_absIn[36] ? 6'h1b : (intAsRawFloat_absIn[35] ? 6'h1c : (intAsRawFloat_absIn[34] ? 6'h1d : (intAsRawFloat_absIn[33] ? 6'h1e : (intAsRawFloat_absIn[32] ? 6'h1f : (intAsRawFloat_absIn[31] ? 6'h20 : (intAsRawFloat_absIn[30] ? 6'h21 : (intAsRawFloat_absIn[29] ? 6'h22 : (intAsRawFloat_absIn[28] ? 6'h23 : (intAsRawFloat_absIn[27] ? 6'h24 : (intAsRawFloat_absIn[26] ? 6'h25 : (intAsRawFloat_absIn[25] ? 6'h26 : (intAsRawFloat_absIn[24] ? 6'h27 : (intAsRawFloat_absIn[23] ? 6'h28 : (intAsRawFloat_absIn[22] ? 6'h29 : (intAsRawFloat_absIn[21] ? 6'h2a : (intAsRawFloat_absIn[20] ? 6'h2b : (intAsRawFloat_absIn[19] ? 6'h2c : (intAsRawFloat_absIn[18] ? 6'h2d : (intAsRawFloat_absIn[17] ? 6'h2e : (intAsRawFloat_absIn[16] ? 6'h2f : (intAsRawFloat_absIn[15] ? 6'h30 : (intAsRawFloat_absIn[14] ? 6'h31 : (intAsRawFloat_absIn[13] ? 6'h32 : (intAsRawFloat_absIn[12] ? 6'h33 : (intAsRawFloat_absIn[11] ? 6'h34 : (intAsRawFloat_absIn[10] ? 6'h35 : (intAsRawFloat_absIn[9] ? 6'h36 : (intAsRawFloat_absIn[8] ? 6'h37 : (intAsRawFloat_absIn[7] ? 6'h38 : (intAsRawFloat_absIn[6] ? 6'h39 : (intAsRawFloat_absIn[5] ? 6'h3a : (intAsRawFloat_absIn[4] ? 6'h3b : (intAsRawFloat_absIn[3] ? 6'h3c : (intAsRawFloat_absIn[2] ? 6'h3d : {5'h1f, ~intAsRawFloat_absIn[1]}))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [126:0] _intAsRawFloat_sig_T = {63'h0000000000000000, intAsRawFloat_absIn} << intAsRawFloat_adjustedNormDist;
	RoundAnyRawFNToRecFN_ie7_is64_oe11_os53 roundAnyRawFNToRecFN(
		.io_in_isZero(~_intAsRawFloat_sig_T[63]),
		.io_in_sign(intAsRawFloat_sign),
		.io_in_sExp({3'h2, ~intAsRawFloat_adjustedNormDist}),
		.io_in_sig({1'h0, _intAsRawFloat_sig_T[63:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module INToRecFN_i64_e8_s24 (
	io_signedIn,
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_signedIn;
	input [63:0] io_in;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire intAsRawFloat_sign = io_signedIn & io_in[63];
	wire [63:0] intAsRawFloat_absIn = (intAsRawFloat_sign ? 64'h0000000000000000 - io_in : io_in);
	wire [5:0] intAsRawFloat_adjustedNormDist = (intAsRawFloat_absIn[63] ? 6'h00 : (intAsRawFloat_absIn[62] ? 6'h01 : (intAsRawFloat_absIn[61] ? 6'h02 : (intAsRawFloat_absIn[60] ? 6'h03 : (intAsRawFloat_absIn[59] ? 6'h04 : (intAsRawFloat_absIn[58] ? 6'h05 : (intAsRawFloat_absIn[57] ? 6'h06 : (intAsRawFloat_absIn[56] ? 6'h07 : (intAsRawFloat_absIn[55] ? 6'h08 : (intAsRawFloat_absIn[54] ? 6'h09 : (intAsRawFloat_absIn[53] ? 6'h0a : (intAsRawFloat_absIn[52] ? 6'h0b : (intAsRawFloat_absIn[51] ? 6'h0c : (intAsRawFloat_absIn[50] ? 6'h0d : (intAsRawFloat_absIn[49] ? 6'h0e : (intAsRawFloat_absIn[48] ? 6'h0f : (intAsRawFloat_absIn[47] ? 6'h10 : (intAsRawFloat_absIn[46] ? 6'h11 : (intAsRawFloat_absIn[45] ? 6'h12 : (intAsRawFloat_absIn[44] ? 6'h13 : (intAsRawFloat_absIn[43] ? 6'h14 : (intAsRawFloat_absIn[42] ? 6'h15 : (intAsRawFloat_absIn[41] ? 6'h16 : (intAsRawFloat_absIn[40] ? 6'h17 : (intAsRawFloat_absIn[39] ? 6'h18 : (intAsRawFloat_absIn[38] ? 6'h19 : (intAsRawFloat_absIn[37] ? 6'h1a : (intAsRawFloat_absIn[36] ? 6'h1b : (intAsRawFloat_absIn[35] ? 6'h1c : (intAsRawFloat_absIn[34] ? 6'h1d : (intAsRawFloat_absIn[33] ? 6'h1e : (intAsRawFloat_absIn[32] ? 6'h1f : (intAsRawFloat_absIn[31] ? 6'h20 : (intAsRawFloat_absIn[30] ? 6'h21 : (intAsRawFloat_absIn[29] ? 6'h22 : (intAsRawFloat_absIn[28] ? 6'h23 : (intAsRawFloat_absIn[27] ? 6'h24 : (intAsRawFloat_absIn[26] ? 6'h25 : (intAsRawFloat_absIn[25] ? 6'h26 : (intAsRawFloat_absIn[24] ? 6'h27 : (intAsRawFloat_absIn[23] ? 6'h28 : (intAsRawFloat_absIn[22] ? 6'h29 : (intAsRawFloat_absIn[21] ? 6'h2a : (intAsRawFloat_absIn[20] ? 6'h2b : (intAsRawFloat_absIn[19] ? 6'h2c : (intAsRawFloat_absIn[18] ? 6'h2d : (intAsRawFloat_absIn[17] ? 6'h2e : (intAsRawFloat_absIn[16] ? 6'h2f : (intAsRawFloat_absIn[15] ? 6'h30 : (intAsRawFloat_absIn[14] ? 6'h31 : (intAsRawFloat_absIn[13] ? 6'h32 : (intAsRawFloat_absIn[12] ? 6'h33 : (intAsRawFloat_absIn[11] ? 6'h34 : (intAsRawFloat_absIn[10] ? 6'h35 : (intAsRawFloat_absIn[9] ? 6'h36 : (intAsRawFloat_absIn[8] ? 6'h37 : (intAsRawFloat_absIn[7] ? 6'h38 : (intAsRawFloat_absIn[6] ? 6'h39 : (intAsRawFloat_absIn[5] ? 6'h3a : (intAsRawFloat_absIn[4] ? 6'h3b : (intAsRawFloat_absIn[3] ? 6'h3c : (intAsRawFloat_absIn[2] ? 6'h3d : {5'h1f, ~intAsRawFloat_absIn[1]}))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [126:0] _intAsRawFloat_sig_T = {63'h0000000000000000, intAsRawFloat_absIn} << intAsRawFloat_adjustedNormDist;
	RoundAnyRawFNToRecFN_ie7_is64_oe8_os24 roundAnyRawFNToRecFN(
		.io_in_isZero(~_intAsRawFloat_sig_T[63]),
		.io_in_sign(intAsRawFloat_sign),
		.io_in_sExp({3'h2, ~intAsRawFloat_adjustedNormDist}),
		.io_in_sig({1'h0, _intAsRawFloat_sig_T[63:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module IntegerPipe (
	clock,
	reset,
	io_iss_op_eidx,
	io_iss_op_rvs1_eew,
	io_iss_op_rvs2_eew,
	io_iss_op_vd_eew,
	io_iss_op_sew,
	io_iss_op_funct3,
	io_iss_op_funct6,
	io_iss_op_rs1,
	io_iss_op_rs2,
	io_iss_op_rvs1_data,
	io_iss_op_rvs2_data,
	io_set_vxsat,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_eidx,
	io_pipe_0_bits_rvs1_eew,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_rm,
	io_pipe_0_bits_wvd_eg,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_vm,
	io_pipe_0_bits_rmask,
	io_pipe_0_bits_wmask,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data,
	io_pipe_1_valid,
	io_pipe_1_bits_vd_eew,
	io_pipe_1_bits_wvd_eg,
	io_pipe_1_bits_funct6,
	io_pipe_1_bits_wmask,
	io_pipe_1_bits_rvs1_data,
	io_pipe_1_bits_rvs2_data
);
	input clock;
	input reset;
	input [7:0] io_iss_op_eidx;
	input [1:0] io_iss_op_rvs1_eew;
	input [1:0] io_iss_op_rvs2_eew;
	input [1:0] io_iss_op_vd_eew;
	input [1:0] io_iss_op_sew;
	input [2:0] io_iss_op_funct3;
	input [5:0] io_iss_op_funct6;
	input [4:0] io_iss_op_rs1;
	input [4:0] io_iss_op_rs2;
	input [127:0] io_iss_op_rvs1_data;
	input [127:0] io_iss_op_rvs2_data;
	output wire io_set_vxsat;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [7:0] io_pipe_0_bits_eidx;
	input [1:0] io_pipe_0_bits_rvs1_eew;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [2:0] io_pipe_0_bits_rm;
	input [5:0] io_pipe_0_bits_wvd_eg;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input io_pipe_0_bits_vm;
	input [15:0] io_pipe_0_bits_rmask;
	input [15:0] io_pipe_0_bits_wmask;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input io_pipe_1_valid;
	input [1:0] io_pipe_1_bits_vd_eew;
	input [5:0] io_pipe_1_bits_wvd_eg;
	input [5:0] io_pipe_1_bits_funct6;
	input [15:0] io_pipe_1_bits_wmask;
	input [127:0] io_pipe_1_bits_rvs1_data;
	input [127:0] io_pipe_1_bits_rvs2_data;
	wire [15:0] _sat_arr_io_set_vxsat;
	wire [7:0] _sat_arr_io_out_0;
	wire [7:0] _sat_arr_io_out_1;
	wire [7:0] _sat_arr_io_out_2;
	wire [7:0] _sat_arr_io_out_3;
	wire [7:0] _sat_arr_io_out_4;
	wire [7:0] _sat_arr_io_out_5;
	wire [7:0] _sat_arr_io_out_6;
	wire [7:0] _sat_arr_io_out_7;
	wire [7:0] _sat_arr_io_out_8;
	wire [7:0] _sat_arr_io_out_9;
	wire [7:0] _sat_arr_io_out_10;
	wire [7:0] _sat_arr_io_out_11;
	wire [7:0] _sat_arr_io_out_12;
	wire [7:0] _sat_arr_io_out_13;
	wire [7:0] _sat_arr_io_out_14;
	wire [7:0] _sat_arr_io_out_15;
	wire [15:0] _cmp_arr_io_minmax;
	wire [15:0] _cmp_arr_io_result;
	wire [7:0] _adder_arr_io_out_0;
	wire [7:0] _adder_arr_io_out_1;
	wire [7:0] _adder_arr_io_out_2;
	wire [7:0] _adder_arr_io_out_3;
	wire [7:0] _adder_arr_io_out_4;
	wire [7:0] _adder_arr_io_out_5;
	wire [7:0] _adder_arr_io_out_6;
	wire [7:0] _adder_arr_io_out_7;
	wire [7:0] _adder_arr_io_out_8;
	wire [7:0] _adder_arr_io_out_9;
	wire [7:0] _adder_arr_io_out_10;
	wire [7:0] _adder_arr_io_out_11;
	wire [7:0] _adder_arr_io_out_12;
	wire [7:0] _adder_arr_io_out_13;
	wire [7:0] _adder_arr_io_out_14;
	wire [7:0] _adder_arr_io_out_15;
	wire _adder_arr_io_carry_0;
	wire _adder_arr_io_carry_1;
	wire _adder_arr_io_carry_2;
	wire _adder_arr_io_carry_3;
	wire _adder_arr_io_carry_4;
	wire _adder_arr_io_carry_5;
	wire _adder_arr_io_carry_6;
	wire _adder_arr_io_carry_7;
	wire _adder_arr_io_carry_8;
	wire _adder_arr_io_carry_9;
	wire _adder_arr_io_carry_10;
	wire _adder_arr_io_carry_11;
	wire _adder_arr_io_carry_12;
	wire _adder_arr_io_carry_13;
	wire _adder_arr_io_carry_14;
	wire _adder_arr_io_carry_15;
	reg outs_1_1;
	reg ctrl_signals_11;
	reg ctrl_signals_10;
	reg ctrl_signals_9;
	reg ctrl_signals_8;
	reg ctrl_signals_7;
	reg ctrl_signals_6;
	reg ctrl_signals_5;
	reg outs_3_1;
	reg outs_2_1;
	reg outs_0_1;
	reg ctrl_signals_1;
	wire [7:0] in1_bytes_0 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[7:0] : io_pipe_0_bits_rvs1_data[7:0]);
	wire [7:0] in1_bytes_1 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[15:8] : io_pipe_0_bits_rvs1_data[15:8]);
	wire [7:0] in1_bytes_2 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[23:16] : io_pipe_0_bits_rvs1_data[23:16]);
	wire [7:0] in1_bytes_3 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[31:24] : io_pipe_0_bits_rvs1_data[31:24]);
	wire [7:0] in1_bytes_4 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[39:32] : io_pipe_0_bits_rvs1_data[39:32]);
	wire [7:0] in1_bytes_5 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[47:40] : io_pipe_0_bits_rvs1_data[47:40]);
	wire [7:0] in1_bytes_6 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[55:48] : io_pipe_0_bits_rvs1_data[55:48]);
	wire [7:0] in1_bytes_7 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[63:56] : io_pipe_0_bits_rvs1_data[63:56]);
	wire [7:0] in1_bytes_8 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[71:64] : io_pipe_0_bits_rvs1_data[71:64]);
	wire [7:0] in1_bytes_9 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[79:72] : io_pipe_0_bits_rvs1_data[79:72]);
	wire [7:0] in1_bytes_10 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[87:80] : io_pipe_0_bits_rvs1_data[87:80]);
	wire [7:0] in1_bytes_11 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[95:88] : io_pipe_0_bits_rvs1_data[95:88]);
	wire [7:0] in1_bytes_12 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[103:96] : io_pipe_0_bits_rvs1_data[103:96]);
	wire [7:0] in1_bytes_13 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[111:104] : io_pipe_0_bits_rvs1_data[111:104]);
	wire [7:0] in1_bytes_14 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[119:112] : io_pipe_0_bits_rvs1_data[119:112]);
	wire [7:0] in1_bytes_15 = (ctrl_signals_11 ? io_pipe_0_bits_rvs2_data[127:120] : io_pipe_0_bits_rvs1_data[127:120]);
	wire [7:0] in2_bytes_0 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[7:0] : io_pipe_0_bits_rvs2_data[7:0]);
	wire [7:0] in2_bytes_1 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[15:8] : io_pipe_0_bits_rvs2_data[15:8]);
	wire [7:0] in2_bytes_2 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[23:16] : io_pipe_0_bits_rvs2_data[23:16]);
	wire [7:0] in2_bytes_3 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[31:24] : io_pipe_0_bits_rvs2_data[31:24]);
	wire [7:0] in2_bytes_4 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[39:32] : io_pipe_0_bits_rvs2_data[39:32]);
	wire [7:0] in2_bytes_5 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[47:40] : io_pipe_0_bits_rvs2_data[47:40]);
	wire [7:0] in2_bytes_6 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[55:48] : io_pipe_0_bits_rvs2_data[55:48]);
	wire [7:0] in2_bytes_7 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[63:56] : io_pipe_0_bits_rvs2_data[63:56]);
	wire [7:0] in2_bytes_8 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[71:64] : io_pipe_0_bits_rvs2_data[71:64]);
	wire [7:0] in2_bytes_9 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[79:72] : io_pipe_0_bits_rvs2_data[79:72]);
	wire [7:0] in2_bytes_10 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[87:80] : io_pipe_0_bits_rvs2_data[87:80]);
	wire [7:0] in2_bytes_11 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[95:88] : io_pipe_0_bits_rvs2_data[95:88]);
	wire [7:0] in2_bytes_12 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[103:96] : io_pipe_0_bits_rvs2_data[103:96]);
	wire [7:0] in2_bytes_13 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[111:104] : io_pipe_0_bits_rvs2_data[111:104]);
	wire [7:0] in2_bytes_14 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[119:112] : io_pipe_0_bits_rvs2_data[119:112]);
	wire [7:0] in2_bytes_15 = (ctrl_signals_11 ? io_pipe_0_bits_rvs1_data[127:120] : io_pipe_0_bits_rvs2_data[127:120]);
	reg [7:0] narrow_vs1_0;
	reg [7:0] narrow_vs1_1;
	reg [7:0] narrow_vs1_2;
	reg [7:0] narrow_vs1_3;
	reg [7:0] narrow_vs1_4;
	reg [7:0] narrow_vs1_5;
	reg [7:0] narrow_vs1_6;
	reg [7:0] narrow_vs1_7;
	reg [7:0] narrow_vs1_8;
	reg [7:0] narrow_vs1_9;
	reg [7:0] narrow_vs1_10;
	reg [7:0] narrow_vs1_11;
	reg [7:0] narrow_vs1_12;
	reg [7:0] narrow_vs1_13;
	reg [7:0] narrow_vs1_14;
	reg [7:0] narrow_vs1_15;
	reg [7:0] narrow_vs2_0;
	reg [7:0] narrow_vs2_1;
	reg [7:0] narrow_vs2_2;
	reg [7:0] narrow_vs2_3;
	reg [7:0] narrow_vs2_4;
	reg [7:0] narrow_vs2_5;
	reg [7:0] narrow_vs2_6;
	reg [7:0] narrow_vs2_7;
	reg [7:0] narrow_vs2_8;
	reg [7:0] narrow_vs2_9;
	reg [7:0] narrow_vs2_10;
	reg [7:0] narrow_vs2_11;
	reg [7:0] narrow_vs2_12;
	reg [7:0] narrow_vs2_13;
	reg [7:0] narrow_vs2_14;
	reg [7:0] narrow_vs2_15;
	wire [63:0] _GEN = {{8 {io_pipe_0_bits_rmask[1]}}, {8 {io_pipe_0_bits_rmask[0]}}, {4 {io_pipe_0_bits_rmask[3]}}, {4 {io_pipe_0_bits_rmask[2]}}, {4 {io_pipe_0_bits_rmask[1]}}, {4 {io_pipe_0_bits_rmask[0]}}, {2 {io_pipe_0_bits_rmask[7]}}, {2 {io_pipe_0_bits_rmask[6]}}, {2 {io_pipe_0_bits_rmask[5]}}, {2 {io_pipe_0_bits_rmask[4]}}, {2 {io_pipe_0_bits_rmask[3]}}, {2 {io_pipe_0_bits_rmask[2]}}, {2 {io_pipe_0_bits_rmask[1]}}, {2 {io_pipe_0_bits_rmask[0]}}, io_pipe_0_bits_rmask};
	wire _GEN_0 = io_pipe_0_bits_rvs1_eew < io_pipe_0_bits_vd_eew;
	wire _GEN_1 = io_pipe_0_bits_rvs2_eew < io_pipe_0_bits_vd_eew;
	wire [63:0] _GEN_2 = {7'h00, io_pipe_0_bits_rmask[1], 7'h00, io_pipe_0_bits_rmask[0], 3'h0, io_pipe_0_bits_rmask[3], 3'h0, io_pipe_0_bits_rmask[2], 3'h0, io_pipe_0_bits_rmask[1], 3'h0, io_pipe_0_bits_rmask[0], 1'h0, io_pipe_0_bits_rmask[7], 1'h0, io_pipe_0_bits_rmask[6], 1'h0, io_pipe_0_bits_rmask[5], 1'h0, io_pipe_0_bits_rmask[4], 1'h0, io_pipe_0_bits_rmask[3], 1'h0, io_pipe_0_bits_rmask[2], 1'h0, io_pipe_0_bits_rmask[1], 1'h0, io_pipe_0_bits_rmask[0], io_pipe_0_bits_rmask};
	wire [63:0] _GEN_3 = {_adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_7, _adder_arr_io_carry_15, _adder_arr_io_carry_11, _adder_arr_io_carry_7, _adder_arr_io_carry_3, _adder_arr_io_carry_15, _adder_arr_io_carry_11, _adder_arr_io_carry_7, _adder_arr_io_carry_3, _adder_arr_io_carry_15, _adder_arr_io_carry_11, _adder_arr_io_carry_7, _adder_arr_io_carry_3, _adder_arr_io_carry_15, _adder_arr_io_carry_11, _adder_arr_io_carry_7, _adder_arr_io_carry_3, _adder_arr_io_carry_15, _adder_arr_io_carry_13, _adder_arr_io_carry_11, _adder_arr_io_carry_9, _adder_arr_io_carry_7, _adder_arr_io_carry_5, _adder_arr_io_carry_3, _adder_arr_io_carry_1, _adder_arr_io_carry_15, _adder_arr_io_carry_13, _adder_arr_io_carry_11, _adder_arr_io_carry_9, _adder_arr_io_carry_7, _adder_arr_io_carry_5, _adder_arr_io_carry_3, _adder_arr_io_carry_1, _adder_arr_io_carry_15, _adder_arr_io_carry_14, _adder_arr_io_carry_13, _adder_arr_io_carry_12, _adder_arr_io_carry_11, _adder_arr_io_carry_10, _adder_arr_io_carry_9, _adder_arr_io_carry_8, _adder_arr_io_carry_7, _adder_arr_io_carry_6, _adder_arr_io_carry_5, _adder_arr_io_carry_4, _adder_arr_io_carry_3, _adder_arr_io_carry_2, _adder_arr_io_carry_1, _adder_arr_io_carry_0};
	reg [7:0] r_0;
	reg [7:0] r_1;
	reg [7:0] r_2;
	reg [7:0] r_3;
	reg [7:0] r_4;
	reg [7:0] r_5;
	reg [7:0] r_6;
	reg [7:0] r_7;
	reg [7:0] r_8;
	reg [7:0] r_9;
	reg [7:0] r_10;
	reg [7:0] r_11;
	reg [7:0] r_12;
	reg [7:0] r_13;
	reg [7:0] r_14;
	reg [7:0] r_15;
	reg sat_arr_io_carry_r_0;
	reg sat_arr_io_carry_r_1;
	reg sat_arr_io_carry_r_2;
	reg sat_arr_io_carry_r_3;
	reg sat_arr_io_carry_r_4;
	reg sat_arr_io_carry_r_5;
	reg sat_arr_io_carry_r_6;
	reg sat_arr_io_carry_r_7;
	reg sat_arr_io_carry_r_8;
	reg sat_arr_io_carry_r_9;
	reg sat_arr_io_carry_r_10;
	reg sat_arr_io_carry_r_11;
	reg sat_arr_io_carry_r_12;
	reg sat_arr_io_carry_r_13;
	reg sat_arr_io_carry_r_14;
	reg sat_arr_io_carry_r_15;
	reg sat_arr_io_sub_r;
	wire [7:0] _GEN_4 = {5'h00, 3'h4 - {1'h0, io_pipe_0_bits_vd_eew}};
	wire [7:0] _narrowing_ext_in_sel_T_2 = io_pipe_0_bits_eidx >> _GEN_4;
	wire [63:0] narrowing_ext_in_0 = (_narrowing_ext_in_sel_T_2[0] ? io_pipe_0_bits_rvs2_data[127:64] : io_pipe_0_bits_rvs2_data[63:0]);
	wire [7:0] _narrowing_ext_in_sel_T_5 = io_pipe_0_bits_eidx >> _GEN_4;
	wire [127:0] _GEN_5 = {io_pipe_0_bits_rvs2_data[127:96], io_pipe_0_bits_rvs2_data[95:64], io_pipe_0_bits_rvs2_data[63:32], io_pipe_0_bits_rvs2_data[31:0]};
	wire [31:0] narrowing_ext_in_1 = _GEN_5[_narrowing_ext_in_sel_T_5[1:0] * 32+:32];
	wire [7:0] _narrowing_ext_in_sel_T_8 = io_pipe_0_bits_eidx >> _GEN_4;
	wire [127:0] _GEN_6 = {io_pipe_0_bits_rvs2_data[127:112], io_pipe_0_bits_rvs2_data[111:96], io_pipe_0_bits_rvs2_data[95:80], io_pipe_0_bits_rvs2_data[79:64], io_pipe_0_bits_rvs2_data[63:48], io_pipe_0_bits_rvs2_data[47:32], io_pipe_0_bits_rvs2_data[31:16], io_pipe_0_bits_rvs2_data[15:0]};
	wire [15:0] narrowing_ext_in_2 = _GEN_6[_narrowing_ext_in_sel_T_8[2:0] * 16+:16];
	wire _narrowing_ext_out_T_13 = io_pipe_0_bits_rvs2_eew == 2'h0;
	wire _narrowing_ext_out_T_8 = io_pipe_0_bits_vd_eew == 2'h2;
	wire _narrowing_ext_out_T_17 = io_pipe_0_bits_rvs2_eew == 2'h1;
	wire [63:0] _GEN_7 = {14'h0000, io_pipe_0_bits_wmask[8], io_pipe_0_bits_wmask[0], 12'h000, io_pipe_0_bits_wmask[12], io_pipe_0_bits_wmask[8], io_pipe_0_bits_wmask[4], io_pipe_0_bits_wmask[0], 8'h00, io_pipe_0_bits_wmask[14], io_pipe_0_bits_wmask[12], io_pipe_0_bits_wmask[10], io_pipe_0_bits_wmask[8], io_pipe_0_bits_wmask[6], io_pipe_0_bits_wmask[4], io_pipe_0_bits_wmask[2], io_pipe_0_bits_wmask[0], io_pipe_0_bits_wmask};
	wire [27:0] _GEN_8 = {io_pipe_0_bits_eidx[6:1], 1'h0, io_pipe_0_bits_eidx[6:2], 2'h0, io_pipe_0_bits_eidx[6:3], 3'h0, io_pipe_0_bits_eidx[6:4], 4'h0};
	wire [142:0] _mask_write_mask_T_68 = {127'h00000000000000000000000000000000, _GEN_7[io_pipe_0_bits_rvs1_eew * 16+:16]} << _GEN_8[io_pipe_0_bits_rvs1_eew * 7+:7];
	wire [5:0] iss_ctrl_decode_invInputs = ~io_iss_op_funct6;
	wire [1:0] _iss_ctrl_decode_andMatrixOutputs_T_2 = {io_iss_op_funct6[2], iss_ctrl_decode_invInputs[4]};
	wire [2:0] _iss_ctrl_decode_andMatrixOutputs_T_8 = {iss_ctrl_decode_invInputs[0], io_iss_op_funct6[4], iss_ctrl_decode_invInputs[5]};
	wire [3:0] _iss_ctrl_decode_andMatrixOutputs_T_12 = {io_iss_op_funct6[0], iss_ctrl_decode_invInputs[2], io_iss_op_funct6[4], iss_ctrl_decode_invInputs[5]};
	wire [1:0] _iss_ctrl_decode_andMatrixOutputs_T_15 = {io_iss_op_funct6[3], io_iss_op_funct6[4]};
	wire [7:0] _GEN_9 = {5'h00, 3'h4 - {1'h0, io_iss_op_vd_eew}};
	wire [7:0] _narrow_vs1_T_2 = io_iss_op_eidx >> _GEN_9;
	wire [7:0] narrow_vs1_lo = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[71:64] : io_iss_op_rvs1_data[7:0]);
	wire [7:0] narrow_vs1_lo_1 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[79:72] : io_iss_op_rvs1_data[15:8]);
	wire [7:0] narrow_vs1_lo_2 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[87:80] : io_iss_op_rvs1_data[23:16]);
	wire [7:0] narrow_vs1_lo_3 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[95:88] : io_iss_op_rvs1_data[31:24]);
	wire [7:0] narrow_vs1_lo_4 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[103:96] : io_iss_op_rvs1_data[39:32]);
	wire [7:0] narrow_vs1_lo_5 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[111:104] : io_iss_op_rvs1_data[47:40]);
	wire [7:0] narrow_vs1_lo_6 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[119:112] : io_iss_op_rvs1_data[55:48]);
	wire [7:0] narrow_vs1_lo_7 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[127:120] : io_iss_op_rvs1_data[63:56]);
	wire [15:0] narrow_vs1_lo_8 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[79:64] : io_iss_op_rvs1_data[15:0]);
	wire [15:0] narrow_vs1_lo_9 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[95:80] : io_iss_op_rvs1_data[31:16]);
	wire [15:0] narrow_vs1_lo_10 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[111:96] : io_iss_op_rvs1_data[47:32]);
	wire [15:0] narrow_vs1_lo_11 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[127:112] : io_iss_op_rvs1_data[63:48]);
	wire [31:0] narrow_vs1_lo_12 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[95:64] : io_iss_op_rvs1_data[31:0]);
	wire [31:0] narrow_vs1_lo_13 = (_narrow_vs1_T_2[0] ? io_iss_op_rvs1_data[127:96] : io_iss_op_rvs1_data[63:32]);
	wire [127:0] _narrow_vs1_T_5 = {{8 {narrow_vs1_lo_7[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_7, {8 {narrow_vs1_lo_6[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_6, {8 {narrow_vs1_lo_5[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_5, {8 {narrow_vs1_lo_4[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_4, {8 {narrow_vs1_lo_3[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_3, {8 {narrow_vs1_lo_2[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_2, {8 {narrow_vs1_lo_1[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo_1, {8 {narrow_vs1_lo[7] & io_iss_op_funct6[0]}}, narrow_vs1_lo};
	wire [511:0] _GEN_10 = {_narrow_vs1_T_5, {32 {narrow_vs1_lo_13[31] & io_iss_op_funct6[0]}}, narrow_vs1_lo_13, {32 {narrow_vs1_lo_12[31] & io_iss_op_funct6[0]}}, narrow_vs1_lo_12, {16 {narrow_vs1_lo_11[15] & io_iss_op_funct6[0]}}, narrow_vs1_lo_11, {16 {narrow_vs1_lo_10[15] & io_iss_op_funct6[0]}}, narrow_vs1_lo_10, {16 {narrow_vs1_lo_9[15] & io_iss_op_funct6[0]}}, narrow_vs1_lo_9, {16 {narrow_vs1_lo_8[15] & io_iss_op_funct6[0]}}, narrow_vs1_lo_8, _narrow_vs1_T_5};
	wire [7:0] _narrow_vs2_T_2 = io_iss_op_eidx >> _GEN_9;
	wire [7:0] narrow_vs2_lo = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[71:64] : io_iss_op_rvs2_data[7:0]);
	wire [7:0] narrow_vs2_lo_1 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[79:72] : io_iss_op_rvs2_data[15:8]);
	wire [7:0] narrow_vs2_lo_2 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[87:80] : io_iss_op_rvs2_data[23:16]);
	wire [7:0] narrow_vs2_lo_3 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[95:88] : io_iss_op_rvs2_data[31:24]);
	wire [7:0] narrow_vs2_lo_4 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[103:96] : io_iss_op_rvs2_data[39:32]);
	wire [7:0] narrow_vs2_lo_5 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[111:104] : io_iss_op_rvs2_data[47:40]);
	wire [7:0] narrow_vs2_lo_6 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[119:112] : io_iss_op_rvs2_data[55:48]);
	wire [7:0] narrow_vs2_lo_7 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[127:120] : io_iss_op_rvs2_data[63:56]);
	wire [15:0] narrow_vs2_lo_8 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[79:64] : io_iss_op_rvs2_data[15:0]);
	wire [15:0] narrow_vs2_lo_9 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[95:80] : io_iss_op_rvs2_data[31:16]);
	wire [15:0] narrow_vs2_lo_10 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[111:96] : io_iss_op_rvs2_data[47:32]);
	wire [15:0] narrow_vs2_lo_11 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[127:112] : io_iss_op_rvs2_data[63:48]);
	wire [31:0] narrow_vs2_lo_12 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[95:64] : io_iss_op_rvs2_data[31:0]);
	wire [31:0] narrow_vs2_lo_13 = (_narrow_vs2_T_2[0] ? io_iss_op_rvs2_data[127:96] : io_iss_op_rvs2_data[63:32]);
	wire [127:0] _narrow_vs2_T_5 = {{8 {narrow_vs2_lo_7[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_7, {8 {narrow_vs2_lo_6[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_6, {8 {narrow_vs2_lo_5[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_5, {8 {narrow_vs2_lo_4[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_4, {8 {narrow_vs2_lo_3[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_3, {8 {narrow_vs2_lo_2[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_2, {8 {narrow_vs2_lo_1[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo_1, {8 {narrow_vs2_lo[7] & io_iss_op_funct6[0]}}, narrow_vs2_lo};
	wire [511:0] _GEN_11 = {_narrow_vs2_T_5, {32 {narrow_vs2_lo_13[31] & io_iss_op_funct6[0]}}, narrow_vs2_lo_13, {32 {narrow_vs2_lo_12[31] & io_iss_op_funct6[0]}}, narrow_vs2_lo_12, {16 {narrow_vs2_lo_11[15] & io_iss_op_funct6[0]}}, narrow_vs2_lo_11, {16 {narrow_vs2_lo_10[15] & io_iss_op_funct6[0]}}, narrow_vs2_lo_10, {16 {narrow_vs2_lo_9[15] & io_iss_op_funct6[0]}}, narrow_vs2_lo_9, {16 {narrow_vs2_lo_8[15] & io_iss_op_funct6[0]}}, narrow_vs2_lo_8, _narrow_vs2_T_5};
	always @(posedge clock) begin
		outs_1_1 <= |{&_iss_ctrl_decode_andMatrixOutputs_T_12, &_iss_ctrl_decode_andMatrixOutputs_T_15};
		ctrl_signals_11 <= |{&{io_iss_op_funct6[0], io_iss_op_funct6[1], iss_ctrl_decode_invInputs[3], iss_ctrl_decode_invInputs[4], iss_ctrl_decode_invInputs[5]}, &{io_iss_op_funct6[1], io_iss_op_funct6[2], iss_ctrl_decode_invInputs[4]}, &{io_iss_op_funct6[1], io_iss_op_funct6[2], io_iss_op_funct6[3]}};
		ctrl_signals_10 <= |{io_iss_op_funct6[1], io_iss_op_funct6[2], &_iss_ctrl_decode_andMatrixOutputs_T_2};
		ctrl_signals_9 <= &_iss_ctrl_decode_andMatrixOutputs_T_8;
		ctrl_signals_8 <= |{&_iss_ctrl_decode_andMatrixOutputs_T_8, &_iss_ctrl_decode_andMatrixOutputs_T_12};
		ctrl_signals_7 <= io_iss_op_funct6[3];
		ctrl_signals_6 <= io_iss_op_funct6[1];
		ctrl_signals_5 <= &{iss_ctrl_decode_invInputs[4], io_iss_op_funct6[5]};
		outs_3_1 <= &{io_iss_op_funct6[2], iss_ctrl_decode_invInputs[3], io_iss_op_funct6[4], iss_ctrl_decode_invInputs[5]};
		outs_2_1 <= &_iss_ctrl_decode_andMatrixOutputs_T_2;
		outs_0_1 <= &{iss_ctrl_decode_invInputs[0], io_iss_op_funct6[1], iss_ctrl_decode_invInputs[2], iss_ctrl_decode_invInputs[3], iss_ctrl_decode_invInputs[5], io_iss_op_funct3[1]};
		ctrl_signals_1 <= &_iss_ctrl_decode_andMatrixOutputs_T_15;
		narrow_vs1_0 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 7-:8];
		narrow_vs1_1 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 15-:8];
		narrow_vs1_2 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 23-:8];
		narrow_vs1_3 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 31-:8];
		narrow_vs1_4 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 39-:8];
		narrow_vs1_5 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 47-:8];
		narrow_vs1_6 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 55-:8];
		narrow_vs1_7 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 63-:8];
		narrow_vs1_8 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 71-:8];
		narrow_vs1_9 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 79-:8];
		narrow_vs1_10 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 87-:8];
		narrow_vs1_11 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 95-:8];
		narrow_vs1_12 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 103-:8];
		narrow_vs1_13 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 111-:8];
		narrow_vs1_14 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 119-:8];
		narrow_vs1_15 <= _GEN_10[(io_iss_op_rvs1_eew * 128) + 127-:8];
		narrow_vs2_0 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 7-:8];
		narrow_vs2_1 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 15-:8];
		narrow_vs2_2 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 23-:8];
		narrow_vs2_3 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 31-:8];
		narrow_vs2_4 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 39-:8];
		narrow_vs2_5 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 47-:8];
		narrow_vs2_6 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 55-:8];
		narrow_vs2_7 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 63-:8];
		narrow_vs2_8 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 71-:8];
		narrow_vs2_9 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 79-:8];
		narrow_vs2_10 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 87-:8];
		narrow_vs2_11 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 95-:8];
		narrow_vs2_12 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 103-:8];
		narrow_vs2_13 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 111-:8];
		narrow_vs2_14 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 119-:8];
		narrow_vs2_15 <= _GEN_11[(io_iss_op_rvs2_eew * 128) + 127-:8];
		if (io_pipe_0_valid & ctrl_signals_5) begin
			r_0 <= _adder_arr_io_out_0;
			r_1 <= _adder_arr_io_out_1;
			r_2 <= _adder_arr_io_out_2;
			r_3 <= _adder_arr_io_out_3;
			r_4 <= _adder_arr_io_out_4;
			r_5 <= _adder_arr_io_out_5;
			r_6 <= _adder_arr_io_out_6;
			r_7 <= _adder_arr_io_out_7;
			r_8 <= _adder_arr_io_out_8;
			r_9 <= _adder_arr_io_out_9;
			r_10 <= _adder_arr_io_out_10;
			r_11 <= _adder_arr_io_out_11;
			r_12 <= _adder_arr_io_out_12;
			r_13 <= _adder_arr_io_out_13;
			r_14 <= _adder_arr_io_out_14;
			r_15 <= _adder_arr_io_out_15;
		end
		if (io_pipe_0_valid & ctrl_signals_5) begin
			sat_arr_io_carry_r_0 <= _adder_arr_io_carry_0;
			sat_arr_io_carry_r_1 <= _adder_arr_io_carry_1;
			sat_arr_io_carry_r_2 <= _adder_arr_io_carry_2;
			sat_arr_io_carry_r_3 <= _adder_arr_io_carry_3;
			sat_arr_io_carry_r_4 <= _adder_arr_io_carry_4;
			sat_arr_io_carry_r_5 <= _adder_arr_io_carry_5;
			sat_arr_io_carry_r_6 <= _adder_arr_io_carry_6;
			sat_arr_io_carry_r_7 <= _adder_arr_io_carry_7;
			sat_arr_io_carry_r_8 <= _adder_arr_io_carry_8;
			sat_arr_io_carry_r_9 <= _adder_arr_io_carry_9;
			sat_arr_io_carry_r_10 <= _adder_arr_io_carry_10;
			sat_arr_io_carry_r_11 <= _adder_arr_io_carry_11;
			sat_arr_io_carry_r_12 <= _adder_arr_io_carry_12;
			sat_arr_io_carry_r_13 <= _adder_arr_io_carry_13;
			sat_arr_io_carry_r_14 <= _adder_arr_io_carry_14;
			sat_arr_io_carry_r_15 <= _adder_arr_io_carry_15;
		end
		if (io_pipe_0_valid & ctrl_signals_5)
			sat_arr_io_sub_r <= ctrl_signals_6;
	end
	AdderArray adder_arr(
		.io_in1_0((_GEN_0 ? narrow_vs1_0 : in1_bytes_0)),
		.io_in1_1((_GEN_0 ? narrow_vs1_1 : in1_bytes_1)),
		.io_in1_2((_GEN_0 ? narrow_vs1_2 : in1_bytes_2)),
		.io_in1_3((_GEN_0 ? narrow_vs1_3 : in1_bytes_3)),
		.io_in1_4((_GEN_0 ? narrow_vs1_4 : in1_bytes_4)),
		.io_in1_5((_GEN_0 ? narrow_vs1_5 : in1_bytes_5)),
		.io_in1_6((_GEN_0 ? narrow_vs1_6 : in1_bytes_6)),
		.io_in1_7((_GEN_0 ? narrow_vs1_7 : in1_bytes_7)),
		.io_in1_8((_GEN_0 ? narrow_vs1_8 : in1_bytes_8)),
		.io_in1_9((_GEN_0 ? narrow_vs1_9 : in1_bytes_9)),
		.io_in1_10((_GEN_0 ? narrow_vs1_10 : in1_bytes_10)),
		.io_in1_11((_GEN_0 ? narrow_vs1_11 : in1_bytes_11)),
		.io_in1_12((_GEN_0 ? narrow_vs1_12 : in1_bytes_12)),
		.io_in1_13((_GEN_0 ? narrow_vs1_13 : in1_bytes_13)),
		.io_in1_14((_GEN_0 ? narrow_vs1_14 : in1_bytes_14)),
		.io_in1_15((_GEN_0 ? narrow_vs1_15 : in1_bytes_15)),
		.io_in2_0((_GEN_1 ? narrow_vs2_0 : in2_bytes_0)),
		.io_in2_1((_GEN_1 ? narrow_vs2_1 : in2_bytes_1)),
		.io_in2_2((_GEN_1 ? narrow_vs2_2 : in2_bytes_2)),
		.io_in2_3((_GEN_1 ? narrow_vs2_3 : in2_bytes_3)),
		.io_in2_4((_GEN_1 ? narrow_vs2_4 : in2_bytes_4)),
		.io_in2_5((_GEN_1 ? narrow_vs2_5 : in2_bytes_5)),
		.io_in2_6((_GEN_1 ? narrow_vs2_6 : in2_bytes_6)),
		.io_in2_7((_GEN_1 ? narrow_vs2_7 : in2_bytes_7)),
		.io_in2_8((_GEN_1 ? narrow_vs2_8 : in2_bytes_8)),
		.io_in2_9((_GEN_1 ? narrow_vs2_9 : in2_bytes_9)),
		.io_in2_10((_GEN_1 ? narrow_vs2_10 : in2_bytes_10)),
		.io_in2_11((_GEN_1 ? narrow_vs2_11 : in2_bytes_11)),
		.io_in2_12((_GEN_1 ? narrow_vs2_12 : in2_bytes_12)),
		.io_in2_13((_GEN_1 ? narrow_vs2_13 : in2_bytes_13)),
		.io_in2_14((_GEN_1 ? narrow_vs2_14 : in2_bytes_14)),
		.io_in2_15((_GEN_1 ? narrow_vs2_15 : in2_bytes_15)),
		.io_incr_0(1'h0),
		.io_incr_1(1'h0),
		.io_incr_2(1'h0),
		.io_incr_3(1'h0),
		.io_incr_4(1'h0),
		.io_incr_5(1'h0),
		.io_incr_6(1'h0),
		.io_incr_7(1'h0),
		.io_incr_8(1'h0),
		.io_incr_9(1'h0),
		.io_incr_10(1'h0),
		.io_incr_11(1'h0),
		.io_incr_12(1'h0),
		.io_incr_13(1'h0),
		.io_incr_14(1'h0),
		.io_incr_15(1'h0),
		.io_mask_carry(_GEN_2[io_pipe_0_bits_rvs2_eew * 16+:16]),
		.io_signed(io_pipe_0_bits_funct6[0]),
		.io_eew(io_pipe_0_bits_vd_eew),
		.io_avg(ctrl_signals_7),
		.io_rm(io_pipe_0_bits_rm[1:0]),
		.io_sub(ctrl_signals_6),
		.io_cmask(ctrl_signals_8 & (~io_pipe_0_bits_vm | ctrl_signals_9)),
		.io_out_0(_adder_arr_io_out_0),
		.io_out_1(_adder_arr_io_out_1),
		.io_out_2(_adder_arr_io_out_2),
		.io_out_3(_adder_arr_io_out_3),
		.io_out_4(_adder_arr_io_out_4),
		.io_out_5(_adder_arr_io_out_5),
		.io_out_6(_adder_arr_io_out_6),
		.io_out_7(_adder_arr_io_out_7),
		.io_out_8(_adder_arr_io_out_8),
		.io_out_9(_adder_arr_io_out_9),
		.io_out_10(_adder_arr_io_out_10),
		.io_out_11(_adder_arr_io_out_11),
		.io_out_12(_adder_arr_io_out_12),
		.io_out_13(_adder_arr_io_out_13),
		.io_out_14(_adder_arr_io_out_14),
		.io_out_15(_adder_arr_io_out_15),
		.io_carry_0(_adder_arr_io_carry_0),
		.io_carry_1(_adder_arr_io_carry_1),
		.io_carry_2(_adder_arr_io_carry_2),
		.io_carry_3(_adder_arr_io_carry_3),
		.io_carry_4(_adder_arr_io_carry_4),
		.io_carry_5(_adder_arr_io_carry_5),
		.io_carry_6(_adder_arr_io_carry_6),
		.io_carry_7(_adder_arr_io_carry_7),
		.io_carry_8(_adder_arr_io_carry_8),
		.io_carry_9(_adder_arr_io_carry_9),
		.io_carry_10(_adder_arr_io_carry_10),
		.io_carry_11(_adder_arr_io_carry_11),
		.io_carry_12(_adder_arr_io_carry_12),
		.io_carry_13(_adder_arr_io_carry_13),
		.io_carry_14(_adder_arr_io_carry_14),
		.io_carry_15(_adder_arr_io_carry_15)
	);
	CompareArray cmp_arr(
		.io_in1_0(in1_bytes_0),
		.io_in1_1(in1_bytes_1),
		.io_in1_2(in1_bytes_2),
		.io_in1_3(in1_bytes_3),
		.io_in1_4(in1_bytes_4),
		.io_in1_5(in1_bytes_5),
		.io_in1_6(in1_bytes_6),
		.io_in1_7(in1_bytes_7),
		.io_in1_8(in1_bytes_8),
		.io_in1_9(in1_bytes_9),
		.io_in1_10(in1_bytes_10),
		.io_in1_11(in1_bytes_11),
		.io_in1_12(in1_bytes_12),
		.io_in1_13(in1_bytes_13),
		.io_in1_14(in1_bytes_14),
		.io_in1_15(in1_bytes_15),
		.io_in2_0(in2_bytes_0),
		.io_in2_1(in2_bytes_1),
		.io_in2_2(in2_bytes_2),
		.io_in2_3(in2_bytes_3),
		.io_in2_4(in2_bytes_4),
		.io_in2_5(in2_bytes_5),
		.io_in2_6(in2_bytes_6),
		.io_in2_7(in2_bytes_7),
		.io_in2_8(in2_bytes_8),
		.io_in2_9(in2_bytes_9),
		.io_in2_10(in2_bytes_10),
		.io_in2_11(in2_bytes_11),
		.io_in2_12(in2_bytes_12),
		.io_in2_13(in2_bytes_13),
		.io_in2_14(in2_bytes_14),
		.io_in2_15(in2_bytes_15),
		.io_eew(io_pipe_0_bits_rvs1_eew),
		.io_signed(io_pipe_0_bits_funct6[0]),
		.io_less(ctrl_signals_10),
		.io_sle(io_pipe_0_bits_funct6[2:1] == 2'h2),
		.io_inv(io_pipe_0_bits_funct6[0]),
		.io_minmax(_cmp_arr_io_minmax),
		.io_result(_cmp_arr_io_result)
	);
	SaturatedSumArray sat_arr(
		.io_sum_0(r_0),
		.io_sum_1(r_1),
		.io_sum_2(r_2),
		.io_sum_3(r_3),
		.io_sum_4(r_4),
		.io_sum_5(r_5),
		.io_sum_6(r_6),
		.io_sum_7(r_7),
		.io_sum_8(r_8),
		.io_sum_9(r_9),
		.io_sum_10(r_10),
		.io_sum_11(r_11),
		.io_sum_12(r_12),
		.io_sum_13(r_13),
		.io_sum_14(r_14),
		.io_sum_15(r_15),
		.io_carry_0(sat_arr_io_carry_r_0),
		.io_carry_1(sat_arr_io_carry_r_1),
		.io_carry_2(sat_arr_io_carry_r_2),
		.io_carry_3(sat_arr_io_carry_r_3),
		.io_carry_4(sat_arr_io_carry_r_4),
		.io_carry_5(sat_arr_io_carry_r_5),
		.io_carry_6(sat_arr_io_carry_r_6),
		.io_carry_7(sat_arr_io_carry_r_7),
		.io_carry_8(sat_arr_io_carry_r_8),
		.io_carry_9(sat_arr_io_carry_r_9),
		.io_carry_10(sat_arr_io_carry_r_10),
		.io_carry_11(sat_arr_io_carry_r_11),
		.io_carry_12(sat_arr_io_carry_r_12),
		.io_carry_13(sat_arr_io_carry_r_13),
		.io_carry_14(sat_arr_io_carry_r_14),
		.io_carry_15(sat_arr_io_carry_r_15),
		.io_in1_sign_0(io_pipe_1_bits_rvs1_data[7]),
		.io_in1_sign_1(io_pipe_1_bits_rvs1_data[15]),
		.io_in1_sign_2(io_pipe_1_bits_rvs1_data[23]),
		.io_in1_sign_3(io_pipe_1_bits_rvs1_data[31]),
		.io_in1_sign_4(io_pipe_1_bits_rvs1_data[39]),
		.io_in1_sign_5(io_pipe_1_bits_rvs1_data[47]),
		.io_in1_sign_6(io_pipe_1_bits_rvs1_data[55]),
		.io_in1_sign_7(io_pipe_1_bits_rvs1_data[63]),
		.io_in1_sign_8(io_pipe_1_bits_rvs1_data[71]),
		.io_in1_sign_9(io_pipe_1_bits_rvs1_data[79]),
		.io_in1_sign_10(io_pipe_1_bits_rvs1_data[87]),
		.io_in1_sign_11(io_pipe_1_bits_rvs1_data[95]),
		.io_in1_sign_12(io_pipe_1_bits_rvs1_data[103]),
		.io_in1_sign_13(io_pipe_1_bits_rvs1_data[111]),
		.io_in1_sign_14(io_pipe_1_bits_rvs1_data[119]),
		.io_in1_sign_15(io_pipe_1_bits_rvs1_data[127]),
		.io_in2_sign_0(io_pipe_1_bits_rvs2_data[7]),
		.io_in2_sign_1(io_pipe_1_bits_rvs2_data[15]),
		.io_in2_sign_2(io_pipe_1_bits_rvs2_data[23]),
		.io_in2_sign_3(io_pipe_1_bits_rvs2_data[31]),
		.io_in2_sign_4(io_pipe_1_bits_rvs2_data[39]),
		.io_in2_sign_5(io_pipe_1_bits_rvs2_data[47]),
		.io_in2_sign_6(io_pipe_1_bits_rvs2_data[55]),
		.io_in2_sign_7(io_pipe_1_bits_rvs2_data[63]),
		.io_in2_sign_8(io_pipe_1_bits_rvs2_data[71]),
		.io_in2_sign_9(io_pipe_1_bits_rvs2_data[79]),
		.io_in2_sign_10(io_pipe_1_bits_rvs2_data[87]),
		.io_in2_sign_11(io_pipe_1_bits_rvs2_data[95]),
		.io_in2_sign_12(io_pipe_1_bits_rvs2_data[103]),
		.io_in2_sign_13(io_pipe_1_bits_rvs2_data[111]),
		.io_in2_sign_14(io_pipe_1_bits_rvs2_data[119]),
		.io_in2_sign_15(io_pipe_1_bits_rvs2_data[127]),
		.io_sub(sat_arr_io_sub_r),
		.io_eew(io_pipe_1_bits_vd_eew),
		.io_signed(io_pipe_1_bits_funct6[0]),
		.io_set_vxsat(_sat_arr_io_set_vxsat),
		.io_out_0(_sat_arr_io_out_0),
		.io_out_1(_sat_arr_io_out_1),
		.io_out_2(_sat_arr_io_out_2),
		.io_out_3(_sat_arr_io_out_3),
		.io_out_4(_sat_arr_io_out_4),
		.io_out_5(_sat_arr_io_out_5),
		.io_out_6(_sat_arr_io_out_6),
		.io_out_7(_sat_arr_io_out_7),
		.io_out_8(_sat_arr_io_out_8),
		.io_out_9(_sat_arr_io_out_9),
		.io_out_10(_sat_arr_io_out_10),
		.io_out_11(_sat_arr_io_out_11),
		.io_out_12(_sat_arr_io_out_12),
		.io_out_13(_sat_arr_io_out_13),
		.io_out_14(_sat_arr_io_out_14),
		.io_out_15(_sat_arr_io_out_15)
	);
	assign io_set_vxsat = io_pipe_1_valid & |((io_pipe_1_valid ? _sat_arr_io_set_vxsat : 16'h0000) & io_pipe_1_bits_wmask);
	assign io_write_valid = io_pipe_1_valid | (io_pipe_0_valid & ~ctrl_signals_5);
	assign io_write_bits_eg = (io_pipe_1_valid ? io_pipe_1_bits_wvd_eg : io_pipe_0_bits_wvd_eg);
	assign io_write_bits_data = (io_pipe_1_valid ? {_sat_arr_io_out_15, _sat_arr_io_out_14, _sat_arr_io_out_13, _sat_arr_io_out_12, _sat_arr_io_out_11, _sat_arr_io_out_10, _sat_arr_io_out_9, _sat_arr_io_out_8, _sat_arr_io_out_7, _sat_arr_io_out_6, _sat_arr_io_out_5, _sat_arr_io_out_4, _sat_arr_io_out_3, _sat_arr_io_out_2, _sat_arr_io_out_1, _sat_arr_io_out_0} : (((outs_0_1 | outs_1_1) | outs_2_1) | outs_3_1 ? (((outs_0_1 ? ((((((io_pipe_0_bits_vd_eew == 2'h1) & _narrowing_ext_out_T_13 ? {{8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[63]}}, narrowing_ext_in_0[63:56], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[55]}}, narrowing_ext_in_0[55:48], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[47]}}, narrowing_ext_in_0[47:40], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[39]}}, narrowing_ext_in_0[39:32], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[31]}}, narrowing_ext_in_0[31:24], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[23]}}, narrowing_ext_in_0[23:16], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[15]}}, narrowing_ext_in_0[15:8], {8 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[7]}}, narrowing_ext_in_0[7:0]} : 128'h00000000000000000000000000000000) | (_narrowing_ext_out_T_8 & _narrowing_ext_out_T_13 ? {{24 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[31]}}, narrowing_ext_in_1[31:24], {24 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[23]}}, narrowing_ext_in_1[23:16], {24 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[15]}}, narrowing_ext_in_1[15:8], {24 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[7]}}, narrowing_ext_in_1[7:0]} : 128'h00000000000000000000000000000000)) | (_narrowing_ext_out_T_8 & _narrowing_ext_out_T_17 ? {{16 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[63]}}, narrowing_ext_in_0[63:48], {16 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[47]}}, narrowing_ext_in_0[47:32], {16 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[31]}}, narrowing_ext_in_0[31:16], {16 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[15]}}, narrowing_ext_in_0[15:0]} : 128'h00000000000000000000000000000000)) | (&io_pipe_0_bits_vd_eew & _narrowing_ext_out_T_13 ? {{56 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_2[15]}}, narrowing_ext_in_2[15:8], {56 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_2[7]}}, narrowing_ext_in_2[7:0]} : 128'h00000000000000000000000000000000)) | (&io_pipe_0_bits_vd_eew & _narrowing_ext_out_T_17 ? {{48 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[31]}}, narrowing_ext_in_1[31:16], {48 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_1[15]}}, narrowing_ext_in_1[15:0]} : 128'h00000000000000000000000000000000)) | (&io_pipe_0_bits_vd_eew & (io_pipe_0_bits_rvs2_eew == 2'h2) ? {{32 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[63]}}, narrowing_ext_in_0[63:32], {32 {io_pipe_0_bits_rs1[0] & narrowing_ext_in_0[31]}}, narrowing_ext_in_0[31:0]} : 128'h00000000000000000000000000000000) : 128'h00000000000000000000000000000000) | (outs_1_1 ? {2 {{2 {{2 {(ctrl_signals_1 ? _cmp_arr_io_result : _GEN_3[io_pipe_0_bits_rvs1_eew * 16+:16] ^ {16 {ctrl_signals_6}})}}}}}} : 128'h00000000000000000000000000000000)) | (outs_2_1 ? {(_cmp_arr_io_minmax[15] ? io_pipe_0_bits_rvs2_data[127:120] : io_pipe_0_bits_rvs1_data[127:120]), (_cmp_arr_io_minmax[14] ? io_pipe_0_bits_rvs2_data[119:112] : io_pipe_0_bits_rvs1_data[119:112]), (_cmp_arr_io_minmax[13] ? io_pipe_0_bits_rvs2_data[111:104] : io_pipe_0_bits_rvs1_data[111:104]), (_cmp_arr_io_minmax[12] ? io_pipe_0_bits_rvs2_data[103:96] : io_pipe_0_bits_rvs1_data[103:96]), (_cmp_arr_io_minmax[11] ? io_pipe_0_bits_rvs2_data[95:88] : io_pipe_0_bits_rvs1_data[95:88]), (_cmp_arr_io_minmax[10] ? io_pipe_0_bits_rvs2_data[87:80] : io_pipe_0_bits_rvs1_data[87:80]), (_cmp_arr_io_minmax[9] ? io_pipe_0_bits_rvs2_data[79:72] : io_pipe_0_bits_rvs1_data[79:72]), (_cmp_arr_io_minmax[8] ? io_pipe_0_bits_rvs2_data[71:64] : io_pipe_0_bits_rvs1_data[71:64]), (_cmp_arr_io_minmax[7] ? io_pipe_0_bits_rvs2_data[63:56] : io_pipe_0_bits_rvs1_data[63:56]), (_cmp_arr_io_minmax[6] ? io_pipe_0_bits_rvs2_data[55:48] : io_pipe_0_bits_rvs1_data[55:48]), (_cmp_arr_io_minmax[5] ? io_pipe_0_bits_rvs2_data[47:40] : io_pipe_0_bits_rvs1_data[47:40]), (_cmp_arr_io_minmax[4] ? io_pipe_0_bits_rvs2_data[39:32] : io_pipe_0_bits_rvs1_data[39:32]), (_cmp_arr_io_minmax[3] ? io_pipe_0_bits_rvs2_data[31:24] : io_pipe_0_bits_rvs1_data[31:24]), (_cmp_arr_io_minmax[2] ? io_pipe_0_bits_rvs2_data[23:16] : io_pipe_0_bits_rvs1_data[23:16]), (_cmp_arr_io_minmax[1] ? io_pipe_0_bits_rvs2_data[15:8] : io_pipe_0_bits_rvs1_data[15:8]), (_cmp_arr_io_minmax[0] ? io_pipe_0_bits_rvs2_data[7:0] : io_pipe_0_bits_rvs1_data[7:0])} : 128'h00000000000000000000000000000000)) | (outs_3_1 ? {(_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 15] ? io_pipe_0_bits_rvs1_data[127:120] : io_pipe_0_bits_rvs2_data[127:120]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 14] ? io_pipe_0_bits_rvs1_data[119:112] : io_pipe_0_bits_rvs2_data[119:112]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 13] ? io_pipe_0_bits_rvs1_data[111:104] : io_pipe_0_bits_rvs2_data[111:104]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 12] ? io_pipe_0_bits_rvs1_data[103:96] : io_pipe_0_bits_rvs2_data[103:96]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 11] ? io_pipe_0_bits_rvs1_data[95:88] : io_pipe_0_bits_rvs2_data[95:88]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 10] ? io_pipe_0_bits_rvs1_data[87:80] : io_pipe_0_bits_rvs2_data[87:80]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 9] ? io_pipe_0_bits_rvs1_data[79:72] : io_pipe_0_bits_rvs2_data[79:72]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 8] ? io_pipe_0_bits_rvs1_data[71:64] : io_pipe_0_bits_rvs2_data[71:64]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 7] ? io_pipe_0_bits_rvs1_data[63:56] : io_pipe_0_bits_rvs2_data[63:56]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 6] ? io_pipe_0_bits_rvs1_data[55:48] : io_pipe_0_bits_rvs2_data[55:48]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 5] ? io_pipe_0_bits_rvs1_data[47:40] : io_pipe_0_bits_rvs2_data[47:40]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 4] ? io_pipe_0_bits_rvs1_data[39:32] : io_pipe_0_bits_rvs2_data[39:32]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 3] ? io_pipe_0_bits_rvs1_data[31:24] : io_pipe_0_bits_rvs2_data[31:24]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 2] ? io_pipe_0_bits_rvs1_data[23:16] : io_pipe_0_bits_rvs2_data[23:16]), (_GEN[(io_pipe_0_bits_rvs2_eew * 16) + 1] ? io_pipe_0_bits_rvs1_data[15:8] : io_pipe_0_bits_rvs2_data[15:8]), (_GEN[io_pipe_0_bits_rvs2_eew * 16] ? io_pipe_0_bits_rvs1_data[7:0] : io_pipe_0_bits_rvs2_data[7:0])} : 128'h00000000000000000000000000000000) : {_adder_arr_io_out_15, _adder_arr_io_out_14, _adder_arr_io_out_13, _adder_arr_io_out_12, _adder_arr_io_out_11, _adder_arr_io_out_10, _adder_arr_io_out_9, _adder_arr_io_out_8, _adder_arr_io_out_7, _adder_arr_io_out_6, _adder_arr_io_out_5, _adder_arr_io_out_4, _adder_arr_io_out_3, _adder_arr_io_out_2, _adder_arr_io_out_1, _adder_arr_io_out_0}));
	assign io_write_bits_mask = (io_pipe_1_valid ? {{8 {io_pipe_1_bits_wmask[15]}}, {8 {io_pipe_1_bits_wmask[14]}}, {8 {io_pipe_1_bits_wmask[13]}}, {8 {io_pipe_1_bits_wmask[12]}}, {8 {io_pipe_1_bits_wmask[11]}}, {8 {io_pipe_1_bits_wmask[10]}}, {8 {io_pipe_1_bits_wmask[9]}}, {8 {io_pipe_1_bits_wmask[8]}}, {8 {io_pipe_1_bits_wmask[7]}}, {8 {io_pipe_1_bits_wmask[6]}}, {8 {io_pipe_1_bits_wmask[5]}}, {8 {io_pipe_1_bits_wmask[4]}}, {8 {io_pipe_1_bits_wmask[3]}}, {8 {io_pipe_1_bits_wmask[2]}}, {8 {io_pipe_1_bits_wmask[1]}}, {8 {io_pipe_1_bits_wmask[0]}}} : (outs_1_1 ? _mask_write_mask_T_68[127:0] : {{8 {io_pipe_0_bits_wmask[15]}}, {8 {io_pipe_0_bits_wmask[14]}}, {8 {io_pipe_0_bits_wmask[13]}}, {8 {io_pipe_0_bits_wmask[12]}}, {8 {io_pipe_0_bits_wmask[11]}}, {8 {io_pipe_0_bits_wmask[10]}}, {8 {io_pipe_0_bits_wmask[9]}}, {8 {io_pipe_0_bits_wmask[8]}}, {8 {io_pipe_0_bits_wmask[7]}}, {8 {io_pipe_0_bits_wmask[6]}}, {8 {io_pipe_0_bits_wmask[5]}}, {8 {io_pipe_0_bits_wmask[4]}}, {8 {io_pipe_0_bits_wmask[3]}}, {8 {io_pipe_0_bits_wmask[2]}}, {8 {io_pipe_0_bits_wmask[1]}}, {8 {io_pipe_0_bits_wmask[0]}}}));
endmodule
module IssueQueue (
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_bits,
	io_enq_bits_vconfig_vl,
	io_enq_bits_vconfig_vtype_vsew,
	io_enq_bits_vconfig_vtype_vlmul_sign,
	io_enq_bits_vconfig_vtype_vlmul_mag,
	io_enq_bits_vstart,
	io_enq_bits_segstart,
	io_enq_bits_segend,
	io_enq_bits_rs1_data,
	io_enq_bits_vat,
	io_enq_bits_rm,
	io_enq_bits_emul,
	io_enq_bits_debug_id,
	io_enq_bits_mop,
	io_enq_bits_reduction,
	io_enq_bits_scalar_to_vd0,
	io_enq_bits_wide_vd,
	io_enq_bits_wide_vs2,
	io_enq_bits_writes_mask,
	io_enq_bits_reads_vs1_mask,
	io_enq_bits_reads_vs2_mask,
	io_enq_bits_renv1,
	io_enq_bits_renv2,
	io_enq_bits_renvd,
	io_enq_bits_renvm,
	io_enq_bits_wvd,
	io_enq_bits_seq,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_bits,
	io_deq_bits_vconfig_vl,
	io_deq_bits_vconfig_vtype_vsew,
	io_deq_bits_vconfig_vtype_vlmul_sign,
	io_deq_bits_vconfig_vtype_vlmul_mag,
	io_deq_bits_vstart,
	io_deq_bits_segstart,
	io_deq_bits_segend,
	io_deq_bits_rs1_data,
	io_deq_bits_vat,
	io_deq_bits_rm,
	io_deq_bits_emul,
	io_deq_bits_debug_id,
	io_deq_bits_mop,
	io_deq_bits_reduction,
	io_deq_bits_scalar_to_vd0,
	io_deq_bits_wide_vd,
	io_deq_bits_wide_vs2,
	io_deq_bits_writes_mask,
	io_deq_bits_reads_vs1_mask,
	io_deq_bits_reads_vs2_mask,
	io_deq_bits_renv1,
	io_deq_bits_renv2,
	io_deq_bits_renvd,
	io_deq_bits_renvm,
	io_deq_bits_wvd,
	io_deq_bits_seq
);
	output wire io_enq_ready;
	input io_enq_valid;
	input [31:0] io_enq_bits_bits;
	input [8:0] io_enq_bits_vconfig_vl;
	input [2:0] io_enq_bits_vconfig_vtype_vsew;
	input io_enq_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_enq_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_enq_bits_vstart;
	input [2:0] io_enq_bits_segstart;
	input [2:0] io_enq_bits_segend;
	input [63:0] io_enq_bits_rs1_data;
	input [2:0] io_enq_bits_vat;
	input [2:0] io_enq_bits_rm;
	input [1:0] io_enq_bits_emul;
	input [15:0] io_enq_bits_debug_id;
	input [1:0] io_enq_bits_mop;
	input io_enq_bits_reduction;
	input io_enq_bits_scalar_to_vd0;
	input io_enq_bits_wide_vd;
	input io_enq_bits_wide_vs2;
	input io_enq_bits_writes_mask;
	input io_enq_bits_reads_vs1_mask;
	input io_enq_bits_reads_vs2_mask;
	input io_enq_bits_renv1;
	input io_enq_bits_renv2;
	input io_enq_bits_renvd;
	input io_enq_bits_renvm;
	input io_enq_bits_wvd;
	input io_enq_bits_seq;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [31:0] io_deq_bits_bits;
	output wire [8:0] io_deq_bits_vconfig_vl;
	output wire [2:0] io_deq_bits_vconfig_vtype_vsew;
	output wire io_deq_bits_vconfig_vtype_vlmul_sign;
	output wire [1:0] io_deq_bits_vconfig_vtype_vlmul_mag;
	output wire [7:0] io_deq_bits_vstart;
	output wire [2:0] io_deq_bits_segstart;
	output wire [2:0] io_deq_bits_segend;
	output wire [63:0] io_deq_bits_rs1_data;
	output wire [2:0] io_deq_bits_vat;
	output wire [2:0] io_deq_bits_rm;
	output wire [1:0] io_deq_bits_emul;
	output wire [15:0] io_deq_bits_debug_id;
	output wire [1:0] io_deq_bits_mop;
	output wire io_deq_bits_reduction;
	output wire io_deq_bits_scalar_to_vd0;
	output wire io_deq_bits_wide_vd;
	output wire io_deq_bits_wide_vs2;
	output wire io_deq_bits_writes_mask;
	output wire io_deq_bits_reads_vs1_mask;
	output wire io_deq_bits_reads_vs2_mask;
	output wire io_deq_bits_renv1;
	output wire io_deq_bits_renv2;
	output wire io_deq_bits_renvd;
	output wire io_deq_bits_renvm;
	output wire io_deq_bits_wvd;
	output wire io_deq_bits_seq;
	assign io_enq_ready = io_deq_ready;
	assign io_deq_valid = io_enq_valid;
	assign io_deq_bits_bits = io_enq_bits_bits;
	assign io_deq_bits_vconfig_vl = io_enq_bits_vconfig_vl;
	assign io_deq_bits_vconfig_vtype_vsew = io_enq_bits_vconfig_vtype_vsew;
	assign io_deq_bits_vconfig_vtype_vlmul_sign = io_enq_bits_vconfig_vtype_vlmul_sign;
	assign io_deq_bits_vconfig_vtype_vlmul_mag = io_enq_bits_vconfig_vtype_vlmul_mag;
	assign io_deq_bits_vstart = io_enq_bits_vstart;
	assign io_deq_bits_segstart = io_enq_bits_segstart;
	assign io_deq_bits_segend = io_enq_bits_segend;
	assign io_deq_bits_rs1_data = io_enq_bits_rs1_data;
	assign io_deq_bits_vat = io_enq_bits_vat;
	assign io_deq_bits_rm = io_enq_bits_rm;
	assign io_deq_bits_emul = io_enq_bits_emul;
	assign io_deq_bits_debug_id = io_enq_bits_debug_id;
	assign io_deq_bits_mop = io_enq_bits_mop;
	assign io_deq_bits_reduction = io_enq_bits_reduction;
	assign io_deq_bits_scalar_to_vd0 = io_enq_bits_scalar_to_vd0;
	assign io_deq_bits_wide_vd = io_enq_bits_wide_vd;
	assign io_deq_bits_wide_vs2 = io_enq_bits_wide_vs2;
	assign io_deq_bits_writes_mask = io_enq_bits_writes_mask;
	assign io_deq_bits_reads_vs1_mask = io_enq_bits_reads_vs1_mask;
	assign io_deq_bits_reads_vs2_mask = io_enq_bits_reads_vs2_mask;
	assign io_deq_bits_renv1 = io_enq_bits_renv1;
	assign io_deq_bits_renv2 = io_enq_bits_renv2;
	assign io_deq_bits_renvd = io_enq_bits_renvd;
	assign io_deq_bits_renvm = io_enq_bits_renvm;
	assign io_deq_bits_wvd = io_enq_bits_wvd;
	assign io_deq_bits_seq = io_enq_bits_seq;
endmodule
module IssueQueue_2 (
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_bits,
	io_enq_bits_vconfig_vl,
	io_enq_bits_vconfig_vtype_vsew,
	io_enq_bits_vconfig_vtype_vlmul_sign,
	io_enq_bits_vconfig_vtype_vlmul_mag,
	io_enq_bits_vstart,
	io_enq_bits_rs1_data,
	io_enq_bits_vat,
	io_enq_bits_emul,
	io_enq_bits_wide_vd,
	io_enq_bits_rs1_is_rs2,
	io_enq_bits_renv2,
	io_enq_bits_renvm,
	io_enq_bits_seq,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_bits,
	io_deq_bits_vconfig_vl,
	io_deq_bits_vconfig_vtype_vsew,
	io_deq_bits_vconfig_vtype_vlmul_sign,
	io_deq_bits_vconfig_vtype_vlmul_mag,
	io_deq_bits_vstart,
	io_deq_bits_rs1_data,
	io_deq_bits_vat,
	io_deq_bits_emul,
	io_deq_bits_wide_vd,
	io_deq_bits_rs1_is_rs2,
	io_deq_bits_renv2,
	io_deq_bits_renvm,
	io_deq_bits_seq
);
	output wire io_enq_ready;
	input io_enq_valid;
	input [31:0] io_enq_bits_bits;
	input [8:0] io_enq_bits_vconfig_vl;
	input [2:0] io_enq_bits_vconfig_vtype_vsew;
	input io_enq_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_enq_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_enq_bits_vstart;
	input [63:0] io_enq_bits_rs1_data;
	input [2:0] io_enq_bits_vat;
	input [1:0] io_enq_bits_emul;
	input io_enq_bits_wide_vd;
	input io_enq_bits_rs1_is_rs2;
	input io_enq_bits_renv2;
	input io_enq_bits_renvm;
	input [1:0] io_enq_bits_seq;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [31:0] io_deq_bits_bits;
	output wire [8:0] io_deq_bits_vconfig_vl;
	output wire [2:0] io_deq_bits_vconfig_vtype_vsew;
	output wire io_deq_bits_vconfig_vtype_vlmul_sign;
	output wire [1:0] io_deq_bits_vconfig_vtype_vlmul_mag;
	output wire [7:0] io_deq_bits_vstart;
	output wire [63:0] io_deq_bits_rs1_data;
	output wire [2:0] io_deq_bits_vat;
	output wire [1:0] io_deq_bits_emul;
	output wire io_deq_bits_wide_vd;
	output wire io_deq_bits_rs1_is_rs2;
	output wire io_deq_bits_renv2;
	output wire io_deq_bits_renvm;
	output wire [1:0] io_deq_bits_seq;
	assign io_enq_ready = io_deq_ready;
	assign io_deq_valid = io_enq_valid;
	assign io_deq_bits_bits = io_enq_bits_bits;
	assign io_deq_bits_vconfig_vl = io_enq_bits_vconfig_vl;
	assign io_deq_bits_vconfig_vtype_vsew = io_enq_bits_vconfig_vtype_vsew;
	assign io_deq_bits_vconfig_vtype_vlmul_sign = io_enq_bits_vconfig_vtype_vlmul_sign;
	assign io_deq_bits_vconfig_vtype_vlmul_mag = io_enq_bits_vconfig_vtype_vlmul_mag;
	assign io_deq_bits_vstart = io_enq_bits_vstart;
	assign io_deq_bits_rs1_data = io_enq_bits_rs1_data;
	assign io_deq_bits_vat = io_enq_bits_vat;
	assign io_deq_bits_emul = io_enq_bits_emul;
	assign io_deq_bits_wide_vd = io_enq_bits_wide_vd;
	assign io_deq_bits_rs1_is_rs2 = io_enq_bits_rs1_is_rs2;
	assign io_deq_bits_renv2 = io_enq_bits_renv2;
	assign io_deq_bits_renvm = io_enq_bits_renvm;
	assign io_deq_bits_seq = io_enq_bits_seq;
endmodule
module IterativeIntegerDivider (
	clock,
	reset,
	io_stall,
	io_iss_valid,
	io_iss_op_rvs1_eew,
	io_iss_op_rvs2_eew,
	io_iss_op_rvd_eew,
	io_iss_op_wvd_eg,
	io_iss_op_funct6,
	io_iss_op_wmask,
	io_iss_op_rvs1_elem,
	io_iss_op_rvs2_elem,
	io_write_ready,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_hazard_valid,
	io_hazard_bits_eg,
	io_busy
);
	input clock;
	input reset;
	output wire io_stall;
	input io_iss_valid;
	input [1:0] io_iss_op_rvs1_eew;
	input [1:0] io_iss_op_rvs2_eew;
	input [1:0] io_iss_op_rvd_eew;
	input [5:0] io_iss_op_wvd_eg;
	input [5:0] io_iss_op_funct6;
	input [15:0] io_iss_op_wmask;
	input [63:0] io_iss_op_rvs1_elem;
	input [63:0] io_iss_op_rvs2_elem;
	input io_write_ready;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	output wire io_hazard_valid;
	output wire [5:0] io_hazard_bits_eg;
	output wire io_busy;
	wire last;
	wire _div_io_req_ready;
	wire _div_io_resp_valid;
	wire [63:0] _div_io_resp_bits_data;
	reg valid;
	reg [1:0] op_rvd_eew;
	reg [5:0] op_wvd_eg;
	reg [15:0] op_wmask;
	reg div_io_req_valid_REG;
	reg div_io_req_valid_REG_1;
	reg [63:0] rq_rvs1;
	reg [63:0] rq_rvs2;
	reg [1:0] rq_rvs1_eew;
	reg [1:0] rq_rvs2_eew;
	reg [2:0] rq_fn;
	reg rq_sign1;
	reg rq_sign2;
	reg [2:0] div_io_req_bits_fn_REG;
	reg [64:0] div_io_req_bits_in1_REG;
	reg [64:0] div_io_req_bits_in2_REG;
	wire [511:0] _GEN = {{2 {_div_io_resp_bits_data}}, {2 {{2 {_div_io_resp_bits_data[31:0]}}}}, {2 {{2 {{2 {_div_io_resp_bits_data[15:0]}}}}}}, {2 {{2 {{2 {{2 {_div_io_resp_bits_data[7:0]}}}}}}}}};
	assign last = io_write_ready & _div_io_resp_valid;
	wire [11:0] _GEN_0 = 12'hde5;
	wire [259:0] _GEN_1 = {rq_rvs2[63], rq_rvs2, {33 {rq_rvs2[31]}}, rq_rvs2[31:0], {49 {rq_rvs2[15]}}, rq_rvs2[15:0], {57 {rq_rvs2[7]}}, rq_rvs2[7:0]};
	wire [259:0] _GEN_2 = {rq_rvs1[63], rq_rvs1, {33 {rq_rvs1[31]}}, rq_rvs1[31:0], {49 {rq_rvs1[15]}}, rq_rvs1[15:0], {57 {rq_rvs1[7]}}, rq_rvs1[7:0]};
	always @(posedge clock) begin
		if (reset) begin
			valid <= 1'h0;
			div_io_req_valid_REG <= 1'h0;
			div_io_req_valid_REG_1 <= 1'h0;
		end
		else begin
			valid <= io_iss_valid | (~last & valid);
			div_io_req_valid_REG <= io_iss_valid;
			div_io_req_valid_REG_1 <= div_io_req_valid_REG;
		end
		if (valid)
			;
		else begin
			op_rvd_eew <= io_iss_op_rvd_eew;
			op_wvd_eg <= io_iss_op_wvd_eg;
			op_wmask <= io_iss_op_wmask;
		end
		rq_rvs1 <= io_iss_op_rvs1_elem;
		rq_rvs2 <= io_iss_op_rvs2_elem;
		rq_rvs1_eew <= io_iss_op_rvs1_eew;
		rq_rvs2_eew <= io_iss_op_rvs2_eew;
		rq_fn <= _GEN_0[io_iss_op_funct6[1:0] * 3+:3];
		rq_sign1 <= io_iss_op_funct6[0];
		rq_sign2 <= io_iss_op_funct6[0];
		div_io_req_bits_fn_REG <= rq_fn;
		div_io_req_bits_in1_REG <= (rq_sign2 ? _GEN_1[rq_rvs2_eew * 65+:65] : {1'h0, rq_rvs2});
		div_io_req_bits_in2_REG <= (rq_sign1 ? _GEN_2[rq_rvs1_eew * 65+:65] : {1'h0, rq_rvs1});
	end
	MulDiv div(
		.clock(clock),
		.reset(reset),
		.io_req_ready(_div_io_req_ready),
		.io_req_valid(div_io_req_valid_REG_1),
		.io_req_bits_fn({2'h0, div_io_req_bits_fn_REG}),
		.io_req_bits_in1(div_io_req_bits_in1_REG[63:0]),
		.io_req_bits_in2(div_io_req_bits_in2_REG[63:0]),
		.io_resp_ready(io_write_ready),
		.io_resp_valid(_div_io_resp_valid),
		.io_resp_bits_data(_div_io_resp_bits_data)
	);
	assign io_stall = ~_div_io_req_ready | valid;
	assign io_write_valid = _div_io_resp_valid;
	assign io_write_bits_eg = op_wvd_eg;
	assign io_write_bits_data = _GEN[op_rvd_eew * 128+:128];
	assign io_write_bits_mask = {{8 {op_wmask[15]}}, {8 {op_wmask[14]}}, {8 {op_wmask[13]}}, {8 {op_wmask[12]}}, {8 {op_wmask[11]}}, {8 {op_wmask[10]}}, {8 {op_wmask[9]}}, {8 {op_wmask[8]}}, {8 {op_wmask[7]}}, {8 {op_wmask[6]}}, {8 {op_wmask[5]}}, {8 {op_wmask[4]}}, {8 {op_wmask[3]}}, {8 {op_wmask[2]}}, {8 {op_wmask[1]}}, {8 {op_wmask[0]}}};
	assign io_hazard_valid = valid;
	assign io_hazard_bits_eg = op_wvd_eg;
	assign io_busy = valid;
endmodule
module LoadSequencer (
	clock,
	reset,
	io_dis_ready,
	io_dis_valid,
	io_dis_bits_bits,
	io_dis_bits_vconfig_vl,
	io_dis_bits_vconfig_vtype_vsew,
	io_dis_bits_vstart,
	io_dis_bits_segstart,
	io_dis_bits_segend,
	io_dis_bits_vat,
	io_dis_bits_emul,
	io_dis_bits_debug_id,
	io_dis_bits_mop,
	io_seq_hazard_valid,
	io_seq_hazard_bits_vat,
	io_seq_hazard_bits_rintent,
	io_seq_hazard_bits_wintent,
	io_vat,
	io_older_writes,
	io_older_reads,
	io_vat_head,
	io_busy,
	io_iss_ready,
	io_iss_valid,
	io_iss_bits_eidx_wmask,
	io_iss_bits_use_rmask,
	io_iss_bits_wvd_eg,
	io_iss_bits_elem_size,
	io_iss_bits_eidx,
	io_iss_bits_tail,
	io_iss_bits_debug_id,
	io_iss_bits_vat,
	io_rvm_ready,
	io_rvm_valid,
	io_rvm_bits_eg,
	io_rvm_bits_oldest
);
	input clock;
	input reset;
	output wire io_dis_ready;
	input io_dis_valid;
	input [31:0] io_dis_bits_bits;
	input [8:0] io_dis_bits_vconfig_vl;
	input [2:0] io_dis_bits_vconfig_vtype_vsew;
	input [7:0] io_dis_bits_vstart;
	input [2:0] io_dis_bits_segstart;
	input [2:0] io_dis_bits_segend;
	input [2:0] io_dis_bits_vat;
	input [1:0] io_dis_bits_emul;
	input [15:0] io_dis_bits_debug_id;
	input [1:0] io_dis_bits_mop;
	output wire io_seq_hazard_valid;
	output wire [2:0] io_seq_hazard_bits_vat;
	output wire [63:0] io_seq_hazard_bits_rintent;
	output wire [63:0] io_seq_hazard_bits_wintent;
	output wire [2:0] io_vat;
	input [63:0] io_older_writes;
	input [63:0] io_older_reads;
	input [2:0] io_vat_head;
	output wire io_busy;
	input io_iss_ready;
	output wire io_iss_valid;
	output wire [15:0] io_iss_bits_eidx_wmask;
	output wire io_iss_bits_use_rmask;
	output wire [5:0] io_iss_bits_wvd_eg;
	output wire [1:0] io_iss_bits_elem_size;
	output wire [7:0] io_iss_bits_eidx;
	output wire io_iss_bits_tail;
	output wire [15:0] io_iss_bits_debug_id;
	output wire [2:0] io_iss_bits_vat;
	input io_rvm_ready;
	output wire io_rvm_valid;
	output wire [5:0] io_rvm_bits_eg;
	output wire io_rvm_bits_oldest;
	wire [5:0] _io_iss_bits_wvd_eg_T_7;
	wire io_iss_valid_0;
	wire _eidx_7;
	reg valid;
	reg [31:0] inst_bits;
	reg [8:0] inst_vconfig_vl;
	reg [2:0] inst_vconfig_vtype_vsew;
	reg [2:0] inst_segend;
	reg [2:0] inst_vat;
	reg [1:0] inst_emul;
	reg [15:0] inst_debug_id;
	reg [1:0] inst_mop;
	reg [7:0] eidx;
	reg [2:0] sidx;
	reg [63:0] wvd_mask;
	reg [1:0] rvm_mask;
	wire [2:0] _GEN = {1'h0, inst_bits[13:12]};
	wire [2:0] _next_eidx_next_T_8 = 3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [15:0] _next_eidx_next_T_14 = {7'h00, {1'h0, eidx >> _next_eidx_next_T_8} + 9'h001} << _next_eidx_next_T_8;
	wire [8:0] next_eidx = (inst_vconfig_vl > _next_eidx_next_T_14[8:0] ? _next_eidx_next_T_14[8:0] : inst_vconfig_vl);
	wire tail = (next_eidx == inst_vconfig_vl) & (sidx == (~(|inst_bits[27:26]) & (inst_bits[24:20] == 5'h08) ? 3'h0 : inst_bits[31:29]));
	wire _io_dis_ready_T_1 = io_iss_ready & io_iss_valid_0;
	wire io_dis_ready_0 = ~valid | (tail & _io_dis_ready_T_1);
	wire [63:0] _rvm_mask_T_4 = 64'h0000000000000001 << _eidx_7;
	wire [63:0] vd_write_oh = 64'h0000000000000001 << _io_iss_bits_wvd_eg_T_7;
	assign _eidx_7 = eidx[7];
	assign io_iss_valid_0 = (valid & ({(inst_bits[25] ? 64'h0000000000000000 : _rvm_mask_T_4) & io_older_writes, vd_write_oh & io_older_writes, vd_write_oh & io_older_reads} == 192'h000000000000000000000000000000000000000000000000)) & (inst_bits[25] | io_rvm_ready);
	wire [5:0] _io_iss_bits_wvd_eg_T_1 = {3'h0, sidx} << inst_emul;
	wire [7:0] io_iss_bits_wvd_eg_off = eidx >> (3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN));
	assign _io_iss_bits_wvd_eg_T_7 = {inst_bits[11:7] + _io_iss_bits_wvd_eg_T_1[4:0], 1'h0} + io_iss_bits_wvd_eg_off[5:0];
	wire [14:0] _head_mask_T_4 = {7'h00, eidx} << (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [30:0] head_mask = 31'h0000ffff << _head_mask_T_4[3:0];
	wire [15:0] _tail_mask_T_4 = {7'h00, next_eidx} << (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [4:0] _GEN_0 = {3'h0, io_dis_bits_emul};
	wire [4:0] rd_group = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [1:0] group = 2'h0 >> io_dis_bits_emul;
	wire [4:0] _GEN_1 = {4'h0, group[0]};
	wire [4:0] _GEN_2 = {2'h0, io_dis_bits_bits[31:29]};
	wire [4:0] rd_group_1 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [1:0] group_1 = 2'h1 >> io_dis_bits_emul;
	wire [4:0] _GEN_3 = {4'h0, group_1[0]};
	wire [4:0] rd_group_2 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_4 = {3'h0, 2'h2 >> io_dis_bits_emul};
	wire [4:0] rd_group_3 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_5 = {3'h0, 2'h3 >> io_dis_bits_emul};
	wire [2:0] _GEN_6 = {1'h0, io_dis_bits_emul};
	wire [4:0] rd_group_4 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_7 = {2'h0, 3'h4 >> _GEN_6};
	wire [4:0] rd_group_5 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_8 = {2'h0, 3'h5 >> _GEN_6};
	wire [4:0] rd_group_6 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_9 = {2'h0, 3'h6 >> _GEN_6};
	wire [4:0] rd_group_7 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_10 = {2'h0, 3'h7 >> _GEN_6};
	wire [3:0] _GEN_11 = {2'h0, io_dis_bits_emul};
	wire [4:0] rd_group_8 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_12 = {1'h0, 4'h8 >> _GEN_11};
	wire [4:0] rd_group_9 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_13 = {1'h0, 4'h9 >> _GEN_11};
	wire [4:0] rd_group_10 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_14 = {1'h0, 4'ha >> _GEN_11};
	wire [4:0] rd_group_11 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_15 = {1'h0, 4'hb >> _GEN_11};
	wire [4:0] rd_group_12 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_16 = {1'h0, 4'hc >> _GEN_11};
	wire [4:0] rd_group_13 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_17 = {1'h0, 4'hd >> _GEN_11};
	wire [4:0] rd_group_14 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_18 = {1'h0, 4'he >> _GEN_11};
	wire [4:0] rd_group_15 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] _GEN_19 = {1'h0, 4'hf >> _GEN_11};
	wire [4:0] group_16 = 5'h10 >> _GEN_0;
	wire [4:0] rd_group_16 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_17 = 5'h11 >> _GEN_0;
	wire [4:0] rd_group_17 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_18 = 5'h12 >> _GEN_0;
	wire [4:0] rd_group_18 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_19 = 5'h13 >> _GEN_0;
	wire [4:0] rd_group_19 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_20 = 5'h14 >> _GEN_0;
	wire [4:0] rd_group_20 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_21 = 5'h15 >> _GEN_0;
	wire [4:0] rd_group_21 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_22 = 5'h16 >> _GEN_0;
	wire [4:0] rd_group_22 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_23 = 5'h17 >> _GEN_0;
	wire [4:0] rd_group_23 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_24 = 5'h18 >> _GEN_0;
	wire [4:0] rd_group_24 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_25 = 5'h19 >> _GEN_0;
	wire [4:0] rd_group_25 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_26 = 5'h1a >> _GEN_0;
	wire [4:0] rd_group_26 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_27 = 5'h1b >> _GEN_0;
	wire [4:0] rd_group_27 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_28 = 5'h1c >> _GEN_0;
	wire [4:0] rd_group_28 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_29 = 5'h1d >> _GEN_0;
	wire [4:0] rd_group_29 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_30 = 5'h1e >> _GEN_0;
	wire [4:0] rd_group_30 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire [4:0] group_31 = 5'h1f >> _GEN_0;
	wire [4:0] rd_group_31 = io_dis_bits_bits[11:7] >> _GEN_0;
	wire _GEN_20 = io_dis_ready_0 & io_dis_valid;
	wire _GEN_21 = _io_dis_ready_T_1 & ~tail;
	wire [2:0] _offset_T = 3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire _GEN_22 = sidx == (~(|inst_bits[27:26]) & (inst_bits[24:20] == 5'h08) ? 3'h0 : inst_bits[31:29]);
	always @(posedge clock) begin
		if (reset)
			valid <= 1'h0;
		else
			valid <= _GEN_20 | (_io_dis_ready_T_1 ? ~tail : valid);
		if (_GEN_20) begin
			inst_bits <= io_dis_bits_bits;
			inst_vconfig_vl <= io_dis_bits_vconfig_vl;
			inst_vconfig_vtype_vsew <= io_dis_bits_vconfig_vtype_vsew;
			inst_segend <= io_dis_bits_segend;
			inst_vat <= io_dis_bits_vat;
			inst_emul <= io_dis_bits_emul;
			inst_debug_id <= io_dis_bits_debug_id;
			inst_mop <= io_dis_bits_mop;
		end
		if (_GEN_21 & _GEN_22)
			eidx <= next_eidx[7:0];
		else if (_GEN_20)
			eidx <= io_dis_bits_vstart;
		if (_GEN_21)
			sidx <= (_GEN_22 ? 3'h0 : sidx + 3'h1);
		else if (_GEN_20)
			sidx <= io_dis_bits_segstart;
		if (~_GEN_21 | ((next_eidx >> _offset_T) == {1'h0, eidx >> _offset_T})) begin
			if (_GEN_20)
				wvd_mask <= {{2 {(group_31 >= rd_group_31) & (group_31 <= (rd_group_31 + _GEN_2))}}, {2 {(group_30 >= rd_group_30) & (group_30 <= (rd_group_30 + _GEN_2))}}, {2 {(group_29 >= rd_group_29) & (group_29 <= (rd_group_29 + _GEN_2))}}, {2 {(group_28 >= rd_group_28) & (group_28 <= (rd_group_28 + _GEN_2))}}, {2 {(group_27 >= rd_group_27) & (group_27 <= (rd_group_27 + _GEN_2))}}, {2 {(group_26 >= rd_group_26) & (group_26 <= (rd_group_26 + _GEN_2))}}, {2 {(group_25 >= rd_group_25) & (group_25 <= (rd_group_25 + _GEN_2))}}, {2 {(group_24 >= rd_group_24) & (group_24 <= (rd_group_24 + _GEN_2))}}, {2 {(group_23 >= rd_group_23) & (group_23 <= (rd_group_23 + _GEN_2))}}, {2 {(group_22 >= rd_group_22) & (group_22 <= (rd_group_22 + _GEN_2))}}, {2 {(group_21 >= rd_group_21) & (group_21 <= (rd_group_21 + _GEN_2))}}, {2 {(group_20 >= rd_group_20) & (group_20 <= (rd_group_20 + _GEN_2))}}, {2 {(group_19 >= rd_group_19) & (group_19 <= (rd_group_19 + _GEN_2))}}, {2 {(group_18 >= rd_group_18) & (group_18 <= (rd_group_18 + _GEN_2))}}, {2 {(group_17 >= rd_group_17) & (group_17 <= (rd_group_17 + _GEN_2))}}, {2 {(group_16 >= rd_group_16) & (group_16 <= (rd_group_16 + _GEN_2))}}, {2 {(_GEN_19 >= rd_group_15) & (_GEN_19 <= (rd_group_15 + _GEN_2))}}, {2 {(_GEN_18 >= rd_group_14) & (_GEN_18 <= (rd_group_14 + _GEN_2))}}, {2 {(_GEN_17 >= rd_group_13) & (_GEN_17 <= (rd_group_13 + _GEN_2))}}, {2 {(_GEN_16 >= rd_group_12) & (_GEN_16 <= (rd_group_12 + _GEN_2))}}, {2 {(_GEN_15 >= rd_group_11) & (_GEN_15 <= (rd_group_11 + _GEN_2))}}, {2 {(_GEN_14 >= rd_group_10) & (_GEN_14 <= (rd_group_10 + _GEN_2))}}, {2 {(_GEN_13 >= rd_group_9) & (_GEN_13 <= (rd_group_9 + _GEN_2))}}, {2 {(_GEN_12 >= rd_group_8) & (_GEN_12 <= (rd_group_8 + _GEN_2))}}, {2 {(_GEN_10 >= rd_group_7) & (_GEN_10 <= (rd_group_7 + _GEN_2))}}, {2 {(_GEN_9 >= rd_group_6) & (_GEN_9 <= (rd_group_6 + _GEN_2))}}, {2 {(_GEN_8 >= rd_group_5) & (_GEN_8 <= (rd_group_5 + _GEN_2))}}, {2 {(_GEN_7 >= rd_group_4) & (_GEN_7 <= (rd_group_4 + _GEN_2))}}, {2 {(_GEN_5 >= rd_group_3) & (_GEN_5 <= (rd_group_3 + _GEN_2))}}, {2 {(_GEN_4 >= rd_group_2) & (_GEN_4 <= (rd_group_2 + _GEN_2))}}, {2 {(_GEN_3 >= rd_group_1) & (_GEN_3 <= (rd_group_1 + _GEN_2))}}, {2 {(_GEN_1 >= rd_group) & (_GEN_1 <= (rd_group + _GEN_2))}}};
		end
		else
			wvd_mask <= wvd_mask & ~vd_write_oh;
		if (~_GEN_21 | ({7'h00, next_eidx[8:7]} == {8'h00, _eidx_7})) begin
			if (_GEN_20)
				rvm_mask <= {2 {~io_dis_bits_bits[25]}};
		end
		else
			rvm_mask <= ~_rvm_mask_T_4[1:0] & rvm_mask;
	end
	assign io_dis_ready = io_dis_ready_0;
	assign io_seq_hazard_valid = valid;
	assign io_seq_hazard_bits_vat = inst_vat;
	assign io_seq_hazard_bits_rintent = {62'h0000000000000000, rvm_mask};
	assign io_seq_hazard_bits_wintent = wvd_mask;
	assign io_vat = inst_vat;
	assign io_busy = valid;
	assign io_iss_valid = io_iss_valid_0;
	assign io_iss_bits_eidx_wmask = ((sidx > inst_segend) & |(~(|inst_bits[27:26]) & (inst_bits[24:20] == 5'h08) ? 3'h0 : inst_bits[31:29]) ? 16'h0000 : head_mask[15:0] & (16'hffff >> (4'h0 - _tail_mask_T_4[3:0])));
	assign io_iss_bits_use_rmask = ~inst_bits[25];
	assign io_iss_bits_wvd_eg = _io_iss_bits_wvd_eg_T_7;
	assign io_iss_bits_elem_size = (inst_mop[0] ? inst_vconfig_vtype_vsew[1:0] : inst_bits[13:12]);
	assign io_iss_bits_eidx = eidx;
	assign io_iss_bits_tail = tail;
	assign io_iss_bits_debug_id = inst_debug_id;
	assign io_iss_bits_vat = inst_vat;
	assign io_rvm_valid = valid & ~inst_bits[25];
	assign io_rvm_bits_eg = {5'h00, _eidx_7};
	assign io_rvm_bits_oldest = inst_vat == io_vat_head;
endmodule
module MaskUnit (
	clock,
	reset,
	io_stall,
	io_scalar_write_ready,
	io_scalar_write_valid,
	io_scalar_write_bits_data,
	io_scalar_write_bits_fp,
	io_scalar_write_bits_size,
	io_scalar_write_bits_rd,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_eidx,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_rvd_eew,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_full_tail_mask,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rd,
	io_pipe_0_bits_head,
	io_pipe_0_bits_tail,
	io_pipe_0_bits_wmask,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data,
	io_pipe_0_bits_rvm_data,
	io_pipe_1_valid,
	io_pipe_1_bits_wvd_eg
);
	input clock;
	input reset;
	output wire io_stall;
	input io_scalar_write_ready;
	output wire io_scalar_write_valid;
	output wire [63:0] io_scalar_write_bits_data;
	output wire io_scalar_write_bits_fp;
	output wire [1:0] io_scalar_write_bits_size;
	output wire [4:0] io_scalar_write_bits_rd;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [7:0] io_pipe_0_bits_eidx;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [1:0] io_pipe_0_bits_rvd_eew;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [127:0] io_pipe_0_bits_full_tail_mask;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rd;
	input io_pipe_0_bits_head;
	input io_pipe_0_bits_tail;
	input [15:0] io_pipe_0_bits_wmask;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input [127:0] io_pipe_0_bits_rvm_data;
	input io_pipe_1_valid;
	input [5:0] io_pipe_1_bits_wvd_eg;
	reg scalar_wb_busy;
	reg [63:0] scalar_wb_data;
	reg [4:0] scalar_wb_rd;
	reg scalar_wb_fp;
	reg [1:0] scalar_wb_size;
	reg found_first;
	reg write_vector_pipe_b;
	reg [127:0] write_mask_pipe_b;
	reg [127:0] write_data_pipe_b;
	wire [63:0] _GEN = 64'h0003000f00ffffff;
	wire [7:0] _eew_mask_T_11 = {4'h0, {2'h0, {1'h0, io_pipe_0_bits_rvs2_eew == 2'h0} | {2 {io_pipe_0_bits_rvs2_eew == 2'h1}}} | {4 {io_pipe_0_bits_rvs2_eew == 2'h2}}} | {8 {&io_pipe_0_bits_rvs2_eew}};
	wire [63:0] eew_mask = {{8 {_eew_mask_T_11[7]}}, {8 {_eew_mask_T_11[6]}}, {8 {_eew_mask_T_11[5]}}, {8 {_eew_mask_T_11[4]}}, {8 {_eew_mask_T_11[3]}}, {8 {_eew_mask_T_11[2]}}, {8 {_eew_mask_T_11[1]}}, {8 {_eew_mask_T_11[0]}}};
	wire [3:0] _GEN_0 = {io_pipe_0_bits_rvs2_data[63], io_pipe_0_bits_rvs2_data[31], io_pipe_0_bits_rvs2_data[15], io_pipe_0_bits_rvs2_data[7]};
	wire opmvx = io_pipe_0_bits_funct3 == 3'h6;
	wire _set_first_T_1 = io_pipe_0_bits_rs1 == 5'h03;
	wire [127:0] elems = (io_pipe_0_bits_rvs2_data & io_pipe_0_bits_rvm_data) & io_pipe_0_bits_full_tail_mask;
	wire _ff_oh_T = (io_pipe_0_bits_rvs2_data[0] & io_pipe_0_bits_rvm_data[0]) & io_pipe_0_bits_full_tail_mask[0];
	wire _ff_oh_T_1 = (io_pipe_0_bits_rvs2_data[1] & io_pipe_0_bits_rvm_data[1]) & io_pipe_0_bits_full_tail_mask[1];
	wire _ff_oh_T_2 = (io_pipe_0_bits_rvs2_data[2] & io_pipe_0_bits_rvm_data[2]) & io_pipe_0_bits_full_tail_mask[2];
	wire _ff_oh_T_3 = (io_pipe_0_bits_rvs2_data[3] & io_pipe_0_bits_rvm_data[3]) & io_pipe_0_bits_full_tail_mask[3];
	wire _ff_oh_T_4 = (io_pipe_0_bits_rvs2_data[4] & io_pipe_0_bits_rvm_data[4]) & io_pipe_0_bits_full_tail_mask[4];
	wire _ff_oh_T_5 = (io_pipe_0_bits_rvs2_data[5] & io_pipe_0_bits_rvm_data[5]) & io_pipe_0_bits_full_tail_mask[5];
	wire _ff_oh_T_6 = (io_pipe_0_bits_rvs2_data[6] & io_pipe_0_bits_rvm_data[6]) & io_pipe_0_bits_full_tail_mask[6];
	wire _ff_oh_T_7 = (io_pipe_0_bits_rvs2_data[7] & io_pipe_0_bits_rvm_data[7]) & io_pipe_0_bits_full_tail_mask[7];
	wire _ff_oh_T_8 = (io_pipe_0_bits_rvs2_data[8] & io_pipe_0_bits_rvm_data[8]) & io_pipe_0_bits_full_tail_mask[8];
	wire _ff_oh_T_9 = (io_pipe_0_bits_rvs2_data[9] & io_pipe_0_bits_rvm_data[9]) & io_pipe_0_bits_full_tail_mask[9];
	wire _ff_oh_T_10 = (io_pipe_0_bits_rvs2_data[10] & io_pipe_0_bits_rvm_data[10]) & io_pipe_0_bits_full_tail_mask[10];
	wire _ff_oh_T_11 = (io_pipe_0_bits_rvs2_data[11] & io_pipe_0_bits_rvm_data[11]) & io_pipe_0_bits_full_tail_mask[11];
	wire _ff_oh_T_12 = (io_pipe_0_bits_rvs2_data[12] & io_pipe_0_bits_rvm_data[12]) & io_pipe_0_bits_full_tail_mask[12];
	wire _ff_oh_T_13 = (io_pipe_0_bits_rvs2_data[13] & io_pipe_0_bits_rvm_data[13]) & io_pipe_0_bits_full_tail_mask[13];
	wire _ff_oh_T_14 = (io_pipe_0_bits_rvs2_data[14] & io_pipe_0_bits_rvm_data[14]) & io_pipe_0_bits_full_tail_mask[14];
	wire _ff_oh_T_15 = (io_pipe_0_bits_rvs2_data[15] & io_pipe_0_bits_rvm_data[15]) & io_pipe_0_bits_full_tail_mask[15];
	wire _ff_oh_T_16 = (io_pipe_0_bits_rvs2_data[16] & io_pipe_0_bits_rvm_data[16]) & io_pipe_0_bits_full_tail_mask[16];
	wire _ff_oh_T_17 = (io_pipe_0_bits_rvs2_data[17] & io_pipe_0_bits_rvm_data[17]) & io_pipe_0_bits_full_tail_mask[17];
	wire _ff_oh_T_18 = (io_pipe_0_bits_rvs2_data[18] & io_pipe_0_bits_rvm_data[18]) & io_pipe_0_bits_full_tail_mask[18];
	wire _ff_oh_T_19 = (io_pipe_0_bits_rvs2_data[19] & io_pipe_0_bits_rvm_data[19]) & io_pipe_0_bits_full_tail_mask[19];
	wire _ff_oh_T_20 = (io_pipe_0_bits_rvs2_data[20] & io_pipe_0_bits_rvm_data[20]) & io_pipe_0_bits_full_tail_mask[20];
	wire _ff_oh_T_21 = (io_pipe_0_bits_rvs2_data[21] & io_pipe_0_bits_rvm_data[21]) & io_pipe_0_bits_full_tail_mask[21];
	wire _ff_oh_T_22 = (io_pipe_0_bits_rvs2_data[22] & io_pipe_0_bits_rvm_data[22]) & io_pipe_0_bits_full_tail_mask[22];
	wire _ff_oh_T_23 = (io_pipe_0_bits_rvs2_data[23] & io_pipe_0_bits_rvm_data[23]) & io_pipe_0_bits_full_tail_mask[23];
	wire _ff_oh_T_24 = (io_pipe_0_bits_rvs2_data[24] & io_pipe_0_bits_rvm_data[24]) & io_pipe_0_bits_full_tail_mask[24];
	wire _ff_oh_T_25 = (io_pipe_0_bits_rvs2_data[25] & io_pipe_0_bits_rvm_data[25]) & io_pipe_0_bits_full_tail_mask[25];
	wire _ff_oh_T_26 = (io_pipe_0_bits_rvs2_data[26] & io_pipe_0_bits_rvm_data[26]) & io_pipe_0_bits_full_tail_mask[26];
	wire _ff_oh_T_27 = (io_pipe_0_bits_rvs2_data[27] & io_pipe_0_bits_rvm_data[27]) & io_pipe_0_bits_full_tail_mask[27];
	wire _ff_oh_T_28 = (io_pipe_0_bits_rvs2_data[28] & io_pipe_0_bits_rvm_data[28]) & io_pipe_0_bits_full_tail_mask[28];
	wire _ff_oh_T_29 = (io_pipe_0_bits_rvs2_data[29] & io_pipe_0_bits_rvm_data[29]) & io_pipe_0_bits_full_tail_mask[29];
	wire _ff_oh_T_30 = (io_pipe_0_bits_rvs2_data[30] & io_pipe_0_bits_rvm_data[30]) & io_pipe_0_bits_full_tail_mask[30];
	wire _ff_oh_T_31 = (io_pipe_0_bits_rvs2_data[31] & io_pipe_0_bits_rvm_data[31]) & io_pipe_0_bits_full_tail_mask[31];
	wire _ff_oh_T_32 = (io_pipe_0_bits_rvs2_data[32] & io_pipe_0_bits_rvm_data[32]) & io_pipe_0_bits_full_tail_mask[32];
	wire _ff_oh_T_33 = (io_pipe_0_bits_rvs2_data[33] & io_pipe_0_bits_rvm_data[33]) & io_pipe_0_bits_full_tail_mask[33];
	wire _ff_oh_T_34 = (io_pipe_0_bits_rvs2_data[34] & io_pipe_0_bits_rvm_data[34]) & io_pipe_0_bits_full_tail_mask[34];
	wire _ff_oh_T_35 = (io_pipe_0_bits_rvs2_data[35] & io_pipe_0_bits_rvm_data[35]) & io_pipe_0_bits_full_tail_mask[35];
	wire _ff_oh_T_36 = (io_pipe_0_bits_rvs2_data[36] & io_pipe_0_bits_rvm_data[36]) & io_pipe_0_bits_full_tail_mask[36];
	wire _ff_oh_T_37 = (io_pipe_0_bits_rvs2_data[37] & io_pipe_0_bits_rvm_data[37]) & io_pipe_0_bits_full_tail_mask[37];
	wire _ff_oh_T_38 = (io_pipe_0_bits_rvs2_data[38] & io_pipe_0_bits_rvm_data[38]) & io_pipe_0_bits_full_tail_mask[38];
	wire _ff_oh_T_39 = (io_pipe_0_bits_rvs2_data[39] & io_pipe_0_bits_rvm_data[39]) & io_pipe_0_bits_full_tail_mask[39];
	wire _ff_oh_T_40 = (io_pipe_0_bits_rvs2_data[40] & io_pipe_0_bits_rvm_data[40]) & io_pipe_0_bits_full_tail_mask[40];
	wire _ff_oh_T_41 = (io_pipe_0_bits_rvs2_data[41] & io_pipe_0_bits_rvm_data[41]) & io_pipe_0_bits_full_tail_mask[41];
	wire _ff_oh_T_42 = (io_pipe_0_bits_rvs2_data[42] & io_pipe_0_bits_rvm_data[42]) & io_pipe_0_bits_full_tail_mask[42];
	wire _ff_oh_T_43 = (io_pipe_0_bits_rvs2_data[43] & io_pipe_0_bits_rvm_data[43]) & io_pipe_0_bits_full_tail_mask[43];
	wire _ff_oh_T_44 = (io_pipe_0_bits_rvs2_data[44] & io_pipe_0_bits_rvm_data[44]) & io_pipe_0_bits_full_tail_mask[44];
	wire _ff_oh_T_45 = (io_pipe_0_bits_rvs2_data[45] & io_pipe_0_bits_rvm_data[45]) & io_pipe_0_bits_full_tail_mask[45];
	wire _ff_oh_T_46 = (io_pipe_0_bits_rvs2_data[46] & io_pipe_0_bits_rvm_data[46]) & io_pipe_0_bits_full_tail_mask[46];
	wire _ff_oh_T_47 = (io_pipe_0_bits_rvs2_data[47] & io_pipe_0_bits_rvm_data[47]) & io_pipe_0_bits_full_tail_mask[47];
	wire _ff_oh_T_48 = (io_pipe_0_bits_rvs2_data[48] & io_pipe_0_bits_rvm_data[48]) & io_pipe_0_bits_full_tail_mask[48];
	wire _ff_oh_T_49 = (io_pipe_0_bits_rvs2_data[49] & io_pipe_0_bits_rvm_data[49]) & io_pipe_0_bits_full_tail_mask[49];
	wire _ff_oh_T_50 = (io_pipe_0_bits_rvs2_data[50] & io_pipe_0_bits_rvm_data[50]) & io_pipe_0_bits_full_tail_mask[50];
	wire _ff_oh_T_51 = (io_pipe_0_bits_rvs2_data[51] & io_pipe_0_bits_rvm_data[51]) & io_pipe_0_bits_full_tail_mask[51];
	wire _ff_oh_T_52 = (io_pipe_0_bits_rvs2_data[52] & io_pipe_0_bits_rvm_data[52]) & io_pipe_0_bits_full_tail_mask[52];
	wire _ff_oh_T_53 = (io_pipe_0_bits_rvs2_data[53] & io_pipe_0_bits_rvm_data[53]) & io_pipe_0_bits_full_tail_mask[53];
	wire _ff_oh_T_54 = (io_pipe_0_bits_rvs2_data[54] & io_pipe_0_bits_rvm_data[54]) & io_pipe_0_bits_full_tail_mask[54];
	wire _ff_oh_T_55 = (io_pipe_0_bits_rvs2_data[55] & io_pipe_0_bits_rvm_data[55]) & io_pipe_0_bits_full_tail_mask[55];
	wire _ff_oh_T_56 = (io_pipe_0_bits_rvs2_data[56] & io_pipe_0_bits_rvm_data[56]) & io_pipe_0_bits_full_tail_mask[56];
	wire _ff_oh_T_57 = (io_pipe_0_bits_rvs2_data[57] & io_pipe_0_bits_rvm_data[57]) & io_pipe_0_bits_full_tail_mask[57];
	wire _ff_oh_T_58 = (io_pipe_0_bits_rvs2_data[58] & io_pipe_0_bits_rvm_data[58]) & io_pipe_0_bits_full_tail_mask[58];
	wire _ff_oh_T_59 = (io_pipe_0_bits_rvs2_data[59] & io_pipe_0_bits_rvm_data[59]) & io_pipe_0_bits_full_tail_mask[59];
	wire _ff_oh_T_60 = (io_pipe_0_bits_rvs2_data[60] & io_pipe_0_bits_rvm_data[60]) & io_pipe_0_bits_full_tail_mask[60];
	wire _ff_oh_T_61 = (io_pipe_0_bits_rvs2_data[61] & io_pipe_0_bits_rvm_data[61]) & io_pipe_0_bits_full_tail_mask[61];
	wire _ff_oh_T_62 = (io_pipe_0_bits_rvs2_data[62] & io_pipe_0_bits_rvm_data[62]) & io_pipe_0_bits_full_tail_mask[62];
	wire _ff_oh_T_63 = (io_pipe_0_bits_rvs2_data[63] & io_pipe_0_bits_rvm_data[63]) & io_pipe_0_bits_full_tail_mask[63];
	wire _ff_oh_T_64 = (io_pipe_0_bits_rvs2_data[64] & io_pipe_0_bits_rvm_data[64]) & io_pipe_0_bits_full_tail_mask[64];
	wire _ff_oh_T_65 = (io_pipe_0_bits_rvs2_data[65] & io_pipe_0_bits_rvm_data[65]) & io_pipe_0_bits_full_tail_mask[65];
	wire _ff_oh_T_66 = (io_pipe_0_bits_rvs2_data[66] & io_pipe_0_bits_rvm_data[66]) & io_pipe_0_bits_full_tail_mask[66];
	wire _ff_oh_T_67 = (io_pipe_0_bits_rvs2_data[67] & io_pipe_0_bits_rvm_data[67]) & io_pipe_0_bits_full_tail_mask[67];
	wire _ff_oh_T_68 = (io_pipe_0_bits_rvs2_data[68] & io_pipe_0_bits_rvm_data[68]) & io_pipe_0_bits_full_tail_mask[68];
	wire _ff_oh_T_69 = (io_pipe_0_bits_rvs2_data[69] & io_pipe_0_bits_rvm_data[69]) & io_pipe_0_bits_full_tail_mask[69];
	wire _ff_oh_T_70 = (io_pipe_0_bits_rvs2_data[70] & io_pipe_0_bits_rvm_data[70]) & io_pipe_0_bits_full_tail_mask[70];
	wire _ff_oh_T_71 = (io_pipe_0_bits_rvs2_data[71] & io_pipe_0_bits_rvm_data[71]) & io_pipe_0_bits_full_tail_mask[71];
	wire _ff_oh_T_72 = (io_pipe_0_bits_rvs2_data[72] & io_pipe_0_bits_rvm_data[72]) & io_pipe_0_bits_full_tail_mask[72];
	wire _ff_oh_T_73 = (io_pipe_0_bits_rvs2_data[73] & io_pipe_0_bits_rvm_data[73]) & io_pipe_0_bits_full_tail_mask[73];
	wire _ff_oh_T_74 = (io_pipe_0_bits_rvs2_data[74] & io_pipe_0_bits_rvm_data[74]) & io_pipe_0_bits_full_tail_mask[74];
	wire _ff_oh_T_75 = (io_pipe_0_bits_rvs2_data[75] & io_pipe_0_bits_rvm_data[75]) & io_pipe_0_bits_full_tail_mask[75];
	wire _ff_oh_T_76 = (io_pipe_0_bits_rvs2_data[76] & io_pipe_0_bits_rvm_data[76]) & io_pipe_0_bits_full_tail_mask[76];
	wire _ff_oh_T_77 = (io_pipe_0_bits_rvs2_data[77] & io_pipe_0_bits_rvm_data[77]) & io_pipe_0_bits_full_tail_mask[77];
	wire _ff_oh_T_78 = (io_pipe_0_bits_rvs2_data[78] & io_pipe_0_bits_rvm_data[78]) & io_pipe_0_bits_full_tail_mask[78];
	wire _ff_oh_T_79 = (io_pipe_0_bits_rvs2_data[79] & io_pipe_0_bits_rvm_data[79]) & io_pipe_0_bits_full_tail_mask[79];
	wire _ff_oh_T_80 = (io_pipe_0_bits_rvs2_data[80] & io_pipe_0_bits_rvm_data[80]) & io_pipe_0_bits_full_tail_mask[80];
	wire _ff_oh_T_81 = (io_pipe_0_bits_rvs2_data[81] & io_pipe_0_bits_rvm_data[81]) & io_pipe_0_bits_full_tail_mask[81];
	wire _ff_oh_T_82 = (io_pipe_0_bits_rvs2_data[82] & io_pipe_0_bits_rvm_data[82]) & io_pipe_0_bits_full_tail_mask[82];
	wire _ff_oh_T_83 = (io_pipe_0_bits_rvs2_data[83] & io_pipe_0_bits_rvm_data[83]) & io_pipe_0_bits_full_tail_mask[83];
	wire _ff_oh_T_84 = (io_pipe_0_bits_rvs2_data[84] & io_pipe_0_bits_rvm_data[84]) & io_pipe_0_bits_full_tail_mask[84];
	wire _ff_oh_T_85 = (io_pipe_0_bits_rvs2_data[85] & io_pipe_0_bits_rvm_data[85]) & io_pipe_0_bits_full_tail_mask[85];
	wire _ff_oh_T_86 = (io_pipe_0_bits_rvs2_data[86] & io_pipe_0_bits_rvm_data[86]) & io_pipe_0_bits_full_tail_mask[86];
	wire _ff_oh_T_87 = (io_pipe_0_bits_rvs2_data[87] & io_pipe_0_bits_rvm_data[87]) & io_pipe_0_bits_full_tail_mask[87];
	wire _ff_oh_T_88 = (io_pipe_0_bits_rvs2_data[88] & io_pipe_0_bits_rvm_data[88]) & io_pipe_0_bits_full_tail_mask[88];
	wire _ff_oh_T_89 = (io_pipe_0_bits_rvs2_data[89] & io_pipe_0_bits_rvm_data[89]) & io_pipe_0_bits_full_tail_mask[89];
	wire _ff_oh_T_90 = (io_pipe_0_bits_rvs2_data[90] & io_pipe_0_bits_rvm_data[90]) & io_pipe_0_bits_full_tail_mask[90];
	wire _ff_oh_T_91 = (io_pipe_0_bits_rvs2_data[91] & io_pipe_0_bits_rvm_data[91]) & io_pipe_0_bits_full_tail_mask[91];
	wire _ff_oh_T_92 = (io_pipe_0_bits_rvs2_data[92] & io_pipe_0_bits_rvm_data[92]) & io_pipe_0_bits_full_tail_mask[92];
	wire _ff_oh_T_93 = (io_pipe_0_bits_rvs2_data[93] & io_pipe_0_bits_rvm_data[93]) & io_pipe_0_bits_full_tail_mask[93];
	wire _ff_oh_T_94 = (io_pipe_0_bits_rvs2_data[94] & io_pipe_0_bits_rvm_data[94]) & io_pipe_0_bits_full_tail_mask[94];
	wire _ff_oh_T_95 = (io_pipe_0_bits_rvs2_data[95] & io_pipe_0_bits_rvm_data[95]) & io_pipe_0_bits_full_tail_mask[95];
	wire _ff_oh_T_96 = (io_pipe_0_bits_rvs2_data[96] & io_pipe_0_bits_rvm_data[96]) & io_pipe_0_bits_full_tail_mask[96];
	wire _ff_oh_T_97 = (io_pipe_0_bits_rvs2_data[97] & io_pipe_0_bits_rvm_data[97]) & io_pipe_0_bits_full_tail_mask[97];
	wire _ff_oh_T_98 = (io_pipe_0_bits_rvs2_data[98] & io_pipe_0_bits_rvm_data[98]) & io_pipe_0_bits_full_tail_mask[98];
	wire _ff_oh_T_99 = (io_pipe_0_bits_rvs2_data[99] & io_pipe_0_bits_rvm_data[99]) & io_pipe_0_bits_full_tail_mask[99];
	wire _ff_oh_T_100 = (io_pipe_0_bits_rvs2_data[100] & io_pipe_0_bits_rvm_data[100]) & io_pipe_0_bits_full_tail_mask[100];
	wire _ff_oh_T_101 = (io_pipe_0_bits_rvs2_data[101] & io_pipe_0_bits_rvm_data[101]) & io_pipe_0_bits_full_tail_mask[101];
	wire _ff_oh_T_102 = (io_pipe_0_bits_rvs2_data[102] & io_pipe_0_bits_rvm_data[102]) & io_pipe_0_bits_full_tail_mask[102];
	wire _ff_oh_T_103 = (io_pipe_0_bits_rvs2_data[103] & io_pipe_0_bits_rvm_data[103]) & io_pipe_0_bits_full_tail_mask[103];
	wire _ff_oh_T_104 = (io_pipe_0_bits_rvs2_data[104] & io_pipe_0_bits_rvm_data[104]) & io_pipe_0_bits_full_tail_mask[104];
	wire _ff_oh_T_105 = (io_pipe_0_bits_rvs2_data[105] & io_pipe_0_bits_rvm_data[105]) & io_pipe_0_bits_full_tail_mask[105];
	wire _ff_oh_T_106 = (io_pipe_0_bits_rvs2_data[106] & io_pipe_0_bits_rvm_data[106]) & io_pipe_0_bits_full_tail_mask[106];
	wire _ff_oh_T_107 = (io_pipe_0_bits_rvs2_data[107] & io_pipe_0_bits_rvm_data[107]) & io_pipe_0_bits_full_tail_mask[107];
	wire _ff_oh_T_108 = (io_pipe_0_bits_rvs2_data[108] & io_pipe_0_bits_rvm_data[108]) & io_pipe_0_bits_full_tail_mask[108];
	wire _ff_oh_T_109 = (io_pipe_0_bits_rvs2_data[109] & io_pipe_0_bits_rvm_data[109]) & io_pipe_0_bits_full_tail_mask[109];
	wire _ff_oh_T_110 = (io_pipe_0_bits_rvs2_data[110] & io_pipe_0_bits_rvm_data[110]) & io_pipe_0_bits_full_tail_mask[110];
	wire _ff_oh_T_111 = (io_pipe_0_bits_rvs2_data[111] & io_pipe_0_bits_rvm_data[111]) & io_pipe_0_bits_full_tail_mask[111];
	wire _ff_oh_T_112 = (io_pipe_0_bits_rvs2_data[112] & io_pipe_0_bits_rvm_data[112]) & io_pipe_0_bits_full_tail_mask[112];
	wire _ff_oh_T_113 = (io_pipe_0_bits_rvs2_data[113] & io_pipe_0_bits_rvm_data[113]) & io_pipe_0_bits_full_tail_mask[113];
	wire _ff_oh_T_114 = (io_pipe_0_bits_rvs2_data[114] & io_pipe_0_bits_rvm_data[114]) & io_pipe_0_bits_full_tail_mask[114];
	wire _ff_oh_T_115 = (io_pipe_0_bits_rvs2_data[115] & io_pipe_0_bits_rvm_data[115]) & io_pipe_0_bits_full_tail_mask[115];
	wire _ff_oh_T_116 = (io_pipe_0_bits_rvs2_data[116] & io_pipe_0_bits_rvm_data[116]) & io_pipe_0_bits_full_tail_mask[116];
	wire _ff_oh_T_117 = (io_pipe_0_bits_rvs2_data[117] & io_pipe_0_bits_rvm_data[117]) & io_pipe_0_bits_full_tail_mask[117];
	wire _ff_oh_T_118 = (io_pipe_0_bits_rvs2_data[118] & io_pipe_0_bits_rvm_data[118]) & io_pipe_0_bits_full_tail_mask[118];
	wire _ff_oh_T_119 = (io_pipe_0_bits_rvs2_data[119] & io_pipe_0_bits_rvm_data[119]) & io_pipe_0_bits_full_tail_mask[119];
	wire _ff_oh_T_120 = (io_pipe_0_bits_rvs2_data[120] & io_pipe_0_bits_rvm_data[120]) & io_pipe_0_bits_full_tail_mask[120];
	wire _ff_oh_T_121 = (io_pipe_0_bits_rvs2_data[121] & io_pipe_0_bits_rvm_data[121]) & io_pipe_0_bits_full_tail_mask[121];
	wire _ff_oh_T_122 = (io_pipe_0_bits_rvs2_data[122] & io_pipe_0_bits_rvm_data[122]) & io_pipe_0_bits_full_tail_mask[122];
	wire _ff_oh_T_123 = (io_pipe_0_bits_rvs2_data[123] & io_pipe_0_bits_rvm_data[123]) & io_pipe_0_bits_full_tail_mask[123];
	wire _ff_oh_T_124 = (io_pipe_0_bits_rvs2_data[124] & io_pipe_0_bits_rvm_data[124]) & io_pipe_0_bits_full_tail_mask[124];
	wire _ff_oh_T_125 = (io_pipe_0_bits_rvs2_data[125] & io_pipe_0_bits_rvm_data[125]) & io_pipe_0_bits_full_tail_mask[125];
	wire _ff_oh_T_126 = (io_pipe_0_bits_rvs2_data[126] & io_pipe_0_bits_rvm_data[126]) & io_pipe_0_bits_full_tail_mask[126];
	wire _ff_oh_T_127 = (io_pipe_0_bits_rvs2_data[127] & io_pipe_0_bits_rvm_data[127]) & io_pipe_0_bits_full_tail_mask[127];
	wire [125:0] _GEN_1 = elems[126:1] | elems[125:0];
	wire [123:0] _GEN_2 = elems[124:1] | elems[123:0];
	wire [119:0] _GEN_3 = elems[120:1] | elems[119:0];
	wire [115:0] _GEN_4 = elems[116:1] | elems[115:0];
	wire [111:0] _GEN_5 = elems[112:1] | elems[111:0];
	wire [107:0] _GEN_6 = elems[108:1] | elems[107:0];
	wire [103:0] _GEN_7 = elems[104:1] | elems[103:0];
	wire [99:0] _GEN_8 = elems[100:1] | elems[99:0];
	wire [95:0] _GEN_9 = elems[96:1] | elems[95:0];
	wire [91:0] _GEN_10 = elems[92:1] | elems[91:0];
	wire [87:0] _GEN_11 = elems[88:1] | elems[87:0];
	wire [83:0] _GEN_12 = elems[84:1] | elems[83:0];
	wire [79:0] _GEN_13 = elems[80:1] | elems[79:0];
	wire [75:0] _GEN_14 = elems[76:1] | elems[75:0];
	wire [71:0] _GEN_15 = elems[72:1] | elems[71:0];
	wire [67:0] _GEN_16 = elems[68:1] | elems[67:0];
	wire [63:0] _GEN_17 = elems[64:1] | elems[63:0];
	wire [59:0] _GEN_18 = elems[60:1] | elems[59:0];
	wire [55:0] _GEN_19 = elems[56:1] | elems[55:0];
	wire [51:0] _GEN_20 = elems[52:1] | elems[51:0];
	wire [47:0] _GEN_21 = elems[48:1] | elems[47:0];
	wire [43:0] _GEN_22 = elems[44:1] | elems[43:0];
	wire [39:0] _GEN_23 = elems[40:1] | elems[39:0];
	wire [35:0] _GEN_24 = elems[36:1] | elems[35:0];
	wire [31:0] _GEN_25 = elems[32:1] | elems[31:0];
	wire [27:0] _GEN_26 = elems[28:1] | elems[27:0];
	wire [23:0] _GEN_27 = elems[24:1] | elems[23:0];
	wire [19:0] _GEN_28 = elems[20:1] | elems[19:0];
	wire [15:0] _GEN_29 = elems[16:1] | elems[15:0];
	wire [11:0] _GEN_30 = elems[12:1] | elems[11:0];
	wire [7:0] _GEN_31 = elems[8:1] | elems[7:0];
	wire [3:0] _GEN_32 = elems[4:1] | elems[3:0];
	wire [121:0] _GEN_33 = (_GEN_2[123:2] | elems[122:1]) | elems[121:0];
	wire [117:0] _GEN_34 = (_GEN_3[119:2] | elems[118:1]) | elems[117:0];
	wire [109:0] _GEN_35 = (_GEN_5[111:2] | elems[110:1]) | elems[109:0];
	wire [101:0] _GEN_36 = (_GEN_7[103:2] | elems[102:1]) | elems[101:0];
	wire [93:0] _GEN_37 = (_GEN_9[95:2] | elems[94:1]) | elems[93:0];
	wire [85:0] _GEN_38 = (_GEN_11[87:2] | elems[86:1]) | elems[85:0];
	wire [77:0] _GEN_39 = (_GEN_13[79:2] | elems[78:1]) | elems[77:0];
	wire [69:0] _GEN_40 = (_GEN_15[71:2] | elems[70:1]) | elems[69:0];
	wire [61:0] _GEN_41 = (_GEN_17[63:2] | elems[62:1]) | elems[61:0];
	wire [53:0] _GEN_42 = (_GEN_19[55:2] | elems[54:1]) | elems[53:0];
	wire [45:0] _GEN_43 = (_GEN_21[47:2] | elems[46:1]) | elems[45:0];
	wire [37:0] _GEN_44 = (_GEN_23[39:2] | elems[38:1]) | elems[37:0];
	wire [29:0] _GEN_45 = (_GEN_25[31:2] | elems[30:1]) | elems[29:0];
	wire [21:0] _GEN_46 = (_GEN_27[23:2] | elems[22:1]) | elems[21:0];
	wire [13:0] _GEN_47 = (_GEN_29[15:2] | elems[14:1]) | elems[13:0];
	wire [5:0] _GEN_48 = (_GEN_31[7:2] | elems[6:1]) | elems[5:0];
	wire [120:0] _GEN_49 = _GEN_1[124:4] | _GEN_33[120:0];
	wire [113:0] _GEN_50 = ((_GEN_34[117:4] | _GEN_4[115:2]) | elems[114:1]) | elems[113:0];
	wire [105:0] _GEN_51 = ((_GEN_35[109:4] | _GEN_6[107:2]) | elems[106:1]) | elems[105:0];
	wire [89:0] _GEN_52 = ((_GEN_37[93:4] | _GEN_10[91:2]) | elems[90:1]) | elems[89:0];
	wire [73:0] _GEN_53 = ((_GEN_39[77:4] | _GEN_14[75:2]) | elems[74:1]) | elems[73:0];
	wire [57:0] _GEN_54 = ((_GEN_41[61:4] | _GEN_18[59:2]) | elems[58:1]) | elems[57:0];
	wire [41:0] _GEN_55 = ((_GEN_43[45:4] | _GEN_22[43:2]) | elems[42:1]) | elems[41:0];
	wire [25:0] _GEN_56 = ((_GEN_45[29:4] | _GEN_26[27:2]) | elems[26:1]) | elems[25:0];
	wire [9:0] _GEN_57 = ((_GEN_47[13:4] | _GEN_30[11:2]) | elems[10:1]) | elems[9:0];
	wire [112:0] _GEN_58 = _GEN_49[120:8] | _GEN_50[112:0];
	wire [97:0] _GEN_59 = (((_GEN_51[105:8] | _GEN_36[101:4]) | _GEN_8[99:2]) | elems[98:1]) | elems[97:0];
	wire [81:0] _GEN_60 = (((_GEN_52[89:8] | _GEN_38[85:4]) | _GEN_12[83:2]) | elems[82:1]) | elems[81:0];
	wire [49:0] _GEN_61 = (((_GEN_54[57:8] | _GEN_42[53:4]) | _GEN_20[51:2]) | elems[50:1]) | elems[49:0];
	wire [17:0] _GEN_62 = (((_GEN_56[25:8] | _GEN_46[21:4]) | _GEN_28[19:2]) | elems[18:1]) | elems[17:0];
	wire [96:0] _GEN_63 = _GEN_58[112:16] | _GEN_59[96:0];
	wire [65:0] _GEN_64 = ((((_GEN_60[81:16] | _GEN_53[73:8]) | _GEN_40[69:4]) | _GEN_16[67:2]) | elems[66:1]) | elems[65:0];
	wire [33:0] _GEN_65 = ((((_GEN_61[49:16] | _GEN_55[41:8]) | _GEN_44[37:4]) | _GEN_24[35:2]) | elems[34:1]) | elems[33:0];
	wire [64:0] _GEN_66 = _GEN_63[96:32] | _GEN_64[64:0];
	wire [1:0] _GEN_67 = (((((_GEN_65[33:32] | _GEN_62[17:16]) | _GEN_57[9:8]) | _GEN_48[5:4]) | _GEN_32[3:2]) | elems[2:1]) | elems[1:0];
	wire first_here = (~found_first | io_pipe_0_bits_head) & |elems;
	wire [8:0] scalar_wb_rdata = (io_pipe_0_bits_head ? 9'h000 : scalar_wb_data[8:0]);
	wire [127:0] _iota_dlenb_grouped_T_2 = (io_pipe_0_bits_rs1[0] ? 128'hffffffffffffffffffffffffffffffff : elems);
	wire [127:0] _iota_dlenb_grouped_T_13 = (io_pipe_0_bits_rs1[0] ? 128'hffffffffffffffffffffffffffffffff : elems);
	wire [127:0] _iota_dlenb_grouped_T_32 = (io_pipe_0_bits_rs1[0] ? 128'hffffffffffffffffffffffffffffffff : elems);
	wire [127:0] _iota_dlenb_grouped_T_67 = (io_pipe_0_bits_rs1[0] ? 128'hffffffffffffffffffffffffffffffff : elems);
	wire [127:0] _GEN_68 = {_iota_dlenb_grouped_T_67[127:126], _iota_dlenb_grouped_T_67[125:124], _iota_dlenb_grouped_T_67[123:122], _iota_dlenb_grouped_T_67[121:120], _iota_dlenb_grouped_T_67[119:118], _iota_dlenb_grouped_T_67[117:116], _iota_dlenb_grouped_T_67[115:114], _iota_dlenb_grouped_T_67[113:112], _iota_dlenb_grouped_T_67[111:110], _iota_dlenb_grouped_T_67[109:108], _iota_dlenb_grouped_T_67[107:106], _iota_dlenb_grouped_T_67[105:104], _iota_dlenb_grouped_T_67[103:102], _iota_dlenb_grouped_T_67[101:100], _iota_dlenb_grouped_T_67[99:98], _iota_dlenb_grouped_T_67[97:96], _iota_dlenb_grouped_T_67[95:94], _iota_dlenb_grouped_T_67[93:92], _iota_dlenb_grouped_T_67[91:90], _iota_dlenb_grouped_T_67[89:88], _iota_dlenb_grouped_T_67[87:86], _iota_dlenb_grouped_T_67[85:84], _iota_dlenb_grouped_T_67[83:82], _iota_dlenb_grouped_T_67[81:80], _iota_dlenb_grouped_T_67[79:78], _iota_dlenb_grouped_T_67[77:76], _iota_dlenb_grouped_T_67[75:74], _iota_dlenb_grouped_T_67[73:72], _iota_dlenb_grouped_T_67[71:70], _iota_dlenb_grouped_T_67[69:68], _iota_dlenb_grouped_T_67[67:66], _iota_dlenb_grouped_T_67[65:64], _iota_dlenb_grouped_T_67[63:62], _iota_dlenb_grouped_T_67[61:60], _iota_dlenb_grouped_T_67[59:58], _iota_dlenb_grouped_T_67[57:56], _iota_dlenb_grouped_T_67[55:54], _iota_dlenb_grouped_T_67[53:52], _iota_dlenb_grouped_T_67[51:50], _iota_dlenb_grouped_T_67[49:48], _iota_dlenb_grouped_T_67[47:46], _iota_dlenb_grouped_T_67[45:44], _iota_dlenb_grouped_T_67[43:42], _iota_dlenb_grouped_T_67[41:40], _iota_dlenb_grouped_T_67[39:38], _iota_dlenb_grouped_T_67[37:36], _iota_dlenb_grouped_T_67[35:34], _iota_dlenb_grouped_T_67[33:32], _iota_dlenb_grouped_T_67[31:30], _iota_dlenb_grouped_T_67[29:28], _iota_dlenb_grouped_T_67[27:26], _iota_dlenb_grouped_T_67[25:24], _iota_dlenb_grouped_T_67[23:22], _iota_dlenb_grouped_T_67[21:20], _iota_dlenb_grouped_T_67[19:18], _iota_dlenb_grouped_T_67[17:16], _iota_dlenb_grouped_T_67[15:14], _iota_dlenb_grouped_T_67[13:12], _iota_dlenb_grouped_T_67[11:10], _iota_dlenb_grouped_T_67[9:8], _iota_dlenb_grouped_T_67[7:6], _iota_dlenb_grouped_T_67[5:4], _iota_dlenb_grouped_T_67[3:2], _iota_dlenb_grouped_T_67[1:0]};
	wire [127:0] _GEN_69 = {_iota_dlenb_grouped_T_32[127:124], _iota_dlenb_grouped_T_32[123:120], _iota_dlenb_grouped_T_32[119:116], _iota_dlenb_grouped_T_32[115:112], _iota_dlenb_grouped_T_32[111:108], _iota_dlenb_grouped_T_32[107:104], _iota_dlenb_grouped_T_32[103:100], _iota_dlenb_grouped_T_32[99:96], _iota_dlenb_grouped_T_32[95:92], _iota_dlenb_grouped_T_32[91:88], _iota_dlenb_grouped_T_32[87:84], _iota_dlenb_grouped_T_32[83:80], _iota_dlenb_grouped_T_32[79:76], _iota_dlenb_grouped_T_32[75:72], _iota_dlenb_grouped_T_32[71:68], _iota_dlenb_grouped_T_32[67:64], _iota_dlenb_grouped_T_32[63:60], _iota_dlenb_grouped_T_32[59:56], _iota_dlenb_grouped_T_32[55:52], _iota_dlenb_grouped_T_32[51:48], _iota_dlenb_grouped_T_32[47:44], _iota_dlenb_grouped_T_32[43:40], _iota_dlenb_grouped_T_32[39:36], _iota_dlenb_grouped_T_32[35:32], _iota_dlenb_grouped_T_32[31:28], _iota_dlenb_grouped_T_32[27:24], _iota_dlenb_grouped_T_32[23:20], _iota_dlenb_grouped_T_32[19:16], _iota_dlenb_grouped_T_32[15:12], _iota_dlenb_grouped_T_32[11:8], _iota_dlenb_grouped_T_32[7:4], _iota_dlenb_grouped_T_32[3:0]};
	wire [127:0] _GEN_70 = {_iota_dlenb_grouped_T_13[127:120], _iota_dlenb_grouped_T_13[119:112], _iota_dlenb_grouped_T_13[111:104], _iota_dlenb_grouped_T_13[103:96], _iota_dlenb_grouped_T_13[95:88], _iota_dlenb_grouped_T_13[87:80], _iota_dlenb_grouped_T_13[79:72], _iota_dlenb_grouped_T_13[71:64], _iota_dlenb_grouped_T_13[63:56], _iota_dlenb_grouped_T_13[55:48], _iota_dlenb_grouped_T_13[47:40], _iota_dlenb_grouped_T_13[39:32], _iota_dlenb_grouped_T_13[31:24], _iota_dlenb_grouped_T_13[23:16], _iota_dlenb_grouped_T_13[15:8], _iota_dlenb_grouped_T_13[7:0]};
	wire [127:0] _GEN_71 = {_iota_dlenb_grouped_T_2[127:112], _iota_dlenb_grouped_T_2[111:96], _iota_dlenb_grouped_T_2[95:80], _iota_dlenb_grouped_T_2[79:64], _iota_dlenb_grouped_T_2[63:48], _iota_dlenb_grouped_T_2[47:32], _iota_dlenb_grouped_T_2[31:16], _iota_dlenb_grouped_T_2[15:0]};
	wire [63:0] _GEN_72 = {14'h0000, _GEN_68[io_pipe_0_bits_eidx[6:1] * 2+:2], 12'h000, _GEN_69[io_pipe_0_bits_eidx[6:2] * 4+:4], 8'h00, _GEN_70[io_pipe_0_bits_eidx[6:3] * 8+:8], _GEN_71[io_pipe_0_bits_eidx[6:4] * 16+:16]};
	wire [8:0] _iota_sums_T_95 = {8'h00, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_143 = {7'h00, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_191 = {6'h00, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {2'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]}} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_239 = {6'h00, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_287 = {5'h00, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {3'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]}} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_335 = {5'h00, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {2'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}}} + scalar_wb_rdata;
	wire [8:0] _iota_sums_T_383 = {5'h00, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {2'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]}}} + scalar_wb_rdata;
	wire _write_data_T = opmvx | (io_pipe_0_bits_funct3 == 3'h5);
	wire [7:0] _write_mask_T_12 = {4'h0, {2'h0, {1'h0, io_pipe_0_bits_vd_eew == 2'h0} | {2 {io_pipe_0_bits_vd_eew == 2'h1}}} | {4 {io_pipe_0_bits_vd_eew == 2'h2}}} | {8 {&io_pipe_0_bits_vd_eew}};
	wire [7:0] popc = {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T} + {1'h0, _ff_oh_T_1}} + {1'h0, {1'h0, _ff_oh_T_2} + {1'h0, _ff_oh_T_3}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_4} + {1'h0, _ff_oh_T_5}} + {1'h0, {1'h0, _ff_oh_T_6} + {1'h0, _ff_oh_T_7}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_8} + {1'h0, _ff_oh_T_9}} + {1'h0, {1'h0, _ff_oh_T_10} + {1'h0, _ff_oh_T_11}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_12} + {1'h0, _ff_oh_T_13}} + {1'h0, {1'h0, _ff_oh_T_14} + {1'h0, _ff_oh_T_15}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_16} + {1'h0, _ff_oh_T_17}} + {1'h0, {1'h0, _ff_oh_T_18} + {1'h0, _ff_oh_T_19}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_20} + {1'h0, _ff_oh_T_21}} + {1'h0, {1'h0, _ff_oh_T_22} + {1'h0, _ff_oh_T_23}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_24} + {1'h0, _ff_oh_T_25}} + {1'h0, {1'h0, _ff_oh_T_26} + {1'h0, _ff_oh_T_27}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_28} + {1'h0, _ff_oh_T_29}} + {1'h0, {1'h0, _ff_oh_T_30} + {1'h0, _ff_oh_T_31}}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_32} + {1'h0, _ff_oh_T_33}} + {1'h0, {1'h0, _ff_oh_T_34} + {1'h0, _ff_oh_T_35}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_36} + {1'h0, _ff_oh_T_37}} + {1'h0, {1'h0, _ff_oh_T_38} + {1'h0, _ff_oh_T_39}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_40} + {1'h0, _ff_oh_T_41}} + {1'h0, {1'h0, _ff_oh_T_42} + {1'h0, _ff_oh_T_43}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_44} + {1'h0, _ff_oh_T_45}} + {1'h0, {1'h0, _ff_oh_T_46} + {1'h0, _ff_oh_T_47}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_48} + {1'h0, _ff_oh_T_49}} + {1'h0, {1'h0, _ff_oh_T_50} + {1'h0, _ff_oh_T_51}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_52} + {1'h0, _ff_oh_T_53}} + {1'h0, {1'h0, _ff_oh_T_54} + {1'h0, _ff_oh_T_55}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_56} + {1'h0, _ff_oh_T_57}} + {1'h0, {1'h0, _ff_oh_T_58} + {1'h0, _ff_oh_T_59}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_60} + {1'h0, _ff_oh_T_61}} + {1'h0, {1'h0, _ff_oh_T_62} + {1'h0, _ff_oh_T_63}}}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_64} + {1'h0, _ff_oh_T_65}} + {1'h0, {1'h0, _ff_oh_T_66} + {1'h0, _ff_oh_T_67}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_68} + {1'h0, _ff_oh_T_69}} + {1'h0, {1'h0, _ff_oh_T_70} + {1'h0, _ff_oh_T_71}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_72} + {1'h0, _ff_oh_T_73}} + {1'h0, {1'h0, _ff_oh_T_74} + {1'h0, _ff_oh_T_75}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_76} + {1'h0, _ff_oh_T_77}} + {1'h0, {1'h0, _ff_oh_T_78} + {1'h0, _ff_oh_T_79}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_80} + {1'h0, _ff_oh_T_81}} + {1'h0, {1'h0, _ff_oh_T_82} + {1'h0, _ff_oh_T_83}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_84} + {1'h0, _ff_oh_T_85}} + {1'h0, {1'h0, _ff_oh_T_86} + {1'h0, _ff_oh_T_87}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_88} + {1'h0, _ff_oh_T_89}} + {1'h0, {1'h0, _ff_oh_T_90} + {1'h0, _ff_oh_T_91}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_92} + {1'h0, _ff_oh_T_93}} + {1'h0, {1'h0, _ff_oh_T_94} + {1'h0, _ff_oh_T_95}}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_96} + {1'h0, _ff_oh_T_97}} + {1'h0, {1'h0, _ff_oh_T_98} + {1'h0, _ff_oh_T_99}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_100} + {1'h0, _ff_oh_T_101}} + {1'h0, {1'h0, _ff_oh_T_102} + {1'h0, _ff_oh_T_103}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_104} + {1'h0, _ff_oh_T_105}} + {1'h0, {1'h0, _ff_oh_T_106} + {1'h0, _ff_oh_T_107}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_108} + {1'h0, _ff_oh_T_109}} + {1'h0, {1'h0, _ff_oh_T_110} + {1'h0, _ff_oh_T_111}}}}} + {1'h0, {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_112} + {1'h0, _ff_oh_T_113}} + {1'h0, {1'h0, _ff_oh_T_114} + {1'h0, _ff_oh_T_115}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_116} + {1'h0, _ff_oh_T_117}} + {1'h0, {1'h0, _ff_oh_T_118} + {1'h0, _ff_oh_T_119}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _ff_oh_T_120} + {1'h0, _ff_oh_T_121}} + {1'h0, {1'h0, _ff_oh_T_122} + {1'h0, _ff_oh_T_123}}} + {1'h0, {1'h0, {1'h0, _ff_oh_T_124} + {1'h0, _ff_oh_T_125}} + {1'h0, {1'h0, _ff_oh_T_126} + {1'h0, _ff_oh_T_127}}}}}}};
	wire [7:0] _scalar_wb_data_T_3 = io_pipe_0_bits_eidx + {1'h0, (_ff_oh_T ? 7'h00 : (_ff_oh_T_1 ? 7'h01 : (_ff_oh_T_2 ? 7'h02 : (_ff_oh_T_3 ? 7'h03 : (_ff_oh_T_4 ? 7'h04 : (_ff_oh_T_5 ? 7'h05 : (_ff_oh_T_6 ? 7'h06 : (_ff_oh_T_7 ? 7'h07 : (_ff_oh_T_8 ? 7'h08 : (_ff_oh_T_9 ? 7'h09 : (_ff_oh_T_10 ? 7'h0a : (_ff_oh_T_11 ? 7'h0b : (_ff_oh_T_12 ? 7'h0c : (_ff_oh_T_13 ? 7'h0d : (_ff_oh_T_14 ? 7'h0e : (_ff_oh_T_15 ? 7'h0f : (_ff_oh_T_16 ? 7'h10 : (_ff_oh_T_17 ? 7'h11 : (_ff_oh_T_18 ? 7'h12 : (_ff_oh_T_19 ? 7'h13 : (_ff_oh_T_20 ? 7'h14 : (_ff_oh_T_21 ? 7'h15 : (_ff_oh_T_22 ? 7'h16 : (_ff_oh_T_23 ? 7'h17 : (_ff_oh_T_24 ? 7'h18 : (_ff_oh_T_25 ? 7'h19 : (_ff_oh_T_26 ? 7'h1a : (_ff_oh_T_27 ? 7'h1b : (_ff_oh_T_28 ? 7'h1c : (_ff_oh_T_29 ? 7'h1d : (_ff_oh_T_30 ? 7'h1e : (_ff_oh_T_31 ? 7'h1f : (_ff_oh_T_32 ? 7'h20 : (_ff_oh_T_33 ? 7'h21 : (_ff_oh_T_34 ? 7'h22 : (_ff_oh_T_35 ? 7'h23 : (_ff_oh_T_36 ? 7'h24 : (_ff_oh_T_37 ? 7'h25 : (_ff_oh_T_38 ? 7'h26 : (_ff_oh_T_39 ? 7'h27 : (_ff_oh_T_40 ? 7'h28 : (_ff_oh_T_41 ? 7'h29 : (_ff_oh_T_42 ? 7'h2a : (_ff_oh_T_43 ? 7'h2b : (_ff_oh_T_44 ? 7'h2c : (_ff_oh_T_45 ? 7'h2d : (_ff_oh_T_46 ? 7'h2e : (_ff_oh_T_47 ? 7'h2f : (_ff_oh_T_48 ? 7'h30 : (_ff_oh_T_49 ? 7'h31 : (_ff_oh_T_50 ? 7'h32 : (_ff_oh_T_51 ? 7'h33 : (_ff_oh_T_52 ? 7'h34 : (_ff_oh_T_53 ? 7'h35 : (_ff_oh_T_54 ? 7'h36 : (_ff_oh_T_55 ? 7'h37 : (_ff_oh_T_56 ? 7'h38 : (_ff_oh_T_57 ? 7'h39 : (_ff_oh_T_58 ? 7'h3a : (_ff_oh_T_59 ? 7'h3b : (_ff_oh_T_60 ? 7'h3c : (_ff_oh_T_61 ? 7'h3d : (_ff_oh_T_62 ? 7'h3e : (_ff_oh_T_63 ? 7'h3f : (_ff_oh_T_64 ? 7'h40 : (_ff_oh_T_65 ? 7'h41 : (_ff_oh_T_66 ? 7'h42 : (_ff_oh_T_67 ? 7'h43 : (_ff_oh_T_68 ? 7'h44 : (_ff_oh_T_69 ? 7'h45 : (_ff_oh_T_70 ? 7'h46 : (_ff_oh_T_71 ? 7'h47 : (_ff_oh_T_72 ? 7'h48 : (_ff_oh_T_73 ? 7'h49 : (_ff_oh_T_74 ? 7'h4a : (_ff_oh_T_75 ? 7'h4b : (_ff_oh_T_76 ? 7'h4c : (_ff_oh_T_77 ? 7'h4d : (_ff_oh_T_78 ? 7'h4e : (_ff_oh_T_79 ? 7'h4f : (_ff_oh_T_80 ? 7'h50 : (_ff_oh_T_81 ? 7'h51 : (_ff_oh_T_82 ? 7'h52 : (_ff_oh_T_83 ? 7'h53 : (_ff_oh_T_84 ? 7'h54 : (_ff_oh_T_85 ? 7'h55 : (_ff_oh_T_86 ? 7'h56 : (_ff_oh_T_87 ? 7'h57 : (_ff_oh_T_88 ? 7'h58 : (_ff_oh_T_89 ? 7'h59 : (_ff_oh_T_90 ? 7'h5a : (_ff_oh_T_91 ? 7'h5b : (_ff_oh_T_92 ? 7'h5c : (_ff_oh_T_93 ? 7'h5d : (_ff_oh_T_94 ? 7'h5e : (_ff_oh_T_95 ? 7'h5f : (_ff_oh_T_96 ? 7'h60 : (_ff_oh_T_97 ? 7'h61 : (_ff_oh_T_98 ? 7'h62 : (_ff_oh_T_99 ? 7'h63 : (_ff_oh_T_100 ? 7'h64 : (_ff_oh_T_101 ? 7'h65 : (_ff_oh_T_102 ? 7'h66 : (_ff_oh_T_103 ? 7'h67 : (_ff_oh_T_104 ? 7'h68 : (_ff_oh_T_105 ? 7'h69 : (_ff_oh_T_106 ? 7'h6a : (_ff_oh_T_107 ? 7'h6b : (_ff_oh_T_108 ? 7'h6c : (_ff_oh_T_109 ? 7'h6d : (_ff_oh_T_110 ? 7'h6e : (_ff_oh_T_111 ? 7'h6f : (_ff_oh_T_112 ? 7'h70 : (_ff_oh_T_113 ? 7'h71 : (_ff_oh_T_114 ? 7'h72 : (_ff_oh_T_115 ? 7'h73 : (_ff_oh_T_116 ? 7'h74 : (_ff_oh_T_117 ? 7'h75 : (_ff_oh_T_118 ? 7'h76 : (_ff_oh_T_119 ? 7'h77 : (_ff_oh_T_120 ? 7'h78 : (_ff_oh_T_121 ? 7'h79 : (_ff_oh_T_122 ? 7'h7a : (_ff_oh_T_123 ? 7'h7b : (_ff_oh_T_124 ? 7'h7c : (_ff_oh_T_125 ? 7'h7d : {6'h3f, ~_ff_oh_T_126}))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))};
	wire [127:0] _set_T_1 = (((io_pipe_0_bits_rs1 == 5'h02) | _set_first_T_1) & first_here ? (_ff_oh_T ? 128'h00000000000000000000000000000001 : (_ff_oh_T_1 ? 128'h00000000000000000000000000000002 : (_ff_oh_T_2 ? 128'h00000000000000000000000000000004 : (_ff_oh_T_3 ? 128'h00000000000000000000000000000008 : (_ff_oh_T_4 ? 128'h00000000000000000000000000000010 : (_ff_oh_T_5 ? 128'h00000000000000000000000000000020 : (_ff_oh_T_6 ? 128'h00000000000000000000000000000040 : (_ff_oh_T_7 ? 128'h00000000000000000000000000000080 : (_ff_oh_T_8 ? 128'h00000000000000000000000000000100 : (_ff_oh_T_9 ? 128'h00000000000000000000000000000200 : (_ff_oh_T_10 ? 128'h00000000000000000000000000000400 : (_ff_oh_T_11 ? 128'h00000000000000000000000000000800 : (_ff_oh_T_12 ? 128'h00000000000000000000000000001000 : (_ff_oh_T_13 ? 128'h00000000000000000000000000002000 : (_ff_oh_T_14 ? 128'h00000000000000000000000000004000 : (_ff_oh_T_15 ? 128'h00000000000000000000000000008000 : (_ff_oh_T_16 ? 128'h00000000000000000000000000010000 : (_ff_oh_T_17 ? 128'h00000000000000000000000000020000 : (_ff_oh_T_18 ? 128'h00000000000000000000000000040000 : (_ff_oh_T_19 ? 128'h00000000000000000000000000080000 : (_ff_oh_T_20 ? 128'h00000000000000000000000000100000 : (_ff_oh_T_21 ? 128'h00000000000000000000000000200000 : (_ff_oh_T_22 ? 128'h00000000000000000000000000400000 : (_ff_oh_T_23 ? 128'h00000000000000000000000000800000 : (_ff_oh_T_24 ? 128'h00000000000000000000000001000000 : (_ff_oh_T_25 ? 128'h00000000000000000000000002000000 : (_ff_oh_T_26 ? 128'h00000000000000000000000004000000 : (_ff_oh_T_27 ? 128'h00000000000000000000000008000000 : (_ff_oh_T_28 ? 128'h00000000000000000000000010000000 : (_ff_oh_T_29 ? 128'h00000000000000000000000020000000 : (_ff_oh_T_30 ? 128'h00000000000000000000000040000000 : (_ff_oh_T_31 ? 128'h00000000000000000000000080000000 : (_ff_oh_T_32 ? 128'h00000000000000000000000100000000 : (_ff_oh_T_33 ? 128'h00000000000000000000000200000000 : (_ff_oh_T_34 ? 128'h00000000000000000000000400000000 : (_ff_oh_T_35 ? 128'h00000000000000000000000800000000 : (_ff_oh_T_36 ? 128'h00000000000000000000001000000000 : (_ff_oh_T_37 ? 128'h00000000000000000000002000000000 : (_ff_oh_T_38 ? 128'h00000000000000000000004000000000 : (_ff_oh_T_39 ? 128'h00000000000000000000008000000000 : (_ff_oh_T_40 ? 128'h00000000000000000000010000000000 : (_ff_oh_T_41 ? 128'h00000000000000000000020000000000 : (_ff_oh_T_42 ? 128'h00000000000000000000040000000000 : (_ff_oh_T_43 ? 128'h00000000000000000000080000000000 : (_ff_oh_T_44 ? 128'h00000000000000000000100000000000 : (_ff_oh_T_45 ? 128'h00000000000000000000200000000000 : (_ff_oh_T_46 ? 128'h00000000000000000000400000000000 : (_ff_oh_T_47 ? 128'h00000000000000000000800000000000 : (_ff_oh_T_48 ? 128'h00000000000000000001000000000000 : (_ff_oh_T_49 ? 128'h00000000000000000002000000000000 : (_ff_oh_T_50 ? 128'h00000000000000000004000000000000 : (_ff_oh_T_51 ? 128'h00000000000000000008000000000000 : (_ff_oh_T_52 ? 128'h00000000000000000010000000000000 : (_ff_oh_T_53 ? 128'h00000000000000000020000000000000 : (_ff_oh_T_54 ? 128'h00000000000000000040000000000000 : (_ff_oh_T_55 ? 128'h00000000000000000080000000000000 : (_ff_oh_T_56 ? 128'h00000000000000000100000000000000 : (_ff_oh_T_57 ? 128'h00000000000000000200000000000000 : (_ff_oh_T_58 ? 128'h00000000000000000400000000000000 : (_ff_oh_T_59 ? 128'h00000000000000000800000000000000 : (_ff_oh_T_60 ? 128'h00000000000000001000000000000000 : (_ff_oh_T_61 ? 128'h00000000000000002000000000000000 : (_ff_oh_T_62 ? 128'h00000000000000004000000000000000 : (_ff_oh_T_63 ? 128'h00000000000000008000000000000000 : (_ff_oh_T_64 ? 128'h00000000000000010000000000000000 : (_ff_oh_T_65 ? 128'h00000000000000020000000000000000 : (_ff_oh_T_66 ? 128'h00000000000000040000000000000000 : (_ff_oh_T_67 ? 128'h00000000000000080000000000000000 : (_ff_oh_T_68 ? 128'h00000000000000100000000000000000 : (_ff_oh_T_69 ? 128'h00000000000000200000000000000000 : (_ff_oh_T_70 ? 128'h00000000000000400000000000000000 : (_ff_oh_T_71 ? 128'h00000000000000800000000000000000 : (_ff_oh_T_72 ? 128'h00000000000001000000000000000000 : (_ff_oh_T_73 ? 128'h00000000000002000000000000000000 : (_ff_oh_T_74 ? 128'h00000000000004000000000000000000 : (_ff_oh_T_75 ? 128'h00000000000008000000000000000000 : (_ff_oh_T_76 ? 128'h00000000000010000000000000000000 : (_ff_oh_T_77 ? 128'h00000000000020000000000000000000 : (_ff_oh_T_78 ? 128'h00000000000040000000000000000000 : (_ff_oh_T_79 ? 128'h00000000000080000000000000000000 : (_ff_oh_T_80 ? 128'h00000000000100000000000000000000 : (_ff_oh_T_81 ? 128'h00000000000200000000000000000000 : (_ff_oh_T_82 ? 128'h00000000000400000000000000000000 : (_ff_oh_T_83 ? 128'h00000000000800000000000000000000 : (_ff_oh_T_84 ? 128'h00000000001000000000000000000000 : (_ff_oh_T_85 ? 128'h00000000002000000000000000000000 : (_ff_oh_T_86 ? 128'h00000000004000000000000000000000 : (_ff_oh_T_87 ? 128'h00000000008000000000000000000000 : (_ff_oh_T_88 ? 128'h00000000010000000000000000000000 : (_ff_oh_T_89 ? 128'h00000000020000000000000000000000 : (_ff_oh_T_90 ? 128'h00000000040000000000000000000000 : (_ff_oh_T_91 ? 128'h00000000080000000000000000000000 : (_ff_oh_T_92 ? 128'h00000000100000000000000000000000 : (_ff_oh_T_93 ? 128'h00000000200000000000000000000000 : (_ff_oh_T_94 ? 128'h00000000400000000000000000000000 : (_ff_oh_T_95 ? 128'h00000000800000000000000000000000 : (_ff_oh_T_96 ? 128'h00000001000000000000000000000000 : (_ff_oh_T_97 ? 128'h00000002000000000000000000000000 : (_ff_oh_T_98 ? 128'h00000004000000000000000000000000 : (_ff_oh_T_99 ? 128'h00000008000000000000000000000000 : (_ff_oh_T_100 ? 128'h00000010000000000000000000000000 : (_ff_oh_T_101 ? 128'h00000020000000000000000000000000 : (_ff_oh_T_102 ? 128'h00000040000000000000000000000000 : (_ff_oh_T_103 ? 128'h00000080000000000000000000000000 : (_ff_oh_T_104 ? 128'h00000100000000000000000000000000 : (_ff_oh_T_105 ? 128'h00000200000000000000000000000000 : (_ff_oh_T_106 ? 128'h00000400000000000000000000000000 : (_ff_oh_T_107 ? 128'h00000800000000000000000000000000 : (_ff_oh_T_108 ? 128'h00001000000000000000000000000000 : (_ff_oh_T_109 ? 128'h00002000000000000000000000000000 : (_ff_oh_T_110 ? 128'h00004000000000000000000000000000 : (_ff_oh_T_111 ? 128'h00008000000000000000000000000000 : (_ff_oh_T_112 ? 128'h00010000000000000000000000000000 : (_ff_oh_T_113 ? 128'h00020000000000000000000000000000 : (_ff_oh_T_114 ? 128'h00040000000000000000000000000000 : (_ff_oh_T_115 ? 128'h00080000000000000000000000000000 : (_ff_oh_T_116 ? 128'h00100000000000000000000000000000 : (_ff_oh_T_117 ? 128'h00200000000000000000000000000000 : (_ff_oh_T_118 ? 128'h00400000000000000000000000000000 : (_ff_oh_T_119 ? 128'h00800000000000000000000000000000 : (_ff_oh_T_120 ? 128'h01000000000000000000000000000000 : (_ff_oh_T_121 ? 128'h02000000000000000000000000000000 : (_ff_oh_T_122 ? 128'h04000000000000000000000000000000 : (_ff_oh_T_123 ? 128'h08000000000000000000000000000000 : (_ff_oh_T_124 ? 128'h10000000000000000000000000000000 : (_ff_oh_T_125 ? 128'h20000000000000000000000000000000 : (_ff_oh_T_126 ? 128'h40000000000000000000000000000000 : {_ff_oh_T_127, 127'h00000000000000000000000000000000}))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))) : 128'h00000000000000000000000000000000);
	wire [127:0] _GEN_73 = {(((((elems[0] | _GEN_1[125]) | _GEN_33[121]) | _GEN_50[113]) | _GEN_59[97]) | _GEN_64[65]) | _GEN_67[1], _GEN_66[64] | _GEN_67[0], (((((_GEN_66[63] | _GEN_65[31]) | _GEN_62[15]) | _GEN_57[7]) | _GEN_48[3]) | _GEN_32[1]) | elems[0], ((((_GEN_66[62] | _GEN_65[30]) | _GEN_62[14]) | _GEN_57[6]) | _GEN_48[2]) | _GEN_32[0], ((((_GEN_66[61] | _GEN_65[29]) | _GEN_62[13]) | _GEN_57[5]) | _GEN_48[1]) | elems[0], (((_GEN_66[60] | _GEN_65[28]) | _GEN_62[12]) | _GEN_57[4]) | _GEN_48[0], ((((_GEN_66[59] | _GEN_65[27]) | _GEN_62[11]) | _GEN_57[3]) | _GEN_31[1]) | elems[0], (((_GEN_66[58] | _GEN_65[26]) | _GEN_62[10]) | _GEN_57[2]) | _GEN_31[0], (((_GEN_66[57] | _GEN_65[25]) | _GEN_62[9]) | _GEN_57[1]) | elems[0], ((_GEN_66[56] | _GEN_65[24]) | _GEN_62[8]) | _GEN_57[0], ((((_GEN_66[55] | _GEN_65[23]) | _GEN_62[7]) | _GEN_47[3]) | _GEN_30[1]) | elems[0], (((_GEN_66[54] | _GEN_65[22]) | _GEN_62[6]) | _GEN_47[2]) | _GEN_30[0], (((_GEN_66[53] | _GEN_65[21]) | _GEN_62[5]) | _GEN_47[1]) | elems[0], ((_GEN_66[52] | _GEN_65[20]) | _GEN_62[4]) | _GEN_47[0], (((_GEN_66[51] | _GEN_65[19]) | _GEN_62[3]) | _GEN_29[1]) | elems[0], ((_GEN_66[50] | _GEN_65[18]) | _GEN_62[2]) | _GEN_29[0], ((_GEN_66[49] | _GEN_65[17]) | _GEN_62[1]) | elems[0], (_GEN_66[48] | _GEN_65[16]) | _GEN_62[0], ((((_GEN_66[47] | _GEN_65[15]) | _GEN_56[7]) | _GEN_46[3]) | _GEN_28[1]) | elems[0], (((_GEN_66[46] | _GEN_65[14]) | _GEN_56[6]) | _GEN_46[2]) | _GEN_28[0], (((_GEN_66[45] | _GEN_65[13]) | _GEN_56[5]) | _GEN_46[1]) | elems[0], ((_GEN_66[44] | _GEN_65[12]) | _GEN_56[4]) | _GEN_46[0], (((_GEN_66[43] | _GEN_65[11]) | _GEN_56[3]) | _GEN_27[1]) | elems[0], ((_GEN_66[42] | _GEN_65[10]) | _GEN_56[2]) | _GEN_27[0], ((_GEN_66[41] | _GEN_65[9]) | _GEN_56[1]) | elems[0], (_GEN_66[40] | _GEN_65[8]) | _GEN_56[0], (((_GEN_66[39] | _GEN_65[7]) | _GEN_45[3]) | _GEN_26[1]) | elems[0], ((_GEN_66[38] | _GEN_65[6]) | _GEN_45[2]) | _GEN_26[0], ((_GEN_66[37] | _GEN_65[5]) | _GEN_45[1]) | elems[0], (_GEN_66[36] | _GEN_65[4]) | _GEN_45[0], ((_GEN_66[35] | _GEN_65[3]) | _GEN_25[1]) | elems[0], (_GEN_66[34] | _GEN_65[2]) | _GEN_25[0], (_GEN_66[33] | _GEN_65[1]) | elems[0], _GEN_66[32] | _GEN_65[0], ((((_GEN_66[31] | _GEN_61[15]) | _GEN_55[7]) | _GEN_44[3]) | _GEN_24[1]) | elems[0], (((_GEN_66[30] | _GEN_61[14]) | _GEN_55[6]) | _GEN_44[2]) | _GEN_24[0], (((_GEN_66[29] | _GEN_61[13]) | _GEN_55[5]) | _GEN_44[1]) | elems[0], ((_GEN_66[28] | _GEN_61[12]) | _GEN_55[4]) | _GEN_44[0], (((_GEN_66[27] | _GEN_61[11]) | _GEN_55[3]) | _GEN_23[1]) | elems[0], ((_GEN_66[26] | _GEN_61[10]) | _GEN_55[2]) | _GEN_23[0], ((_GEN_66[25] | _GEN_61[9]) | _GEN_55[1]) | elems[0], (_GEN_66[24] | _GEN_61[8]) | _GEN_55[0], (((_GEN_66[23] | _GEN_61[7]) | _GEN_43[3]) | _GEN_22[1]) | elems[0], ((_GEN_66[22] | _GEN_61[6]) | _GEN_43[2]) | _GEN_22[0], ((_GEN_66[21] | _GEN_61[5]) | _GEN_43[1]) | elems[0], (_GEN_66[20] | _GEN_61[4]) | _GEN_43[0], ((_GEN_66[19] | _GEN_61[3]) | _GEN_21[1]) | elems[0], (_GEN_66[18] | _GEN_61[2]) | _GEN_21[0], (_GEN_66[17] | _GEN_61[1]) | elems[0], _GEN_66[16] | _GEN_61[0], (((_GEN_66[15] | _GEN_54[7]) | _GEN_42[3]) | _GEN_20[1]) | elems[0], ((_GEN_66[14] | _GEN_54[6]) | _GEN_42[2]) | _GEN_20[0], ((_GEN_66[13] | _GEN_54[5]) | _GEN_42[1]) | elems[0], (_GEN_66[12] | _GEN_54[4]) | _GEN_42[0], ((_GEN_66[11] | _GEN_54[3]) | _GEN_19[1]) | elems[0], (_GEN_66[10] | _GEN_54[2]) | _GEN_19[0], (_GEN_66[9] | _GEN_54[1]) | elems[0], _GEN_66[8] | _GEN_54[0], ((_GEN_66[7] | _GEN_41[3]) | _GEN_18[1]) | elems[0], (_GEN_66[6] | _GEN_41[2]) | _GEN_18[0], (_GEN_66[5] | _GEN_41[1]) | elems[0], _GEN_66[4] | _GEN_41[0], (_GEN_66[3] | _GEN_17[1]) | elems[0], _GEN_66[2] | _GEN_17[0], _GEN_66[1] | elems[0], _GEN_66[0], ((((_GEN_63[31] | _GEN_60[15]) | _GEN_53[7]) | _GEN_40[3]) | _GEN_16[1]) | elems[0], (((_GEN_63[30] | _GEN_60[14]) | _GEN_53[6]) | _GEN_40[2]) | _GEN_16[0], (((_GEN_63[29] | _GEN_60[13]) | _GEN_53[5]) | _GEN_40[1]) | elems[0], ((_GEN_63[28] | _GEN_60[12]) | _GEN_53[4]) | _GEN_40[0], (((_GEN_63[27] | _GEN_60[11]) | _GEN_53[3]) | _GEN_15[1]) | elems[0], ((_GEN_63[26] | _GEN_60[10]) | _GEN_53[2]) | _GEN_15[0], ((_GEN_63[25] | _GEN_60[9]) | _GEN_53[1]) | elems[0], (_GEN_63[24] | _GEN_60[8]) | _GEN_53[0], (((_GEN_63[23] | _GEN_60[7]) | _GEN_39[3]) | _GEN_14[1]) | elems[0], ((_GEN_63[22] | _GEN_60[6]) | _GEN_39[2]) | _GEN_14[0], ((_GEN_63[21] | _GEN_60[5]) | _GEN_39[1]) | elems[0], (_GEN_63[20] | _GEN_60[4]) | _GEN_39[0], ((_GEN_63[19] | _GEN_60[3]) | _GEN_13[1]) | elems[0], (_GEN_63[18] | _GEN_60[2]) | _GEN_13[0], (_GEN_63[17] | _GEN_60[1]) | elems[0], _GEN_63[16] | _GEN_60[0], (((_GEN_63[15] | _GEN_52[7]) | _GEN_38[3]) | _GEN_12[1]) | elems[0], ((_GEN_63[14] | _GEN_52[6]) | _GEN_38[2]) | _GEN_12[0], ((_GEN_63[13] | _GEN_52[5]) | _GEN_38[1]) | elems[0], (_GEN_63[12] | _GEN_52[4]) | _GEN_38[0], ((_GEN_63[11] | _GEN_52[3]) | _GEN_11[1]) | elems[0], (_GEN_63[10] | _GEN_52[2]) | _GEN_11[0], (_GEN_63[9] | _GEN_52[1]) | elems[0], _GEN_63[8] | _GEN_52[0], ((_GEN_63[7] | _GEN_37[3]) | _GEN_10[1]) | elems[0], (_GEN_63[6] | _GEN_37[2]) | _GEN_10[0], (_GEN_63[5] | _GEN_37[1]) | elems[0], _GEN_63[4] | _GEN_37[0], (_GEN_63[3] | _GEN_9[1]) | elems[0], _GEN_63[2] | _GEN_9[0], _GEN_63[1] | elems[0], _GEN_63[0], (((_GEN_58[15] | _GEN_51[7]) | _GEN_36[3]) | _GEN_8[1]) | elems[0], ((_GEN_58[14] | _GEN_51[6]) | _GEN_36[2]) | _GEN_8[0], ((_GEN_58[13] | _GEN_51[5]) | _GEN_36[1]) | elems[0], (_GEN_58[12] | _GEN_51[4]) | _GEN_36[0], ((_GEN_58[11] | _GEN_51[3]) | _GEN_7[1]) | elems[0], (_GEN_58[10] | _GEN_51[2]) | _GEN_7[0], (_GEN_58[9] | _GEN_51[1]) | elems[0], _GEN_58[8] | _GEN_51[0], ((_GEN_58[7] | _GEN_35[3]) | _GEN_6[1]) | elems[0], (_GEN_58[6] | _GEN_35[2]) | _GEN_6[0], (_GEN_58[5] | _GEN_35[1]) | elems[0], _GEN_58[4] | _GEN_35[0], (_GEN_58[3] | _GEN_5[1]) | elems[0], _GEN_58[2] | _GEN_5[0], _GEN_58[1] | elems[0], _GEN_58[0], ((_GEN_49[7] | _GEN_34[3]) | _GEN_4[1]) | elems[0], (_GEN_49[6] | _GEN_34[2]) | _GEN_4[0], (_GEN_49[5] | _GEN_34[1]) | elems[0], _GEN_49[4] | _GEN_34[0], (_GEN_49[3] | _GEN_3[1]) | elems[0], _GEN_49[2] | _GEN_3[0], _GEN_49[1] | elems[0], _GEN_49[0], (_GEN_1[3] | _GEN_2[1]) | elems[0], _GEN_1[2] | _GEN_2[0], _GEN_1[1] | elems[0], _GEN_1[0], elems[0], 1'h0};
	wire [127:0] _iota_out_T = {{3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 11]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 12]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 13]}} + {2'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 14]}}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 11]}}} + {2'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 12]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 13]}}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 11]}}} + {3'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 12]}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {2'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 11]}}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {2'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}} + {2'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10]}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {3'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9]}}} + scalar_wb_rdata[7:0], {3'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + {4'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8]}} + scalar_wb_rdata[7:0], {4'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7]}}}} + scalar_wb_rdata[7:0], _iota_sums_T_383[7:0], _iota_sums_T_335[7:0], _iota_sums_T_287[7:0], _iota_sums_T_239[7:0], _iota_sums_T_191[7:0], _iota_sums_T_143[7:0], _iota_sums_T_95[7:0], scalar_wb_rdata[7:0]};
	wire [511:0] _GEN_74 = {55'h00000000000000, _iota_sums_T_95, 55'h00000000000000, scalar_wb_rdata, 23'h000000, _iota_sums_T_191, 23'h000000, _iota_sums_T_143, 23'h000000, _iota_sums_T_95, 23'h000000, scalar_wb_rdata, 7'h00, _iota_sums_T_383, 7'h00, _iota_sums_T_335, 7'h00, _iota_sums_T_287, 7'h00, _iota_sums_T_239, 7'h00, _iota_sums_T_191, 7'h00, _iota_sums_T_143, 7'h00, _iota_sums_T_95, 7'h00, scalar_wb_rdata, _iota_out_T};
	wire opmvv = io_pipe_0_bits_funct3 == 3'h2;
	wire opfvv = io_pipe_0_bits_funct3 == 3'h1;
	wire wxunary0 = opmvv & ~io_pipe_0_bits_funct6[2];
	wire _GEN_75 = io_pipe_0_valid & io_pipe_0_bits_tail;
	wire munary0 = opmvv & io_pipe_0_bits_funct6[2];
	wire [63:0] _GEN_76 = (io_pipe_0_bits_rvs2_data[63:0] & eew_mask) | ({64 {_GEN_0[io_pipe_0_bits_rvs2_eew] & (opmvv | opmvx)}} & ~eew_mask);
	always @(posedge clock) begin
		if (reset)
			scalar_wb_busy <= 1'h0;
		else
			scalar_wb_busy <= ~(io_scalar_write_ready & scalar_wb_busy) & (_GEN_75 ? wxunary0 | opfvv : scalar_wb_busy);
		if (io_pipe_0_valid) begin
			if (munary0)
				scalar_wb_data <= {55'h00000000000000, scalar_wb_rdata + {4'h0, {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[io_pipe_0_bits_rvd_eew * 16] & _GEN[io_pipe_0_bits_vd_eew * 16]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 1] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 1]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 2] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 2]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 3] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 3]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 4] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 4]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 5] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 5]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 6] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 6]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 7] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 7]}}}} + {1'h0, {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 8] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 8]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 9] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 9]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 10] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 10]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 11] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 11]}}} + {1'h0, {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 12] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 12]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 13] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 13]}} + {1'h0, {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 14] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 14]} + {1'h0, _GEN_72[(io_pipe_0_bits_rvd_eew * 16) + 15] & _GEN[(io_pipe_0_bits_vd_eew * 16) + 15]}}}}}};
			else if (opfvv)
				scalar_wb_data <= _GEN_76;
			else if (wxunary0) begin
				if (io_pipe_0_bits_rs1 == 5'h10)
					scalar_wb_data <= {55'h00000000000000, scalar_wb_rdata + {1'h0, popc}};
				else if (io_pipe_0_bits_rs1 == 5'h11) begin
					if (first_here)
						scalar_wb_data <= {56'h00000000000000, _scalar_wb_data_T_3};
					else if (~found_first | io_pipe_0_bits_head)
						scalar_wb_data <= 64'hffffffffffffffff;
					else if (io_pipe_0_bits_head)
						scalar_wb_data <= 64'h0000000000000000;
				end
				else
					scalar_wb_data <= _GEN_76;
			end
			else if (io_pipe_0_bits_head)
				scalar_wb_data <= 64'h0000000000000000;
			scalar_wb_rd <= io_pipe_0_bits_rd;
			scalar_wb_size <= io_pipe_0_bits_rvs2_eew;
			found_first <= first_here | (~io_pipe_0_bits_head & found_first);
			write_vector_pipe_b <= _write_data_T | munary0;
			write_mask_pipe_b <= ({64'h0000000000000000, (_write_data_T ? {{8 {_write_mask_T_12[7]}}, {8 {_write_mask_T_12[6]}}, {8 {_write_mask_T_12[5]}}, {8 {_write_mask_T_12[4]}}, {8 {_write_mask_T_12[3]}}, {8 {_write_mask_T_12[2]}}, {8 {_write_mask_T_12[1]}}, {8 {_write_mask_T_12[0]}}} : 64'h0000000000000000)} | (munary0 & io_pipe_0_bits_rs1[4] ? {{8 {io_pipe_0_bits_wmask[15]}}, {8 {io_pipe_0_bits_wmask[14]}}, {8 {io_pipe_0_bits_wmask[13]}}, {8 {io_pipe_0_bits_wmask[12]}}, {8 {io_pipe_0_bits_wmask[11]}}, {8 {io_pipe_0_bits_wmask[10]}}, {8 {io_pipe_0_bits_wmask[9]}}, {8 {io_pipe_0_bits_wmask[8]}}, {8 {io_pipe_0_bits_wmask[7]}}, {8 {io_pipe_0_bits_wmask[6]}}, {8 {io_pipe_0_bits_wmask[5]}}, {8 {io_pipe_0_bits_wmask[4]}}, {8 {io_pipe_0_bits_wmask[3]}}, {8 {io_pipe_0_bits_wmask[2]}}, {8 {io_pipe_0_bits_wmask[1]}}, {8 {io_pipe_0_bits_wmask[0]}}} : 128'h00000000000000000000000000000000)) | (munary0 & ~io_pipe_0_bits_rs1[4] ? io_pipe_0_bits_full_tail_mask & io_pipe_0_bits_rvm_data : 128'h00000000000000000000000000000000);
			write_data_pipe_b <= ({64'h0000000000000000, (_write_data_T ? io_pipe_0_bits_rvs1_data[63:0] : 64'h0000000000000000)} | (munary0 & io_pipe_0_bits_rs1[4] ? _GEN_74[io_pipe_0_bits_vd_eew * 128+:128] : 128'h00000000000000000000000000000000)) | (munary0 & ~io_pipe_0_bits_rs1[4] ? (~((io_pipe_0_bits_rs1 == 5'h01) | _set_first_T_1) | (found_first & ~io_pipe_0_bits_head) ? 128'h00000000000000000000000000000000 : ~({128 {|elems}} & (elems | _GEN_73))) | _set_T_1 : 128'h00000000000000000000000000000000);
		end
		if (_GEN_75)
			scalar_wb_fp <= opfvv;
	end
	assign io_stall = scalar_wb_busy | (io_pipe_0_valid & io_pipe_0_bits_tail);
	assign io_scalar_write_valid = scalar_wb_busy;
	assign io_scalar_write_bits_data = scalar_wb_data;
	assign io_scalar_write_bits_fp = scalar_wb_fp;
	assign io_scalar_write_bits_size = scalar_wb_size;
	assign io_scalar_write_bits_rd = scalar_wb_rd;
	assign io_write_valid = io_pipe_1_valid & write_vector_pipe_b;
	assign io_write_bits_eg = io_pipe_1_bits_wvd_eg;
	assign io_write_bits_data = write_data_pipe_b;
	assign io_write_bits_mask = write_mask_pipe_b;
endmodule
module MulDiv (
	clock,
	reset,
	io_req_ready,
	io_req_valid,
	io_req_bits_fn,
	io_req_bits_in1,
	io_req_bits_in2,
	io_resp_ready,
	io_resp_valid,
	io_resp_bits_data
);
	input clock;
	input reset;
	output wire io_req_ready;
	input io_req_valid;
	input [4:0] io_req_bits_fn;
	input [63:0] io_req_bits_in1;
	input [63:0] io_req_bits_in2;
	input io_resp_ready;
	output wire io_resp_valid;
	output wire [63:0] io_resp_bits_data;
	reg [2:0] state;
	reg [6:0] count;
	reg neg_out;
	reg isHi;
	reg resHi;
	reg [64:0] divisor;
	reg [129:0] remainder;
	wire [63:0] result = (resHi ? remainder[128:65] : remainder[63:0]);
	wire io_resp_valid_0 = (state == 3'h6) | &state;
	wire io_req_ready_0 = state == 3'h0;
	wire [1:0] _decoded_andMatrixOutputs_T = {~io_req_bits_fn[0], io_req_bits_fn[2]};
	wire [1:0] _decoded_andMatrixOutputs_T_1 = {io_req_bits_fn[1], io_req_bits_fn[2]};
	wire lhs_sign = &_decoded_andMatrixOutputs_T & io_req_bits_in1[63];
	wire rhs_sign = &_decoded_andMatrixOutputs_T & io_req_bits_in2[63];
	wire [64:0] _subtractor_T_1 = remainder[128:64] - divisor;
	wire _GEN = state == 3'h1;
	wire _GEN_0 = state == 3'h5;
	wire _GEN_1 = state == 3'h3;
	wire _GEN_2 = _GEN_1 & (count == 7'h40);
	wire _GEN_3 = io_req_ready_0 & io_req_valid;
	always @(posedge clock) begin
		if (reset)
			state <= 3'h0;
		else if (_GEN_3)
			state <= {1'h0, ~(lhs_sign | rhs_sign), 1'h1};
		else if (io_resp_ready & io_resp_valid_0)
			state <= 3'h0;
		else if (_GEN_2)
			state <= {1'h1, ~neg_out, 1'h1};
		else if (_GEN_0)
			state <= 3'h7;
		else if (_GEN)
			state <= 3'h3;
		if (_GEN_3) begin
			count <= 7'h00;
			isHi <= &_decoded_andMatrixOutputs_T_1;
			divisor <= {rhs_sign, io_req_bits_in2};
			remainder <= {66'h00000000000000000, io_req_bits_in1};
		end
		else begin
			if (_GEN_1) begin
				count <= count + 7'h01;
				remainder <= {1'h0, (_subtractor_T_1[64] ? remainder[127:64] : _subtractor_T_1[63:0]), remainder[63:0], ~_subtractor_T_1[64]};
			end
			else if (_GEN_0 | (_GEN & remainder[63]))
				remainder <= {66'h00000000000000000, 64'h0000000000000000 - result};
			if (_GEN & divisor[63])
				divisor <= _subtractor_T_1;
		end
		neg_out <= (_GEN_3 ? (&_decoded_andMatrixOutputs_T_1 ? lhs_sign : lhs_sign != rhs_sign) : ~(((_GEN_1 & (count == 7'h00)) & ~_subtractor_T_1[64]) & ~isHi) & neg_out);
		resHi <= ~_GEN_3 & (_GEN_2 ? isHi : ~_GEN_0 & resHi);
	end
	assign io_req_ready = io_req_ready_0;
	assign io_resp_valid = io_resp_valid_0;
	assign io_resp_bits_data = result;
endmodule
module OldestRRArbiter (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_eg,
	io_in_0_bits_oldest,
	io_out_ready,
	io_out_valid,
	io_out_bits_eg
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	input io_in_0_bits_oldest;
	input io_out_ready;
	output wire io_out_valid;
	output wire [5:0] io_out_bits_eg;
	wire _arb_io_in_0_ready;
	wire _arb_io_out_valid;
	wire [5:0] _arb_io_out_bits_eg;
	wire oldest_oh_0 = io_in_0_valid & io_in_0_bits_oldest;
	RRArbiter_1 arb(
		.io_in_0_ready(_arb_io_in_0_ready),
		.io_in_0_valid(io_in_0_valid),
		.io_in_0_bits_eg(io_in_0_bits_eg),
		.io_out_ready(io_out_ready),
		.io_out_valid(_arb_io_out_valid),
		.io_out_bits_eg(_arb_io_out_bits_eg)
	);
	assign io_in_0_ready = (oldest_oh_0 ? oldest_oh_0 & io_out_ready : _arb_io_in_0_ready);
	assign io_out_valid = oldest_oh_0 | _arb_io_out_valid;
	assign io_out_bits_eg = (oldest_oh_0 ? io_in_0_bits_eg : _arb_io_out_bits_eg);
endmodule
module OldestRRArbiter_14 (
	clock,
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_eg,
	io_in_0_bits_oldest,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_eg,
	io_in_1_bits_oldest,
	io_in_2_ready,
	io_in_2_valid,
	io_in_2_bits_eg,
	io_in_2_bits_oldest,
	io_in_3_ready,
	io_in_3_valid,
	io_in_3_bits_eg,
	io_out_ready,
	io_out_bits_eg
);
	input clock;
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	input io_in_0_bits_oldest;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [5:0] io_in_1_bits_eg;
	input io_in_1_bits_oldest;
	output wire io_in_2_ready;
	input io_in_2_valid;
	input [5:0] io_in_2_bits_eg;
	input io_in_2_bits_oldest;
	output wire io_in_3_ready;
	input io_in_3_valid;
	input [5:0] io_in_3_bits_eg;
	input io_out_ready;
	output wire [5:0] io_out_bits_eg;
	wire _arb_io_in_0_ready;
	wire _arb_io_in_1_ready;
	wire _arb_io_in_2_ready;
	wire _arb_io_in_3_ready;
	wire [5:0] _arb_io_out_bits_eg;
	wire oldest_oh_0 = io_in_0_valid & io_in_0_bits_oldest;
	wire oldest_oh_1 = io_in_1_valid & io_in_1_bits_oldest;
	wire oldest_oh_2 = io_in_2_valid & io_in_2_bits_oldest;
	wire _GEN = (oldest_oh_0 | oldest_oh_1) | oldest_oh_2;
	RRArbiter_15 arb(
		.clock(clock),
		.io_in_0_ready(_arb_io_in_0_ready),
		.io_in_0_valid(io_in_0_valid),
		.io_in_0_bits_eg(io_in_0_bits_eg),
		.io_in_1_ready(_arb_io_in_1_ready),
		.io_in_1_valid(io_in_1_valid),
		.io_in_1_bits_eg(io_in_1_bits_eg),
		.io_in_2_ready(_arb_io_in_2_ready),
		.io_in_2_valid(io_in_2_valid),
		.io_in_2_bits_eg(io_in_2_bits_eg),
		.io_in_3_ready(_arb_io_in_3_ready),
		.io_in_3_valid(io_in_3_valid),
		.io_in_3_bits_eg(io_in_3_bits_eg),
		.io_out_ready(io_out_ready),
		.io_out_bits_eg(_arb_io_out_bits_eg)
	);
	assign io_in_0_ready = (_GEN ? oldest_oh_0 & io_out_ready : _arb_io_in_0_ready);
	assign io_in_1_ready = (_GEN ? oldest_oh_1 & io_out_ready : _arb_io_in_1_ready);
	assign io_in_2_ready = (_GEN ? oldest_oh_2 & io_out_ready : _arb_io_in_2_ready);
	assign io_in_3_ready = ~_GEN & _arb_io_in_3_ready;
	assign io_out_bits_eg = (_GEN ? ((oldest_oh_0 ? io_in_0_bits_eg : 6'h00) | (oldest_oh_1 ? io_in_1_bits_eg : 6'h00)) | (oldest_oh_2 ? io_in_2_bits_eg : 6'h00) : _arb_io_out_bits_eg);
endmodule
module PermuteUnit (
	clock,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_eidx,
	io_pipe_0_bits_vl,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_wvd_eg,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_head,
	io_pipe_0_bits_tail,
	io_pipe_0_bits_wmask,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data
);
	input clock;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [7:0] io_pipe_0_bits_eidx;
	input [8:0] io_pipe_0_bits_vl;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [5:0] io_pipe_0_bits_wvd_eg;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input io_pipe_0_bits_head;
	input io_pipe_0_bits_tail;
	input [15:0] io_pipe_0_bits_wmask;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	reg [4:0] wvd_reg;
	reg [63:0] result_reg;
	wire _slide1_T = io_pipe_0_bits_funct3 == 3'h0;
	wire _slide1_T_1 = io_pipe_0_bits_funct3 == 3'h3;
	wire _slide1_T_2 = io_pipe_0_bits_funct3 == 3'h4;
	wire [6:0] _mvnrr_WIRE = {1'h0, io_pipe_0_bits_funct6};
	wire [6:0] _compress_T_3 = ((io_pipe_0_bits_funct3 == 3'h2) | (io_pipe_0_bits_funct3 == 3'h6) ? _mvnrr_WIRE : 7'h40);
	wire compress = _compress_T_3 == 7'h17;
	wire rgather = (((_slide1_T | _slide1_T_1) | _slide1_T_2 ? _mvnrr_WIRE : 7'h40) == 7'h0c) | (_slide1_T & (((_slide1_T | _slide1_T_1) | _slide1_T_2 ? _mvnrr_WIRE : 7'h40) == 7'h0e));
	wire [3:0] elem_eidx = (rgather ? io_pipe_0_bits_rvs1_data[3:0] : io_pipe_0_bits_eidx[3:0]);
	wire [127:0] _GEN = {io_pipe_0_bits_rvs2_data[127:120], io_pipe_0_bits_rvs2_data[119:112], io_pipe_0_bits_rvs2_data[111:104], io_pipe_0_bits_rvs2_data[103:96], io_pipe_0_bits_rvs2_data[95:88], io_pipe_0_bits_rvs2_data[87:80], io_pipe_0_bits_rvs2_data[79:72], io_pipe_0_bits_rvs2_data[71:64], io_pipe_0_bits_rvs2_data[63:56], io_pipe_0_bits_rvs2_data[55:48], io_pipe_0_bits_rvs2_data[47:40], io_pipe_0_bits_rvs2_data[39:32], io_pipe_0_bits_rvs2_data[31:24], io_pipe_0_bits_rvs2_data[23:16], io_pipe_0_bits_rvs2_data[15:8], io_pipe_0_bits_rvs2_data[7:0]};
	wire [127:0] _GEN_0 = {io_pipe_0_bits_rvs2_data[127:112], io_pipe_0_bits_rvs2_data[111:96], io_pipe_0_bits_rvs2_data[95:80], io_pipe_0_bits_rvs2_data[79:64], io_pipe_0_bits_rvs2_data[63:48], io_pipe_0_bits_rvs2_data[47:32], io_pipe_0_bits_rvs2_data[31:16], io_pipe_0_bits_rvs2_data[15:0]};
	wire [127:0] _GEN_1 = {io_pipe_0_bits_rvs2_data[127:96], io_pipe_0_bits_rvs2_data[95:64], io_pipe_0_bits_rvs2_data[63:32], io_pipe_0_bits_rvs2_data[31:0]};
	wire [255:0] _GEN_2 = {(elem_eidx[0] ? io_pipe_0_bits_rvs2_data[127:64] : io_pipe_0_bits_rvs2_data[63:0]), 32'h00000000, _GEN_1[elem_eidx[1:0] * 32+:32], 48'h000000000000, _GEN_0[elem_eidx[2:0] * 16+:16], 56'h00000000000000, _GEN[elem_eidx * 8+:8]};
	wire [63:0] splat_v = ((compress | io_pipe_0_bits_head) | _slide1_T ? _GEN_2[io_pipe_0_bits_rvs2_eew * 64+:64] : result_reg);
	wire [127:0] _compress_bit_T_1 = io_pipe_0_bits_rvs1_data >> io_pipe_0_bits_eidx[6:0];
	wire [8:0] _compress_eidx_T = (io_pipe_0_bits_head ? 9'h000 : result_reg[8:0]);
	wire [3:0] shifted_mask_eidx = (compress ? _compress_eidx_T[3:0] : io_pipe_0_bits_vl[3:0] - 4'h1);
	wire [63:0] _GEN_3 = {{8 {shifted_mask_eidx[0]}}, {8 {~shifted_mask_eidx[0]}}, {4 {&shifted_mask_eidx[1:0]}}, {4 {shifted_mask_eidx[1:0] == 2'h2}}, {4 {shifted_mask_eidx[1:0] == 2'h1}}, {4 {shifted_mask_eidx[1:0] == 2'h0}}, {2 {&shifted_mask_eidx[2:0]}}, {2 {shifted_mask_eidx[2:0] == 3'h6}}, {2 {shifted_mask_eidx[2:0] == 3'h5}}, {2 {shifted_mask_eidx[2:0] == 3'h4}}, {2 {shifted_mask_eidx[2:0] == 3'h3}}, {2 {shifted_mask_eidx[2:0] == 3'h2}}, {2 {shifted_mask_eidx[2:0] == 3'h1}}, {2 {shifted_mask_eidx[2:0] == 3'h0}}, 16'h0001 << shifted_mask_eidx};
	wire [15:0] _use_rvs1_mask_T = ((_slide1_T | _slide1_T_1) | _slide1_T_2 ? 16'h0000 : (io_pipe_0_bits_funct6[0] ? (io_pipe_0_bits_tail ? _GEN_3[io_pipe_0_bits_rvs2_eew * 16+:16] : 16'h0000) : {8'h00, (io_pipe_0_bits_head ? {4'h0, {2'h0, {1'h0, io_pipe_0_bits_rvs2_eew == 2'h0} | {2 {io_pipe_0_bits_rvs2_eew == 2'h1}}} | {4 {io_pipe_0_bits_rvs2_eew == 2'h2}}} | {8 {&io_pipe_0_bits_rvs2_eew}} : 8'h00)}));
	wire [127:0] use_rvs1_mask = {{8 {_use_rvs1_mask_T[15]}}, {8 {_use_rvs1_mask_T[14]}}, {8 {_use_rvs1_mask_T[13]}}, {8 {_use_rvs1_mask_T[12]}}, {8 {_use_rvs1_mask_T[11]}}, {8 {_use_rvs1_mask_T[10]}}, {8 {_use_rvs1_mask_T[9]}}, {8 {_use_rvs1_mask_T[8]}}, {8 {_use_rvs1_mask_T[7]}}, {8 {_use_rvs1_mask_T[6]}}, {8 {_use_rvs1_mask_T[5]}}, {8 {_use_rvs1_mask_T[4]}}, {8 {_use_rvs1_mask_T[3]}}, {8 {_use_rvs1_mask_T[2]}}, {8 {_use_rvs1_mask_T[1]}}, {8 {_use_rvs1_mask_T[0]}}};
	wire [15:0] wmask = (_slide1_T & (((_slide1_T | _slide1_T_1) | _slide1_T_2 ? _mvnrr_WIRE : 7'h40) == 7'h27) ? 16'hffff : (compress ? (_compress_bit_T_1[0] ? _GEN_3[io_pipe_0_bits_rvs2_eew * 16+:16] : 16'h0000) : io_pipe_0_bits_wmask));
	wire [8:0] io_write_bits_eg_off = _compress_eidx_T >> (3'h4 - {1'h0, io_pipe_0_bits_rvs2_eew});
	wire _GEN_4 = io_pipe_0_valid & io_pipe_0_bits_head;
	always @(posedge clock) begin
		if (_GEN_4)
			wvd_reg <= io_pipe_0_bits_wvd_eg[5:1];
		if (io_pipe_0_valid & compress)
			result_reg <= {55'h00000000000000, _compress_eidx_T + {8'h00, _compress_bit_T_1[0]}};
		else if (_GEN_4 & rgather)
			result_reg <= _GEN_2[io_pipe_0_bits_rvs2_eew * 64+:64];
	end
	assign io_write_valid = io_pipe_0_valid & ((_compress_T_3 != 7'h17) | _compress_bit_T_1[0]);
	assign io_write_bits_eg = (compress ? {(io_pipe_0_bits_head ? io_pipe_0_bits_wvd_eg[5:1] : wvd_reg), 1'h0} + io_write_bits_eg_off[5:0] : io_pipe_0_bits_wvd_eg);
	assign io_write_bits_data = (rgather | compress ? (((io_pipe_0_bits_rvs2_eew == 2'h0 ? {2 {{2 {{2 {{2 {splat_v[7:0]}}}}}}}} : 128'h00000000000000000000000000000000) | (io_pipe_0_bits_rvs2_eew == 2'h1 ? {2 {{2 {{2 {splat_v[15:0]}}}}}} : 128'h00000000000000000000000000000000)) | (io_pipe_0_bits_rvs2_eew == 2'h2 ? {2 {{2 {splat_v[31:0]}}}} : 128'h00000000000000000000000000000000)) | (&io_pipe_0_bits_rvs2_eew ? {2 {splat_v}} : 128'h00000000000000000000000000000000) : (io_pipe_0_bits_rvs2_data & ~use_rvs1_mask) | (io_pipe_0_bits_rvs1_data & use_rvs1_mask));
	assign io_write_bits_mask = {{8 {wmask[15]}}, {8 {wmask[14]}}, {8 {wmask[13]}}, {8 {wmask[12]}}, {8 {wmask[11]}}, {8 {wmask[10]}}, {8 {wmask[9]}}, {8 {wmask[8]}}, {8 {wmask[7]}}, {8 {wmask[6]}}, {8 {wmask[5]}}, {8 {wmask[4]}}, {8 {wmask[3]}}, {8 {wmask[2]}}, {8 {wmask[1]}}, {8 {wmask[0]}}};
endmodule
module PipeScheduler (
	clock,
	reset,
	io_reqs_0_request,
	io_reqs_0_available,
	io_reqs_0_fire,
	io_reqs_0_depth
);
	input clock;
	input reset;
	input io_reqs_0_request;
	output wire io_reqs_0_available;
	input io_reqs_0_fire;
	input [2:0] io_reqs_0_depth;
	reg [6:0] tracker;
	wire [7:0] allocs = (io_reqs_0_fire & io_reqs_0_request ? 8'h01 << io_reqs_0_depth : 8'h00);
	always @(posedge clock)
		if (reset)
			tracker <= 7'h00;
		else if (|{tracker, allocs})
			tracker <= {1'h0, tracker[6:1]} | allocs[7:1];
	assign io_reqs_0_available = ~(((((((tracker[6] & io_reqs_0_request) & (io_reqs_0_depth == 3'h6)) | ((tracker[5] & io_reqs_0_request) & (io_reqs_0_depth == 3'h5))) | ((tracker[4] & io_reqs_0_request) & (io_reqs_0_depth == 3'h4))) | ((tracker[3] & io_reqs_0_request) & (io_reqs_0_depth == 3'h3))) | ((tracker[2] & io_reqs_0_request) & (io_reqs_0_depth == 3'h2))) | ((tracker[1] & io_reqs_0_request) & (io_reqs_0_depth == 3'h1))) & ~((tracker[0] & io_reqs_0_request) & (io_reqs_0_depth == 3'h0));
endmodule
module PipeScheduler_1 (
	clock,
	reset,
	io_reqs_0_request,
	io_reqs_0_available,
	io_reqs_0_fire,
	io_reqs_0_depth,
	io_reqs_1_request,
	io_reqs_1_available,
	io_reqs_1_fire,
	io_reqs_1_depth
);
	input clock;
	input reset;
	input io_reqs_0_request;
	output wire io_reqs_0_available;
	input io_reqs_0_fire;
	input [2:0] io_reqs_0_depth;
	input io_reqs_1_request;
	output wire io_reqs_1_available;
	input io_reqs_1_fire;
	input [2:0] io_reqs_1_depth;
	reg [6:0] tracker;
	wire active = io_reqs_0_request & (io_reqs_0_depth == 3'h0);
	wire active_2 = io_reqs_0_request & (io_reqs_0_depth == 3'h1);
	wire active_4 = io_reqs_0_request & (io_reqs_0_depth == 3'h2);
	wire active_6 = io_reqs_0_request & (io_reqs_0_depth == 3'h3);
	wire active_8 = io_reqs_0_request & (io_reqs_0_depth == 3'h4);
	wire active_10 = io_reqs_0_request & (io_reqs_0_depth == 3'h5);
	wire active_12 = io_reqs_0_request & (io_reqs_0_depth == 3'h6);
	wire [7:0] allocs = (io_reqs_0_fire & io_reqs_0_request ? 8'h01 << io_reqs_0_depth : 8'h00) | (io_reqs_1_fire & io_reqs_1_request ? 8'h01 << io_reqs_1_depth : 8'h00);
	always @(posedge clock)
		if (reset)
			tracker <= 7'h00;
		else if (|{tracker, allocs})
			tracker <= {1'h0, tracker[6:1]} | allocs[7:1];
	assign io_reqs_0_available = ~((((((tracker[6] & active_12) | (tracker[5] & active_10)) | (tracker[4] & active_8)) | (tracker[3] & active_6)) | (tracker[2] & active_4)) | (tracker[1] & active_2)) & ~(tracker[0] & active);
	assign io_reqs_1_available = ~((((((((tracker[6] | active_12) & io_reqs_1_request) & (io_reqs_1_depth == 3'h6)) | (((tracker[5] | active_10) & io_reqs_1_request) & (io_reqs_1_depth == 3'h5))) | (((tracker[4] | active_8) & io_reqs_1_request) & (io_reqs_1_depth == 3'h4))) | (((tracker[3] | active_6) & io_reqs_1_request) & (io_reqs_1_depth == 3'h3))) | (((tracker[2] | active_4) & io_reqs_1_request) & (io_reqs_1_depth == 3'h2))) | (((tracker[1] | active_2) & io_reqs_1_request) & (io_reqs_1_depth == 3'h1))) & ~(((tracker[0] | active) & io_reqs_1_request) & (io_reqs_1_depth == 3'h0));
endmodule
module Queue2_GatherIndex (
	clock,
	reset,
	io_enq_ready,
	io_enq_valid,
	io_enq_bits_eidx,
	io_enq_bits_eg,
	io_deq_ready,
	io_deq_valid,
	io_deq_bits_eidx,
	io_deq_bits_eg
);
	input clock;
	input reset;
	output wire io_enq_ready;
	input io_enq_valid;
	input [63:0] io_enq_bits_eidx;
	input [5:0] io_enq_bits_eg;
	input io_deq_ready;
	output wire io_deq_valid;
	output wire [63:0] io_deq_bits_eidx;
	output wire [5:0] io_deq_bits_eg;
	wire [69:0] _ram_ext_R0_data;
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
	ram_2x70 ram_ext(
		.R0_addr(wrap_1),
		.R0_en(1'h1),
		.R0_clk(clock),
		.R0_data(_ram_ext_R0_data),
		.W0_addr(wrap),
		.W0_en(do_enq),
		.W0_clk(clock),
		.W0_data({io_enq_bits_eg, io_enq_bits_eidx})
	);
	assign io_enq_ready = ~full;
	assign io_deq_valid = ~empty;
	assign io_deq_bits_eidx = _ram_ext_R0_data[63:0];
	assign io_deq_bits_eg = _ram_ext_R0_data[69:64];
endmodule
module RRArbiter_1 (
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_eg,
	io_out_ready,
	io_out_valid,
	io_out_bits_eg
);
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	input io_out_ready;
	output wire io_out_valid;
	output wire [5:0] io_out_bits_eg;
	assign io_in_0_ready = io_out_ready;
	assign io_out_valid = io_in_0_valid;
	assign io_out_bits_eg = io_in_0_bits_eg;
endmodule
module RRArbiter_15 (
	clock,
	io_in_0_ready,
	io_in_0_valid,
	io_in_0_bits_eg,
	io_in_1_ready,
	io_in_1_valid,
	io_in_1_bits_eg,
	io_in_2_ready,
	io_in_2_valid,
	io_in_2_bits_eg,
	io_in_3_ready,
	io_in_3_valid,
	io_in_3_bits_eg,
	io_out_ready,
	io_out_bits_eg
);
	input clock;
	output wire io_in_0_ready;
	input io_in_0_valid;
	input [5:0] io_in_0_bits_eg;
	output wire io_in_1_ready;
	input io_in_1_valid;
	input [5:0] io_in_1_bits_eg;
	output wire io_in_2_ready;
	input io_in_2_valid;
	input [5:0] io_in_2_bits_eg;
	output wire io_in_3_ready;
	input io_in_3_valid;
	input [5:0] io_in_3_bits_eg;
	input io_out_ready;
	output wire [5:0] io_out_bits_eg;
	wire [1:0] io_chosen_choice;
	wire [23:0] _GEN = {io_in_3_bits_eg, io_in_2_bits_eg, io_in_1_bits_eg, io_in_0_bits_eg};
	reg [1:0] ctrl_validMask_grantMask_lastGrant;
	wire ctrl_validMask_grantMask_1 = ctrl_validMask_grantMask_lastGrant == 2'h0;
	wire ctrl_validMask_grantMask_3 = ctrl_validMask_grantMask_lastGrant != 2'h3;
	wire ctrl_validMask_1 = io_in_1_valid & ctrl_validMask_grantMask_1;
	wire ctrl_validMask_2 = io_in_2_valid & ~ctrl_validMask_grantMask_lastGrant[1];
	wire ctrl_validMask_3 = io_in_3_valid & ctrl_validMask_grantMask_3;
	wire _ctrl_T_1 = ctrl_validMask_1 | ctrl_validMask_2;
	wire _ctrl_T_2 = _ctrl_T_1 | ctrl_validMask_3;
	wire _ctrl_T_3 = _ctrl_T_2 | io_in_0_valid;
	wire _ctrl_T_4 = _ctrl_T_3 | io_in_1_valid;
	assign io_chosen_choice = (ctrl_validMask_1 ? 2'h1 : (ctrl_validMask_2 ? 2'h2 : (ctrl_validMask_3 ? 2'h3 : (io_in_0_valid ? 2'h0 : (io_in_1_valid ? 2'h1 : {1'h1, ~io_in_2_valid})))));
	wire [3:0] _GEN_0 = {io_in_3_valid, io_in_2_valid, io_in_1_valid, io_in_0_valid};
	always @(posedge clock)
		if (io_out_ready & _GEN_0[io_chosen_choice])
			ctrl_validMask_grantMask_lastGrant <= io_chosen_choice;
	assign io_in_0_ready = ~_ctrl_T_2 & io_out_ready;
	assign io_in_1_ready = (ctrl_validMask_grantMask_1 | ~_ctrl_T_3) & io_out_ready;
	assign io_in_2_ready = ((~ctrl_validMask_1 & ~ctrl_validMask_grantMask_lastGrant[1]) | ~_ctrl_T_4) & io_out_ready;
	assign io_in_3_ready = ((~_ctrl_T_1 & ctrl_validMask_grantMask_3) | ~(_ctrl_T_4 | io_in_2_valid)) & io_out_ready;
	assign io_out_bits_eg = _GEN[io_chosen_choice * 6+:6];
endmodule
module RecFNToINDynamic_e11_s53 (
	io_in,
	io_outW,
	io_roundingMode,
	io_signedOut,
	io_out,
	io_intExceptionFlags
);
	input [64:0] io_in;
	input [2:0] io_outW;
	input [2:0] io_roundingMode;
	input io_signedOut;
	output wire [63:0] io_out;
	output wire [2:0] io_intExceptionFlags;
	wire rawIn_isNaN = &io_in[63:62] & io_in[61];
	wire magJustBelowOne = ~io_in[63] & (&io_in[62:52]);
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire [115:0] shiftedSig = {63'h0000000000000000, io_in[63], io_in[51:0]} << (io_in[63] ? {1'h0, {1'h0, (io_outW[0] ? io_in[55:52] : 4'h0)} | (io_outW[1] ? io_in[56:52] : 5'h00)} | (io_outW[2] ? io_in[57:52] : 6'h00) : 6'h00);
	wire [1:0] _roundIncr_near_even_T_6 = {shiftedSig[51], |shiftedSig[50:0]};
	wire common_inexact = (io_in[63] ? |_roundIncr_near_even_T_6 : |io_in[63:61]);
	wire roundIncr = ((((io_roundingMode == 3'h0) & ((io_in[63] & (&shiftedSig[52:51] | &_roundIncr_near_even_T_6)) | (magJustBelowOne & |_roundIncr_near_even_T_6))) | ((io_roundingMode == 3'h4) & ((io_in[63] & shiftedSig[51]) | magJustBelowOne))) | ((((io_roundingMode == 3'h2) | roundingMode_odd) & io_in[64]) & common_inexact)) | (((io_roundingMode == 3'h3) & ~io_in[64]) & common_inexact);
	wire [63:0] complUnroundedInt = (io_in[64] ? ((io_outW[0] ? ~shiftedSig[115:52] : 64'h0000000000000000) | (io_outW[1] ? ~shiftedSig[115:52] : 64'h0000000000000000)) | (io_outW[2] ? ~shiftedSig[115:52] : 64'h0000000000000000) : (|io_outW ? shiftedSig[115:52] : 64'h0000000000000000));
	wire [63:0] _roundedInt_T_3 = (roundIncr ^ io_in[64] ? complUnroundedInt + 64'h0000000000000001 : complUnroundedInt);
	wire magGeOne_atOverflowEdge = ((io_outW[0] & (io_in[62:52] == 11'h00f)) | (io_outW[1] & (io_in[62:52] == 11'h01f))) | (io_outW[2] & (io_in[62:52] == 11'h03f));
	wire roundCarryBut2 = (((io_outW[0] & (&shiftedSig[65:52])) | (io_outW[1] & (&shiftedSig[81:52]))) | (io_outW[2] & (&shiftedSig[113:52]))) & roundIncr;
	wire common_overflow = (io_in[63] ? (((io_outW[0] & |io_in[62:56]) | (io_outW[1] & |io_in[62:57])) | (io_outW[2] & |io_in[62:58])) | (io_signedOut ? (io_in[64] ? magGeOne_atOverflowEdge & (|({32'h00000000, {16'h0000, (io_outW[0] ? shiftedSig[66:52] : 15'h0000)} | (io_outW[1] ? shiftedSig[82:52] : 31'h00000000)} | (io_outW[2] ? shiftedSig[114:52] : 63'h0000000000000000)) | roundIncr) : magGeOne_atOverflowEdge | ((((io_outW[0] & (io_in[62:52] == 11'h00e)) | (io_outW[1] & (io_in[62:52] == 11'h01e))) | (io_outW[2] & (io_in[62:52] == 11'h03e))) & roundCarryBut2)) : io_in[64] | ((magGeOne_atOverflowEdge & (((io_outW[0] & shiftedSig[66]) | (io_outW[1] & shiftedSig[82])) | (io_outW[2] & shiftedSig[114]))) & roundCarryBut2)) : (~io_signedOut & io_in[64]) & roundIncr);
	wire invalidExc = rawIn_isNaN | (&io_in[63:62] & ~io_in[61]);
	wire excSign = ~rawIn_isNaN & io_in[64];
	wire [63:0] _excOut_T_9 = (io_signedOut == excSign ? {io_outW[2], 31'h00000000, io_outW[1], 15'h0000, io_outW[0], 15'h0000} : 64'h0000000000000000);
	assign io_out = (invalidExc | common_overflow ? {_excOut_T_9[63], _excOut_T_9[62:0] | (excSign ? 63'h0000000000000000 : {32'h00000000, {16'h0000, {15 {io_outW[0]}}} | {31 {io_outW[1]}}} | {63 {io_outW[2]}})} : {_roundedInt_T_3[63:1], _roundedInt_T_3[0] | (roundingMode_odd & common_inexact)});
	assign io_intExceptionFlags = {invalidExc, ~invalidExc & common_overflow, (~invalidExc & ~common_overflow) & common_inexact};
endmodule
module RecFNToINDynamic_e5_s11 (
	io_in,
	io_roundingMode,
	io_signedOut,
	io_out,
	io_intExceptionFlags
);
	input [16:0] io_in;
	input [2:0] io_roundingMode;
	input io_signedOut;
	output wire [15:0] io_out;
	output wire [2:0] io_intExceptionFlags;
	wire rawIn_isNaN = &io_in[15:14] & io_in[13];
	wire magJustBelowOne = ~io_in[15] & (&io_in[14:10]);
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire [25:0] shiftedSig = {15'h0000, io_in[15], io_in[9:0]} << (io_in[15] ? io_in[13:10] : 4'h0);
	wire [1:0] _roundIncr_near_even_T_6 = {shiftedSig[9], |shiftedSig[8:0]};
	wire common_inexact = (io_in[15] ? |_roundIncr_near_even_T_6 : |io_in[15:13]);
	wire roundIncr = ((((io_roundingMode == 3'h0) & ((io_in[15] & (&shiftedSig[10:9] | &_roundIncr_near_even_T_6)) | (magJustBelowOne & |_roundIncr_near_even_T_6))) | ((io_roundingMode == 3'h4) & ((io_in[15] & shiftedSig[9]) | magJustBelowOne))) | ((((io_roundingMode == 3'h2) | roundingMode_odd) & io_in[16]) & common_inexact)) | (((io_roundingMode == 3'h3) & ~io_in[16]) & common_inexact);
	wire [15:0] complUnroundedInt = {16 {io_in[16]}} ^ shiftedSig[25:10];
	wire [15:0] _roundedInt_T_3 = (roundIncr ^ io_in[16] ? complUnroundedInt + 16'h0001 : complUnroundedInt);
	wire magGeOne_atOverflowEdge = io_in[14:10] == 5'h0f;
	wire roundCarryBut2 = &shiftedSig[23:10] & roundIncr;
	wire common_overflow = (io_in[15] ? io_in[14] | (io_signedOut ? (io_in[16] ? magGeOne_atOverflowEdge & (|shiftedSig[24:10] | roundIncr) : magGeOne_atOverflowEdge | ((io_in[14:10] == 5'h0e) & roundCarryBut2)) : io_in[16] | ((magGeOne_atOverflowEdge & shiftedSig[24]) & roundCarryBut2)) : (~io_signedOut & io_in[16]) & roundIncr);
	wire invalidExc = rawIn_isNaN | (&io_in[15:14] & ~io_in[13]);
	wire excSign = ~rawIn_isNaN & io_in[16];
	assign io_out = (invalidExc | common_overflow ? {io_signedOut == excSign, {15 {~excSign}}} : {_roundedInt_T_3[15:1], _roundedInt_T_3[0] | (roundingMode_odd & common_inexact)});
	assign io_intExceptionFlags = {invalidExc, ~invalidExc & common_overflow, (~invalidExc & ~common_overflow) & common_inexact};
endmodule
module RecFNToINDynamic_e8_s24 (
	io_in,
	io_outW,
	io_roundingMode,
	io_signedOut,
	io_out,
	io_intExceptionFlags
);
	input [32:0] io_in;
	input [1:0] io_outW;
	input [2:0] io_roundingMode;
	input io_signedOut;
	output wire [31:0] io_out;
	output wire [2:0] io_intExceptionFlags;
	wire rawIn_isNaN = &io_in[31:30] & io_in[29];
	wire magJustBelowOne = ~io_in[31] & (&io_in[30:23]);
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire [54:0] shiftedSig = {31'h00000000, io_in[31], io_in[22:0]} << (io_in[31] ? {1'h0, (io_outW[0] ? io_in[26:23] : 4'h0)} | (io_outW[1] ? io_in[27:23] : 5'h00) : 5'h00);
	wire [1:0] _roundIncr_near_even_T_6 = {shiftedSig[22], |shiftedSig[21:0]};
	wire common_inexact = (io_in[31] ? |_roundIncr_near_even_T_6 : |io_in[31:29]);
	wire roundIncr = ((((io_roundingMode == 3'h0) & ((io_in[31] & (&shiftedSig[23:22] | &_roundIncr_near_even_T_6)) | (magJustBelowOne & |_roundIncr_near_even_T_6))) | ((io_roundingMode == 3'h4) & ((io_in[31] & shiftedSig[22]) | magJustBelowOne))) | ((((io_roundingMode == 3'h2) | roundingMode_odd) & io_in[32]) & common_inexact)) | (((io_roundingMode == 3'h3) & ~io_in[32]) & common_inexact);
	wire [31:0] complUnroundedInt = (io_in[32] ? (io_outW[0] ? ~shiftedSig[54:23] : 32'h00000000) | (io_outW[1] ? ~shiftedSig[54:23] : 32'h00000000) : (|io_outW ? shiftedSig[54:23] : 32'h00000000));
	wire [31:0] _roundedInt_T_3 = (roundIncr ^ io_in[32] ? complUnroundedInt + 32'h00000001 : complUnroundedInt);
	wire magGeOne_atOverflowEdge = (io_outW[0] & (io_in[30:23] == 8'h0f)) | (io_outW[1] & (io_in[30:23] == 8'h1f));
	wire roundCarryBut2 = ((io_outW[0] & (&shiftedSig[36:23])) | (io_outW[1] & (&shiftedSig[52:23]))) & roundIncr;
	wire common_overflow = (io_in[31] ? ((io_outW[0] & |io_in[30:27]) | (io_outW[1] & |io_in[30:28])) | (io_signedOut ? (io_in[32] ? magGeOne_atOverflowEdge & (|({16'h0000, (io_outW[0] ? shiftedSig[37:23] : 15'h0000)} | (io_outW[1] ? shiftedSig[53:23] : 31'h00000000)) | roundIncr) : magGeOne_atOverflowEdge | (((io_outW[0] & (io_in[30:23] == 8'h0e)) | (io_outW[1] & (io_in[30:23] == 8'h1e))) & roundCarryBut2)) : io_in[32] | ((magGeOne_atOverflowEdge & ((io_outW[0] & shiftedSig[37]) | (io_outW[1] & shiftedSig[53]))) & roundCarryBut2)) : (~io_signedOut & io_in[32]) & roundIncr);
	wire invalidExc = rawIn_isNaN | (&io_in[31:30] & ~io_in[29]);
	wire excSign = ~rawIn_isNaN & io_in[32];
	wire [31:0] _excOut_T_6 = (io_signedOut == excSign ? {io_outW[1], 15'h0000, io_outW[0], 15'h0000} : 32'h00000000);
	assign io_out = (invalidExc | common_overflow ? {_excOut_T_6[31], _excOut_T_6[30:0] | (excSign ? 31'h00000000 : {16'h0000, {15 {io_outW[0]}}} | {31 {io_outW[1]}})} : {_roundedInt_T_3[31:1], _roundedInt_T_3[0] | (roundingMode_odd & common_inexact)});
	assign io_intExceptionFlags = {invalidExc, ~invalidExc & common_overflow, (~invalidExc & ~common_overflow) & common_inexact};
endmodule
module RecFNToRecFN_384 (
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input [32:0] io_in;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire rawIn_isNaN = &io_in[31:30] & io_in[29];
	RoundAnyRawFNToRecFN_ie8_is24_oe5_os11 roundAnyRawFNToRecFN(
		.io_invalidExc(rawIn_isNaN & ~io_in[22]),
		.io_in_isNaN(rawIn_isNaN),
		.io_in_isInf(&io_in[31:30] & ~io_in[29]),
		.io_in_isZero(~(|io_in[31:29])),
		.io_in_sign(io_in[32]),
		.io_in_sExp({1'h0, io_in[31:23]}),
		.io_in_sig({1'h0, |io_in[31:29], io_in[22:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RecFNToRecFN_8064 (
	io_in,
	io_out,
	io_exceptionFlags
);
	input [16:0] io_in;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire rawIn_isNaN = &io_in[15:14] & io_in[13];
	RoundAnyRawFNToRecFN_ie5_is11_oe8_os24 roundAnyRawFNToRecFN(
		.io_invalidExc(rawIn_isNaN & ~io_in[9]),
		.io_in_isNaN(rawIn_isNaN),
		.io_in_isInf(&io_in[15:14] & ~io_in[13]),
		.io_in_isZero(~(|io_in[15:13])),
		.io_in_sign(io_in[16]),
		.io_in_sExp({1'h0, io_in[15:10]}),
		.io_in_sig({1'h0, |io_in[15:13], io_in[9:0]}),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RecFNToRecFN_8066 (
	io_in,
	io_out,
	io_exceptionFlags
);
	input [32:0] io_in;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire rawIn_isNaN = &io_in[31:30] & io_in[29];
	RoundAnyRawFNToRecFN_ie8_is24_oe11_os53 roundAnyRawFNToRecFN(
		.io_invalidExc(rawIn_isNaN & ~io_in[22]),
		.io_in_isNaN(rawIn_isNaN),
		.io_in_isInf(&io_in[31:30] & ~io_in[29]),
		.io_in_isZero(~(|io_in[31:29])),
		.io_in_sign(io_in[32]),
		.io_in_sExp({1'h0, io_in[31:23]}),
		.io_in_sig({1'h0, |io_in[31:29], io_in[22:0]}),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RecFNToRecFN_8073 (
	io_in,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input [64:0] io_in;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire rawIn_isNaN = &io_in[63:62] & io_in[61];
	RoundAnyRawFNToRecFN_ie11_is53_oe8_os24 roundAnyRawFNToRecFN(
		.io_invalidExc(rawIn_isNaN & ~io_in[51]),
		.io_in_isNaN(rawIn_isNaN),
		.io_in_isInf(&io_in[63:62] & ~io_in[61]),
		.io_in_isZero(~(|io_in[63:61])),
		.io_in_sign(io_in[64]),
		.io_in_sExp({1'h0, io_in[63:52]}),
		.io_in_sig({1'h0, |io_in[63:61], io_in[51:0]}),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RegisterAccess (
	clock,
	reset,
	io_vls_rvm_req_ready,
	io_vls_rvm_req_valid,
	io_vls_rvm_req_bits_eg,
	io_vls_rvm_req_bits_oldest,
	io_vls_rvm_resp,
	io_vss_rvd_req_ready,
	io_vss_rvd_req_valid,
	io_vss_rvd_req_bits_eg,
	io_vss_rvd_req_bits_oldest,
	io_vss_rvd_resp,
	io_vss_rvm_req_ready,
	io_vss_rvm_req_valid,
	io_vss_rvm_req_bits_eg,
	io_vss_rvm_req_bits_oldest,
	io_vss_rvm_resp,
	io_vxs_0_rvs1_req_ready,
	io_vxs_0_rvs1_req_valid,
	io_vxs_0_rvs1_req_bits_eg,
	io_vxs_0_rvs1_req_bits_oldest,
	io_vxs_0_rvs1_resp,
	io_vxs_0_rvs2_req_ready,
	io_vxs_0_rvs2_req_valid,
	io_vxs_0_rvs2_req_bits_eg,
	io_vxs_0_rvs2_req_bits_oldest,
	io_vxs_0_rvs2_resp,
	io_vxs_0_rvd_req_ready,
	io_vxs_0_rvd_req_valid,
	io_vxs_0_rvd_req_bits_eg,
	io_vxs_0_rvd_req_bits_oldest,
	io_vxs_0_rvd_resp,
	io_vxs_0_rvm_req_ready,
	io_vxs_0_rvm_req_valid,
	io_vxs_0_rvm_req_bits_eg,
	io_vxs_0_rvm_req_bits_oldest,
	io_vxs_0_rvm_resp,
	io_vxs_0_pipe_write_req_request,
	io_vxs_0_pipe_write_req_available,
	io_vxs_0_pipe_write_req_fire,
	io_vxs_0_pipe_write_req_bank_sel,
	io_vxs_0_pipe_write_req_pipe_depth,
	io_vxs_0_pipe_write_req_oldest,
	io_vps_rvs2_req_ready,
	io_vps_rvs2_req_valid,
	io_vps_rvs2_req_bits_eg,
	io_vps_rvs2_req_bits_oldest,
	io_vps_rvs2_resp,
	io_vps_rvm_req_ready,
	io_vps_rvm_req_valid,
	io_vps_rvm_req_bits_eg,
	io_vps_rvm_req_bits_oldest,
	io_vps_rvm_resp,
	io_frontend_rindex_req_ready,
	io_frontend_rindex_req_valid,
	io_frontend_rindex_req_bits_eg,
	io_frontend_rindex_resp,
	io_frontend_rmask_req_ready,
	io_frontend_rmask_req_valid,
	io_frontend_rmask_req_bits_eg,
	io_frontend_rmask_resp,
	io_pipe_writes_0_valid,
	io_pipe_writes_0_bits_eg,
	io_pipe_writes_0_bits_data,
	io_pipe_writes_0_bits_mask,
	io_iter_writes_0_ready,
	io_iter_writes_0_valid,
	io_iter_writes_0_bits_eg,
	io_iter_writes_0_bits_data,
	io_iter_writes_0_bits_mask,
	io_load_write_ready,
	io_load_write_valid,
	io_load_write_bits_eg,
	io_load_write_bits_data,
	io_load_write_bits_mask
);
	input clock;
	input reset;
	output wire io_vls_rvm_req_ready;
	input io_vls_rvm_req_valid;
	input [5:0] io_vls_rvm_req_bits_eg;
	input io_vls_rvm_req_bits_oldest;
	output wire [127:0] io_vls_rvm_resp;
	output wire io_vss_rvd_req_ready;
	input io_vss_rvd_req_valid;
	input [5:0] io_vss_rvd_req_bits_eg;
	input io_vss_rvd_req_bits_oldest;
	output wire [127:0] io_vss_rvd_resp;
	output wire io_vss_rvm_req_ready;
	input io_vss_rvm_req_valid;
	input [5:0] io_vss_rvm_req_bits_eg;
	input io_vss_rvm_req_bits_oldest;
	output wire [127:0] io_vss_rvm_resp;
	output wire io_vxs_0_rvs1_req_ready;
	input io_vxs_0_rvs1_req_valid;
	input [5:0] io_vxs_0_rvs1_req_bits_eg;
	input io_vxs_0_rvs1_req_bits_oldest;
	output wire [127:0] io_vxs_0_rvs1_resp;
	output wire io_vxs_0_rvs2_req_ready;
	input io_vxs_0_rvs2_req_valid;
	input [5:0] io_vxs_0_rvs2_req_bits_eg;
	input io_vxs_0_rvs2_req_bits_oldest;
	output wire [127:0] io_vxs_0_rvs2_resp;
	output wire io_vxs_0_rvd_req_ready;
	input io_vxs_0_rvd_req_valid;
	input [5:0] io_vxs_0_rvd_req_bits_eg;
	input io_vxs_0_rvd_req_bits_oldest;
	output wire [127:0] io_vxs_0_rvd_resp;
	output wire io_vxs_0_rvm_req_ready;
	input io_vxs_0_rvm_req_valid;
	input [5:0] io_vxs_0_rvm_req_bits_eg;
	input io_vxs_0_rvm_req_bits_oldest;
	output wire [127:0] io_vxs_0_rvm_resp;
	input io_vxs_0_pipe_write_req_request;
	output wire io_vxs_0_pipe_write_req_available;
	input io_vxs_0_pipe_write_req_fire;
	input [1:0] io_vxs_0_pipe_write_req_bank_sel;
	input [2:0] io_vxs_0_pipe_write_req_pipe_depth;
	input io_vxs_0_pipe_write_req_oldest;
	output wire io_vps_rvs2_req_ready;
	input io_vps_rvs2_req_valid;
	input [5:0] io_vps_rvs2_req_bits_eg;
	input io_vps_rvs2_req_bits_oldest;
	output wire [127:0] io_vps_rvs2_resp;
	output wire io_vps_rvm_req_ready;
	input io_vps_rvm_req_valid;
	input [5:0] io_vps_rvm_req_bits_eg;
	input io_vps_rvm_req_bits_oldest;
	output wire [127:0] io_vps_rvm_resp;
	output wire io_frontend_rindex_req_ready;
	input io_frontend_rindex_req_valid;
	input [5:0] io_frontend_rindex_req_bits_eg;
	output wire [127:0] io_frontend_rindex_resp;
	output wire io_frontend_rmask_req_ready;
	input io_frontend_rmask_req_valid;
	input [5:0] io_frontend_rmask_req_bits_eg;
	output wire [127:0] io_frontend_rmask_resp;
	input io_pipe_writes_0_valid;
	input [5:0] io_pipe_writes_0_bits_eg;
	input [127:0] io_pipe_writes_0_bits_data;
	input [127:0] io_pipe_writes_0_bits_mask;
	output wire io_iter_writes_0_ready;
	input io_iter_writes_0_valid;
	input [5:0] io_iter_writes_0_bits_eg;
	input [127:0] io_iter_writes_0_bits_data;
	input [127:0] io_iter_writes_0_bits_mask;
	output wire io_load_write_ready;
	input io_load_write_valid;
	input [5:0] io_load_write_bits_eg;
	input [127:0] io_load_write_bits_data;
	input [127:0] io_load_write_bits_mask;
	wire _vrf_io_read_5_0_req_ready;
	wire _vrf_io_read_3_0_req_ready;
	wire _vrf_io_read_2_0_req_ready;
	wire _vrf_io_read_1_0_req_ready;
	wire _vrf_io_read_0_0_req_ready;
	wire _vrf_io_mask_read_1_0_req_ready;
	wire _vrf_io_mask_read_1_1_req_ready;
	wire _vrf_io_mask_read_1_2_req_ready;
	wire _vrf_io_mask_read_0_0_req_ready;
	reg resetting;
	reg [5:0] reset_ctr;
	always @(posedge clock)
		if (reset) begin
			resetting <= 1'h1;
			reset_ctr <= 6'h00;
		end
		else begin
			resetting <= ~(resetting & (&reset_ctr)) & resetting;
			if (resetting)
				reset_ctr <= reset_ctr + 6'h01;
		end
	RegisterFile vrf(
		.clock(clock),
		.reset(reset),
		.io_read_5_0_req_ready(_vrf_io_read_5_0_req_ready),
		.io_read_5_0_req_valid(io_vss_rvd_req_valid),
		.io_read_5_0_req_bits_eg(io_vss_rvd_req_bits_eg),
		.io_read_5_0_req_bits_oldest(io_vss_rvd_req_bits_oldest),
		.io_read_5_0_resp(io_vss_rvd_resp),
		.io_read_4_0_req_ready(io_frontend_rindex_req_ready),
		.io_read_4_0_req_valid(io_frontend_rindex_req_valid),
		.io_read_4_0_req_bits_eg(io_frontend_rindex_req_bits_eg),
		.io_read_4_0_resp(io_frontend_rindex_resp),
		.io_read_3_0_req_ready(_vrf_io_read_3_0_req_ready),
		.io_read_3_0_req_valid(io_vps_rvs2_req_valid),
		.io_read_3_0_req_bits_eg(io_vps_rvs2_req_bits_eg),
		.io_read_3_0_req_bits_oldest(io_vps_rvs2_req_bits_oldest),
		.io_read_3_0_resp(io_vps_rvs2_resp),
		.io_read_2_0_req_ready(_vrf_io_read_2_0_req_ready),
		.io_read_2_0_req_valid(io_vxs_0_rvd_req_valid),
		.io_read_2_0_req_bits_eg(io_vxs_0_rvd_req_bits_eg),
		.io_read_2_0_req_bits_oldest(io_vxs_0_rvd_req_bits_oldest),
		.io_read_2_0_resp(io_vxs_0_rvd_resp),
		.io_read_1_0_req_ready(_vrf_io_read_1_0_req_ready),
		.io_read_1_0_req_valid(io_vxs_0_rvs2_req_valid),
		.io_read_1_0_req_bits_eg(io_vxs_0_rvs2_req_bits_eg),
		.io_read_1_0_req_bits_oldest(io_vxs_0_rvs2_req_bits_oldest),
		.io_read_1_0_resp(io_vxs_0_rvs2_resp),
		.io_read_0_0_req_ready(_vrf_io_read_0_0_req_ready),
		.io_read_0_0_req_valid(io_vxs_0_rvs1_req_valid),
		.io_read_0_0_req_bits_eg(io_vxs_0_rvs1_req_bits_eg),
		.io_read_0_0_req_bits_oldest(io_vxs_0_rvs1_req_bits_oldest),
		.io_read_0_0_resp(io_vxs_0_rvs1_resp),
		.io_mask_read_1_0_req_ready(_vrf_io_mask_read_1_0_req_ready),
		.io_mask_read_1_0_req_valid(io_vls_rvm_req_valid),
		.io_mask_read_1_0_req_bits_eg(io_vls_rvm_req_bits_eg),
		.io_mask_read_1_0_req_bits_oldest(io_vls_rvm_req_bits_oldest),
		.io_mask_read_1_0_resp(io_vls_rvm_resp),
		.io_mask_read_1_1_req_ready(_vrf_io_mask_read_1_1_req_ready),
		.io_mask_read_1_1_req_valid(io_vss_rvm_req_valid),
		.io_mask_read_1_1_req_bits_eg(io_vss_rvm_req_bits_eg),
		.io_mask_read_1_1_req_bits_oldest(io_vss_rvm_req_bits_oldest),
		.io_mask_read_1_1_resp(io_vss_rvm_resp),
		.io_mask_read_1_2_req_ready(_vrf_io_mask_read_1_2_req_ready),
		.io_mask_read_1_2_req_valid(io_vps_rvm_req_valid),
		.io_mask_read_1_2_req_bits_eg(io_vps_rvm_req_bits_eg),
		.io_mask_read_1_2_req_bits_oldest(io_vps_rvm_req_bits_oldest),
		.io_mask_read_1_2_resp(io_vps_rvm_resp),
		.io_mask_read_1_3_req_ready(io_frontend_rmask_req_ready),
		.io_mask_read_1_3_req_valid(io_frontend_rmask_req_valid),
		.io_mask_read_1_3_req_bits_eg(io_frontend_rmask_req_bits_eg),
		.io_mask_read_1_3_resp(io_frontend_rmask_resp),
		.io_mask_read_0_0_req_ready(_vrf_io_mask_read_0_0_req_ready),
		.io_mask_read_0_0_req_valid(io_vxs_0_rvm_req_valid),
		.io_mask_read_0_0_req_bits_eg(io_vxs_0_rvm_req_bits_eg),
		.io_mask_read_0_0_req_bits_oldest(io_vxs_0_rvm_req_bits_oldest),
		.io_mask_read_0_0_resp(io_vxs_0_rvm_resp),
		.io_pipe_write_reqs_0_request(io_vxs_0_pipe_write_req_request),
		.io_pipe_write_reqs_0_available(io_vxs_0_pipe_write_req_available),
		.io_pipe_write_reqs_0_fire(io_vxs_0_pipe_write_req_fire),
		.io_pipe_write_reqs_0_bank_sel(io_vxs_0_pipe_write_req_bank_sel),
		.io_pipe_write_reqs_0_pipe_depth(io_vxs_0_pipe_write_req_pipe_depth),
		.io_pipe_write_reqs_0_oldest(io_vxs_0_pipe_write_req_oldest),
		.io_pipe_writes_0_valid(io_pipe_writes_0_valid),
		.io_pipe_writes_0_bits_eg(io_pipe_writes_0_bits_eg),
		.io_pipe_writes_0_bits_data(io_pipe_writes_0_bits_data),
		.io_pipe_writes_0_bits_mask(io_pipe_writes_0_bits_mask),
		.io_ll_writes_0_valid(resetting),
		.io_ll_writes_0_bits_eg(reset_ctr),
		.io_ll_writes_1_ready(io_load_write_ready),
		.io_ll_writes_1_valid(io_load_write_valid),
		.io_ll_writes_1_bits_eg(io_load_write_bits_eg),
		.io_ll_writes_1_bits_data(io_load_write_bits_data),
		.io_ll_writes_1_bits_mask(io_load_write_bits_mask),
		.io_ll_writes_2_ready(io_iter_writes_0_ready),
		.io_ll_writes_2_valid(io_iter_writes_0_valid),
		.io_ll_writes_2_bits_eg(io_iter_writes_0_bits_eg),
		.io_ll_writes_2_bits_data(io_iter_writes_0_bits_data),
		.io_ll_writes_2_bits_mask(io_iter_writes_0_bits_mask)
	);
	assign io_vls_rvm_req_ready = ~resetting & _vrf_io_mask_read_1_0_req_ready;
	assign io_vss_rvd_req_ready = ~resetting & _vrf_io_read_5_0_req_ready;
	assign io_vss_rvm_req_ready = ~resetting & _vrf_io_mask_read_1_1_req_ready;
	assign io_vxs_0_rvs1_req_ready = ~resetting & _vrf_io_read_0_0_req_ready;
	assign io_vxs_0_rvs2_req_ready = ~resetting & _vrf_io_read_1_0_req_ready;
	assign io_vxs_0_rvd_req_ready = ~resetting & _vrf_io_read_2_0_req_ready;
	assign io_vxs_0_rvm_req_ready = ~resetting & _vrf_io_mask_read_0_0_req_ready;
	assign io_vps_rvs2_req_ready = ~resetting & _vrf_io_read_3_0_req_ready;
	assign io_vps_rvm_req_ready = ~resetting & _vrf_io_mask_read_1_2_req_ready;
endmodule
module RegisterFile (
	clock,
	reset,
	io_read_5_0_req_ready,
	io_read_5_0_req_valid,
	io_read_5_0_req_bits_eg,
	io_read_5_0_req_bits_oldest,
	io_read_5_0_resp,
	io_read_4_0_req_ready,
	io_read_4_0_req_valid,
	io_read_4_0_req_bits_eg,
	io_read_4_0_resp,
	io_read_3_0_req_ready,
	io_read_3_0_req_valid,
	io_read_3_0_req_bits_eg,
	io_read_3_0_req_bits_oldest,
	io_read_3_0_resp,
	io_read_2_0_req_ready,
	io_read_2_0_req_valid,
	io_read_2_0_req_bits_eg,
	io_read_2_0_req_bits_oldest,
	io_read_2_0_resp,
	io_read_1_0_req_ready,
	io_read_1_0_req_valid,
	io_read_1_0_req_bits_eg,
	io_read_1_0_req_bits_oldest,
	io_read_1_0_resp,
	io_read_0_0_req_ready,
	io_read_0_0_req_valid,
	io_read_0_0_req_bits_eg,
	io_read_0_0_req_bits_oldest,
	io_read_0_0_resp,
	io_mask_read_1_0_req_ready,
	io_mask_read_1_0_req_valid,
	io_mask_read_1_0_req_bits_eg,
	io_mask_read_1_0_req_bits_oldest,
	io_mask_read_1_0_resp,
	io_mask_read_1_1_req_ready,
	io_mask_read_1_1_req_valid,
	io_mask_read_1_1_req_bits_eg,
	io_mask_read_1_1_req_bits_oldest,
	io_mask_read_1_1_resp,
	io_mask_read_1_2_req_ready,
	io_mask_read_1_2_req_valid,
	io_mask_read_1_2_req_bits_eg,
	io_mask_read_1_2_req_bits_oldest,
	io_mask_read_1_2_resp,
	io_mask_read_1_3_req_ready,
	io_mask_read_1_3_req_valid,
	io_mask_read_1_3_req_bits_eg,
	io_mask_read_1_3_resp,
	io_mask_read_0_0_req_ready,
	io_mask_read_0_0_req_valid,
	io_mask_read_0_0_req_bits_eg,
	io_mask_read_0_0_req_bits_oldest,
	io_mask_read_0_0_resp,
	io_pipe_write_reqs_0_request,
	io_pipe_write_reqs_0_available,
	io_pipe_write_reqs_0_fire,
	io_pipe_write_reqs_0_bank_sel,
	io_pipe_write_reqs_0_pipe_depth,
	io_pipe_write_reqs_0_oldest,
	io_pipe_writes_0_valid,
	io_pipe_writes_0_bits_eg,
	io_pipe_writes_0_bits_data,
	io_pipe_writes_0_bits_mask,
	io_ll_writes_0_valid,
	io_ll_writes_0_bits_eg,
	io_ll_writes_1_ready,
	io_ll_writes_1_valid,
	io_ll_writes_1_bits_eg,
	io_ll_writes_1_bits_data,
	io_ll_writes_1_bits_mask,
	io_ll_writes_2_ready,
	io_ll_writes_2_valid,
	io_ll_writes_2_bits_eg,
	io_ll_writes_2_bits_data,
	io_ll_writes_2_bits_mask
);
	input clock;
	input reset;
	output wire io_read_5_0_req_ready;
	input io_read_5_0_req_valid;
	input [5:0] io_read_5_0_req_bits_eg;
	input io_read_5_0_req_bits_oldest;
	output wire [127:0] io_read_5_0_resp;
	output wire io_read_4_0_req_ready;
	input io_read_4_0_req_valid;
	input [5:0] io_read_4_0_req_bits_eg;
	output wire [127:0] io_read_4_0_resp;
	output wire io_read_3_0_req_ready;
	input io_read_3_0_req_valid;
	input [5:0] io_read_3_0_req_bits_eg;
	input io_read_3_0_req_bits_oldest;
	output wire [127:0] io_read_3_0_resp;
	output wire io_read_2_0_req_ready;
	input io_read_2_0_req_valid;
	input [5:0] io_read_2_0_req_bits_eg;
	input io_read_2_0_req_bits_oldest;
	output wire [127:0] io_read_2_0_resp;
	output wire io_read_1_0_req_ready;
	input io_read_1_0_req_valid;
	input [5:0] io_read_1_0_req_bits_eg;
	input io_read_1_0_req_bits_oldest;
	output wire [127:0] io_read_1_0_resp;
	output wire io_read_0_0_req_ready;
	input io_read_0_0_req_valid;
	input [5:0] io_read_0_0_req_bits_eg;
	input io_read_0_0_req_bits_oldest;
	output wire [127:0] io_read_0_0_resp;
	output wire io_mask_read_1_0_req_ready;
	input io_mask_read_1_0_req_valid;
	input [5:0] io_mask_read_1_0_req_bits_eg;
	input io_mask_read_1_0_req_bits_oldest;
	output wire [127:0] io_mask_read_1_0_resp;
	output wire io_mask_read_1_1_req_ready;
	input io_mask_read_1_1_req_valid;
	input [5:0] io_mask_read_1_1_req_bits_eg;
	input io_mask_read_1_1_req_bits_oldest;
	output wire [127:0] io_mask_read_1_1_resp;
	output wire io_mask_read_1_2_req_ready;
	input io_mask_read_1_2_req_valid;
	input [5:0] io_mask_read_1_2_req_bits_eg;
	input io_mask_read_1_2_req_bits_oldest;
	output wire [127:0] io_mask_read_1_2_resp;
	output wire io_mask_read_1_3_req_ready;
	input io_mask_read_1_3_req_valid;
	input [5:0] io_mask_read_1_3_req_bits_eg;
	output wire [127:0] io_mask_read_1_3_resp;
	output wire io_mask_read_0_0_req_ready;
	input io_mask_read_0_0_req_valid;
	input [5:0] io_mask_read_0_0_req_bits_eg;
	input io_mask_read_0_0_req_bits_oldest;
	output wire [127:0] io_mask_read_0_0_resp;
	input io_pipe_write_reqs_0_request;
	output wire io_pipe_write_reqs_0_available;
	input io_pipe_write_reqs_0_fire;
	input [1:0] io_pipe_write_reqs_0_bank_sel;
	input [2:0] io_pipe_write_reqs_0_pipe_depth;
	input io_pipe_write_reqs_0_oldest;
	input io_pipe_writes_0_valid;
	input [5:0] io_pipe_writes_0_bits_eg;
	input [127:0] io_pipe_writes_0_bits_data;
	input [127:0] io_pipe_writes_0_bits_mask;
	input io_ll_writes_0_valid;
	input [5:0] io_ll_writes_0_bits_eg;
	output wire io_ll_writes_1_ready;
	input io_ll_writes_1_valid;
	input [5:0] io_ll_writes_1_bits_eg;
	input [127:0] io_ll_writes_1_bits_data;
	input [127:0] io_ll_writes_1_bits_mask;
	output wire io_ll_writes_2_ready;
	input io_ll_writes_2_valid;
	input [5:0] io_ll_writes_2_bits_eg;
	input [127:0] io_ll_writes_2_bits_data;
	input [127:0] io_ll_writes_2_bits_mask;
	wire req_stalls_0;
	wire _ll_arb_1_io_in_1_ready;
	wire _ll_arb_1_io_in_2_ready;
	wire _ll_arb_1_io_out_valid;
	wire [5:0] _ll_arb_1_io_out_bits_eg;
	wire [127:0] _ll_arb_1_io_out_bits_data;
	wire [127:0] _ll_arb_1_io_out_bits_mask;
	wire _scheduler_1_io_reqs_0_available;
	wire _scheduler_1_io_reqs_1_available;
	wire _ll_arb_io_in_1_ready;
	wire _ll_arb_io_in_2_ready;
	wire _ll_arb_io_out_valid;
	wire [5:0] _ll_arb_io_out_bits_eg;
	wire [127:0] _ll_arb_io_out_bits_data;
	wire [127:0] _ll_arb_io_out_bits_mask;
	wire _scheduler_io_reqs_0_available;
	wire _scheduler_io_reqs_1_available;
	wire [5:0] _mask_xbar_1_io_out_0_req_bits_eg;
	wire [5:0] _mask_xbar_1_io_out_1_req_bits_eg;
	wire [5:0] _mask_xbar_io_out_0_req_bits_eg;
	wire [5:0] _mask_xbar_io_out_1_req_bits_eg;
	wire _xbar_5_io_out_0_req_valid;
	wire [5:0] _xbar_5_io_out_0_req_bits_eg;
	wire _xbar_5_io_out_1_req_valid;
	wire [5:0] _xbar_5_io_out_1_req_bits_eg;
	wire _xbar_4_io_out_0_req_valid;
	wire [5:0] _xbar_4_io_out_0_req_bits_eg;
	wire _xbar_4_io_out_1_req_valid;
	wire [5:0] _xbar_4_io_out_1_req_bits_eg;
	wire _xbar_3_io_out_0_req_valid;
	wire [5:0] _xbar_3_io_out_0_req_bits_eg;
	wire _xbar_3_io_out_1_req_valid;
	wire [5:0] _xbar_3_io_out_1_req_bits_eg;
	wire _xbar_2_io_out_0_req_valid;
	wire [5:0] _xbar_2_io_out_0_req_bits_eg;
	wire _xbar_2_io_out_1_req_valid;
	wire [5:0] _xbar_2_io_out_1_req_bits_eg;
	wire _xbar_1_io_out_0_req_valid;
	wire [5:0] _xbar_1_io_out_0_req_bits_eg;
	wire _xbar_1_io_out_1_req_valid;
	wire [5:0] _xbar_1_io_out_1_req_bits_eg;
	wire _xbar_io_out_0_req_valid;
	wire [5:0] _xbar_io_out_0_req_bits_eg;
	wire _xbar_io_out_1_req_valid;
	wire [5:0] _xbar_io_out_1_req_bits_eg;
	wire _vrf_1_io_read_0_req_ready;
	wire [127:0] _vrf_1_io_read_0_resp;
	wire _vrf_1_io_read_1_req_ready;
	wire [127:0] _vrf_1_io_read_1_resp;
	wire _vrf_1_io_read_2_req_ready;
	wire [127:0] _vrf_1_io_read_2_resp;
	wire _vrf_1_io_read_3_req_ready;
	wire [127:0] _vrf_1_io_read_3_resp;
	wire _vrf_1_io_read_4_req_ready;
	wire [127:0] _vrf_1_io_read_4_resp;
	wire _vrf_1_io_read_5_req_ready;
	wire [127:0] _vrf_1_io_read_5_resp;
	wire _vrf_1_io_mask_read_0_req_ready;
	wire [127:0] _vrf_1_io_mask_read_0_resp;
	wire _vrf_1_io_mask_read_1_req_ready;
	wire [127:0] _vrf_1_io_mask_read_1_resp;
	wire _vrf_1_io_ll_write_ready;
	wire _vrf_0_io_read_0_req_ready;
	wire [127:0] _vrf_0_io_read_0_resp;
	wire _vrf_0_io_read_1_req_ready;
	wire [127:0] _vrf_0_io_read_1_resp;
	wire _vrf_0_io_read_2_req_ready;
	wire [127:0] _vrf_0_io_read_2_resp;
	wire _vrf_0_io_read_3_req_ready;
	wire [127:0] _vrf_0_io_read_3_resp;
	wire _vrf_0_io_read_4_req_ready;
	wire [127:0] _vrf_0_io_read_4_resp;
	wire _vrf_0_io_read_5_req_ready;
	wire [127:0] _vrf_0_io_read_5_resp;
	wire _vrf_0_io_mask_read_0_req_ready;
	wire [127:0] _vrf_0_io_mask_read_0_resp;
	wire _vrf_0_io_mask_read_1_req_ready;
	wire [127:0] _vrf_0_io_mask_read_1_resp;
	wire _vrf_0_io_ll_write_ready;
	wire scheduler_io_reqs_0_request = (io_pipe_write_reqs_0_request & io_pipe_write_reqs_0_bank_sel[0]) & io_pipe_write_reqs_0_oldest;
	wire scheduler_io_reqs_1_request = (io_pipe_write_reqs_0_request & io_pipe_write_reqs_0_bank_sel[0]) & ~io_pipe_write_reqs_0_oldest;
	wire [5:0] vrf_1_io_write_bits_eg = {1'h0, io_pipe_writes_0_bits_eg[5:1]};
	wire [5:0] ll_arb_io_in_0_bits_eg = {1'h0, io_ll_writes_0_bits_eg[5:1]};
	wire [5:0] ll_arb_io_in_1_bits_eg = {1'h0, io_ll_writes_1_bits_eg[5:1]};
	wire [5:0] ll_arb_io_in_2_bits_eg = {1'h0, io_ll_writes_2_bits_eg[5:1]};
	wire scheduler_1_io_reqs_0_request = (io_pipe_write_reqs_0_request & io_pipe_write_reqs_0_bank_sel[1]) & io_pipe_write_reqs_0_oldest;
	wire scheduler_1_io_reqs_1_request = (io_pipe_write_reqs_0_request & io_pipe_write_reqs_0_bank_sel[1]) & ~io_pipe_write_reqs_0_oldest;
	assign req_stalls_0 = (((scheduler_1_io_reqs_1_request & ~_scheduler_1_io_reqs_1_available) | (scheduler_1_io_reqs_0_request & ~_scheduler_1_io_reqs_0_available)) | (scheduler_io_reqs_1_request & ~_scheduler_io_reqs_1_available)) | (scheduler_io_reqs_0_request & ~_scheduler_io_reqs_0_available);
	RegisterFileBank vrf_0(
		.clock(clock),
		.reset(reset),
		.io_read_0_req_ready(_vrf_0_io_read_0_req_ready),
		.io_read_0_req_valid(_xbar_io_out_0_req_valid),
		.io_read_0_req_bits_eg(_xbar_io_out_0_req_bits_eg),
		.io_read_0_resp(_vrf_0_io_read_0_resp),
		.io_read_1_req_ready(_vrf_0_io_read_1_req_ready),
		.io_read_1_req_valid(_xbar_1_io_out_0_req_valid),
		.io_read_1_req_bits_eg(_xbar_1_io_out_0_req_bits_eg),
		.io_read_1_resp(_vrf_0_io_read_1_resp),
		.io_read_2_req_ready(_vrf_0_io_read_2_req_ready),
		.io_read_2_req_valid(_xbar_2_io_out_0_req_valid),
		.io_read_2_req_bits_eg(_xbar_2_io_out_0_req_bits_eg),
		.io_read_2_resp(_vrf_0_io_read_2_resp),
		.io_read_3_req_ready(_vrf_0_io_read_3_req_ready),
		.io_read_3_req_valid(_xbar_3_io_out_0_req_valid),
		.io_read_3_req_bits_eg(_xbar_3_io_out_0_req_bits_eg),
		.io_read_3_resp(_vrf_0_io_read_3_resp),
		.io_read_4_req_ready(_vrf_0_io_read_4_req_ready),
		.io_read_4_req_valid(_xbar_4_io_out_0_req_valid),
		.io_read_4_req_bits_eg(_xbar_4_io_out_0_req_bits_eg),
		.io_read_4_resp(_vrf_0_io_read_4_resp),
		.io_read_5_req_ready(_vrf_0_io_read_5_req_ready),
		.io_read_5_req_valid(_xbar_5_io_out_0_req_valid),
		.io_read_5_req_bits_eg(_xbar_5_io_out_0_req_bits_eg),
		.io_read_5_resp(_vrf_0_io_read_5_resp),
		.io_mask_read_0_req_ready(_vrf_0_io_mask_read_0_req_ready),
		.io_mask_read_0_req_bits_eg(_mask_xbar_io_out_0_req_bits_eg),
		.io_mask_read_0_resp(_vrf_0_io_mask_read_0_resp),
		.io_mask_read_1_req_ready(_vrf_0_io_mask_read_1_req_ready),
		.io_mask_read_1_req_bits_eg(_mask_xbar_1_io_out_0_req_bits_eg),
		.io_mask_read_1_resp(_vrf_0_io_mask_read_1_resp),
		.io_write_valid(~io_pipe_writes_0_bits_eg[0] & io_pipe_writes_0_valid),
		.io_write_bits_eg(vrf_1_io_write_bits_eg),
		.io_write_bits_data(io_pipe_writes_0_bits_data),
		.io_write_bits_mask(io_pipe_writes_0_bits_mask),
		.io_ll_write_ready(_vrf_0_io_ll_write_ready),
		.io_ll_write_valid(_ll_arb_io_out_valid),
		.io_ll_write_bits_eg(_ll_arb_io_out_bits_eg),
		.io_ll_write_bits_data(_ll_arb_io_out_bits_data),
		.io_ll_write_bits_mask(_ll_arb_io_out_bits_mask)
	);
	RegisterFileBank vrf_1(
		.clock(clock),
		.reset(reset),
		.io_read_0_req_ready(_vrf_1_io_read_0_req_ready),
		.io_read_0_req_valid(_xbar_io_out_1_req_valid),
		.io_read_0_req_bits_eg(_xbar_io_out_1_req_bits_eg),
		.io_read_0_resp(_vrf_1_io_read_0_resp),
		.io_read_1_req_ready(_vrf_1_io_read_1_req_ready),
		.io_read_1_req_valid(_xbar_1_io_out_1_req_valid),
		.io_read_1_req_bits_eg(_xbar_1_io_out_1_req_bits_eg),
		.io_read_1_resp(_vrf_1_io_read_1_resp),
		.io_read_2_req_ready(_vrf_1_io_read_2_req_ready),
		.io_read_2_req_valid(_xbar_2_io_out_1_req_valid),
		.io_read_2_req_bits_eg(_xbar_2_io_out_1_req_bits_eg),
		.io_read_2_resp(_vrf_1_io_read_2_resp),
		.io_read_3_req_ready(_vrf_1_io_read_3_req_ready),
		.io_read_3_req_valid(_xbar_3_io_out_1_req_valid),
		.io_read_3_req_bits_eg(_xbar_3_io_out_1_req_bits_eg),
		.io_read_3_resp(_vrf_1_io_read_3_resp),
		.io_read_4_req_ready(_vrf_1_io_read_4_req_ready),
		.io_read_4_req_valid(_xbar_4_io_out_1_req_valid),
		.io_read_4_req_bits_eg(_xbar_4_io_out_1_req_bits_eg),
		.io_read_4_resp(_vrf_1_io_read_4_resp),
		.io_read_5_req_ready(_vrf_1_io_read_5_req_ready),
		.io_read_5_req_valid(_xbar_5_io_out_1_req_valid),
		.io_read_5_req_bits_eg(_xbar_5_io_out_1_req_bits_eg),
		.io_read_5_resp(_vrf_1_io_read_5_resp),
		.io_mask_read_0_req_ready(_vrf_1_io_mask_read_0_req_ready),
		.io_mask_read_0_req_bits_eg(_mask_xbar_io_out_1_req_bits_eg),
		.io_mask_read_0_resp(_vrf_1_io_mask_read_0_resp),
		.io_mask_read_1_req_ready(_vrf_1_io_mask_read_1_req_ready),
		.io_mask_read_1_req_bits_eg(_mask_xbar_1_io_out_1_req_bits_eg),
		.io_mask_read_1_resp(_vrf_1_io_mask_read_1_resp),
		.io_write_valid(io_pipe_writes_0_bits_eg[0] & io_pipe_writes_0_valid),
		.io_write_bits_eg(vrf_1_io_write_bits_eg),
		.io_write_bits_data(io_pipe_writes_0_bits_data),
		.io_write_bits_mask(io_pipe_writes_0_bits_mask),
		.io_ll_write_ready(_vrf_1_io_ll_write_ready),
		.io_ll_write_valid(_ll_arb_1_io_out_valid),
		.io_ll_write_bits_eg(_ll_arb_1_io_out_bits_eg),
		.io_ll_write_bits_data(_ll_arb_1_io_out_bits_data),
		.io_ll_write_bits_mask(_ll_arb_1_io_out_bits_mask)
	);
	RegisterReadXbar xbar(
		.io_in_0_req_ready(io_read_0_0_req_ready),
		.io_in_0_req_valid(io_read_0_0_req_valid),
		.io_in_0_req_bits_eg(io_read_0_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_read_0_0_req_bits_oldest),
		.io_in_0_resp(io_read_0_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_0_req_ready),
		.io_out_0_req_valid(_xbar_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_0_resp),
		.io_out_1_req_ready(_vrf_1_io_read_0_req_ready),
		.io_out_1_req_valid(_xbar_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_0_resp)
	);
	RegisterReadXbar xbar_1(
		.io_in_0_req_ready(io_read_1_0_req_ready),
		.io_in_0_req_valid(io_read_1_0_req_valid),
		.io_in_0_req_bits_eg(io_read_1_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_read_1_0_req_bits_oldest),
		.io_in_0_resp(io_read_1_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_1_req_ready),
		.io_out_0_req_valid(_xbar_1_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_1_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_1_resp),
		.io_out_1_req_ready(_vrf_1_io_read_1_req_ready),
		.io_out_1_req_valid(_xbar_1_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_1_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_1_resp)
	);
	RegisterReadXbar xbar_2(
		.io_in_0_req_ready(io_read_2_0_req_ready),
		.io_in_0_req_valid(io_read_2_0_req_valid),
		.io_in_0_req_bits_eg(io_read_2_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_read_2_0_req_bits_oldest),
		.io_in_0_resp(io_read_2_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_2_req_ready),
		.io_out_0_req_valid(_xbar_2_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_2_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_2_resp),
		.io_out_1_req_ready(_vrf_1_io_read_2_req_ready),
		.io_out_1_req_valid(_xbar_2_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_2_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_2_resp)
	);
	RegisterReadXbar xbar_3(
		.io_in_0_req_ready(io_read_3_0_req_ready),
		.io_in_0_req_valid(io_read_3_0_req_valid),
		.io_in_0_req_bits_eg(io_read_3_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_read_3_0_req_bits_oldest),
		.io_in_0_resp(io_read_3_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_3_req_ready),
		.io_out_0_req_valid(_xbar_3_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_3_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_3_resp),
		.io_out_1_req_ready(_vrf_1_io_read_3_req_ready),
		.io_out_1_req_valid(_xbar_3_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_3_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_3_resp)
	);
	RegisterReadXbar xbar_4(
		.io_in_0_req_ready(io_read_4_0_req_ready),
		.io_in_0_req_valid(io_read_4_0_req_valid),
		.io_in_0_req_bits_eg(io_read_4_0_req_bits_eg),
		.io_in_0_req_bits_oldest(1'h0),
		.io_in_0_resp(io_read_4_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_4_req_ready),
		.io_out_0_req_valid(_xbar_4_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_4_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_4_resp),
		.io_out_1_req_ready(_vrf_1_io_read_4_req_ready),
		.io_out_1_req_valid(_xbar_4_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_4_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_4_resp)
	);
	RegisterReadXbar xbar_5(
		.io_in_0_req_ready(io_read_5_0_req_ready),
		.io_in_0_req_valid(io_read_5_0_req_valid),
		.io_in_0_req_bits_eg(io_read_5_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_read_5_0_req_bits_oldest),
		.io_in_0_resp(io_read_5_0_resp),
		.io_out_0_req_ready(_vrf_0_io_read_5_req_ready),
		.io_out_0_req_valid(_xbar_5_io_out_0_req_valid),
		.io_out_0_req_bits_eg(_xbar_5_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_read_5_resp),
		.io_out_1_req_ready(_vrf_1_io_read_5_req_ready),
		.io_out_1_req_valid(_xbar_5_io_out_1_req_valid),
		.io_out_1_req_bits_eg(_xbar_5_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_read_5_resp)
	);
	RegisterReadXbar mask_xbar(
		.io_in_0_req_ready(io_mask_read_0_0_req_ready),
		.io_in_0_req_valid(io_mask_read_0_0_req_valid),
		.io_in_0_req_bits_eg(io_mask_read_0_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_mask_read_0_0_req_bits_oldest),
		.io_in_0_resp(io_mask_read_0_0_resp),
		.io_out_0_req_ready(_vrf_0_io_mask_read_0_req_ready),
		.io_out_0_req_valid(),
		.io_out_0_req_bits_eg(_mask_xbar_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_mask_read_0_resp),
		.io_out_1_req_ready(_vrf_1_io_mask_read_0_req_ready),
		.io_out_1_req_valid(),
		.io_out_1_req_bits_eg(_mask_xbar_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_mask_read_0_resp)
	);
	RegisterReadXbar_7 mask_xbar_1(
		.clock(clock),
		.io_in_0_req_ready(io_mask_read_1_0_req_ready),
		.io_in_0_req_valid(io_mask_read_1_0_req_valid),
		.io_in_0_req_bits_eg(io_mask_read_1_0_req_bits_eg),
		.io_in_0_req_bits_oldest(io_mask_read_1_0_req_bits_oldest),
		.io_in_0_resp(io_mask_read_1_0_resp),
		.io_in_1_req_ready(io_mask_read_1_1_req_ready),
		.io_in_1_req_valid(io_mask_read_1_1_req_valid),
		.io_in_1_req_bits_eg(io_mask_read_1_1_req_bits_eg),
		.io_in_1_req_bits_oldest(io_mask_read_1_1_req_bits_oldest),
		.io_in_1_resp(io_mask_read_1_1_resp),
		.io_in_2_req_ready(io_mask_read_1_2_req_ready),
		.io_in_2_req_valid(io_mask_read_1_2_req_valid),
		.io_in_2_req_bits_eg(io_mask_read_1_2_req_bits_eg),
		.io_in_2_req_bits_oldest(io_mask_read_1_2_req_bits_oldest),
		.io_in_2_resp(io_mask_read_1_2_resp),
		.io_in_3_req_ready(io_mask_read_1_3_req_ready),
		.io_in_3_req_valid(io_mask_read_1_3_req_valid),
		.io_in_3_req_bits_eg(io_mask_read_1_3_req_bits_eg),
		.io_in_3_resp(io_mask_read_1_3_resp),
		.io_out_0_req_ready(_vrf_0_io_mask_read_1_req_ready),
		.io_out_0_req_bits_eg(_mask_xbar_1_io_out_0_req_bits_eg),
		.io_out_0_resp(_vrf_0_io_mask_read_1_resp),
		.io_out_1_req_ready(_vrf_1_io_mask_read_1_req_ready),
		.io_out_1_req_bits_eg(_mask_xbar_1_io_out_1_req_bits_eg),
		.io_out_1_resp(_vrf_1_io_mask_read_1_resp)
	);
	PipeScheduler_1 scheduler(
		.clock(clock),
		.reset(reset),
		.io_reqs_0_request(scheduler_io_reqs_0_request),
		.io_reqs_0_available(_scheduler_io_reqs_0_available),
		.io_reqs_0_fire(io_pipe_write_reqs_0_fire),
		.io_reqs_0_depth(io_pipe_write_reqs_0_pipe_depth),
		.io_reqs_1_request(scheduler_io_reqs_1_request),
		.io_reqs_1_available(_scheduler_io_reqs_1_available),
		.io_reqs_1_fire(io_pipe_write_reqs_0_fire),
		.io_reqs_1_depth(io_pipe_write_reqs_0_pipe_depth)
	);
	Arbiter3_VectorWrite ll_arb(
		.io_in_0_valid(io_ll_writes_0_valid & ~io_ll_writes_0_bits_eg[0]),
		.io_in_0_bits_eg(ll_arb_io_in_0_bits_eg),
		.io_in_1_ready(_ll_arb_io_in_1_ready),
		.io_in_1_valid(io_ll_writes_1_valid & ~io_ll_writes_1_bits_eg[0]),
		.io_in_1_bits_eg(ll_arb_io_in_1_bits_eg),
		.io_in_1_bits_data(io_ll_writes_1_bits_data),
		.io_in_1_bits_mask(io_ll_writes_1_bits_mask),
		.io_in_2_ready(_ll_arb_io_in_2_ready),
		.io_in_2_valid(io_ll_writes_2_valid & ~io_ll_writes_2_bits_eg[0]),
		.io_in_2_bits_eg(ll_arb_io_in_2_bits_eg),
		.io_in_2_bits_data(io_ll_writes_2_bits_data),
		.io_in_2_bits_mask(io_ll_writes_2_bits_mask),
		.io_out_ready(_vrf_0_io_ll_write_ready),
		.io_out_valid(_ll_arb_io_out_valid),
		.io_out_bits_eg(_ll_arb_io_out_bits_eg),
		.io_out_bits_data(_ll_arb_io_out_bits_data),
		.io_out_bits_mask(_ll_arb_io_out_bits_mask)
	);
	PipeScheduler_1 scheduler_1(
		.clock(clock),
		.reset(reset),
		.io_reqs_0_request(scheduler_1_io_reqs_0_request),
		.io_reqs_0_available(_scheduler_1_io_reqs_0_available),
		.io_reqs_0_fire(io_pipe_write_reqs_0_fire),
		.io_reqs_0_depth(io_pipe_write_reqs_0_pipe_depth),
		.io_reqs_1_request(scheduler_1_io_reqs_1_request),
		.io_reqs_1_available(_scheduler_1_io_reqs_1_available),
		.io_reqs_1_fire(io_pipe_write_reqs_0_fire),
		.io_reqs_1_depth(io_pipe_write_reqs_0_pipe_depth)
	);
	Arbiter3_VectorWrite ll_arb_1(
		.io_in_0_valid(io_ll_writes_0_valid & io_ll_writes_0_bits_eg[0]),
		.io_in_0_bits_eg(ll_arb_io_in_0_bits_eg),
		.io_in_1_ready(_ll_arb_1_io_in_1_ready),
		.io_in_1_valid(io_ll_writes_1_valid & io_ll_writes_1_bits_eg[0]),
		.io_in_1_bits_eg(ll_arb_io_in_1_bits_eg),
		.io_in_1_bits_data(io_ll_writes_1_bits_data),
		.io_in_1_bits_mask(io_ll_writes_1_bits_mask),
		.io_in_2_ready(_ll_arb_1_io_in_2_ready),
		.io_in_2_valid(io_ll_writes_2_valid & io_ll_writes_2_bits_eg[0]),
		.io_in_2_bits_eg(ll_arb_io_in_2_bits_eg),
		.io_in_2_bits_data(io_ll_writes_2_bits_data),
		.io_in_2_bits_mask(io_ll_writes_2_bits_mask),
		.io_out_ready(_vrf_1_io_ll_write_ready),
		.io_out_valid(_ll_arb_1_io_out_valid),
		.io_out_bits_eg(_ll_arb_1_io_out_bits_eg),
		.io_out_bits_data(_ll_arb_1_io_out_bits_data),
		.io_out_bits_mask(_ll_arb_1_io_out_bits_mask)
	);
	assign io_pipe_write_reqs_0_available = ~req_stalls_0;
	assign io_ll_writes_1_ready = (_ll_arb_1_io_in_1_ready & io_ll_writes_1_bits_eg[0]) | (_ll_arb_io_in_1_ready & ~io_ll_writes_1_bits_eg[0]);
	assign io_ll_writes_2_ready = (_ll_arb_1_io_in_2_ready & io_ll_writes_2_bits_eg[0]) | (_ll_arb_io_in_2_ready & ~io_ll_writes_2_bits_eg[0]);
endmodule
module RegisterFileBank (
	clock,
	reset,
	io_read_0_req_ready,
	io_read_0_req_valid,
	io_read_0_req_bits_eg,
	io_read_0_resp,
	io_read_1_req_ready,
	io_read_1_req_valid,
	io_read_1_req_bits_eg,
	io_read_1_resp,
	io_read_2_req_ready,
	io_read_2_req_valid,
	io_read_2_req_bits_eg,
	io_read_2_resp,
	io_read_3_req_ready,
	io_read_3_req_valid,
	io_read_3_req_bits_eg,
	io_read_3_resp,
	io_read_4_req_ready,
	io_read_4_req_valid,
	io_read_4_req_bits_eg,
	io_read_4_resp,
	io_read_5_req_ready,
	io_read_5_req_valid,
	io_read_5_req_bits_eg,
	io_read_5_resp,
	io_mask_read_0_req_ready,
	io_mask_read_0_req_bits_eg,
	io_mask_read_0_resp,
	io_mask_read_1_req_ready,
	io_mask_read_1_req_bits_eg,
	io_mask_read_1_resp,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_ll_write_ready,
	io_ll_write_valid,
	io_ll_write_bits_eg,
	io_ll_write_bits_data,
	io_ll_write_bits_mask
);
	input clock;
	input reset;
	output wire io_read_0_req_ready;
	input io_read_0_req_valid;
	input [5:0] io_read_0_req_bits_eg;
	output wire [127:0] io_read_0_resp;
	output wire io_read_1_req_ready;
	input io_read_1_req_valid;
	input [5:0] io_read_1_req_bits_eg;
	output wire [127:0] io_read_1_resp;
	output wire io_read_2_req_ready;
	input io_read_2_req_valid;
	input [5:0] io_read_2_req_bits_eg;
	output wire [127:0] io_read_2_resp;
	output wire io_read_3_req_ready;
	input io_read_3_req_valid;
	input [5:0] io_read_3_req_bits_eg;
	output wire [127:0] io_read_3_resp;
	output wire io_read_4_req_ready;
	input io_read_4_req_valid;
	input [5:0] io_read_4_req_bits_eg;
	output wire [127:0] io_read_4_resp;
	output wire io_read_5_req_ready;
	input io_read_5_req_valid;
	input [5:0] io_read_5_req_bits_eg;
	output wire [127:0] io_read_5_resp;
	output wire io_mask_read_0_req_ready;
	input [5:0] io_mask_read_0_req_bits_eg;
	output wire [127:0] io_mask_read_0_resp;
	output wire io_mask_read_1_req_ready;
	input [5:0] io_mask_read_1_req_bits_eg;
	output wire [127:0] io_mask_read_1_resp;
	input io_write_valid;
	input [5:0] io_write_bits_eg;
	input [127:0] io_write_bits_data;
	input [127:0] io_write_bits_mask;
	output wire io_ll_write_ready;
	input io_ll_write_valid;
	input [5:0] io_ll_write_bits_eg;
	input [127:0] io_ll_write_bits_data;
	input [127:0] io_ll_write_bits_mask;
	reg ll_write_valid;
	reg [5:0] ll_write_bits_eg;
	reg [127:0] ll_write_bits_data;
	reg [127:0] ll_write_bits_mask;
	reg [127:0] v0_mask;
	wire drain = ~io_write_valid & ll_write_valid;
	wire write_valid = drain | io_write_valid;
	wire [127:0] write_bits_mask = (drain ? ll_write_bits_mask : io_write_bits_mask);
	wire [127:0] write_bits_data = (drain ? ll_write_bits_data : io_write_bits_data);
	wire [5:0] write_bits_eg = (drain ? ll_write_bits_eg : io_write_bits_eg);
	wire io_ll_write_ready_0 = ~ll_write_valid | drain;
	wire [127:0] _GEN = {(write_bits_mask[127] ? write_bits_data[127] : v0_mask[127]), (write_bits_mask[126] ? write_bits_data[126] : v0_mask[126]), (write_bits_mask[125] ? write_bits_data[125] : v0_mask[125]), (write_bits_mask[124] ? write_bits_data[124] : v0_mask[124]), (write_bits_mask[123] ? write_bits_data[123] : v0_mask[123]), (write_bits_mask[122] ? write_bits_data[122] : v0_mask[122]), (write_bits_mask[121] ? write_bits_data[121] : v0_mask[121]), (write_bits_mask[120] ? write_bits_data[120] : v0_mask[120]), (write_bits_mask[119] ? write_bits_data[119] : v0_mask[119]), (write_bits_mask[118] ? write_bits_data[118] : v0_mask[118]), (write_bits_mask[117] ? write_bits_data[117] : v0_mask[117]), (write_bits_mask[116] ? write_bits_data[116] : v0_mask[116]), (write_bits_mask[115] ? write_bits_data[115] : v0_mask[115]), (write_bits_mask[114] ? write_bits_data[114] : v0_mask[114]), (write_bits_mask[113] ? write_bits_data[113] : v0_mask[113]), (write_bits_mask[112] ? write_bits_data[112] : v0_mask[112]), (write_bits_mask[111] ? write_bits_data[111] : v0_mask[111]), (write_bits_mask[110] ? write_bits_data[110] : v0_mask[110]), (write_bits_mask[109] ? write_bits_data[109] : v0_mask[109]), (write_bits_mask[108] ? write_bits_data[108] : v0_mask[108]), (write_bits_mask[107] ? write_bits_data[107] : v0_mask[107]), (write_bits_mask[106] ? write_bits_data[106] : v0_mask[106]), (write_bits_mask[105] ? write_bits_data[105] : v0_mask[105]), (write_bits_mask[104] ? write_bits_data[104] : v0_mask[104]), (write_bits_mask[103] ? write_bits_data[103] : v0_mask[103]), (write_bits_mask[102] ? write_bits_data[102] : v0_mask[102]), (write_bits_mask[101] ? write_bits_data[101] : v0_mask[101]), (write_bits_mask[100] ? write_bits_data[100] : v0_mask[100]), (write_bits_mask[99] ? write_bits_data[99] : v0_mask[99]), (write_bits_mask[98] ? write_bits_data[98] : v0_mask[98]), (write_bits_mask[97] ? write_bits_data[97] : v0_mask[97]), (write_bits_mask[96] ? write_bits_data[96] : v0_mask[96]), (write_bits_mask[95] ? write_bits_data[95] : v0_mask[95]), (write_bits_mask[94] ? write_bits_data[94] : v0_mask[94]), (write_bits_mask[93] ? write_bits_data[93] : v0_mask[93]), (write_bits_mask[92] ? write_bits_data[92] : v0_mask[92]), (write_bits_mask[91] ? write_bits_data[91] : v0_mask[91]), (write_bits_mask[90] ? write_bits_data[90] : v0_mask[90]), (write_bits_mask[89] ? write_bits_data[89] : v0_mask[89]), (write_bits_mask[88] ? write_bits_data[88] : v0_mask[88]), (write_bits_mask[87] ? write_bits_data[87] : v0_mask[87]), (write_bits_mask[86] ? write_bits_data[86] : v0_mask[86]), (write_bits_mask[85] ? write_bits_data[85] : v0_mask[85]), (write_bits_mask[84] ? write_bits_data[84] : v0_mask[84]), (write_bits_mask[83] ? write_bits_data[83] : v0_mask[83]), (write_bits_mask[82] ? write_bits_data[82] : v0_mask[82]), (write_bits_mask[81] ? write_bits_data[81] : v0_mask[81]), (write_bits_mask[80] ? write_bits_data[80] : v0_mask[80]), (write_bits_mask[79] ? write_bits_data[79] : v0_mask[79]), (write_bits_mask[78] ? write_bits_data[78] : v0_mask[78]), (write_bits_mask[77] ? write_bits_data[77] : v0_mask[77]), (write_bits_mask[76] ? write_bits_data[76] : v0_mask[76]), (write_bits_mask[75] ? write_bits_data[75] : v0_mask[75]), (write_bits_mask[74] ? write_bits_data[74] : v0_mask[74]), (write_bits_mask[73] ? write_bits_data[73] : v0_mask[73]), (write_bits_mask[72] ? write_bits_data[72] : v0_mask[72]), (write_bits_mask[71] ? write_bits_data[71] : v0_mask[71]), (write_bits_mask[70] ? write_bits_data[70] : v0_mask[70]), (write_bits_mask[69] ? write_bits_data[69] : v0_mask[69]), (write_bits_mask[68] ? write_bits_data[68] : v0_mask[68]), (write_bits_mask[67] ? write_bits_data[67] : v0_mask[67]), (write_bits_mask[66] ? write_bits_data[66] : v0_mask[66]), (write_bits_mask[65] ? write_bits_data[65] : v0_mask[65]), (write_bits_mask[64] ? write_bits_data[64] : v0_mask[64]), (write_bits_mask[63] ? write_bits_data[63] : v0_mask[63]), (write_bits_mask[62] ? write_bits_data[62] : v0_mask[62]), (write_bits_mask[61] ? write_bits_data[61] : v0_mask[61]), (write_bits_mask[60] ? write_bits_data[60] : v0_mask[60]), (write_bits_mask[59] ? write_bits_data[59] : v0_mask[59]), (write_bits_mask[58] ? write_bits_data[58] : v0_mask[58]), (write_bits_mask[57] ? write_bits_data[57] : v0_mask[57]), (write_bits_mask[56] ? write_bits_data[56] : v0_mask[56]), (write_bits_mask[55] ? write_bits_data[55] : v0_mask[55]), (write_bits_mask[54] ? write_bits_data[54] : v0_mask[54]), (write_bits_mask[53] ? write_bits_data[53] : v0_mask[53]), (write_bits_mask[52] ? write_bits_data[52] : v0_mask[52]), (write_bits_mask[51] ? write_bits_data[51] : v0_mask[51]), (write_bits_mask[50] ? write_bits_data[50] : v0_mask[50]), (write_bits_mask[49] ? write_bits_data[49] : v0_mask[49]), (write_bits_mask[48] ? write_bits_data[48] : v0_mask[48]), (write_bits_mask[47] ? write_bits_data[47] : v0_mask[47]), (write_bits_mask[46] ? write_bits_data[46] : v0_mask[46]), (write_bits_mask[45] ? write_bits_data[45] : v0_mask[45]), (write_bits_mask[44] ? write_bits_data[44] : v0_mask[44]), (write_bits_mask[43] ? write_bits_data[43] : v0_mask[43]), (write_bits_mask[42] ? write_bits_data[42] : v0_mask[42]), (write_bits_mask[41] ? write_bits_data[41] : v0_mask[41]), (write_bits_mask[40] ? write_bits_data[40] : v0_mask[40]), (write_bits_mask[39] ? write_bits_data[39] : v0_mask[39]), (write_bits_mask[38] ? write_bits_data[38] : v0_mask[38]), (write_bits_mask[37] ? write_bits_data[37] : v0_mask[37]), (write_bits_mask[36] ? write_bits_data[36] : v0_mask[36]), (write_bits_mask[35] ? write_bits_data[35] : v0_mask[35]), (write_bits_mask[34] ? write_bits_data[34] : v0_mask[34]), (write_bits_mask[33] ? write_bits_data[33] : v0_mask[33]), (write_bits_mask[32] ? write_bits_data[32] : v0_mask[32]), (write_bits_mask[31] ? write_bits_data[31] : v0_mask[31]), (write_bits_mask[30] ? write_bits_data[30] : v0_mask[30]), (write_bits_mask[29] ? write_bits_data[29] : v0_mask[29]), (write_bits_mask[28] ? write_bits_data[28] : v0_mask[28]), (write_bits_mask[27] ? write_bits_data[27] : v0_mask[27]), (write_bits_mask[26] ? write_bits_data[26] : v0_mask[26]), (write_bits_mask[25] ? write_bits_data[25] : v0_mask[25]), (write_bits_mask[24] ? write_bits_data[24] : v0_mask[24]), (write_bits_mask[23] ? write_bits_data[23] : v0_mask[23]), (write_bits_mask[22] ? write_bits_data[22] : v0_mask[22]), (write_bits_mask[21] ? write_bits_data[21] : v0_mask[21]), (write_bits_mask[20] ? write_bits_data[20] : v0_mask[20]), (write_bits_mask[19] ? write_bits_data[19] : v0_mask[19]), (write_bits_mask[18] ? write_bits_data[18] : v0_mask[18]), (write_bits_mask[17] ? write_bits_data[17] : v0_mask[17]), (write_bits_mask[16] ? write_bits_data[16] : v0_mask[16]), (write_bits_mask[15] ? write_bits_data[15] : v0_mask[15]), (write_bits_mask[14] ? write_bits_data[14] : v0_mask[14]), (write_bits_mask[13] ? write_bits_data[13] : v0_mask[13]), (write_bits_mask[12] ? write_bits_data[12] : v0_mask[12]), (write_bits_mask[11] ? write_bits_data[11] : v0_mask[11]), (write_bits_mask[10] ? write_bits_data[10] : v0_mask[10]), (write_bits_mask[9] ? write_bits_data[9] : v0_mask[9]), (write_bits_mask[8] ? write_bits_data[8] : v0_mask[8]), (write_bits_mask[7] ? write_bits_data[7] : v0_mask[7]), (write_bits_mask[6] ? write_bits_data[6] : v0_mask[6]), (write_bits_mask[5] ? write_bits_data[5] : v0_mask[5]), (write_bits_mask[4] ? write_bits_data[4] : v0_mask[4]), (write_bits_mask[3] ? write_bits_data[3] : v0_mask[3]), (write_bits_mask[2] ? write_bits_data[2] : v0_mask[2]), (write_bits_mask[1] ? write_bits_data[1] : v0_mask[1]), (write_bits_mask[0] ? write_bits_data[0] : v0_mask[0])};
	wire _GEN_0 = io_ll_write_ready_0 & io_ll_write_valid;
	always @(posedge clock) begin
		if (reset)
			ll_write_valid <= 1'h0;
		else
			ll_write_valid <= _GEN_0 | (~drain & ll_write_valid);
		if (_GEN_0) begin
			ll_write_bits_eg <= io_ll_write_bits_eg;
			ll_write_bits_data <= io_ll_write_bits_data;
			ll_write_bits_mask <= io_ll_write_bits_mask;
		end
		if (write_valid & (write_bits_eg == 6'h00))
			v0_mask <= _GEN;
	end
	vrf_32x128 vrf_ext(
		.R0_addr(io_read_5_req_bits_eg[4:0]),
		.R0_en(io_read_5_req_valid),
		.R0_clk(clock),
		.R0_data(io_read_5_resp),
		.R1_addr(io_read_4_req_bits_eg[4:0]),
		.R1_en(io_read_4_req_valid),
		.R1_clk(clock),
		.R1_data(io_read_4_resp),
		.R2_addr(io_read_3_req_bits_eg[4:0]),
		.R2_en(io_read_3_req_valid),
		.R2_clk(clock),
		.R2_data(io_read_3_resp),
		.R3_addr(io_read_2_req_bits_eg[4:0]),
		.R3_en(io_read_2_req_valid),
		.R3_clk(clock),
		.R3_data(io_read_2_resp),
		.R4_addr(io_read_1_req_bits_eg[4:0]),
		.R4_en(io_read_1_req_valid),
		.R4_clk(clock),
		.R4_data(io_read_1_resp),
		.R5_addr(io_read_0_req_bits_eg[4:0]),
		.R5_en(io_read_0_req_valid),
		.R5_clk(clock),
		.R5_data(io_read_0_resp),
		.W0_addr(write_bits_eg[4:0]),
		.W0_en(write_valid),
		.W0_clk(clock),
		.W0_data(write_bits_data),
		.W0_mask(write_bits_mask)
	);
	assign io_read_0_req_ready = ~(ll_write_valid & (io_read_0_req_bits_eg == ll_write_bits_eg));
	assign io_read_1_req_ready = ~(ll_write_valid & (io_read_1_req_bits_eg == ll_write_bits_eg));
	assign io_read_2_req_ready = ~(ll_write_valid & (io_read_2_req_bits_eg == ll_write_bits_eg));
	assign io_read_3_req_ready = ~(ll_write_valid & (io_read_3_req_bits_eg == ll_write_bits_eg));
	assign io_read_4_req_ready = ~(ll_write_valid & (io_read_4_req_bits_eg == ll_write_bits_eg));
	assign io_read_5_req_ready = ~(ll_write_valid & (io_read_5_req_bits_eg == ll_write_bits_eg));
	assign io_mask_read_0_req_ready = ~(ll_write_valid & (io_mask_read_0_req_bits_eg == ll_write_bits_eg));
	assign io_mask_read_0_resp = v0_mask;
	assign io_mask_read_1_req_ready = ~(ll_write_valid & (io_mask_read_1_req_bits_eg == ll_write_bits_eg));
	assign io_mask_read_1_resp = v0_mask;
	assign io_ll_write_ready = io_ll_write_ready_0;
endmodule
module RegisterReadXbar (
	io_in_0_req_ready,
	io_in_0_req_valid,
	io_in_0_req_bits_eg,
	io_in_0_req_bits_oldest,
	io_in_0_resp,
	io_out_0_req_ready,
	io_out_0_req_valid,
	io_out_0_req_bits_eg,
	io_out_0_resp,
	io_out_1_req_ready,
	io_out_1_req_valid,
	io_out_1_req_bits_eg,
	io_out_1_resp
);
	output wire io_in_0_req_ready;
	input io_in_0_req_valid;
	input [5:0] io_in_0_req_bits_eg;
	input io_in_0_req_bits_oldest;
	output wire [127:0] io_in_0_resp;
	input io_out_0_req_ready;
	output wire io_out_0_req_valid;
	output wire [5:0] io_out_0_req_bits_eg;
	input [127:0] io_out_0_resp;
	input io_out_1_req_ready;
	output wire io_out_1_req_valid;
	output wire [5:0] io_out_1_req_bits_eg;
	input [127:0] io_out_1_resp;
	wire _arbs_1_io_in_0_ready;
	wire _arbs_0_io_in_0_ready;
	wire [5:0] arbs_1_io_in_0_bits_eg = {1'h0, io_in_0_req_bits_eg[5:1]};
	OldestRRArbiter arbs_0(
		.io_in_0_ready(_arbs_0_io_in_0_ready),
		.io_in_0_valid(io_in_0_req_valid & ~io_in_0_req_bits_eg[0]),
		.io_in_0_bits_eg(arbs_1_io_in_0_bits_eg),
		.io_in_0_bits_oldest(io_in_0_req_bits_oldest),
		.io_out_ready(io_out_0_req_ready),
		.io_out_valid(io_out_0_req_valid),
		.io_out_bits_eg(io_out_0_req_bits_eg)
	);
	OldestRRArbiter arbs_1(
		.io_in_0_ready(_arbs_1_io_in_0_ready),
		.io_in_0_valid(io_in_0_req_valid & io_in_0_req_bits_eg[0]),
		.io_in_0_bits_eg(arbs_1_io_in_0_bits_eg),
		.io_in_0_bits_oldest(io_in_0_req_bits_oldest),
		.io_out_ready(io_out_1_req_ready),
		.io_out_valid(io_out_1_req_valid),
		.io_out_bits_eg(io_out_1_req_bits_eg)
	);
	assign io_in_0_req_ready = (~io_in_0_req_bits_eg[0] & _arbs_0_io_in_0_ready) | (io_in_0_req_bits_eg[0] & _arbs_1_io_in_0_ready);
	assign io_in_0_resp = (io_in_0_req_bits_eg[0] ? 128'h00000000000000000000000000000000 : io_out_0_resp) | (io_in_0_req_bits_eg[0] ? io_out_1_resp : 128'h00000000000000000000000000000000);
endmodule
module RegisterReadXbar_7 (
	clock,
	io_in_0_req_ready,
	io_in_0_req_valid,
	io_in_0_req_bits_eg,
	io_in_0_req_bits_oldest,
	io_in_0_resp,
	io_in_1_req_ready,
	io_in_1_req_valid,
	io_in_1_req_bits_eg,
	io_in_1_req_bits_oldest,
	io_in_1_resp,
	io_in_2_req_ready,
	io_in_2_req_valid,
	io_in_2_req_bits_eg,
	io_in_2_req_bits_oldest,
	io_in_2_resp,
	io_in_3_req_ready,
	io_in_3_req_valid,
	io_in_3_req_bits_eg,
	io_in_3_resp,
	io_out_0_req_ready,
	io_out_0_req_bits_eg,
	io_out_0_resp,
	io_out_1_req_ready,
	io_out_1_req_bits_eg,
	io_out_1_resp
);
	input clock;
	output wire io_in_0_req_ready;
	input io_in_0_req_valid;
	input [5:0] io_in_0_req_bits_eg;
	input io_in_0_req_bits_oldest;
	output wire [127:0] io_in_0_resp;
	output wire io_in_1_req_ready;
	input io_in_1_req_valid;
	input [5:0] io_in_1_req_bits_eg;
	input io_in_1_req_bits_oldest;
	output wire [127:0] io_in_1_resp;
	output wire io_in_2_req_ready;
	input io_in_2_req_valid;
	input [5:0] io_in_2_req_bits_eg;
	input io_in_2_req_bits_oldest;
	output wire [127:0] io_in_2_resp;
	output wire io_in_3_req_ready;
	input io_in_3_req_valid;
	input [5:0] io_in_3_req_bits_eg;
	output wire [127:0] io_in_3_resp;
	input io_out_0_req_ready;
	output wire [5:0] io_out_0_req_bits_eg;
	input [127:0] io_out_0_resp;
	input io_out_1_req_ready;
	output wire [5:0] io_out_1_req_bits_eg;
	input [127:0] io_out_1_resp;
	wire _arbs_1_io_in_0_ready;
	wire _arbs_1_io_in_1_ready;
	wire _arbs_1_io_in_2_ready;
	wire _arbs_1_io_in_3_ready;
	wire _arbs_0_io_in_0_ready;
	wire _arbs_0_io_in_1_ready;
	wire _arbs_0_io_in_2_ready;
	wire _arbs_0_io_in_3_ready;
	wire [5:0] arbs_1_io_in_0_bits_eg = {1'h0, io_in_0_req_bits_eg[5:1]};
	wire [5:0] arbs_1_io_in_1_bits_eg = {1'h0, io_in_1_req_bits_eg[5:1]};
	wire [5:0] arbs_1_io_in_2_bits_eg = {1'h0, io_in_2_req_bits_eg[5:1]};
	wire [5:0] arbs_1_io_in_3_bits_eg = {1'h0, io_in_3_req_bits_eg[5:1]};
	OldestRRArbiter_14 arbs_0(
		.clock(clock),
		.io_in_0_ready(_arbs_0_io_in_0_ready),
		.io_in_0_valid(io_in_0_req_valid & ~io_in_0_req_bits_eg[0]),
		.io_in_0_bits_eg(arbs_1_io_in_0_bits_eg),
		.io_in_0_bits_oldest(io_in_0_req_bits_oldest),
		.io_in_1_ready(_arbs_0_io_in_1_ready),
		.io_in_1_valid(io_in_1_req_valid & ~io_in_1_req_bits_eg[0]),
		.io_in_1_bits_eg(arbs_1_io_in_1_bits_eg),
		.io_in_1_bits_oldest(io_in_1_req_bits_oldest),
		.io_in_2_ready(_arbs_0_io_in_2_ready),
		.io_in_2_valid(io_in_2_req_valid & ~io_in_2_req_bits_eg[0]),
		.io_in_2_bits_eg(arbs_1_io_in_2_bits_eg),
		.io_in_2_bits_oldest(io_in_2_req_bits_oldest),
		.io_in_3_ready(_arbs_0_io_in_3_ready),
		.io_in_3_valid(io_in_3_req_valid & ~io_in_3_req_bits_eg[0]),
		.io_in_3_bits_eg(arbs_1_io_in_3_bits_eg),
		.io_out_ready(io_out_0_req_ready),
		.io_out_bits_eg(io_out_0_req_bits_eg)
	);
	OldestRRArbiter_14 arbs_1(
		.clock(clock),
		.io_in_0_ready(_arbs_1_io_in_0_ready),
		.io_in_0_valid(io_in_0_req_valid & io_in_0_req_bits_eg[0]),
		.io_in_0_bits_eg(arbs_1_io_in_0_bits_eg),
		.io_in_0_bits_oldest(io_in_0_req_bits_oldest),
		.io_in_1_ready(_arbs_1_io_in_1_ready),
		.io_in_1_valid(io_in_1_req_valid & io_in_1_req_bits_eg[0]),
		.io_in_1_bits_eg(arbs_1_io_in_1_bits_eg),
		.io_in_1_bits_oldest(io_in_1_req_bits_oldest),
		.io_in_2_ready(_arbs_1_io_in_2_ready),
		.io_in_2_valid(io_in_2_req_valid & io_in_2_req_bits_eg[0]),
		.io_in_2_bits_eg(arbs_1_io_in_2_bits_eg),
		.io_in_2_bits_oldest(io_in_2_req_bits_oldest),
		.io_in_3_ready(_arbs_1_io_in_3_ready),
		.io_in_3_valid(io_in_3_req_valid & io_in_3_req_bits_eg[0]),
		.io_in_3_bits_eg(arbs_1_io_in_3_bits_eg),
		.io_out_ready(io_out_1_req_ready),
		.io_out_bits_eg(io_out_1_req_bits_eg)
	);
	assign io_in_0_req_ready = (~io_in_0_req_bits_eg[0] & _arbs_0_io_in_0_ready) | (io_in_0_req_bits_eg[0] & _arbs_1_io_in_0_ready);
	assign io_in_0_resp = (io_in_0_req_bits_eg[0] ? 128'h00000000000000000000000000000000 : io_out_0_resp) | (io_in_0_req_bits_eg[0] ? io_out_1_resp : 128'h00000000000000000000000000000000);
	assign io_in_1_req_ready = (~io_in_1_req_bits_eg[0] & _arbs_0_io_in_1_ready) | (io_in_1_req_bits_eg[0] & _arbs_1_io_in_1_ready);
	assign io_in_1_resp = (io_in_1_req_bits_eg[0] ? 128'h00000000000000000000000000000000 : io_out_0_resp) | (io_in_1_req_bits_eg[0] ? io_out_1_resp : 128'h00000000000000000000000000000000);
	assign io_in_2_req_ready = (~io_in_2_req_bits_eg[0] & _arbs_0_io_in_2_ready) | (io_in_2_req_bits_eg[0] & _arbs_1_io_in_2_ready);
	assign io_in_2_resp = (io_in_2_req_bits_eg[0] ? 128'h00000000000000000000000000000000 : io_out_0_resp) | (io_in_2_req_bits_eg[0] ? io_out_1_resp : 128'h00000000000000000000000000000000);
	assign io_in_3_req_ready = (~io_in_3_req_bits_eg[0] & _arbs_0_io_in_3_ready) | (io_in_3_req_bits_eg[0] & _arbs_1_io_in_3_ready);
	assign io_in_3_resp = (io_in_3_req_bits_eg[0] ? 128'h00000000000000000000000000000000 : io_out_0_resp) | (io_in_3_req_bits_eg[0] ? io_out_1_resp : 128'h00000000000000000000000000000000);
endmodule
module RoundAnyRawFNToRecFN_ie11_is53_oe8_os24 (
	io_invalidExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [12:0] io_in_sExp;
	input [53:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [13:0] sAdjustedExp = {io_in_sExp[12], io_in_sExp} - 14'h0700;
	wire [8:0] _roundMask_T_1 = ~sAdjustedExp[8:0];
	wire [64:0] _GEN = {59'h000000000000000, _roundMask_T_1[5:0]};
	wire [64:0] roundMask_shift = $signed(65'sh10000000000000000 >>> _GEN);
	wire [64:0] roundMask_shift_1 = $signed(65'sh10000000000000000 >>> _GEN);
	wire [24:0] _roundMask_T_74 = (_roundMask_T_1[8] ? (_roundMask_T_1[7] ? {~(_roundMask_T_1[6] ? 22'h000000 : ~{roundMask_shift[42], roundMask_shift[43], roundMask_shift[44], roundMask_shift[45], roundMask_shift[46], roundMask_shift[47], roundMask_shift[48], roundMask_shift[49], roundMask_shift[50], roundMask_shift[51], roundMask_shift[52], roundMask_shift[53], roundMask_shift[54], roundMask_shift[55], roundMask_shift[56], roundMask_shift[57], roundMask_shift[58], roundMask_shift[59], roundMask_shift[60], roundMask_shift[61], roundMask_shift[62], roundMask_shift[63]}), 3'h7} : {22'h000000, (_roundMask_T_1[6] ? {roundMask_shift_1[0], roundMask_shift_1[1], roundMask_shift_1[2]} : 3'h0)}) : 25'h0000000);
	wire [25:0] _GEN_0 = {1'h1, ~_roundMask_T_74};
	wire [25:0] _GEN_1 = {_roundMask_T_74, 1'h1};
	wire [25:0] _roundPosBit_T = (io_in_sig[53:28] & _GEN_0) & _GEN_1;
	wire [25:0] _anyRoundExtra_T = {io_in_sig[52:28], |io_in_sig[27:0]} & _GEN_1;
	wire [51:0] _GEN_2 = {_roundPosBit_T, _anyRoundExtra_T};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [25:0] roundedSig = ((_overflow_roundMagUp_T & |_roundPosBit_T) | (roundMagUp & |_GEN_2) ? ({1'h0, io_in_sig[53:29] | _roundMask_T_74} + 26'h0000001) & ~((roundingMode_near_even & |_roundPosBit_T) & (_anyRoundExtra_T == 26'h0000000) ? {_roundMask_T_74, 1'h1} : 26'h0000000) : {1'h0, io_in_sig[53:29] & ~_roundMask_T_74} | (roundingMode_odd & |_GEN_2 ? _GEN_0 & _GEN_1 : 26'h0000000));
	wire [14:0] sRoundedExp = {sAdjustedExp[13], sAdjustedExp} + {13'h0000, roundedSig[25:24]};
	wire common_totalUnderflow = $signed(sRoundedExp) < 15'sh006b;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	wire commonCase = (~isNaNOut & ~io_in_isInf) & ~io_in_isZero;
	wire overflow = commonCase & ($signed(sRoundedExp[14:7]) > 8'sh02);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMinNonzeroMagOut = (commonCase & common_totalUnderflow) & (roundMagUp | roundingMode_odd);
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire notNaN_isInfOut = io_in_isInf | (overflow & overflow_roundMagUp);
	assign io_out = {~isNaNOut & io_in_sign, (((((((sRoundedExp[8:0] & ~(io_in_isZero | common_totalUnderflow ? 9'h1c0 : 9'h000)) & ~(pegMinNonzeroMagOut ? 9'h194 : 9'h000)) & {1'h1, ~pegMaxFiniteMagOut, 7'h7f}) & {2'h3, ~notNaN_isInfOut, 6'h3f}) | (pegMinNonzeroMagOut ? 9'h06b : 9'h000)) | (pegMaxFiniteMagOut ? 9'h17f : 9'h000)) | (notNaN_isInfOut ? 9'h180 : 9'h000)) | (isNaNOut ? 9'h1c0 : 9'h000), ((isNaNOut | io_in_isZero) | common_totalUnderflow ? {isNaNOut, 22'h000000} : roundedSig[22:0]) | {23 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {io_invalidExc, 1'h0, overflow, commonCase & (common_totalUnderflow | (((|_GEN_2 & ($signed(sAdjustedExp[13:8]) < 6'sh01)) & _roundMask_T_74[0]) & ~(((~_roundMask_T_74[1] & roundedSig[24]) & |_roundPosBit_T) & ((_overflow_roundMagUp_T & io_in_sig[28]) | (roundMagUp & |{io_in_sig[28], |io_in_sig[27:0]}))))), overflow | (commonCase & |{common_totalUnderflow, _roundPosBit_T, _anyRoundExtra_T})};
endmodule
module RoundAnyRawFNToRecFN_ie11_is55_oe11_os53 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [12:0] io_in_sExp;
	input [55:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [11:0] _roundMask_T_1 = ~io_in_sExp[11:0];
	wire [64:0] roundMask_shift = $signed(65'sh10000000000000000 >>> _roundMask_T_1[5:0]);
	wire [18:0] _GEN = {roundMask_shift[18:17], roundMask_shift[20:19], roundMask_shift[22:21], roundMask_shift[24:23], roundMask_shift[26:25], roundMask_shift[28:27], roundMask_shift[30:29], roundMask_shift[32:31], roundMask_shift[34:33], roundMask_shift[36]} & 19'h55555;
	wire [64:0] roundMask_shift_1 = $signed(65'sh10000000000000000 >>> _roundMask_T_1[5:0]);
	wire [53:0] _roundMask_T_128 = (_roundMask_T_1[11] ? (_roundMask_T_1[10] ? {~(((_roundMask_T_1[9] | _roundMask_T_1[8]) | _roundMask_T_1[7]) | _roundMask_T_1[6] ? 51'h0000000000000 : ~{roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], _GEN[18:15] | ({roundMask_shift[20:19], roundMask_shift[22:21]} & 4'h5), roundMask_shift[22], _GEN[13] | roundMask_shift[23], roundMask_shift[24], roundMask_shift[25], _GEN[10:7] | ({roundMask_shift[28:27], roundMask_shift[30:29]} & 4'h5), roundMask_shift[30], _GEN[5] | roundMask_shift[31], roundMask_shift[32], roundMask_shift[33], {_GEN[2:0], 1'h0} | ({roundMask_shift[36:35], roundMask_shift[38:37]} & 4'h5), roundMask_shift[38], roundMask_shift[39], roundMask_shift[40], roundMask_shift[41], roundMask_shift[42], roundMask_shift[43], roundMask_shift[44], roundMask_shift[45], roundMask_shift[46], roundMask_shift[47], roundMask_shift[48], roundMask_shift[49], roundMask_shift[50], roundMask_shift[51], roundMask_shift[52], roundMask_shift[53], roundMask_shift[54], roundMask_shift[55], roundMask_shift[56], roundMask_shift[57], roundMask_shift[58], roundMask_shift[59], roundMask_shift[60], roundMask_shift[61], roundMask_shift[62], roundMask_shift[63]}), 3'h7} : {51'h0000000000000, (((_roundMask_T_1[9] & _roundMask_T_1[8]) & _roundMask_T_1[7]) & _roundMask_T_1[6] ? {roundMask_shift_1[0], roundMask_shift_1[1], roundMask_shift_1[2]} : 3'h0)}) : 54'h00000000000000);
	wire _common_underflow_T_4 = _roundMask_T_128[0] | io_in_sig[55];
	wire [54:0] _GEN_0 = {1'h1, ~_roundMask_T_128[53:1], ~_common_underflow_T_4};
	wire [54:0] _GEN_1 = {_roundMask_T_128[53:1], _common_underflow_T_4, 1'h1};
	wire [54:0] _roundPosBit_T = (io_in_sig[55:1] & _GEN_0) & _GEN_1;
	wire [54:0] _anyRoundExtra_T = io_in_sig[54:0] & _GEN_1;
	wire [109:0] _GEN_2 = {_roundPosBit_T, _anyRoundExtra_T};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [54:0] roundedSig = ((_overflow_roundMagUp_T & |_roundPosBit_T) | (roundMagUp & |_GEN_2) ? ({1'h0, io_in_sig[55:2] | {_roundMask_T_128[53:1], _common_underflow_T_4}} + 55'h00000000000001) & ~((roundingMode_near_even & |_roundPosBit_T) & (_anyRoundExtra_T == 55'h00000000000000) ? {_roundMask_T_128[53:1], _common_underflow_T_4, 1'h1} : 55'h00000000000000) : {1'h0, io_in_sig[55:2] & {~_roundMask_T_128[53:1], ~_common_underflow_T_4}} | (roundingMode_odd & |_GEN_2 ? _GEN_0 & _GEN_1 : 55'h00000000000000));
	wire [13:0] sRoundedExp = {io_in_sExp[12], io_in_sExp} + {12'h000, roundedSig[54:53]};
	wire common_totalUnderflow = $signed(sRoundedExp) < 14'sh03ce;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	wire notNaN_isSpecialInfOut = io_infiniteExc | io_in_isInf;
	wire commonCase = (~isNaNOut & ~notNaN_isSpecialInfOut) & ~io_in_isZero;
	wire overflow = commonCase & ($signed(sRoundedExp[13:10]) > 4'sh2);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMinNonzeroMagOut = (commonCase & common_totalUnderflow) & (roundMagUp | roundingMode_odd);
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire notNaN_isInfOut = notNaN_isSpecialInfOut | (overflow & overflow_roundMagUp);
	assign io_out = {~isNaNOut & io_in_sign, (((((((sRoundedExp[11:0] & ~(io_in_isZero | common_totalUnderflow ? 12'he00 : 12'h000)) & ~(pegMinNonzeroMagOut ? 12'hc31 : 12'h000)) & {1'h1, ~pegMaxFiniteMagOut, 10'h3ff}) & {2'h3, ~notNaN_isInfOut, 9'h1ff}) | (pegMinNonzeroMagOut ? 12'h3ce : 12'h000)) | (pegMaxFiniteMagOut ? 12'hbff : 12'h000)) | (notNaN_isInfOut ? 12'hc00 : 12'h000)) | (isNaNOut ? 12'he00 : 12'h000), ((isNaNOut | io_in_isZero) | common_totalUnderflow ? {isNaNOut, 51'h0000000000000} : (io_in_sig[55] ? roundedSig[52:1] : roundedSig[51:0])) | {52 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {io_invalidExc, io_infiniteExc, overflow, commonCase & (common_totalUnderflow | (((|_GEN_2 & (io_in_sExp[12:11] != 2'h1)) & (io_in_sig[55] ? _roundMask_T_128[1] : _common_underflow_T_4)) & ~(((~(io_in_sig[55] ? _roundMask_T_128[2] : _roundMask_T_128[1]) & (io_in_sig[55] ? roundedSig[54] : roundedSig[53])) & |_roundPosBit_T) & ((_overflow_roundMagUp_T & (io_in_sig[55] ? io_in_sig[2] : io_in_sig[1])) | (roundMagUp & |{io_in_sig[55] & io_in_sig[2], io_in_sig[1:0]}))))), overflow | (commonCase & |{common_totalUnderflow, _roundPosBit_T, _anyRoundExtra_T})};
endmodule
module RoundAnyRawFNToRecFN_ie5_is11_oe8_os24 (
	io_invalidExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [6:0] io_in_sExp;
	input [11:0] io_in_sig;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	assign io_out = {~isNaNOut & io_in_sign, (((({{2 {io_in_sExp[6]}}, io_in_sExp} + 9'h0e0) & ~(io_in_isZero ? 9'h1c0 : 9'h000)) & {2'h3, ~io_in_isInf, 6'h3f}) | (io_in_isInf ? 9'h180 : 9'h000)) | (isNaNOut ? 9'h1c0 : 9'h000), (isNaNOut | io_in_isZero ? {isNaNOut, 22'h000000} : {io_in_sig[9:0], 13'h0000})};
	assign io_exceptionFlags = {io_invalidExc, 4'h0};
endmodule
module RoundAnyRawFNToRecFN_ie5_is13_oe5_os11 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [6:0] io_in_sExp;
	input [13:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [64:0] roundMask_shift = $signed(65'sh10000000000000000 >>> ~io_in_sExp[5:0]);
	wire _common_underflow_T_4 = roundMask_shift[18] | io_in_sig[13];
	wire [12:0] _GEN = {1'h1, ~roundMask_shift[7], ~roundMask_shift[8], ~roundMask_shift[9], ~roundMask_shift[10], ~roundMask_shift[11], ~roundMask_shift[12], ~roundMask_shift[13], ~roundMask_shift[14], ~roundMask_shift[15], ~roundMask_shift[16], ~roundMask_shift[17], ~_common_underflow_T_4};
	wire [12:0] _GEN_0 = {roundMask_shift[7], roundMask_shift[8], roundMask_shift[9], roundMask_shift[10], roundMask_shift[11], roundMask_shift[12], roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], _common_underflow_T_4, 1'h1};
	wire [12:0] _roundPosBit_T = (io_in_sig[13:1] & _GEN) & _GEN_0;
	wire [12:0] _anyRoundExtra_T = io_in_sig[12:0] & _GEN_0;
	wire [25:0] _GEN_1 = {_roundPosBit_T, _anyRoundExtra_T};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [12:0] roundedSig = ((_overflow_roundMagUp_T & |_roundPosBit_T) | (roundMagUp & |_GEN_1) ? ({1'h0, io_in_sig[13:2] | {roundMask_shift[7], roundMask_shift[8], roundMask_shift[9], roundMask_shift[10], roundMask_shift[11], roundMask_shift[12], roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], _common_underflow_T_4}} + 13'h0001) & ~((roundingMode_near_even & |_roundPosBit_T) & (_anyRoundExtra_T == 13'h0000) ? {roundMask_shift[7], roundMask_shift[8], roundMask_shift[9], roundMask_shift[10], roundMask_shift[11], roundMask_shift[12], roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], _common_underflow_T_4, 1'h1} : 13'h0000) : {1'h0, io_in_sig[13:2] & {~roundMask_shift[7], ~roundMask_shift[8], ~roundMask_shift[9], ~roundMask_shift[10], ~roundMask_shift[11], ~roundMask_shift[12], ~roundMask_shift[13], ~roundMask_shift[14], ~roundMask_shift[15], ~roundMask_shift[16], ~roundMask_shift[17], ~_common_underflow_T_4}} | (roundingMode_odd & |_GEN_1 ? _GEN & _GEN_0 : 13'h0000));
	wire [7:0] sRoundedExp = {io_in_sExp[6], io_in_sExp} + {6'h00, roundedSig[12:11]};
	wire common_totalUnderflow = $signed(sRoundedExp) < 8'sh08;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	wire notNaN_isSpecialInfOut = io_infiniteExc | io_in_isInf;
	wire commonCase = (~isNaNOut & ~notNaN_isSpecialInfOut) & ~io_in_isZero;
	wire overflow = commonCase & ($signed(sRoundedExp[7:4]) > 4'sh2);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMinNonzeroMagOut = (commonCase & common_totalUnderflow) & (roundMagUp | roundingMode_odd);
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire notNaN_isInfOut = notNaN_isSpecialInfOut | (overflow & overflow_roundMagUp);
	assign io_out = {~isNaNOut & io_in_sign, (((((((sRoundedExp[5:0] & ~(io_in_isZero | common_totalUnderflow ? 6'h38 : 6'h00)) & ~(pegMinNonzeroMagOut ? 6'h37 : 6'h00)) & {1'h1, ~pegMaxFiniteMagOut, 4'hf}) & {2'h3, ~notNaN_isInfOut, 3'h7}) | {2'h0, pegMinNonzeroMagOut, 3'h0}) | (pegMaxFiniteMagOut ? 6'h2f : 6'h00)) | (notNaN_isInfOut ? 6'h30 : 6'h00)) | (isNaNOut ? 6'h38 : 6'h00), ((isNaNOut | io_in_isZero) | common_totalUnderflow ? {isNaNOut, 9'h000} : (io_in_sig[13] ? roundedSig[10:1] : roundedSig[9:0])) | {10 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {io_invalidExc, io_infiniteExc, overflow, commonCase & (common_totalUnderflow | (((|_GEN_1 & (io_in_sExp[6:5] != 2'h1)) & (io_in_sig[13] ? roundMask_shift[17] : _common_underflow_T_4)) & ~(((~(io_in_sig[13] ? roundMask_shift[16] : roundMask_shift[17]) & (io_in_sig[13] ? roundedSig[12] : roundedSig[11])) & |_roundPosBit_T) & ((_overflow_roundMagUp_T & (io_in_sig[13] ? io_in_sig[2] : io_in_sig[1])) | (roundMagUp & |{io_in_sig[13] & io_in_sig[2], io_in_sig[1:0]}))))), overflow | (commonCase & |{common_totalUnderflow, _roundPosBit_T, _anyRoundExtra_T})};
endmodule
module RoundAnyRawFNToRecFN_ie5_is16_oe5_os11 (
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_in_isZero;
	input io_in_sign;
	input [6:0] io_in_sExp;
	input [16:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [1:0] _GEN = {io_in_sig[4], |io_in_sig[3:0]};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [12:0] roundedSig = ((_overflow_roundMagUp_T & io_in_sig[4]) | (roundMagUp & |_GEN) ? ({1'h0, io_in_sig[16:5]} + 13'h0001) & {12'hfff, ~((roundingMode_near_even & io_in_sig[4]) & ~(|io_in_sig[3:0]))} : {1'h0, io_in_sig[16:6], io_in_sig[5] | ((io_roundingMode == 3'h6) & |_GEN)});
	wire [7:0] sRoundedExp = {io_in_sExp[6], io_in_sExp} + {6'h00, roundedSig[12:11]};
	wire overflow = ~io_in_isZero & ($signed(sRoundedExp[7:4]) > 4'sh2);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire _notNaN_isInfOut_T = overflow & overflow_roundMagUp;
	assign io_out = {io_in_sign, ((((sRoundedExp[5:0] & ~(io_in_isZero ? 6'h38 : 6'h00)) & {1'h1, ~pegMaxFiniteMagOut, 4'hf}) & {2'h3, ~_notNaN_isInfOut_T, 3'h7}) | (pegMaxFiniteMagOut ? 6'h2f : 6'h00)) | (_notNaN_isInfOut_T ? 6'h30 : 6'h00), (io_in_isZero ? 10'h000 : roundedSig[9:0]) | {10 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {2'h0, overflow, 1'h0, overflow | (~io_in_isZero & |_GEN)};
endmodule
module RoundAnyRawFNToRecFN_ie6_is32_oe5_os11 (
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_in_isZero;
	input io_in_sign;
	input [7:0] io_in_sExp;
	input [32:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [8:0] sAdjustedExp = {io_in_sExp[7], io_in_sExp} - 9'h020;
	wire [1:0] _GEN = {io_in_sig[20], |io_in_sig[19:0]};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [12:0] roundedSig = ((_overflow_roundMagUp_T & io_in_sig[20]) | (roundMagUp & |_GEN) ? ({1'h0, io_in_sig[32:21]} + 13'h0001) & {12'hfff, ~((roundingMode_near_even & io_in_sig[20]) & ~(|io_in_sig[19:0]))} : {1'h0, io_in_sig[32:22], io_in_sig[21] | ((io_roundingMode == 3'h6) & |_GEN)});
	wire [9:0] sRoundedExp = {sAdjustedExp[8], sAdjustedExp} + {8'h00, roundedSig[12:11]};
	wire overflow = ~io_in_isZero & ($signed(sRoundedExp[9:4]) > 6'sh02);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire _notNaN_isInfOut_T = overflow & overflow_roundMagUp;
	assign io_out = {io_in_sign, ((((sRoundedExp[5:0] & ~(io_in_isZero ? 6'h38 : 6'h00)) & {1'h1, ~pegMaxFiniteMagOut, 4'hf}) & {2'h3, ~_notNaN_isInfOut_T, 3'h7}) | (pegMaxFiniteMagOut ? 6'h2f : 6'h00)) | (_notNaN_isInfOut_T ? 6'h30 : 6'h00), (io_in_isZero ? 10'h000 : roundedSig[9:0]) | {10 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {2'h0, overflow, 1'h0, overflow | (~io_in_isZero & |_GEN)};
endmodule
module RoundAnyRawFNToRecFN_ie6_is32_oe8_os24 (
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_in_isZero;
	input io_in_sign;
	input [7:0] io_in_sExp;
	input [32:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire [1:0] _GEN = {io_in_sig[7], |io_in_sig[6:0]};
	wire [25:0] roundedSig = (((roundingMode_near_even | (io_roundingMode == 3'h4)) & io_in_sig[7]) | ((((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign)) & |_GEN) ? ({1'h0, io_in_sig[32:8]} + 26'h0000001) & {25'h1ffffff, ~((roundingMode_near_even & io_in_sig[7]) & ~(|io_in_sig[6:0]))} : {1'h0, io_in_sig[32:9], io_in_sig[8] | ((io_roundingMode == 3'h6) & |_GEN)});
	assign io_out = {io_in_sign, (({io_in_sExp[7], io_in_sExp} + {7'h00, roundedSig[25:24]}) + 9'h0c0) & ~(io_in_isZero ? 9'h1c0 : 9'h000), (io_in_isZero ? 23'h000000 : roundedSig[22:0])};
	assign io_exceptionFlags = {4'h0, ~io_in_isZero & |_GEN};
endmodule
module RoundAnyRawFNToRecFN_ie7_is64_oe11_os53 (
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_in_isZero;
	input io_in_sign;
	input [8:0] io_in_sExp;
	input [64:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire [1:0] _GEN = {io_in_sig[10], |io_in_sig[9:0]};
	wire [54:0] roundedSig = (((roundingMode_near_even | (io_roundingMode == 3'h4)) & io_in_sig[10]) | ((((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign)) & |_GEN) ? ({1'h0, io_in_sig[64:11]} + 55'h00000000000001) & {54'h3fffffffffffff, ~((roundingMode_near_even & io_in_sig[10]) & ~(|io_in_sig[9:0]))} : {1'h0, io_in_sig[64:12], io_in_sig[11] | ((io_roundingMode == 3'h6) & |_GEN)});
	assign io_out = {io_in_sign, (({{3 {io_in_sExp[8]}}, io_in_sExp} + {10'h000, roundedSig[54:53]}) + 12'h780) & ~(io_in_isZero ? 12'he00 : 12'h000), (io_in_isZero ? 52'h0000000000000 : roundedSig[51:0])};
	assign io_exceptionFlags = {4'h0, ~io_in_isZero & |_GEN};
endmodule
module RoundAnyRawFNToRecFN_ie7_is64_oe8_os24 (
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_in_isZero;
	input io_in_sign;
	input [8:0] io_in_sExp;
	input [64:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire [1:0] _GEN = {io_in_sig[39], |io_in_sig[38:0]};
	wire [25:0] roundedSig = (((roundingMode_near_even | (io_roundingMode == 3'h4)) & io_in_sig[39]) | ((((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign)) & |_GEN) ? ({1'h0, io_in_sig[64:40]} + 26'h0000001) & {25'h1ffffff, ~((roundingMode_near_even & io_in_sig[39]) & ~(|io_in_sig[38:0]))} : {1'h0, io_in_sig[64:41], io_in_sig[40] | ((io_roundingMode == 3'h6) & |_GEN)});
	assign io_out = {io_in_sign, ((io_in_sExp + {7'h00, roundedSig[25:24]}) + 9'h080) & ~(io_in_isZero ? 9'h1c0 : 9'h000), (io_in_isZero ? 23'h000000 : roundedSig[22:0])};
	assign io_exceptionFlags = {4'h0, ~io_in_isZero & |_GEN};
endmodule
module RoundAnyRawFNToRecFN_ie8_is24_oe11_os53 (
	io_invalidExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [9:0] io_in_sExp;
	input [24:0] io_in_sig;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	assign io_out = {~isNaNOut & io_in_sign, (((({{2 {io_in_sExp[9]}}, io_in_sExp} + 12'h700) & ~(io_in_isZero ? 12'he00 : 12'h000)) & {2'h3, ~io_in_isInf, 9'h1ff}) | (io_in_isInf ? 12'hc00 : 12'h000)) | (isNaNOut ? 12'he00 : 12'h000), (isNaNOut | io_in_isZero ? {isNaNOut, 51'h0000000000000} : {io_in_sig[22:0], 29'h00000000})};
	assign io_exceptionFlags = {io_invalidExc, 4'h0};
endmodule
module RoundAnyRawFNToRecFN_ie8_is24_oe5_os11 (
	io_invalidExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [9:0] io_in_sExp;
	input [24:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [10:0] sAdjustedExp = {io_in_sExp[9], io_in_sExp} - 11'h0e0;
	wire [64:0] roundMask_shift = $signed(65'sh10000000000000000 >>> ~sAdjustedExp[5:0]);
	wire [12:0] _GEN = {1'h1, ~roundMask_shift[7], ~roundMask_shift[8], ~roundMask_shift[9], ~roundMask_shift[10], ~roundMask_shift[11], ~roundMask_shift[12], ~roundMask_shift[13], ~roundMask_shift[14], ~roundMask_shift[15], ~roundMask_shift[16], ~roundMask_shift[17], ~roundMask_shift[18]};
	wire [12:0] _GEN_0 = {roundMask_shift[7], roundMask_shift[8], roundMask_shift[9], roundMask_shift[10], roundMask_shift[11], roundMask_shift[12], roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], roundMask_shift[18], 1'h1};
	wire [12:0] _roundPosBit_T = (io_in_sig[24:12] & _GEN) & _GEN_0;
	wire [12:0] _anyRoundExtra_T = {io_in_sig[23:12], |io_in_sig[11:0]} & _GEN_0;
	wire [25:0] _GEN_1 = {_roundPosBit_T, _anyRoundExtra_T};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [12:0] roundedSig = ((_overflow_roundMagUp_T & |_roundPosBit_T) | (roundMagUp & |_GEN_1) ? ({1'h0, io_in_sig[24] | roundMask_shift[7], io_in_sig[23] | roundMask_shift[8], io_in_sig[22] | roundMask_shift[9], io_in_sig[21] | roundMask_shift[10], io_in_sig[20] | roundMask_shift[11], io_in_sig[19] | roundMask_shift[12], io_in_sig[18] | roundMask_shift[13], io_in_sig[17] | roundMask_shift[14], io_in_sig[16] | roundMask_shift[15], io_in_sig[15] | roundMask_shift[16], io_in_sig[14] | roundMask_shift[17], io_in_sig[13] | roundMask_shift[18]} + 13'h0001) & ~((roundingMode_near_even & |_roundPosBit_T) & (_anyRoundExtra_T == 13'h0000) ? {roundMask_shift[7], roundMask_shift[8], roundMask_shift[9], roundMask_shift[10], roundMask_shift[11], roundMask_shift[12], roundMask_shift[13], roundMask_shift[14], roundMask_shift[15], roundMask_shift[16], roundMask_shift[17], roundMask_shift[18], 1'h1} : 13'h0000) : {1'h0, io_in_sig[24:13] & {~roundMask_shift[7], ~roundMask_shift[8], ~roundMask_shift[9], ~roundMask_shift[10], ~roundMask_shift[11], ~roundMask_shift[12], ~roundMask_shift[13], ~roundMask_shift[14], ~roundMask_shift[15], ~roundMask_shift[16], ~roundMask_shift[17], ~roundMask_shift[18]}} | (roundingMode_odd & |_GEN_1 ? _GEN & _GEN_0 : 13'h0000));
	wire [11:0] sRoundedExp = {sAdjustedExp[10], sAdjustedExp} + {10'h000, roundedSig[12:11]};
	wire common_totalUnderflow = $signed(sRoundedExp) < 12'sh008;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	wire commonCase = (~isNaNOut & ~io_in_isInf) & ~io_in_isZero;
	wire overflow = commonCase & ($signed(sRoundedExp[11:4]) > 8'sh02);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMinNonzeroMagOut = (commonCase & common_totalUnderflow) & (roundMagUp | roundingMode_odd);
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire notNaN_isInfOut = io_in_isInf | (overflow & overflow_roundMagUp);
	assign io_out = {~isNaNOut & io_in_sign, (((((((sRoundedExp[5:0] & ~(io_in_isZero | common_totalUnderflow ? 6'h38 : 6'h00)) & ~(pegMinNonzeroMagOut ? 6'h37 : 6'h00)) & {1'h1, ~pegMaxFiniteMagOut, 4'hf}) & {2'h3, ~notNaN_isInfOut, 3'h7}) | {2'h0, pegMinNonzeroMagOut, 3'h0}) | (pegMaxFiniteMagOut ? 6'h2f : 6'h00)) | (notNaN_isInfOut ? 6'h30 : 6'h00)) | (isNaNOut ? 6'h38 : 6'h00), ((isNaNOut | io_in_isZero) | common_totalUnderflow ? {isNaNOut, 9'h000} : roundedSig[9:0]) | {10 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {io_invalidExc, 1'h0, overflow, commonCase & (common_totalUnderflow | (((|_GEN_1 & ($signed(sAdjustedExp[10:5]) < 6'sh01)) & roundMask_shift[18]) & ~(((~roundMask_shift[17] & roundedSig[11]) & |_roundPosBit_T) & ((_overflow_roundMagUp_T & io_in_sig[12]) | (roundMagUp & |{io_in_sig[12], |io_in_sig[11:0]}))))), overflow | (commonCase & |{common_totalUnderflow, _roundPosBit_T, _anyRoundExtra_T})};
endmodule
module RoundAnyRawFNToRecFN_ie8_is26_oe8_os24 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [9:0] io_in_sExp;
	input [26:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	wire roundingMode_near_even = io_roundingMode == 3'h0;
	wire roundingMode_odd = io_roundingMode == 3'h6;
	wire roundMagUp = ((io_roundingMode == 3'h2) & io_in_sign) | ((io_roundingMode == 3'h3) & ~io_in_sign);
	wire [8:0] _roundMask_T_1 = ~io_in_sExp[8:0];
	wire [64:0] _GEN = {59'h000000000000000, _roundMask_T_1[5:0]};
	wire [64:0] roundMask_shift = $signed(65'sh10000000000000000 >>> _GEN);
	wire [64:0] roundMask_shift_1 = $signed(65'sh10000000000000000 >>> _GEN);
	wire [24:0] _roundMask_T_73 = (_roundMask_T_1[8] ? (_roundMask_T_1[7] ? {~(_roundMask_T_1[6] ? 22'h000000 : ~{roundMask_shift[42], roundMask_shift[43], roundMask_shift[44], roundMask_shift[45], roundMask_shift[46], roundMask_shift[47], roundMask_shift[48], roundMask_shift[49], roundMask_shift[50], roundMask_shift[51], roundMask_shift[52], roundMask_shift[53], roundMask_shift[54], roundMask_shift[55], roundMask_shift[56], roundMask_shift[57], roundMask_shift[58], roundMask_shift[59], roundMask_shift[60], roundMask_shift[61], roundMask_shift[62], roundMask_shift[63]}), 3'h7} : {22'h000000, (_roundMask_T_1[6] ? {roundMask_shift_1[0], roundMask_shift_1[1], roundMask_shift_1[2]} : 3'h0)}) : 25'h0000000);
	wire _common_underflow_T_4 = _roundMask_T_73[0] | io_in_sig[26];
	wire [25:0] _GEN_0 = {1'h1, ~_roundMask_T_73[24:1], ~_common_underflow_T_4};
	wire [25:0] _GEN_1 = {_roundMask_T_73[24:1], _common_underflow_T_4, 1'h1};
	wire [25:0] _roundPosBit_T = (io_in_sig[26:1] & _GEN_0) & _GEN_1;
	wire [25:0] _anyRoundExtra_T = io_in_sig[25:0] & _GEN_1;
	wire [51:0] _GEN_2 = {_roundPosBit_T, _anyRoundExtra_T};
	wire _overflow_roundMagUp_T = roundingMode_near_even | (io_roundingMode == 3'h4);
	wire [25:0] roundedSig = ((_overflow_roundMagUp_T & |_roundPosBit_T) | (roundMagUp & |_GEN_2) ? ({1'h0, io_in_sig[26:2] | {_roundMask_T_73[24:1], _common_underflow_T_4}} + 26'h0000001) & ~((roundingMode_near_even & |_roundPosBit_T) & (_anyRoundExtra_T == 26'h0000000) ? {_roundMask_T_73[24:1], _common_underflow_T_4, 1'h1} : 26'h0000000) : {1'h0, io_in_sig[26:2] & {~_roundMask_T_73[24:1], ~_common_underflow_T_4}} | (roundingMode_odd & |_GEN_2 ? _GEN_0 & _GEN_1 : 26'h0000000));
	wire [10:0] sRoundedExp = {io_in_sExp[9], io_in_sExp} + {9'h000, roundedSig[25:24]};
	wire common_totalUnderflow = $signed(sRoundedExp) < 11'sh06b;
	wire isNaNOut = io_invalidExc | io_in_isNaN;
	wire notNaN_isSpecialInfOut = io_infiniteExc | io_in_isInf;
	wire commonCase = (~isNaNOut & ~notNaN_isSpecialInfOut) & ~io_in_isZero;
	wire overflow = commonCase & ($signed(sRoundedExp[10:7]) > 4'sh2);
	wire overflow_roundMagUp = _overflow_roundMagUp_T | roundMagUp;
	wire pegMinNonzeroMagOut = (commonCase & common_totalUnderflow) & (roundMagUp | roundingMode_odd);
	wire pegMaxFiniteMagOut = overflow & ~overflow_roundMagUp;
	wire notNaN_isInfOut = notNaN_isSpecialInfOut | (overflow & overflow_roundMagUp);
	assign io_out = {~isNaNOut & io_in_sign, (((((((sRoundedExp[8:0] & ~(io_in_isZero | common_totalUnderflow ? 9'h1c0 : 9'h000)) & ~(pegMinNonzeroMagOut ? 9'h194 : 9'h000)) & {1'h1, ~pegMaxFiniteMagOut, 7'h7f}) & {2'h3, ~notNaN_isInfOut, 6'h3f}) | (pegMinNonzeroMagOut ? 9'h06b : 9'h000)) | (pegMaxFiniteMagOut ? 9'h17f : 9'h000)) | (notNaN_isInfOut ? 9'h180 : 9'h000)) | (isNaNOut ? 9'h1c0 : 9'h000), ((isNaNOut | io_in_isZero) | common_totalUnderflow ? {isNaNOut, 22'h000000} : (io_in_sig[26] ? roundedSig[23:1] : roundedSig[22:0])) | {23 {pegMaxFiniteMagOut}}};
	assign io_exceptionFlags = {io_invalidExc, io_infiniteExc, overflow, commonCase & (common_totalUnderflow | (((|_GEN_2 & (io_in_sExp[9:8] != 2'h1)) & (io_in_sig[26] ? _roundMask_T_73[1] : _common_underflow_T_4)) & ~(((~(io_in_sig[26] ? _roundMask_T_73[2] : _roundMask_T_73[1]) & (io_in_sig[26] ? roundedSig[25] : roundedSig[24])) & |_roundPosBit_T) & ((_overflow_roundMagUp_T & (io_in_sig[26] ? io_in_sig[2] : io_in_sig[1])) | (roundMagUp & |{io_in_sig[26] & io_in_sig[2], io_in_sig[1:0]}))))), overflow | (commonCase & |{common_totalUnderflow, _roundPosBit_T, _anyRoundExtra_T})};
endmodule
module RoundRawFNToRecFN_e11_s53 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [12:0] io_in_sExp;
	input [55:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [64:0] io_out;
	output wire [4:0] io_exceptionFlags;
	RoundAnyRawFNToRecFN_ie11_is55_oe11_os53 roundAnyRawFNToRecFN(
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_in_isNaN(io_in_isNaN),
		.io_in_isInf(io_in_isInf),
		.io_in_isZero(io_in_isZero),
		.io_in_sign(io_in_sign),
		.io_in_sExp(io_in_sExp),
		.io_in_sig(io_in_sig),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RoundRawFNToRecFN_e5_s11 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [6:0] io_in_sExp;
	input [13:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [16:0] io_out;
	output wire [4:0] io_exceptionFlags;
	RoundAnyRawFNToRecFN_ie5_is13_oe5_os11 roundAnyRawFNToRecFN(
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_in_isNaN(io_in_isNaN),
		.io_in_isInf(io_in_isInf),
		.io_in_isZero(io_in_isZero),
		.io_in_sign(io_in_sign),
		.io_in_sExp(io_in_sExp),
		.io_in_sig(io_in_sig),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module RoundRawFNToRecFN_e8_s24 (
	io_invalidExc,
	io_infiniteExc,
	io_in_isNaN,
	io_in_isInf,
	io_in_isZero,
	io_in_sign,
	io_in_sExp,
	io_in_sig,
	io_roundingMode,
	io_out,
	io_exceptionFlags
);
	input io_invalidExc;
	input io_infiniteExc;
	input io_in_isNaN;
	input io_in_isInf;
	input io_in_isZero;
	input io_in_sign;
	input [9:0] io_in_sExp;
	input [26:0] io_in_sig;
	input [2:0] io_roundingMode;
	output wire [32:0] io_out;
	output wire [4:0] io_exceptionFlags;
	RoundAnyRawFNToRecFN_ie8_is26_oe8_os24 roundAnyRawFNToRecFN(
		.io_invalidExc(io_invalidExc),
		.io_infiniteExc(io_infiniteExc),
		.io_in_isNaN(io_in_isNaN),
		.io_in_isInf(io_in_isInf),
		.io_in_isZero(io_in_isZero),
		.io_in_sign(io_in_sign),
		.io_in_sExp(io_in_sExp),
		.io_in_sig(io_in_sig),
		.io_roundingMode(io_roundingMode),
		.io_out(io_out),
		.io_exceptionFlags(io_exceptionFlags)
	);
endmodule
module SaturatedSumArray (
	io_sum_0,
	io_sum_1,
	io_sum_2,
	io_sum_3,
	io_sum_4,
	io_sum_5,
	io_sum_6,
	io_sum_7,
	io_sum_8,
	io_sum_9,
	io_sum_10,
	io_sum_11,
	io_sum_12,
	io_sum_13,
	io_sum_14,
	io_sum_15,
	io_carry_0,
	io_carry_1,
	io_carry_2,
	io_carry_3,
	io_carry_4,
	io_carry_5,
	io_carry_6,
	io_carry_7,
	io_carry_8,
	io_carry_9,
	io_carry_10,
	io_carry_11,
	io_carry_12,
	io_carry_13,
	io_carry_14,
	io_carry_15,
	io_in1_sign_0,
	io_in1_sign_1,
	io_in1_sign_2,
	io_in1_sign_3,
	io_in1_sign_4,
	io_in1_sign_5,
	io_in1_sign_6,
	io_in1_sign_7,
	io_in1_sign_8,
	io_in1_sign_9,
	io_in1_sign_10,
	io_in1_sign_11,
	io_in1_sign_12,
	io_in1_sign_13,
	io_in1_sign_14,
	io_in1_sign_15,
	io_in2_sign_0,
	io_in2_sign_1,
	io_in2_sign_2,
	io_in2_sign_3,
	io_in2_sign_4,
	io_in2_sign_5,
	io_in2_sign_6,
	io_in2_sign_7,
	io_in2_sign_8,
	io_in2_sign_9,
	io_in2_sign_10,
	io_in2_sign_11,
	io_in2_sign_12,
	io_in2_sign_13,
	io_in2_sign_14,
	io_in2_sign_15,
	io_sub,
	io_eew,
	io_signed,
	io_set_vxsat,
	io_out_0,
	io_out_1,
	io_out_2,
	io_out_3,
	io_out_4,
	io_out_5,
	io_out_6,
	io_out_7,
	io_out_8,
	io_out_9,
	io_out_10,
	io_out_11,
	io_out_12,
	io_out_13,
	io_out_14,
	io_out_15
);
	input [7:0] io_sum_0;
	input [7:0] io_sum_1;
	input [7:0] io_sum_2;
	input [7:0] io_sum_3;
	input [7:0] io_sum_4;
	input [7:0] io_sum_5;
	input [7:0] io_sum_6;
	input [7:0] io_sum_7;
	input [7:0] io_sum_8;
	input [7:0] io_sum_9;
	input [7:0] io_sum_10;
	input [7:0] io_sum_11;
	input [7:0] io_sum_12;
	input [7:0] io_sum_13;
	input [7:0] io_sum_14;
	input [7:0] io_sum_15;
	input io_carry_0;
	input io_carry_1;
	input io_carry_2;
	input io_carry_3;
	input io_carry_4;
	input io_carry_5;
	input io_carry_6;
	input io_carry_7;
	input io_carry_8;
	input io_carry_9;
	input io_carry_10;
	input io_carry_11;
	input io_carry_12;
	input io_carry_13;
	input io_carry_14;
	input io_carry_15;
	input io_in1_sign_0;
	input io_in1_sign_1;
	input io_in1_sign_2;
	input io_in1_sign_3;
	input io_in1_sign_4;
	input io_in1_sign_5;
	input io_in1_sign_6;
	input io_in1_sign_7;
	input io_in1_sign_8;
	input io_in1_sign_9;
	input io_in1_sign_10;
	input io_in1_sign_11;
	input io_in1_sign_12;
	input io_in1_sign_13;
	input io_in1_sign_14;
	input io_in1_sign_15;
	input io_in2_sign_0;
	input io_in2_sign_1;
	input io_in2_sign_2;
	input io_in2_sign_3;
	input io_in2_sign_4;
	input io_in2_sign_5;
	input io_in2_sign_6;
	input io_in2_sign_7;
	input io_in2_sign_8;
	input io_in2_sign_9;
	input io_in2_sign_10;
	input io_in2_sign_11;
	input io_in2_sign_12;
	input io_in2_sign_13;
	input io_in2_sign_14;
	input io_in2_sign_15;
	input io_sub;
	input [1:0] io_eew;
	input io_signed;
	output wire [15:0] io_set_vxsat;
	output wire [7:0] io_out_0;
	output wire [7:0] io_out_1;
	output wire [7:0] io_out_2;
	output wire [7:0] io_out_3;
	output wire [7:0] io_out_4;
	output wire [7:0] io_out_5;
	output wire [7:0] io_out_6;
	output wire [7:0] io_out_7;
	output wire [7:0] io_out_8;
	output wire [7:0] io_out_9;
	output wire [7:0] io_out_10;
	output wire [7:0] io_out_11;
	output wire [7:0] io_out_12;
	output wire [7:0] io_out_13;
	output wire [7:0] io_out_14;
	output wire [7:0] io_out_15;
	wire _unsigned_mask_T_34 = io_sub ^ io_carry_1;
	wire _unsigned_mask_T_60 = io_sub ^ io_carry_3;
	wire _unsigned_mask_T_36 = io_sub ^ io_carry_5;
	wire _unsigned_mask_T_74 = io_sub ^ io_carry_7;
	wire _unsigned_mask_T_38 = io_sub ^ io_carry_9;
	wire _unsigned_mask_T_62 = io_sub ^ io_carry_11;
	wire _unsigned_mask_T_40 = io_sub ^ io_carry_13;
	wire _unsigned_mask_T_75 = io_sub ^ io_carry_15;
	wire [127:0] _unsigned_clip_T_1 = (io_sub ? 128'h00000000000000000000000000000000 : 128'hffffffffffffffffffffffffffffffff);
	wire [15:0] vs2_sign = {io_in2_sign_15, io_in2_sign_14, io_in2_sign_13, io_in2_sign_12, io_in2_sign_11, io_in2_sign_10, io_in2_sign_9, io_in2_sign_8, io_in2_sign_7, io_in2_sign_6, io_in2_sign_5, io_in2_sign_4, io_in2_sign_3, io_in2_sign_2, io_in2_sign_1, io_in2_sign_0};
	wire [15:0] may_clip = ({16 {~io_sub}} ^ vs2_sign) ^ {io_in1_sign_15, io_in1_sign_14, io_in1_sign_13, io_in1_sign_12, io_in1_sign_11, io_in1_sign_10, io_in1_sign_9, io_in1_sign_8, io_in1_sign_7, io_in1_sign_6, io_in1_sign_5, io_in1_sign_4, io_in1_sign_3, io_in1_sign_2, io_in1_sign_1, io_in1_sign_0};
	wire [15:0] _clip_T = vs2_sign ^ {io_sum_15[7], io_sum_14[7], io_sum_13[7], io_sum_12[7], io_sum_11[7], io_sum_10[7], io_sum_9[7], io_sum_8[7], io_sum_7[7], io_sum_6[7], io_sum_5[7], io_sum_4[7], io_sum_3[7], io_sum_2[7], io_sum_1[7], io_sum_0[7]};
	wire [7:0] vs2_sign_1 = {io_in2_sign_15, io_in2_sign_13, io_in2_sign_11, io_in2_sign_9, io_in2_sign_7, io_in2_sign_5, io_in2_sign_3, io_in2_sign_1};
	wire [7:0] may_clip_1 = ({8 {~io_sub}} ^ vs2_sign_1) ^ {io_in1_sign_15, io_in1_sign_13, io_in1_sign_11, io_in1_sign_9, io_in1_sign_7, io_in1_sign_5, io_in1_sign_3, io_in1_sign_1};
	wire [7:0] _clip_T_1 = vs2_sign_1 ^ {io_sum_15[7], io_sum_13[7], io_sum_11[7], io_sum_9[7], io_sum_7[7], io_sum_5[7], io_sum_3[7], io_sum_1[7]};
	wire [3:0] vs2_sign_2 = {io_in2_sign_15, io_in2_sign_11, io_in2_sign_7, io_in2_sign_3};
	wire [3:0] may_clip_2 = ({4 {~io_sub}} ^ vs2_sign_2) ^ {io_in1_sign_15, io_in1_sign_11, io_in1_sign_7, io_in1_sign_3};
	wire [3:0] _clip_T_2 = vs2_sign_2 ^ {io_sum_15[7], io_sum_11[7], io_sum_7[7], io_sum_3[7]};
	wire [1:0] vs2_sign_3 = {io_in2_sign_15, io_in2_sign_7};
	wire [1:0] may_clip_3 = ({2 {~io_sub}} ^ vs2_sign_3) ^ {io_in1_sign_15, io_in1_sign_7};
	wire [1:0] _clip_T_3 = vs2_sign_3 ^ {io_sum_15[7], io_sum_7[7]};
	wire [511:0] _GEN = {(io_in2_sign_15 ? 64'h8000000000000000 : 64'h7fffffffffffffff), (io_in2_sign_7 ? 64'h8000000000000000 : 64'h7fffffffffffffff), (io_in2_sign_15 ? 32'h80000000 : 32'h7fffffff), (io_in2_sign_11 ? 32'h80000000 : 32'h7fffffff), (io_in2_sign_7 ? 32'h80000000 : 32'h7fffffff), (io_in2_sign_3 ? 32'h80000000 : 32'h7fffffff), (io_in2_sign_15 ? 16'h8000 : 16'h7fff), (io_in2_sign_13 ? 16'h8000 : 16'h7fff), (io_in2_sign_11 ? 16'h8000 : 16'h7fff), (io_in2_sign_9 ? 16'h8000 : 16'h7fff), (io_in2_sign_7 ? 16'h8000 : 16'h7fff), (io_in2_sign_5 ? 16'h8000 : 16'h7fff), (io_in2_sign_3 ? 16'h8000 : 16'h7fff), (io_in2_sign_1 ? 16'h8000 : 16'h7fff), (io_in2_sign_15 ? 8'h80 : 8'h7f), (io_in2_sign_14 ? 8'h80 : 8'h7f), (io_in2_sign_13 ? 8'h80 : 8'h7f), (io_in2_sign_12 ? 8'h80 : 8'h7f), (io_in2_sign_11 ? 8'h80 : 8'h7f), (io_in2_sign_10 ? 8'h80 : 8'h7f), (io_in2_sign_9 ? 8'h80 : 8'h7f), (io_in2_sign_8 ? 8'h80 : 8'h7f), (io_in2_sign_7 ? 8'h80 : 8'h7f), (io_in2_sign_6 ? 8'h80 : 8'h7f), (io_in2_sign_5 ? 8'h80 : 8'h7f), (io_in2_sign_4 ? 8'h80 : 8'h7f), (io_in2_sign_3 ? 8'h80 : 8'h7f), (io_in2_sign_2 ? 8'h80 : 8'h7f), (io_in2_sign_1 ? 8'h80 : 8'h7f), (io_in2_sign_0 ? 8'h80 : 8'h7f)};
	wire [63:0] _GEN_0 = {{8 {_clip_T_3[1] & may_clip_3[1]}}, {8 {_clip_T_3[0] & may_clip_3[0]}}, {4 {_clip_T_2[3] & may_clip_2[3]}}, {4 {_clip_T_2[2] & may_clip_2[2]}}, {4 {_clip_T_2[1] & may_clip_2[1]}}, {4 {_clip_T_2[0] & may_clip_2[0]}}, {2 {_clip_T_1[7] & may_clip_1[7]}}, {2 {_clip_T_1[6] & may_clip_1[6]}}, {2 {_clip_T_1[5] & may_clip_1[5]}}, {2 {_clip_T_1[4] & may_clip_1[4]}}, {2 {_clip_T_1[3] & may_clip_1[3]}}, {2 {_clip_T_1[2] & may_clip_1[2]}}, {2 {_clip_T_1[1] & may_clip_1[1]}}, {2 {_clip_T_1[0] & may_clip_1[0]}}, _clip_T[15] & may_clip[15], _clip_T[14] & may_clip[14], _clip_T[13] & may_clip[13], _clip_T[12] & may_clip[12], _clip_T[11] & may_clip[11], _clip_T[10] & may_clip[10], _clip_T[9] & may_clip[9], _clip_T[8] & may_clip[8], _clip_T[7] & may_clip[7], _clip_T[6] & may_clip[6], _clip_T[5] & may_clip[5], _clip_T[4] & may_clip[4], _clip_T[3] & may_clip[3], _clip_T[2] & may_clip[2], _clip_T[1] & may_clip[1], _clip_T[0] & may_clip[0]};
	wire [63:0] _GEN_1 = {{8 {_unsigned_mask_T_75}}, {8 {_unsigned_mask_T_74}}, {4 {_unsigned_mask_T_75}}, {4 {_unsigned_mask_T_62}}, {4 {_unsigned_mask_T_74}}, {4 {_unsigned_mask_T_60}}, {2 {_unsigned_mask_T_75}}, {2 {_unsigned_mask_T_40}}, {2 {_unsigned_mask_T_62}}, {2 {_unsigned_mask_T_38}}, {2 {_unsigned_mask_T_74}}, {2 {_unsigned_mask_T_36}}, {2 {_unsigned_mask_T_60}}, {2 {_unsigned_mask_T_34}}, _unsigned_mask_T_75, io_sub ^ io_carry_14, _unsigned_mask_T_40, io_sub ^ io_carry_12, _unsigned_mask_T_62, io_sub ^ io_carry_10, _unsigned_mask_T_38, io_sub ^ io_carry_8, _unsigned_mask_T_74, io_sub ^ io_carry_6, _unsigned_mask_T_36, io_sub ^ io_carry_4, _unsigned_mask_T_60, io_sub ^ io_carry_2, _unsigned_mask_T_34, io_sub ^ io_carry_0};
	wire [15:0] mask = (io_signed ? _GEN_0[io_eew * 16+:16] : _GEN_1[io_eew * 16+:16]);
	assign io_set_vxsat = mask;
	assign io_out_0 = (mask[0] ? (io_signed ? _GEN[(io_eew * 128) + 7-:8] : _unsigned_clip_T_1[7:0]) : io_sum_0);
	assign io_out_1 = (mask[1] ? (io_signed ? _GEN[(io_eew * 128) + 15-:8] : _unsigned_clip_T_1[15:8]) : io_sum_1);
	assign io_out_2 = (mask[2] ? (io_signed ? _GEN[(io_eew * 128) + 23-:8] : _unsigned_clip_T_1[23:16]) : io_sum_2);
	assign io_out_3 = (mask[3] ? (io_signed ? _GEN[(io_eew * 128) + 31-:8] : _unsigned_clip_T_1[31:24]) : io_sum_3);
	assign io_out_4 = (mask[4] ? (io_signed ? _GEN[(io_eew * 128) + 39-:8] : _unsigned_clip_T_1[39:32]) : io_sum_4);
	assign io_out_5 = (mask[5] ? (io_signed ? _GEN[(io_eew * 128) + 47-:8] : _unsigned_clip_T_1[47:40]) : io_sum_5);
	assign io_out_6 = (mask[6] ? (io_signed ? _GEN[(io_eew * 128) + 55-:8] : _unsigned_clip_T_1[55:48]) : io_sum_6);
	assign io_out_7 = (mask[7] ? (io_signed ? _GEN[(io_eew * 128) + 63-:8] : _unsigned_clip_T_1[63:56]) : io_sum_7);
	assign io_out_8 = (mask[8] ? (io_signed ? _GEN[(io_eew * 128) + 71-:8] : _unsigned_clip_T_1[71:64]) : io_sum_8);
	assign io_out_9 = (mask[9] ? (io_signed ? _GEN[(io_eew * 128) + 79-:8] : _unsigned_clip_T_1[79:72]) : io_sum_9);
	assign io_out_10 = (mask[10] ? (io_signed ? _GEN[(io_eew * 128) + 87-:8] : _unsigned_clip_T_1[87:80]) : io_sum_10);
	assign io_out_11 = (mask[11] ? (io_signed ? _GEN[(io_eew * 128) + 95-:8] : _unsigned_clip_T_1[95:88]) : io_sum_11);
	assign io_out_12 = (mask[12] ? (io_signed ? _GEN[(io_eew * 128) + 103-:8] : _unsigned_clip_T_1[103:96]) : io_sum_12);
	assign io_out_13 = (mask[13] ? (io_signed ? _GEN[(io_eew * 128) + 111-:8] : _unsigned_clip_T_1[111:104]) : io_sum_13);
	assign io_out_14 = (mask[14] ? (io_signed ? _GEN[(io_eew * 128) + 119-:8] : _unsigned_clip_T_1[119:112]) : io_sum_14);
	assign io_out_15 = (mask[15] ? (io_signed ? _GEN[(io_eew * 128) + 127-:8] : _unsigned_clip_T_1[127:120]) : io_sum_15);
endmodule
module SharedScalarElementwiseFPFMA (
	clock,
	reset,
	io_stall,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_valid,
	io_pipe_0_bits_rvs1_eew,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_sew,
	io_pipe_0_bits_rm,
	io_pipe_0_bits_acc,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rs2,
	io_pipe_0_bits_rvs1_elem,
	io_pipe_0_bits_rvs2_elem,
	io_pipe_0_bits_rvd_elem,
	io_pipe_5_valid,
	io_pipe_5_bits_vd_eew,
	io_pipe_5_bits_wvd_eg,
	io_pipe_5_bits_wmask,
	io_fp_req_ready,
	io_fp_req_valid,
	io_fp_req_bits_ren3,
	io_fp_req_bits_swap23,
	io_fp_req_bits_typeTagIn,
	io_fp_req_bits_typeTagOut,
	io_fp_req_bits_rm,
	io_fp_req_bits_fmaCmd,
	io_fp_req_bits_in1,
	io_fp_req_bits_in2,
	io_fp_req_bits_in3,
	io_fp_resp_valid,
	io_fp_resp_bits_data
);
	input clock;
	input reset;
	output wire io_stall;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input io_pipe_0_valid;
	input [1:0] io_pipe_0_bits_rvs1_eew;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [1:0] io_pipe_0_bits_sew;
	input [2:0] io_pipe_0_bits_rm;
	input io_pipe_0_bits_acc;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rs2;
	input [63:0] io_pipe_0_bits_rvs1_elem;
	input [63:0] io_pipe_0_bits_rvs2_elem;
	input [63:0] io_pipe_0_bits_rvd_elem;
	input io_pipe_5_valid;
	input [1:0] io_pipe_5_bits_vd_eew;
	input [5:0] io_pipe_5_bits_wvd_eg;
	input [15:0] io_pipe_5_bits_wmask;
	input io_fp_req_ready;
	output wire io_fp_req_valid;
	output wire io_fp_req_bits_ren3;
	output wire io_fp_req_bits_swap23;
	output wire [1:0] io_fp_req_bits_typeTagIn;
	output wire [1:0] io_fp_req_bits_typeTagOut;
	output wire [2:0] io_fp_req_bits_rm;
	output wire [1:0] io_fp_req_bits_fmaCmd;
	output wire [64:0] io_fp_req_bits_in1;
	output wire [64:0] io_fp_req_bits_in2;
	output wire [64:0] io_fp_req_bits_in3;
	input io_fp_resp_valid;
	input [64:0] io_fp_resp_bits_data;
	wire [64:0] _s_widen_rvs2_io_out;
	wire [64:0] _s_widen_rvs1_io_out;
	wire [32:0] _h_widen_rvs2_io_out;
	wire [32:0] _h_widen_rvs1_io_out;
	wire [4:0] decode_invInputs = ~io_pipe_0_bits_funct6[4:0];
	wire [2:0] _decode_andMatrixOutputs_T_5 = {decode_invInputs[2], io_pipe_0_bits_funct6[3], decode_invInputs[4]};
	wire [1:0] _decode_andMatrixOutputs_T_7 = {io_pipe_0_bits_funct6[2], io_pipe_0_bits_funct6[3]};
	wire [2:0] _decode_andMatrixOutputs_T_11 = {io_pipe_0_bits_funct6[0], decode_invInputs[4], io_pipe_0_bits_funct6[5]};
	wire vd_eew32 = io_pipe_0_bits_vd_eew == 2'h2;
	wire [1:0] _GEN = {1'h0, vd_eew32};
	wire h_rvs2_rawIn_isZeroExpIn = io_pipe_0_bits_rvs2_elem[14:10] == 5'h00;
	wire [3:0] h_rvs2_rawIn_normDist = (io_pipe_0_bits_rvs2_elem[9] ? 4'h0 : (io_pipe_0_bits_rvs2_elem[8] ? 4'h1 : (io_pipe_0_bits_rvs2_elem[7] ? 4'h2 : (io_pipe_0_bits_rvs2_elem[6] ? 4'h3 : (io_pipe_0_bits_rvs2_elem[5] ? 4'h4 : (io_pipe_0_bits_rvs2_elem[4] ? 4'h5 : (io_pipe_0_bits_rvs2_elem[3] ? 4'h6 : (io_pipe_0_bits_rvs2_elem[2] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs2_elem[1]}))))))));
	wire [24:0] _h_rvs2_rawIn_subnormFract_T = {15'h0000, io_pipe_0_bits_rvs2_elem[9:0]} << h_rvs2_rawIn_normDist;
	wire [5:0] _h_rvs2_rawIn_adjustedExp_T_4 = (h_rvs2_rawIn_isZeroExpIn ? {2'h3, ~h_rvs2_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs2_elem[14:10]}) + {4'h4, (h_rvs2_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [9:0] _h_rvs2_rawIn_out_sig_T_2 = (h_rvs2_rawIn_isZeroExpIn ? {_h_rvs2_rawIn_subnormFract_T[8:0], 1'h0} : io_pipe_0_bits_rvs2_elem[9:0]);
	wire [2:0] _h_rvs2_T_2 = (h_rvs2_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs2_elem[9:0]) ? 3'h0 : _h_rvs2_rawIn_adjustedExp_T_4[5:3]);
	wire _GEN_0 = _h_rvs2_T_2[0] | (&_h_rvs2_rawIn_adjustedExp_T_4[5:4] & |io_pipe_0_bits_rvs2_elem[9:0]);
	wire h_rvs1_rawIn_isZeroExpIn = io_pipe_0_bits_rvs1_elem[14:10] == 5'h00;
	wire [3:0] h_rvs1_rawIn_normDist = (io_pipe_0_bits_rvs1_elem[9] ? 4'h0 : (io_pipe_0_bits_rvs1_elem[8] ? 4'h1 : (io_pipe_0_bits_rvs1_elem[7] ? 4'h2 : (io_pipe_0_bits_rvs1_elem[6] ? 4'h3 : (io_pipe_0_bits_rvs1_elem[5] ? 4'h4 : (io_pipe_0_bits_rvs1_elem[4] ? 4'h5 : (io_pipe_0_bits_rvs1_elem[3] ? 4'h6 : (io_pipe_0_bits_rvs1_elem[2] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvs1_elem[1]}))))))));
	wire [24:0] _h_rvs1_rawIn_subnormFract_T = {15'h0000, io_pipe_0_bits_rvs1_elem[9:0]} << h_rvs1_rawIn_normDist;
	wire [5:0] _h_rvs1_rawIn_adjustedExp_T_4 = (h_rvs1_rawIn_isZeroExpIn ? {2'h3, ~h_rvs1_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs1_elem[14:10]}) + {4'h4, (h_rvs1_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [9:0] _h_rvs1_rawIn_out_sig_T_2 = (h_rvs1_rawIn_isZeroExpIn ? {_h_rvs1_rawIn_subnormFract_T[8:0], 1'h0} : io_pipe_0_bits_rvs1_elem[9:0]);
	wire [2:0] _h_rvs1_T_2 = (h_rvs1_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs1_elem[9:0]) ? 3'h0 : _h_rvs1_rawIn_adjustedExp_T_4[5:3]);
	wire _GEN_1 = _h_rvs1_T_2[0] | (&_h_rvs1_rawIn_adjustedExp_T_4[5:4] & |io_pipe_0_bits_rvs1_elem[9:0]);
	wire h_rvd_rawIn_isZeroExpIn = io_pipe_0_bits_rvd_elem[14:10] == 5'h00;
	wire [3:0] h_rvd_rawIn_normDist = (io_pipe_0_bits_rvd_elem[9] ? 4'h0 : (io_pipe_0_bits_rvd_elem[8] ? 4'h1 : (io_pipe_0_bits_rvd_elem[7] ? 4'h2 : (io_pipe_0_bits_rvd_elem[6] ? 4'h3 : (io_pipe_0_bits_rvd_elem[5] ? 4'h4 : (io_pipe_0_bits_rvd_elem[4] ? 4'h5 : (io_pipe_0_bits_rvd_elem[3] ? 4'h6 : (io_pipe_0_bits_rvd_elem[2] ? 4'h7 : {3'h4, ~io_pipe_0_bits_rvd_elem[1]}))))))));
	wire [24:0] _h_rvd_rawIn_subnormFract_T = {15'h0000, io_pipe_0_bits_rvd_elem[9:0]} << h_rvd_rawIn_normDist;
	wire [5:0] _h_rvd_rawIn_adjustedExp_T_4 = (h_rvd_rawIn_isZeroExpIn ? {2'h3, ~h_rvd_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvd_elem[14:10]}) + {4'h4, (h_rvd_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _h_rvd_T_2 = (h_rvd_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvd_elem[9:0]) ? 3'h0 : _h_rvd_rawIn_adjustedExp_T_4[5:3]);
	wire s_rvs2_rawIn_isZeroExpIn = io_pipe_0_bits_rvs2_elem[30:23] == 8'h00;
	wire [4:0] s_rvs2_rawIn_normDist = (io_pipe_0_bits_rvs2_elem[22] ? 5'h00 : (io_pipe_0_bits_rvs2_elem[21] ? 5'h01 : (io_pipe_0_bits_rvs2_elem[20] ? 5'h02 : (io_pipe_0_bits_rvs2_elem[19] ? 5'h03 : (io_pipe_0_bits_rvs2_elem[18] ? 5'h04 : (io_pipe_0_bits_rvs2_elem[17] ? 5'h05 : (io_pipe_0_bits_rvs2_elem[16] ? 5'h06 : (io_pipe_0_bits_rvs2_elem[15] ? 5'h07 : (io_pipe_0_bits_rvs2_elem[14] ? 5'h08 : (io_pipe_0_bits_rvs2_elem[13] ? 5'h09 : (io_pipe_0_bits_rvs2_elem[12] ? 5'h0a : (io_pipe_0_bits_rvs2_elem[11] ? 5'h0b : (io_pipe_0_bits_rvs2_elem[10] ? 5'h0c : (io_pipe_0_bits_rvs2_elem[9] ? 5'h0d : (io_pipe_0_bits_rvs2_elem[8] ? 5'h0e : (io_pipe_0_bits_rvs2_elem[7] ? 5'h0f : (io_pipe_0_bits_rvs2_elem[6] ? 5'h10 : (io_pipe_0_bits_rvs2_elem[5] ? 5'h11 : (io_pipe_0_bits_rvs2_elem[4] ? 5'h12 : (io_pipe_0_bits_rvs2_elem[3] ? 5'h13 : (io_pipe_0_bits_rvs2_elem[2] ? 5'h14 : (io_pipe_0_bits_rvs2_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [53:0] _s_rvs2_rawIn_subnormFract_T = {31'h00000000, io_pipe_0_bits_rvs2_elem[22:0]} << s_rvs2_rawIn_normDist;
	wire [8:0] _s_rvs2_rawIn_adjustedExp_T_4 = (s_rvs2_rawIn_isZeroExpIn ? {4'hf, ~s_rvs2_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs2_elem[30:23]}) + {7'h20, (s_rvs2_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [22:0] _s_rvs2_rawIn_out_sig_T_2 = (s_rvs2_rawIn_isZeroExpIn ? {_s_rvs2_rawIn_subnormFract_T[21:0], 1'h0} : io_pipe_0_bits_rvs2_elem[22:0]);
	wire [2:0] _s_rvs2_T_2 = (s_rvs2_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs2_elem[22:0]) ? 3'h0 : _s_rvs2_rawIn_adjustedExp_T_4[8:6]);
	wire _GEN_2 = _s_rvs2_T_2[0] | (&_s_rvs2_rawIn_adjustedExp_T_4[8:7] & |io_pipe_0_bits_rvs2_elem[22:0]);
	wire [32:0] s_rvs2 = {io_pipe_0_bits_rvs2_elem[31], _s_rvs2_T_2[2:1], _GEN_2, _s_rvs2_rawIn_adjustedExp_T_4[5:0], _s_rvs2_rawIn_out_sig_T_2};
	wire s_rvs1_rawIn_isZeroExpIn = io_pipe_0_bits_rvs1_elem[30:23] == 8'h00;
	wire [4:0] s_rvs1_rawIn_normDist = (io_pipe_0_bits_rvs1_elem[22] ? 5'h00 : (io_pipe_0_bits_rvs1_elem[21] ? 5'h01 : (io_pipe_0_bits_rvs1_elem[20] ? 5'h02 : (io_pipe_0_bits_rvs1_elem[19] ? 5'h03 : (io_pipe_0_bits_rvs1_elem[18] ? 5'h04 : (io_pipe_0_bits_rvs1_elem[17] ? 5'h05 : (io_pipe_0_bits_rvs1_elem[16] ? 5'h06 : (io_pipe_0_bits_rvs1_elem[15] ? 5'h07 : (io_pipe_0_bits_rvs1_elem[14] ? 5'h08 : (io_pipe_0_bits_rvs1_elem[13] ? 5'h09 : (io_pipe_0_bits_rvs1_elem[12] ? 5'h0a : (io_pipe_0_bits_rvs1_elem[11] ? 5'h0b : (io_pipe_0_bits_rvs1_elem[10] ? 5'h0c : (io_pipe_0_bits_rvs1_elem[9] ? 5'h0d : (io_pipe_0_bits_rvs1_elem[8] ? 5'h0e : (io_pipe_0_bits_rvs1_elem[7] ? 5'h0f : (io_pipe_0_bits_rvs1_elem[6] ? 5'h10 : (io_pipe_0_bits_rvs1_elem[5] ? 5'h11 : (io_pipe_0_bits_rvs1_elem[4] ? 5'h12 : (io_pipe_0_bits_rvs1_elem[3] ? 5'h13 : (io_pipe_0_bits_rvs1_elem[2] ? 5'h14 : (io_pipe_0_bits_rvs1_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [53:0] _s_rvs1_rawIn_subnormFract_T = {31'h00000000, io_pipe_0_bits_rvs1_elem[22:0]} << s_rvs1_rawIn_normDist;
	wire [8:0] _s_rvs1_rawIn_adjustedExp_T_4 = (s_rvs1_rawIn_isZeroExpIn ? {4'hf, ~s_rvs1_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs1_elem[30:23]}) + {7'h20, (s_rvs1_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [22:0] _s_rvs1_rawIn_out_sig_T_2 = (s_rvs1_rawIn_isZeroExpIn ? {_s_rvs1_rawIn_subnormFract_T[21:0], 1'h0} : io_pipe_0_bits_rvs1_elem[22:0]);
	wire [2:0] _s_rvs1_T_2 = (s_rvs1_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs1_elem[22:0]) ? 3'h0 : _s_rvs1_rawIn_adjustedExp_T_4[8:6]);
	wire _GEN_3 = _s_rvs1_T_2[0] | (&_s_rvs1_rawIn_adjustedExp_T_4[8:7] & |io_pipe_0_bits_rvs1_elem[22:0]);
	wire s_rvd_rawIn_isZeroExpIn = io_pipe_0_bits_rvd_elem[30:23] == 8'h00;
	wire [4:0] s_rvd_rawIn_normDist = (io_pipe_0_bits_rvd_elem[22] ? 5'h00 : (io_pipe_0_bits_rvd_elem[21] ? 5'h01 : (io_pipe_0_bits_rvd_elem[20] ? 5'h02 : (io_pipe_0_bits_rvd_elem[19] ? 5'h03 : (io_pipe_0_bits_rvd_elem[18] ? 5'h04 : (io_pipe_0_bits_rvd_elem[17] ? 5'h05 : (io_pipe_0_bits_rvd_elem[16] ? 5'h06 : (io_pipe_0_bits_rvd_elem[15] ? 5'h07 : (io_pipe_0_bits_rvd_elem[14] ? 5'h08 : (io_pipe_0_bits_rvd_elem[13] ? 5'h09 : (io_pipe_0_bits_rvd_elem[12] ? 5'h0a : (io_pipe_0_bits_rvd_elem[11] ? 5'h0b : (io_pipe_0_bits_rvd_elem[10] ? 5'h0c : (io_pipe_0_bits_rvd_elem[9] ? 5'h0d : (io_pipe_0_bits_rvd_elem[8] ? 5'h0e : (io_pipe_0_bits_rvd_elem[7] ? 5'h0f : (io_pipe_0_bits_rvd_elem[6] ? 5'h10 : (io_pipe_0_bits_rvd_elem[5] ? 5'h11 : (io_pipe_0_bits_rvd_elem[4] ? 5'h12 : (io_pipe_0_bits_rvd_elem[3] ? 5'h13 : (io_pipe_0_bits_rvd_elem[2] ? 5'h14 : (io_pipe_0_bits_rvd_elem[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [53:0] _s_rvd_rawIn_subnormFract_T = {31'h00000000, io_pipe_0_bits_rvd_elem[22:0]} << s_rvd_rawIn_normDist;
	wire [8:0] _s_rvd_rawIn_adjustedExp_T_4 = (s_rvd_rawIn_isZeroExpIn ? {4'hf, ~s_rvd_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvd_elem[30:23]}) + {7'h20, (s_rvd_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _s_rvd_T_2 = (s_rvd_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvd_elem[22:0]) ? 3'h0 : _s_rvd_rawIn_adjustedExp_T_4[8:6]);
	wire d_rvs2_rawIn_isZeroExpIn = io_pipe_0_bits_rvs2_elem[62:52] == 11'h000;
	wire [5:0] d_rvs2_rawIn_normDist = (io_pipe_0_bits_rvs2_elem[51] ? 6'h00 : (io_pipe_0_bits_rvs2_elem[50] ? 6'h01 : (io_pipe_0_bits_rvs2_elem[49] ? 6'h02 : (io_pipe_0_bits_rvs2_elem[48] ? 6'h03 : (io_pipe_0_bits_rvs2_elem[47] ? 6'h04 : (io_pipe_0_bits_rvs2_elem[46] ? 6'h05 : (io_pipe_0_bits_rvs2_elem[45] ? 6'h06 : (io_pipe_0_bits_rvs2_elem[44] ? 6'h07 : (io_pipe_0_bits_rvs2_elem[43] ? 6'h08 : (io_pipe_0_bits_rvs2_elem[42] ? 6'h09 : (io_pipe_0_bits_rvs2_elem[41] ? 6'h0a : (io_pipe_0_bits_rvs2_elem[40] ? 6'h0b : (io_pipe_0_bits_rvs2_elem[39] ? 6'h0c : (io_pipe_0_bits_rvs2_elem[38] ? 6'h0d : (io_pipe_0_bits_rvs2_elem[37] ? 6'h0e : (io_pipe_0_bits_rvs2_elem[36] ? 6'h0f : (io_pipe_0_bits_rvs2_elem[35] ? 6'h10 : (io_pipe_0_bits_rvs2_elem[34] ? 6'h11 : (io_pipe_0_bits_rvs2_elem[33] ? 6'h12 : (io_pipe_0_bits_rvs2_elem[32] ? 6'h13 : (io_pipe_0_bits_rvs2_elem[31] ? 6'h14 : (io_pipe_0_bits_rvs2_elem[30] ? 6'h15 : (io_pipe_0_bits_rvs2_elem[29] ? 6'h16 : (io_pipe_0_bits_rvs2_elem[28] ? 6'h17 : (io_pipe_0_bits_rvs2_elem[27] ? 6'h18 : (io_pipe_0_bits_rvs2_elem[26] ? 6'h19 : (io_pipe_0_bits_rvs2_elem[25] ? 6'h1a : (io_pipe_0_bits_rvs2_elem[24] ? 6'h1b : (io_pipe_0_bits_rvs2_elem[23] ? 6'h1c : (io_pipe_0_bits_rvs2_elem[22] ? 6'h1d : (io_pipe_0_bits_rvs2_elem[21] ? 6'h1e : (io_pipe_0_bits_rvs2_elem[20] ? 6'h1f : (io_pipe_0_bits_rvs2_elem[19] ? 6'h20 : (io_pipe_0_bits_rvs2_elem[18] ? 6'h21 : (io_pipe_0_bits_rvs2_elem[17] ? 6'h22 : (io_pipe_0_bits_rvs2_elem[16] ? 6'h23 : (io_pipe_0_bits_rvs2_elem[15] ? 6'h24 : (io_pipe_0_bits_rvs2_elem[14] ? 6'h25 : (io_pipe_0_bits_rvs2_elem[13] ? 6'h26 : (io_pipe_0_bits_rvs2_elem[12] ? 6'h27 : (io_pipe_0_bits_rvs2_elem[11] ? 6'h28 : (io_pipe_0_bits_rvs2_elem[10] ? 6'h29 : (io_pipe_0_bits_rvs2_elem[9] ? 6'h2a : (io_pipe_0_bits_rvs2_elem[8] ? 6'h2b : (io_pipe_0_bits_rvs2_elem[7] ? 6'h2c : (io_pipe_0_bits_rvs2_elem[6] ? 6'h2d : (io_pipe_0_bits_rvs2_elem[5] ? 6'h2e : (io_pipe_0_bits_rvs2_elem[4] ? 6'h2f : (io_pipe_0_bits_rvs2_elem[3] ? 6'h30 : (io_pipe_0_bits_rvs2_elem[2] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs2_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [114:0] _d_rvs2_rawIn_subnormFract_T = {63'h0000000000000000, io_pipe_0_bits_rvs2_elem[51:0]} << d_rvs2_rawIn_normDist;
	wire [11:0] _d_rvs2_rawIn_adjustedExp_T_4 = (d_rvs2_rawIn_isZeroExpIn ? {6'h3f, ~d_rvs2_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs2_elem[62:52]}) + {10'h100, (d_rvs2_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _d_rvs2_T_1 = (d_rvs2_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs2_elem[51:0]) ? 3'h0 : _d_rvs2_rawIn_adjustedExp_T_4[11:9]);
	wire [64:0] d_rvs2 = {io_pipe_0_bits_rvs2_elem[63], _d_rvs2_T_1[2:1], _d_rvs2_T_1[0] | (&_d_rvs2_rawIn_adjustedExp_T_4[11:10] & |io_pipe_0_bits_rvs2_elem[51:0]), _d_rvs2_rawIn_adjustedExp_T_4[8:0], (d_rvs2_rawIn_isZeroExpIn ? {_d_rvs2_rawIn_subnormFract_T[50:0], 1'h0} : io_pipe_0_bits_rvs2_elem[51:0])};
	wire d_rvs1_rawIn_isZeroExpIn = io_pipe_0_bits_rvs1_elem[62:52] == 11'h000;
	wire [5:0] d_rvs1_rawIn_normDist = (io_pipe_0_bits_rvs1_elem[51] ? 6'h00 : (io_pipe_0_bits_rvs1_elem[50] ? 6'h01 : (io_pipe_0_bits_rvs1_elem[49] ? 6'h02 : (io_pipe_0_bits_rvs1_elem[48] ? 6'h03 : (io_pipe_0_bits_rvs1_elem[47] ? 6'h04 : (io_pipe_0_bits_rvs1_elem[46] ? 6'h05 : (io_pipe_0_bits_rvs1_elem[45] ? 6'h06 : (io_pipe_0_bits_rvs1_elem[44] ? 6'h07 : (io_pipe_0_bits_rvs1_elem[43] ? 6'h08 : (io_pipe_0_bits_rvs1_elem[42] ? 6'h09 : (io_pipe_0_bits_rvs1_elem[41] ? 6'h0a : (io_pipe_0_bits_rvs1_elem[40] ? 6'h0b : (io_pipe_0_bits_rvs1_elem[39] ? 6'h0c : (io_pipe_0_bits_rvs1_elem[38] ? 6'h0d : (io_pipe_0_bits_rvs1_elem[37] ? 6'h0e : (io_pipe_0_bits_rvs1_elem[36] ? 6'h0f : (io_pipe_0_bits_rvs1_elem[35] ? 6'h10 : (io_pipe_0_bits_rvs1_elem[34] ? 6'h11 : (io_pipe_0_bits_rvs1_elem[33] ? 6'h12 : (io_pipe_0_bits_rvs1_elem[32] ? 6'h13 : (io_pipe_0_bits_rvs1_elem[31] ? 6'h14 : (io_pipe_0_bits_rvs1_elem[30] ? 6'h15 : (io_pipe_0_bits_rvs1_elem[29] ? 6'h16 : (io_pipe_0_bits_rvs1_elem[28] ? 6'h17 : (io_pipe_0_bits_rvs1_elem[27] ? 6'h18 : (io_pipe_0_bits_rvs1_elem[26] ? 6'h19 : (io_pipe_0_bits_rvs1_elem[25] ? 6'h1a : (io_pipe_0_bits_rvs1_elem[24] ? 6'h1b : (io_pipe_0_bits_rvs1_elem[23] ? 6'h1c : (io_pipe_0_bits_rvs1_elem[22] ? 6'h1d : (io_pipe_0_bits_rvs1_elem[21] ? 6'h1e : (io_pipe_0_bits_rvs1_elem[20] ? 6'h1f : (io_pipe_0_bits_rvs1_elem[19] ? 6'h20 : (io_pipe_0_bits_rvs1_elem[18] ? 6'h21 : (io_pipe_0_bits_rvs1_elem[17] ? 6'h22 : (io_pipe_0_bits_rvs1_elem[16] ? 6'h23 : (io_pipe_0_bits_rvs1_elem[15] ? 6'h24 : (io_pipe_0_bits_rvs1_elem[14] ? 6'h25 : (io_pipe_0_bits_rvs1_elem[13] ? 6'h26 : (io_pipe_0_bits_rvs1_elem[12] ? 6'h27 : (io_pipe_0_bits_rvs1_elem[11] ? 6'h28 : (io_pipe_0_bits_rvs1_elem[10] ? 6'h29 : (io_pipe_0_bits_rvs1_elem[9] ? 6'h2a : (io_pipe_0_bits_rvs1_elem[8] ? 6'h2b : (io_pipe_0_bits_rvs1_elem[7] ? 6'h2c : (io_pipe_0_bits_rvs1_elem[6] ? 6'h2d : (io_pipe_0_bits_rvs1_elem[5] ? 6'h2e : (io_pipe_0_bits_rvs1_elem[4] ? 6'h2f : (io_pipe_0_bits_rvs1_elem[3] ? 6'h30 : (io_pipe_0_bits_rvs1_elem[2] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvs1_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [114:0] _d_rvs1_rawIn_subnormFract_T = {63'h0000000000000000, io_pipe_0_bits_rvs1_elem[51:0]} << d_rvs1_rawIn_normDist;
	wire [11:0] _d_rvs1_rawIn_adjustedExp_T_4 = (d_rvs1_rawIn_isZeroExpIn ? {6'h3f, ~d_rvs1_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvs1_elem[62:52]}) + {10'h100, (d_rvs1_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _d_rvs1_T_1 = (d_rvs1_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvs1_elem[51:0]) ? 3'h0 : _d_rvs1_rawIn_adjustedExp_T_4[11:9]);
	wire d_rvd_rawIn_isZeroExpIn = io_pipe_0_bits_rvd_elem[62:52] == 11'h000;
	wire [5:0] d_rvd_rawIn_normDist = (io_pipe_0_bits_rvd_elem[51] ? 6'h00 : (io_pipe_0_bits_rvd_elem[50] ? 6'h01 : (io_pipe_0_bits_rvd_elem[49] ? 6'h02 : (io_pipe_0_bits_rvd_elem[48] ? 6'h03 : (io_pipe_0_bits_rvd_elem[47] ? 6'h04 : (io_pipe_0_bits_rvd_elem[46] ? 6'h05 : (io_pipe_0_bits_rvd_elem[45] ? 6'h06 : (io_pipe_0_bits_rvd_elem[44] ? 6'h07 : (io_pipe_0_bits_rvd_elem[43] ? 6'h08 : (io_pipe_0_bits_rvd_elem[42] ? 6'h09 : (io_pipe_0_bits_rvd_elem[41] ? 6'h0a : (io_pipe_0_bits_rvd_elem[40] ? 6'h0b : (io_pipe_0_bits_rvd_elem[39] ? 6'h0c : (io_pipe_0_bits_rvd_elem[38] ? 6'h0d : (io_pipe_0_bits_rvd_elem[37] ? 6'h0e : (io_pipe_0_bits_rvd_elem[36] ? 6'h0f : (io_pipe_0_bits_rvd_elem[35] ? 6'h10 : (io_pipe_0_bits_rvd_elem[34] ? 6'h11 : (io_pipe_0_bits_rvd_elem[33] ? 6'h12 : (io_pipe_0_bits_rvd_elem[32] ? 6'h13 : (io_pipe_0_bits_rvd_elem[31] ? 6'h14 : (io_pipe_0_bits_rvd_elem[30] ? 6'h15 : (io_pipe_0_bits_rvd_elem[29] ? 6'h16 : (io_pipe_0_bits_rvd_elem[28] ? 6'h17 : (io_pipe_0_bits_rvd_elem[27] ? 6'h18 : (io_pipe_0_bits_rvd_elem[26] ? 6'h19 : (io_pipe_0_bits_rvd_elem[25] ? 6'h1a : (io_pipe_0_bits_rvd_elem[24] ? 6'h1b : (io_pipe_0_bits_rvd_elem[23] ? 6'h1c : (io_pipe_0_bits_rvd_elem[22] ? 6'h1d : (io_pipe_0_bits_rvd_elem[21] ? 6'h1e : (io_pipe_0_bits_rvd_elem[20] ? 6'h1f : (io_pipe_0_bits_rvd_elem[19] ? 6'h20 : (io_pipe_0_bits_rvd_elem[18] ? 6'h21 : (io_pipe_0_bits_rvd_elem[17] ? 6'h22 : (io_pipe_0_bits_rvd_elem[16] ? 6'h23 : (io_pipe_0_bits_rvd_elem[15] ? 6'h24 : (io_pipe_0_bits_rvd_elem[14] ? 6'h25 : (io_pipe_0_bits_rvd_elem[13] ? 6'h26 : (io_pipe_0_bits_rvd_elem[12] ? 6'h27 : (io_pipe_0_bits_rvd_elem[11] ? 6'h28 : (io_pipe_0_bits_rvd_elem[10] ? 6'h29 : (io_pipe_0_bits_rvd_elem[9] ? 6'h2a : (io_pipe_0_bits_rvd_elem[8] ? 6'h2b : (io_pipe_0_bits_rvd_elem[7] ? 6'h2c : (io_pipe_0_bits_rvd_elem[6] ? 6'h2d : (io_pipe_0_bits_rvd_elem[5] ? 6'h2e : (io_pipe_0_bits_rvd_elem[4] ? 6'h2f : (io_pipe_0_bits_rvd_elem[3] ? 6'h30 : (io_pipe_0_bits_rvd_elem[2] ? 6'h31 : {5'h19, ~io_pipe_0_bits_rvd_elem[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [114:0] _d_rvd_rawIn_subnormFract_T = {63'h0000000000000000, io_pipe_0_bits_rvd_elem[51:0]} << d_rvd_rawIn_normDist;
	wire [11:0] _d_rvd_rawIn_adjustedExp_T_4 = (d_rvd_rawIn_isZeroExpIn ? {6'h3f, ~d_rvd_rawIn_normDist} : {1'h0, io_pipe_0_bits_rvd_elem[62:52]}) + {10'h100, (d_rvd_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire [2:0] _d_rvd_T_1 = (d_rvd_rawIn_isZeroExpIn & ~(|io_pipe_0_bits_rvd_elem[51:0]) ? 3'h0 : _d_rvd_rawIn_adjustedExp_T_4[11:9]);
	wire [64:0] rvd_recoded = (&io_pipe_0_bits_vd_eew ? {io_pipe_0_bits_rvd_elem[63], _d_rvd_T_1[2:1], _d_rvd_T_1[0] | (&_d_rvd_rawIn_adjustedExp_T_4[11:10] & |io_pipe_0_bits_rvd_elem[51:0]), _d_rvd_rawIn_adjustedExp_T_4[8:0], (d_rvd_rawIn_isZeroExpIn ? {_d_rvd_rawIn_subnormFract_T[50:0], 1'h0} : io_pipe_0_bits_rvd_elem[51:0])} : {32'h00000000, (vd_eew32 ? {io_pipe_0_bits_rvd_elem[31], _s_rvd_T_2[2:1], _s_rvd_T_2[0] | (&_s_rvd_rawIn_adjustedExp_T_4[8:7] & |io_pipe_0_bits_rvd_elem[22:0]), _s_rvd_rawIn_adjustedExp_T_4[5:0], (s_rvd_rawIn_isZeroExpIn ? {_s_rvd_rawIn_subnormFract_T[21:0], 1'h0} : io_pipe_0_bits_rvd_elem[22:0])} : {16'h0000, io_pipe_0_bits_rvd_elem[15], _h_rvd_T_2[2:1], _h_rvd_T_2[0] | (&_h_rvd_rawIn_adjustedExp_T_4[5:4] & |io_pipe_0_bits_rvd_elem[9:0]), _h_rvd_rawIn_adjustedExp_T_4[2:0], (h_rvd_rawIn_isZeroExpIn ? {_h_rvd_rawIn_subnormFract_T[8:0], 1'h0} : io_pipe_0_bits_rvd_elem[9:0])})});
	wire _GEN_4 = io_pipe_0_bits_rvs2_eew == 2'h2;
	wire _GEN_5 = io_pipe_0_bits_rvs1_eew == 2'h2;
	wire io_write_bits_data_rawIn_isInf = &io_fp_resp_bits_data[63:62] & ~io_fp_resp_bits_data[61];
	wire io_write_bits_data_isSubnormal = $signed({1'h0, io_fp_resp_bits_data[63:52]}) < 13'sh0402;
	wire [52:0] _io_write_bits_data_denormFract_T_1 = {1'h0, |io_fp_resp_bits_data[63:61], io_fp_resp_bits_data[51:1]} >> (6'h01 - io_fp_resp_bits_data[57:52]);
	wire [32:0] _io_write_bits_data_T_4 = {io_fp_resp_bits_data[31], io_fp_resp_bits_data[52], io_fp_resp_bits_data[30:0]} | (&io_fp_resp_bits_data[64:60] ? 33'h000000000 : 33'h0e0400000);
	wire io_write_bits_data_rawIn_1_isInf = &_io_write_bits_data_T_4[31:30] & ~_io_write_bits_data_T_4[29];
	wire io_write_bits_data_isSubnormal_1 = $signed({1'h0, _io_write_bits_data_T_4[31:23]}) < 10'sh082;
	wire [23:0] _io_write_bits_data_denormFract_T_3 = {1'h0, |_io_write_bits_data_T_4[31:29], _io_write_bits_data_T_4[22:1]} >> (5'h01 - _io_write_bits_data_T_4[27:23]);
	wire [7:0] io_write_bits_data_expOut_2 = (io_write_bits_data_isSubnormal_1 ? 8'h00 : _io_write_bits_data_T_4[30:23] + 8'h7f) | {8 {(&_io_write_bits_data_T_4[31:30] & _io_write_bits_data_T_4[29]) | io_write_bits_data_rawIn_1_isInf}};
	wire [22:0] io_write_bits_data_fractOut_2 = (io_write_bits_data_isSubnormal_1 ? _io_write_bits_data_denormFract_T_3[22:0] : (io_write_bits_data_rawIn_1_isInf ? 23'h000000 : _io_write_bits_data_T_4[22:0]));
	wire [16:0] _io_write_bits_data_T_8 = {io_fp_resp_bits_data[15], io_fp_resp_bits_data[23], io_fp_resp_bits_data[14:0]} | (&io_fp_resp_bits_data[64:60] & (&{io_fp_resp_bits_data[31], io_fp_resp_bits_data[52], io_fp_resp_bits_data[30:28]}) ? 17'h00000 : 17'h0e200);
	wire io_write_bits_data_rawIn_2_isInf = &_io_write_bits_data_T_8[15:14] & ~_io_write_bits_data_T_8[13];
	wire io_write_bits_data_isSubnormal_2 = $signed({1'h0, _io_write_bits_data_T_8[15:10]}) < 7'sh12;
	wire [10:0] _io_write_bits_data_denormFract_T_5 = {1'h0, |_io_write_bits_data_T_8[15:13], _io_write_bits_data_T_8[9:1]} >> (4'h1 - _io_write_bits_data_T_8[13:10]);
	wire [4:0] io_write_bits_data_expOut_4 = (io_write_bits_data_isSubnormal_2 ? 5'h00 : _io_write_bits_data_T_8[14:10] + 5'h0f) | {5 {(&_io_write_bits_data_T_8[15:14] & _io_write_bits_data_T_8[13]) | io_write_bits_data_rawIn_2_isInf}};
	wire [9:0] io_write_bits_data_fractOut_4 = (io_write_bits_data_isSubnormal_2 ? _io_write_bits_data_denormFract_T_5[9:0] : (io_write_bits_data_rawIn_2_isInf ? 10'h000 : _io_write_bits_data_T_8[9:0]));
	RecFNToRecFN_8064 h_widen_rvs1(
		.io_in({io_pipe_0_bits_rvs1_elem[15], _h_rvs1_T_2[2:1], _GEN_1, _h_rvs1_rawIn_adjustedExp_T_4[2:0], _h_rvs1_rawIn_out_sig_T_2}),
		.io_out(_h_widen_rvs1_io_out),
		.io_exceptionFlags()
	);
	RecFNToRecFN_8064 h_widen_rvs2(
		.io_in({io_pipe_0_bits_rvs2_elem[15], _h_rvs2_T_2[2:1], _GEN_0, _h_rvs2_rawIn_adjustedExp_T_4[2:0], _h_rvs2_rawIn_out_sig_T_2}),
		.io_out(_h_widen_rvs2_io_out),
		.io_exceptionFlags()
	);
	RecFNToRecFN_8066 s_widen_rvs1(
		.io_in({io_pipe_0_bits_rvs1_elem[31], _s_rvs1_T_2[2:1], _GEN_3, _s_rvs1_rawIn_adjustedExp_T_4[5:0], _s_rvs1_rawIn_out_sig_T_2}),
		.io_out(_s_widen_rvs1_io_out),
		.io_exceptionFlags()
	);
	RecFNToRecFN_8066 s_widen_rvs2(
		.io_in(s_rvs2),
		.io_out(_s_widen_rvs2_io_out),
		.io_exceptionFlags()
	);
	assign io_stall = ~io_fp_req_ready;
	assign io_write_valid = io_pipe_5_valid;
	assign io_write_bits_eg = io_pipe_5_bits_wvd_eg;
	assign io_write_bits_data = {2 {(&io_pipe_5_bits_vd_eew ? {io_fp_resp_bits_data[64], (io_write_bits_data_isSubnormal ? 11'h000 : io_fp_resp_bits_data[62:52] + 11'h3ff) | {11 {(&io_fp_resp_bits_data[63:62] & io_fp_resp_bits_data[61]) | io_write_bits_data_rawIn_isInf}}, (io_write_bits_data_isSubnormal ? _io_write_bits_data_denormFract_T_1[51:0] : (io_write_bits_data_rawIn_isInf ? 52'h0000000000000 : io_fp_resp_bits_data[51:0]))} : (io_pipe_5_bits_vd_eew == 2'h2 ? {_io_write_bits_data_T_4[32], io_write_bits_data_expOut_2, io_write_bits_data_fractOut_2, _io_write_bits_data_T_4[32], io_write_bits_data_expOut_2, io_write_bits_data_fractOut_2} : {_io_write_bits_data_T_8[16], io_write_bits_data_expOut_4, io_write_bits_data_fractOut_4, _io_write_bits_data_T_8[16], io_write_bits_data_expOut_4, io_write_bits_data_fractOut_4, _io_write_bits_data_T_8[16], io_write_bits_data_expOut_4, io_write_bits_data_fractOut_4, _io_write_bits_data_T_8[16], io_write_bits_data_expOut_4, io_write_bits_data_fractOut_4}))}};
	assign io_write_bits_mask = {{8 {io_pipe_5_bits_wmask[15]}}, {8 {io_pipe_5_bits_wmask[14]}}, {8 {io_pipe_5_bits_wmask[13]}}, {8 {io_pipe_5_bits_wmask[12]}}, {8 {io_pipe_5_bits_wmask[11]}}, {8 {io_pipe_5_bits_wmask[10]}}, {8 {io_pipe_5_bits_wmask[9]}}, {8 {io_pipe_5_bits_wmask[8]}}, {8 {io_pipe_5_bits_wmask[7]}}, {8 {io_pipe_5_bits_wmask[6]}}, {8 {io_pipe_5_bits_wmask[5]}}, {8 {io_pipe_5_bits_wmask[4]}}, {8 {io_pipe_5_bits_wmask[3]}}, {8 {io_pipe_5_bits_wmask[2]}}, {8 {io_pipe_5_bits_wmask[1]}}, {8 {io_pipe_5_bits_wmask[0]}}};
	assign io_fp_req_valid = io_pipe_0_valid;
	assign io_fp_req_bits_ren3 = |{&_decode_andMatrixOutputs_T_5, &_decode_andMatrixOutputs_T_7};
	assign io_fp_req_bits_swap23 = |{&{decode_invInputs[2], decode_invInputs[4]}, &_decode_andMatrixOutputs_T_7, &{decode_invInputs[3], io_pipe_0_bits_funct6[4]}, &_decode_andMatrixOutputs_T_11} & ({&{decode_invInputs[0], io_pipe_0_bits_funct6[2], decode_invInputs[4]}, &_decode_andMatrixOutputs_T_5, &_decode_andMatrixOutputs_T_7, &{io_pipe_0_bits_funct6[3], io_pipe_0_bits_funct6[4]}} == 4'h0);
	assign io_fp_req_bits_typeTagIn = (&io_pipe_0_bits_vd_eew ? 2'h2 : _GEN);
	assign io_fp_req_bits_typeTagOut = (&io_pipe_0_bits_vd_eew ? 2'h2 : _GEN);
	assign io_fp_req_bits_rm = io_pipe_0_bits_rm;
	assign io_fp_req_bits_fmaCmd = {|{&{io_pipe_0_bits_funct6[0], io_pipe_0_bits_funct6[2]}, &_decode_andMatrixOutputs_T_11}, |{&{decode_invInputs[0], io_pipe_0_bits_funct6[1]}, &{io_pipe_0_bits_funct6[0], decode_invInputs[1], io_pipe_0_bits_funct6[3]}}};
	assign io_fp_req_bits_in1 = (&_decode_andMatrixOutputs_T_5 ? rvd_recoded : (&io_pipe_0_bits_rvs2_eew ? d_rvs2 : (&io_pipe_0_bits_vd_eew & _GEN_4 ? _s_widen_rvs2_io_out : (vd_eew32 & (io_pipe_0_bits_rvs2_eew == 2'h1) ? {32'h00000000, _h_widen_rvs2_io_out} : (_GEN_4 ? {32'h00000000, io_pipe_0_bits_rvs2_elem[31], _s_rvs2_T_2[2:1], _GEN_2, _s_rvs2_rawIn_adjustedExp_T_4[5:0], _s_rvs2_rawIn_out_sig_T_2} : {48'h000000000000, io_pipe_0_bits_rvs2_elem[15], _h_rvs2_T_2[2:1], _GEN_0, _h_rvs2_rawIn_adjustedExp_T_4[2:0], _h_rvs2_rawIn_out_sig_T_2})))));
	assign io_fp_req_bits_in2 = (&io_pipe_0_bits_rvs1_eew ? {io_pipe_0_bits_rvs1_elem[63], _d_rvs1_T_1[2:1], _d_rvs1_T_1[0] | (&_d_rvs1_rawIn_adjustedExp_T_4[11:10] & |io_pipe_0_bits_rvs1_elem[51:0]), _d_rvs1_rawIn_adjustedExp_T_4[8:0], (d_rvs1_rawIn_isZeroExpIn ? {_d_rvs1_rawIn_subnormFract_T[50:0], 1'h0} : io_pipe_0_bits_rvs1_elem[51:0])} : ((&io_pipe_0_bits_vd_eew & _GEN_5) & ~io_pipe_0_bits_acc ? _s_widen_rvs1_io_out : ((vd_eew32 & (io_pipe_0_bits_rvs1_eew == 2'h1)) & ~io_pipe_0_bits_acc ? {32'h00000000, _h_widen_rvs1_io_out} : (_GEN_5 ? {32'h00000000, io_pipe_0_bits_rvs1_elem[31], _s_rvs1_T_2[2:1], _GEN_3, _s_rvs1_rawIn_adjustedExp_T_4[5:0], _s_rvs1_rawIn_out_sig_T_2} : {48'h000000000000, io_pipe_0_bits_rvs1_elem[15], _h_rvs1_T_2[2:1], _GEN_1, _h_rvs1_rawIn_adjustedExp_T_4[2:0], _h_rvs1_rawIn_out_sig_T_2}))));
	assign io_fp_req_bits_in3 = (&_decode_andMatrixOutputs_T_5 ? (&io_pipe_0_bits_vd_eew ? d_rvs2 : {32'h00000000, (vd_eew32 ? s_rvs2 : {16'h0000, io_pipe_0_bits_rvs2_elem[15], _h_rvs2_T_2[2:1], _GEN_0, _h_rvs2_rawIn_adjustedExp_T_4[2:0], _h_rvs2_rawIn_out_sig_T_2})}) : rvd_recoded);
endmodule
module ShiftArray (
	clock,
	io_in_eew,
	io_in,
	io_shamt,
	io_rori_hi,
	io_rot,
	io_shl,
	io_signed,
	io_scaling,
	io_rm,
	io_narrowing,
	io_out_0,
	io_out_1,
	io_out_2,
	io_out_3,
	io_out_4,
	io_out_5,
	io_out_6,
	io_out_7,
	io_out_8,
	io_out_9,
	io_out_10,
	io_out_11,
	io_out_12,
	io_out_13,
	io_out_14,
	io_out_15,
	io_set_vxsat
);
	input clock;
	input [1:0] io_in_eew;
	input [127:0] io_in;
	input [127:0] io_shamt;
	input io_rori_hi;
	input io_rot;
	input io_shl;
	input io_signed;
	input io_scaling;
	input [1:0] io_rm;
	input io_narrowing;
	output wire [7:0] io_out_0;
	output wire [7:0] io_out_1;
	output wire [7:0] io_out_2;
	output wire [7:0] io_out_3;
	output wire [7:0] io_out_4;
	output wire [7:0] io_out_5;
	output wire [7:0] io_out_6;
	output wire [7:0] io_out_7;
	output wire [7:0] io_out_8;
	output wire [7:0] io_out_9;
	output wire [7:0] io_out_10;
	output wire [7:0] io_out_11;
	output wire [7:0] io_out_12;
	output wire [7:0] io_out_13;
	output wire [7:0] io_out_14;
	output wire [7:0] io_out_15;
	output wire [15:0] io_set_vxsat;
	wire [7:0] _scaling_array_io_out_0;
	wire [7:0] _scaling_array_io_out_1;
	wire [7:0] _scaling_array_io_out_2;
	wire [7:0] _scaling_array_io_out_3;
	wire [7:0] _scaling_array_io_out_4;
	wire [7:0] _scaling_array_io_out_5;
	wire [7:0] _scaling_array_io_out_6;
	wire [7:0] _scaling_array_io_out_7;
	wire [7:0] _scaling_array_io_out_8;
	wire [7:0] _scaling_array_io_out_9;
	wire [7:0] _scaling_array_io_out_10;
	wire [7:0] _scaling_array_io_out_11;
	wire [7:0] _scaling_array_io_out_12;
	wire [7:0] _scaling_array_io_out_13;
	wire [7:0] _scaling_array_io_out_14;
	wire [7:0] _scaling_array_io_out_15;
	wire _scaling_array_io_carry_1;
	wire _scaling_array_io_carry_3;
	wire _scaling_array_io_carry_5;
	wire _scaling_array_io_carry_7;
	wire _scaling_array_io_carry_9;
	wire _scaling_array_io_carry_11;
	wire _scaling_array_io_carry_13;
	wire _scaling_array_io_carry_15;
	wire [63:0] _shifter_1_io_out;
	wire [7:0] _shifter_1_io_round;
	wire [63:0] _shifter_io_out;
	wire [7:0] _shifter_io_round;
	reg [7:0] shifted_0;
	reg [7:0] shifted_1;
	reg [7:0] shifted_2;
	reg [7:0] shifted_3;
	reg [7:0] shifted_4;
	reg [7:0] shifted_5;
	reg [7:0] shifted_6;
	reg [7:0] shifted_7;
	reg [7:0] shifted_8;
	reg [7:0] shifted_9;
	reg [7:0] shifted_10;
	reg [7:0] shifted_11;
	reg [7:0] shifted_12;
	reg [7:0] shifted_13;
	reg [7:0] shifted_14;
	reg [7:0] shifted_15;
	reg rounding_incrs_0;
	reg rounding_incrs_1;
	reg rounding_incrs_2;
	reg rounding_incrs_3;
	reg rounding_incrs_4;
	reg rounding_incrs_5;
	reg rounding_incrs_6;
	reg rounding_incrs_7;
	reg rounding_incrs_8;
	reg rounding_incrs_9;
	reg rounding_incrs_10;
	reg rounding_incrs_11;
	reg rounding_incrs_12;
	reg rounding_incrs_13;
	reg rounding_incrs_14;
	reg rounding_incrs_15;
	reg [1:0] in_eew_pipe;
	reg signed_pipe;
	reg scaling_pipe;
	reg narrowing_pipe;
	wire [5:0] _shifter_io_shamt_T_4 = {io_rori_hi, 5'h00};
	wire [7:0] _narrow_unsigned_mask_T_25 = {|{_scaling_array_io_carry_15, _scaling_array_io_out_15}, |{_scaling_array_io_carry_13, _scaling_array_io_out_13}, |{_scaling_array_io_carry_11, _scaling_array_io_out_11}, |{_scaling_array_io_carry_9, _scaling_array_io_out_9}, |{_scaling_array_io_carry_7, _scaling_array_io_out_7}, |{_scaling_array_io_carry_5, _scaling_array_io_out_5}, |{_scaling_array_io_carry_3, _scaling_array_io_out_3}, |{_scaling_array_io_carry_1, _scaling_array_io_out_1}};
	wire [1:0] _narrow_out_clipped_T_3 = in_eew_pipe - 2'h1;
	wire [7:0] his_0 = {_scaling_array_io_out_1[6:0], _scaling_array_io_out_0[7]};
	wire [7:0] his_1 = {_scaling_array_io_out_3[6:0], _scaling_array_io_out_2[7]};
	wire [7:0] his_2 = {_scaling_array_io_out_5[6:0], _scaling_array_io_out_4[7]};
	wire [7:0] his_3 = {_scaling_array_io_out_7[6:0], _scaling_array_io_out_6[7]};
	wire [7:0] his_4 = {_scaling_array_io_out_9[6:0], _scaling_array_io_out_8[7]};
	wire [7:0] his_5 = {_scaling_array_io_out_11[6:0], _scaling_array_io_out_10[7]};
	wire [7:0] his_6 = {_scaling_array_io_out_13[6:0], _scaling_array_io_out_12[7]};
	wire [7:0] his_7 = {_scaling_array_io_out_15[6:0], _scaling_array_io_out_14[7]};
	wire [63:0] narrow_signed_clips_0 = {(_scaling_array_io_out_15[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_13[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_11[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_9[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_7[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_5[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_3[7] ? 8'h80 : 8'h7f), (_scaling_array_io_out_1[7] ? 8'h80 : 8'h7f)};
	wire [7:0] narrow_signed_masks_0 = {(_scaling_array_io_out_15[7] & (his_7 != 8'hff)) | (~_scaling_array_io_out_15[7] & |his_7), (_scaling_array_io_out_13[7] & (his_6 != 8'hff)) | (~_scaling_array_io_out_13[7] & |his_6), (_scaling_array_io_out_11[7] & (his_5 != 8'hff)) | (~_scaling_array_io_out_11[7] & |his_5), (_scaling_array_io_out_9[7] & (his_4 != 8'hff)) | (~_scaling_array_io_out_9[7] & |his_4), (_scaling_array_io_out_7[7] & (his_3 != 8'hff)) | (~_scaling_array_io_out_7[7] & |his_3), (_scaling_array_io_out_5[7] & (his_2 != 8'hff)) | (~_scaling_array_io_out_5[7] & |his_2), (_scaling_array_io_out_3[7] & (his_1 != 8'hff)) | (~_scaling_array_io_out_3[7] & |his_1), (_scaling_array_io_out_1[7] & (his_0 != 8'hff)) | (~_scaling_array_io_out_1[7] & |his_0)};
	wire [15:0] his_0_1 = {_scaling_array_io_out_3[6:0], _scaling_array_io_out_2, _scaling_array_io_out_1[7]};
	wire [15:0] his_1_1 = {_scaling_array_io_out_7[6:0], _scaling_array_io_out_6, _scaling_array_io_out_5[7]};
	wire [15:0] his_2_1 = {_scaling_array_io_out_11[6:0], _scaling_array_io_out_10, _scaling_array_io_out_9[7]};
	wire [15:0] his_3_1 = {_scaling_array_io_out_15[6:0], _scaling_array_io_out_14, _scaling_array_io_out_13[7]};
	wire [31:0] his_0_2 = {_scaling_array_io_out_7[6:0], _scaling_array_io_out_6, _scaling_array_io_out_5, _scaling_array_io_out_4, _scaling_array_io_out_3[7]};
	wire [31:0] his_1_2 = {_scaling_array_io_out_15[6:0], _scaling_array_io_out_14, _scaling_array_io_out_13, _scaling_array_io_out_12, _scaling_array_io_out_11[7]};
	wire [255:0] _GEN = {narrow_signed_clips_0, (_scaling_array_io_out_15[7] ? 32'h80000000 : 32'h7fffffff), (_scaling_array_io_out_7[7] ? 32'h80000000 : 32'h7fffffff), (_scaling_array_io_out_15[7] ? 16'h8000 : 16'h7fff), (_scaling_array_io_out_11[7] ? 16'h8000 : 16'h7fff), (_scaling_array_io_out_7[7] ? 16'h8000 : 16'h7fff), (_scaling_array_io_out_3[7] ? 16'h8000 : 16'h7fff), narrow_signed_clips_0};
	wire [31:0] _GEN_0 = {narrow_signed_masks_0, {4 {(_scaling_array_io_out_15[7] & (his_1_2 != 32'hffffffff)) | (~_scaling_array_io_out_15[7] & |his_1_2)}}, {4 {(_scaling_array_io_out_7[7] & (his_0_2 != 32'hffffffff)) | (~_scaling_array_io_out_7[7] & |his_0_2)}}, {2 {(_scaling_array_io_out_15[7] & (his_3_1 != 16'hffff)) | (~_scaling_array_io_out_15[7] & |his_3_1)}}, {2 {(_scaling_array_io_out_11[7] & (his_2_1 != 16'hffff)) | (~_scaling_array_io_out_11[7] & |his_2_1)}}, {2 {(_scaling_array_io_out_7[7] & (his_1_1 != 16'hffff)) | (~_scaling_array_io_out_7[7] & |his_1_1)}}, {2 {(_scaling_array_io_out_3[7] & (his_0_1 != 16'hffff)) | (~_scaling_array_io_out_3[7] & |his_0_1)}}, narrow_signed_masks_0};
	wire [31:0] _GEN_1 = {_narrow_unsigned_mask_T_25, {4 {|{_scaling_array_io_carry_15, _scaling_array_io_out_15, _scaling_array_io_out_14, _scaling_array_io_out_13, _scaling_array_io_out_12}}}, {4 {|{_scaling_array_io_carry_7, _scaling_array_io_out_7, _scaling_array_io_out_6, _scaling_array_io_out_5, _scaling_array_io_out_4}}}, {2 {|{_scaling_array_io_carry_15, _scaling_array_io_out_15, _scaling_array_io_out_14}}}, {2 {|{_scaling_array_io_carry_11, _scaling_array_io_out_11, _scaling_array_io_out_10}}}, {2 {|{_scaling_array_io_carry_7, _scaling_array_io_out_7, _scaling_array_io_out_6}}}, {2 {|{_scaling_array_io_carry_3, _scaling_array_io_out_3, _scaling_array_io_out_2}}}, _narrow_unsigned_mask_T_25};
	wire [7:0] narrow_mask = (signed_pipe ? _GEN_0[_narrow_out_clipped_T_3 * 8+:8] : _GEN_1[_narrow_out_clipped_T_3 * 8+:8]);
	wire [63:0] _narrow_out_clipped_T = {_scaling_array_io_out_14, _scaling_array_io_out_12, _scaling_array_io_out_10, _scaling_array_io_out_8, _scaling_array_io_out_6, _scaling_array_io_out_4, _scaling_array_io_out_2, _scaling_array_io_out_0};
	wire [255:0] _GEN_2 = {_narrow_out_clipped_T, _scaling_array_io_out_11, _scaling_array_io_out_10, _scaling_array_io_out_9, _scaling_array_io_out_8, _scaling_array_io_out_3, _scaling_array_io_out_2, _scaling_array_io_out_1, _scaling_array_io_out_0, _scaling_array_io_out_13, _scaling_array_io_out_12, _scaling_array_io_out_9, _scaling_array_io_out_8, _scaling_array_io_out_5, _scaling_array_io_out_4, _scaling_array_io_out_1, _scaling_array_io_out_0, _narrow_out_clipped_T};
	wire [7:0] narrow_out_clipped_0 = (narrow_mask[0] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 7-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 7-:8]);
	wire [7:0] narrow_out_clipped_1 = (narrow_mask[1] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 15-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 15-:8]);
	wire [7:0] narrow_out_clipped_2 = (narrow_mask[2] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 23-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 23-:8]);
	wire [7:0] narrow_out_clipped_3 = (narrow_mask[3] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 31-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 31-:8]);
	wire [7:0] narrow_out_clipped_4 = (narrow_mask[4] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 39-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 39-:8]);
	wire [7:0] narrow_out_clipped_5 = (narrow_mask[5] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 47-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 47-:8]);
	wire [7:0] narrow_out_clipped_6 = (narrow_mask[6] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 55-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 55-:8]);
	wire [7:0] narrow_out_clipped_7 = (narrow_mask[7] & scaling_pipe ? (signed_pipe ? _GEN[(_narrow_out_clipped_T_3 * 64) + 63-:8] : 8'hff) : _GEN_2[(_narrow_out_clipped_T_3 * 64) + 63-:8]);
	always @(posedge clock) begin
		shifted_0 <= _shifter_io_out[7:0];
		shifted_1 <= _shifter_io_out[15:8];
		shifted_2 <= _shifter_io_out[23:16];
		shifted_3 <= _shifter_io_out[31:24];
		shifted_4 <= _shifter_io_out[39:32];
		shifted_5 <= _shifter_io_out[47:40];
		shifted_6 <= _shifter_io_out[55:48];
		shifted_7 <= _shifter_io_out[63:56];
		shifted_8 <= _shifter_1_io_out[7:0];
		shifted_9 <= _shifter_1_io_out[15:8];
		shifted_10 <= _shifter_1_io_out[23:16];
		shifted_11 <= _shifter_1_io_out[31:24];
		shifted_12 <= _shifter_1_io_out[39:32];
		shifted_13 <= _shifter_1_io_out[47:40];
		shifted_14 <= _shifter_1_io_out[55:48];
		shifted_15 <= _shifter_1_io_out[63:56];
		rounding_incrs_0 <= _shifter_io_round[0];
		rounding_incrs_1 <= _shifter_io_round[1];
		rounding_incrs_2 <= _shifter_io_round[2];
		rounding_incrs_3 <= _shifter_io_round[3];
		rounding_incrs_4 <= _shifter_io_round[4];
		rounding_incrs_5 <= _shifter_io_round[5];
		rounding_incrs_6 <= _shifter_io_round[6];
		rounding_incrs_7 <= _shifter_io_round[7];
		rounding_incrs_8 <= _shifter_1_io_round[0];
		rounding_incrs_9 <= _shifter_1_io_round[1];
		rounding_incrs_10 <= _shifter_1_io_round[2];
		rounding_incrs_11 <= _shifter_1_io_round[3];
		rounding_incrs_12 <= _shifter_1_io_round[4];
		rounding_incrs_13 <= _shifter_1_io_round[5];
		rounding_incrs_14 <= _shifter_1_io_round[6];
		rounding_incrs_15 <= _shifter_1_io_round[7];
		in_eew_pipe <= io_in_eew;
		signed_pipe <= io_signed;
		scaling_pipe <= io_scaling;
		narrowing_pipe <= io_narrowing;
	end
	ShiftUnit shifter(
		.io_in_eew(io_in_eew),
		.io_in(io_in[63:0]),
		.io_shamt({io_shamt[63:6], io_shamt[5:0] | _shifter_io_shamt_T_4}),
		.io_rot(io_rot),
		.io_shl(io_shl),
		.io_signed(io_signed),
		.io_rm(io_rm),
		.io_out(_shifter_io_out),
		.io_round(_shifter_io_round)
	);
	ShiftUnit shifter_1(
		.io_in_eew(io_in_eew),
		.io_in(io_in[127:64]),
		.io_shamt({io_shamt[127:70], io_shamt[69:64] | _shifter_io_shamt_T_4}),
		.io_rot(io_rot),
		.io_shl(io_shl),
		.io_signed(io_signed),
		.io_rm(io_rm),
		.io_out(_shifter_1_io_out),
		.io_round(_shifter_1_io_round)
	);
	AdderArray scaling_array(
		.io_in1_0(shifted_0),
		.io_in1_1(shifted_1),
		.io_in1_2(shifted_2),
		.io_in1_3(shifted_3),
		.io_in1_4(shifted_4),
		.io_in1_5(shifted_5),
		.io_in1_6(shifted_6),
		.io_in1_7(shifted_7),
		.io_in1_8(shifted_8),
		.io_in1_9(shifted_9),
		.io_in1_10(shifted_10),
		.io_in1_11(shifted_11),
		.io_in1_12(shifted_12),
		.io_in1_13(shifted_13),
		.io_in1_14(shifted_14),
		.io_in1_15(shifted_15),
		.io_in2_0(8'h00),
		.io_in2_1(8'h00),
		.io_in2_2(8'h00),
		.io_in2_3(8'h00),
		.io_in2_4(8'h00),
		.io_in2_5(8'h00),
		.io_in2_6(8'h00),
		.io_in2_7(8'h00),
		.io_in2_8(8'h00),
		.io_in2_9(8'h00),
		.io_in2_10(8'h00),
		.io_in2_11(8'h00),
		.io_in2_12(8'h00),
		.io_in2_13(8'h00),
		.io_in2_14(8'h00),
		.io_in2_15(8'h00),
		.io_incr_0(scaling_pipe & rounding_incrs_0),
		.io_incr_1(scaling_pipe & rounding_incrs_1),
		.io_incr_2(scaling_pipe & rounding_incrs_2),
		.io_incr_3(scaling_pipe & rounding_incrs_3),
		.io_incr_4(scaling_pipe & rounding_incrs_4),
		.io_incr_5(scaling_pipe & rounding_incrs_5),
		.io_incr_6(scaling_pipe & rounding_incrs_6),
		.io_incr_7(scaling_pipe & rounding_incrs_7),
		.io_incr_8(scaling_pipe & rounding_incrs_8),
		.io_incr_9(scaling_pipe & rounding_incrs_9),
		.io_incr_10(scaling_pipe & rounding_incrs_10),
		.io_incr_11(scaling_pipe & rounding_incrs_11),
		.io_incr_12(scaling_pipe & rounding_incrs_12),
		.io_incr_13(scaling_pipe & rounding_incrs_13),
		.io_incr_14(scaling_pipe & rounding_incrs_14),
		.io_incr_15(scaling_pipe & rounding_incrs_15),
		.io_mask_carry(16'h0000),
		.io_signed(1'h0),
		.io_eew(in_eew_pipe),
		.io_avg(1'h0),
		.io_rm(2'h0),
		.io_sub(1'h0),
		.io_cmask(1'h0),
		.io_out_0(_scaling_array_io_out_0),
		.io_out_1(_scaling_array_io_out_1),
		.io_out_2(_scaling_array_io_out_2),
		.io_out_3(_scaling_array_io_out_3),
		.io_out_4(_scaling_array_io_out_4),
		.io_out_5(_scaling_array_io_out_5),
		.io_out_6(_scaling_array_io_out_6),
		.io_out_7(_scaling_array_io_out_7),
		.io_out_8(_scaling_array_io_out_8),
		.io_out_9(_scaling_array_io_out_9),
		.io_out_10(_scaling_array_io_out_10),
		.io_out_11(_scaling_array_io_out_11),
		.io_out_12(_scaling_array_io_out_12),
		.io_out_13(_scaling_array_io_out_13),
		.io_out_14(_scaling_array_io_out_14),
		.io_out_15(_scaling_array_io_out_15),
		.io_carry_0(),
		.io_carry_1(_scaling_array_io_carry_1),
		.io_carry_2(),
		.io_carry_3(_scaling_array_io_carry_3),
		.io_carry_4(),
		.io_carry_5(_scaling_array_io_carry_5),
		.io_carry_6(),
		.io_carry_7(_scaling_array_io_carry_7),
		.io_carry_8(),
		.io_carry_9(_scaling_array_io_carry_9),
		.io_carry_10(),
		.io_carry_11(_scaling_array_io_carry_11),
		.io_carry_12(),
		.io_carry_13(_scaling_array_io_carry_13),
		.io_carry_14(),
		.io_carry_15(_scaling_array_io_carry_15)
	);
	assign io_out_0 = (narrowing_pipe ? narrow_out_clipped_0 : _scaling_array_io_out_0);
	assign io_out_1 = (narrowing_pipe ? narrow_out_clipped_1 : _scaling_array_io_out_1);
	assign io_out_2 = (narrowing_pipe ? narrow_out_clipped_2 : _scaling_array_io_out_2);
	assign io_out_3 = (narrowing_pipe ? narrow_out_clipped_3 : _scaling_array_io_out_3);
	assign io_out_4 = (narrowing_pipe ? narrow_out_clipped_4 : _scaling_array_io_out_4);
	assign io_out_5 = (narrowing_pipe ? narrow_out_clipped_5 : _scaling_array_io_out_5);
	assign io_out_6 = (narrowing_pipe ? narrow_out_clipped_6 : _scaling_array_io_out_6);
	assign io_out_7 = (narrowing_pipe ? narrow_out_clipped_7 : _scaling_array_io_out_7);
	assign io_out_8 = (narrowing_pipe ? narrow_out_clipped_0 : _scaling_array_io_out_8);
	assign io_out_9 = (narrowing_pipe ? narrow_out_clipped_1 : _scaling_array_io_out_9);
	assign io_out_10 = (narrowing_pipe ? narrow_out_clipped_2 : _scaling_array_io_out_10);
	assign io_out_11 = (narrowing_pipe ? narrow_out_clipped_3 : _scaling_array_io_out_11);
	assign io_out_12 = (narrowing_pipe ? narrow_out_clipped_4 : _scaling_array_io_out_12);
	assign io_out_13 = (narrowing_pipe ? narrow_out_clipped_5 : _scaling_array_io_out_13);
	assign io_out_14 = (narrowing_pipe ? narrow_out_clipped_6 : _scaling_array_io_out_14);
	assign io_out_15 = (narrowing_pipe ? narrow_out_clipped_7 : _scaling_array_io_out_15);
	assign io_set_vxsat = (narrowing_pipe & scaling_pipe ? {2 {narrow_mask}} : 16'h0000);
endmodule
module ShiftBlock (
	io_in,
	io_shamt,
	io_shl,
	io_sign,
	io_rm,
	io_out,
	io_round
);
	input [63:0] io_in;
	input [6:0] io_shamt;
	input io_shl;
	input io_sign;
	input [1:0] io_rm;
	output wire [63:0] io_out;
	output wire io_round;
	wire [37:0] _GEN = {io_in[11:8], io_in[15:12], io_in[19:16], io_in[23:20], io_in[27:24], io_in[31:28], io_in[35:32], io_in[39:36], io_in[43:40], io_in[47:46]} & 38'h3333333333;
	wire [7:0] _GEN_0 = _GEN[37:30] | ({io_in[15:12], io_in[19:16]} & 8'h33);
	wire [1:0] _GEN_1 = _GEN[27:26] | io_in[21:20];
	wire [7:0] _GEN_2 = _GEN[21:14] | ({io_in[31:28], io_in[35:32]} & 8'h33);
	wire [1:0] _GEN_3 = _GEN[11:10] | io_in[37:36];
	wire [7:0] _GEN_4 = {_GEN[5:0], 2'h0} | ({io_in[47:44], io_in[51:48]} & 8'h33);
	wire [50:0] _GEN_5 = {io_in[5:4], io_in[7:6], io_in[9:8], _GEN_0, io_in[19:18], _GEN_1, io_in[23:22], io_in[25:24], _GEN_2, io_in[35:34], _GEN_3, io_in[39:38], io_in[41:40], _GEN_4, io_in[51:50], io_in[53:52], io_in[55]} & 51'h5555555555555;
	wire [65:0] _full_shifted_T_63 = $signed($signed({(io_shl ? {1'h0, io_in[0], io_in[1], io_in[2], io_in[3], io_in[4], _GEN_5[50:47] | ({io_in[7:6], io_in[9:8]} & 4'h5), _GEN_5[46:39] | (_GEN_0 & 8'h55), _GEN_0[1], _GEN_5[37] | io_in[18], {io_in[19], 1'h0} | (_GEN_1 & 2'h1), _GEN_5[34:31] | ({io_in[23:22], io_in[25:24]} & 4'h5), _GEN_5[30:23] | (_GEN_2 & 8'h55), _GEN_2[1], _GEN_5[21] | io_in[34], {io_in[35], 1'h0} | (_GEN_3 & 2'h1), _GEN_5[18:15] | ({io_in[39:38], io_in[41:40]} & 4'h5), _GEN_5[14:7] | (_GEN_4 & 8'h55), _GEN_4[1], _GEN_5[5] | io_in[50], io_in[51], io_in[52], {_GEN_5[2:0], 1'h0} | ({io_in[55:54], io_in[57:56]} & 4'h5), io_in[57], io_in[58], io_in[59], io_in[60], io_in[61], io_in[62], io_in[63]} : {io_sign, io_in}), 1'h0}) >>> io_shamt);
	wire [37:0] _GEN_6 = {_full_shifted_T_63[12:9], _full_shifted_T_63[16:13], _full_shifted_T_63[20:17], _full_shifted_T_63[24:21], _full_shifted_T_63[28:25], _full_shifted_T_63[32:29], _full_shifted_T_63[36:33], _full_shifted_T_63[40:37], _full_shifted_T_63[44:41], _full_shifted_T_63[48:47]} & 38'h3333333333;
	wire [7:0] _GEN_7 = _GEN_6[37:30] | ({_full_shifted_T_63[16:13], _full_shifted_T_63[20:17]} & 8'h33);
	wire [1:0] _GEN_8 = _GEN_6[27:26] | _full_shifted_T_63[22:21];
	wire [7:0] _GEN_9 = _GEN_6[21:14] | ({_full_shifted_T_63[32:29], _full_shifted_T_63[36:33]} & 8'h33);
	wire [1:0] _GEN_10 = _GEN_6[11:10] | _full_shifted_T_63[38:37];
	wire [7:0] _GEN_11 = {_GEN_6[5:0], 2'h0} | ({_full_shifted_T_63[48:45], _full_shifted_T_63[52:49]} & 8'h33);
	wire [50:0] _GEN_12 = {_full_shifted_T_63[6:5], _full_shifted_T_63[8:7], _full_shifted_T_63[10:9], _GEN_7, _full_shifted_T_63[20:19], _GEN_8, _full_shifted_T_63[24:23], _full_shifted_T_63[26:25], _GEN_9, _full_shifted_T_63[36:35], _GEN_10, _full_shifted_T_63[40:39], _full_shifted_T_63[42:41], _GEN_11, _full_shifted_T_63[52:51], _full_shifted_T_63[54:53], _full_shifted_T_63[56]} & 51'h5555555555555;
	wire [127:0] _io_round_T_2 = 128'h00000000000000000000000000000001 << io_shamt;
	wire [64:0] _io_round_T_3 = _io_round_T_2[64:0] - 65'h00000000000000001;
	wire [63:0] _io_round_T_7 = io_in & _io_round_T_3[64:1];
	assign io_out = (io_shl ? {_full_shifted_T_63[1], _full_shifted_T_63[2], _full_shifted_T_63[3], _full_shifted_T_63[4], _full_shifted_T_63[5], _GEN_12[50:47] | ({_full_shifted_T_63[8:7], _full_shifted_T_63[10:9]} & 4'h5), _GEN_12[46:39] | (_GEN_7 & 8'h55), _GEN_7[1], _GEN_12[37] | _full_shifted_T_63[19], {_full_shifted_T_63[20], 1'h0} | (_GEN_8 & 2'h1), _GEN_12[34:31] | ({_full_shifted_T_63[24:23], _full_shifted_T_63[26:25]} & 4'h5), _GEN_12[30:23] | (_GEN_9 & 8'h55), _GEN_9[1], _GEN_12[21] | _full_shifted_T_63[35], {_full_shifted_T_63[36], 1'h0} | (_GEN_10 & 2'h1), _GEN_12[18:15] | ({_full_shifted_T_63[40:39], _full_shifted_T_63[42:41]} & 4'h5), _GEN_12[14:7] | (_GEN_11 & 8'h55), _GEN_11[1], _GEN_12[5] | _full_shifted_T_63[51], _full_shifted_T_63[52], _full_shifted_T_63[53], {_GEN_12[2:0], 1'h0} | ({_full_shifted_T_63[56:55], _full_shifted_T_63[58:57]} & 4'h5), _full_shifted_T_63[58], _full_shifted_T_63[59], _full_shifted_T_63[60], _full_shifted_T_63[61], _full_shifted_T_63[62], _full_shifted_T_63[63], _full_shifted_T_63[64]} : _full_shifted_T_63[64:1]);
	assign io_round = (&io_rm ? ~_full_shifted_T_63[1] & |{_full_shifted_T_63[0], _io_round_T_7} : ((io_rm != 2'h2) & (((io_rm != 2'h1) | (|_io_round_T_7)) | _full_shifted_T_63[1])) & _full_shifted_T_63[0]);
endmodule
module ShiftBlock_2 (
	io_in,
	io_shamt,
	io_shl,
	io_sign,
	io_rm,
	io_out,
	io_round
);
	input [31:0] io_in;
	input [5:0] io_shamt;
	input io_shl;
	input io_sign;
	input [1:0] io_rm;
	output wire [31:0] io_out;
	output wire io_round;
	wire [18:0] _GEN = {io_in[5:4], io_in[7:6], io_in[9:8], io_in[11:10], io_in[13:12], io_in[15:14], io_in[17:16], io_in[19:18], io_in[21:20], io_in[23]} & 19'h55555;
	wire [33:0] _full_shifted_T_53 = $signed($signed({(io_shl ? {1'h0, io_in[0], io_in[1], io_in[2], io_in[3], io_in[4], _GEN[18:15] | ({io_in[7:6], io_in[9:8]} & 4'h5), io_in[9], _GEN[13] | io_in[10], io_in[11], io_in[12], _GEN[10:7] | ({io_in[15:14], io_in[17:16]} & 4'h5), io_in[17], _GEN[5] | io_in[18], io_in[19], io_in[20], {_GEN[2:0], 1'h0} | ({io_in[23:22], io_in[25:24]} & 4'h5), io_in[25], io_in[26], io_in[27], io_in[28], io_in[29], io_in[30], io_in[31]} : {io_sign, io_in}), 1'h0}) >>> io_shamt);
	wire [18:0] _GEN_0 = {_full_shifted_T_53[6:5], _full_shifted_T_53[8:7], _full_shifted_T_53[10:9], _full_shifted_T_53[12:11], _full_shifted_T_53[14:13], _full_shifted_T_53[16:15], _full_shifted_T_53[18:17], _full_shifted_T_53[20:19], _full_shifted_T_53[22:21], _full_shifted_T_53[24]} & 19'h55555;
	wire [63:0] _io_round_T_2 = 64'h0000000000000001 << io_shamt;
	wire [32:0] _io_round_T_3 = _io_round_T_2[32:0] - 33'h000000001;
	wire [31:0] _io_round_T_7 = io_in & _io_round_T_3[32:1];
	assign io_out = (io_shl ? {_full_shifted_T_53[1], _full_shifted_T_53[2], _full_shifted_T_53[3], _full_shifted_T_53[4], _full_shifted_T_53[5], _GEN_0[18:15] | ({_full_shifted_T_53[8:7], _full_shifted_T_53[10:9]} & 4'h5), _full_shifted_T_53[10], _GEN_0[13] | _full_shifted_T_53[11], _full_shifted_T_53[12], _full_shifted_T_53[13], _GEN_0[10:7] | ({_full_shifted_T_53[16:15], _full_shifted_T_53[18:17]} & 4'h5), _full_shifted_T_53[18], _GEN_0[5] | _full_shifted_T_53[19], _full_shifted_T_53[20], _full_shifted_T_53[21], {_GEN_0[2:0], 1'h0} | ({_full_shifted_T_53[24:23], _full_shifted_T_53[26:25]} & 4'h5), _full_shifted_T_53[26], _full_shifted_T_53[27], _full_shifted_T_53[28], _full_shifted_T_53[29], _full_shifted_T_53[30], _full_shifted_T_53[31], _full_shifted_T_53[32]} : _full_shifted_T_53[32:1]);
	assign io_round = (&io_rm ? ~_full_shifted_T_53[1] & |{_full_shifted_T_53[0], _io_round_T_7} : ((io_rm != 2'h2) & (((io_rm != 2'h1) | (|_io_round_T_7)) | _full_shifted_T_53[1])) & _full_shifted_T_53[0]);
endmodule
module ShiftBlock_4 (
	io_in,
	io_shamt,
	io_shl,
	io_sign,
	io_rm,
	io_out,
	io_round
);
	input [15:0] io_in;
	input [4:0] io_shamt;
	input io_shl;
	input io_sign;
	input [1:0] io_rm;
	output wire [15:0] io_out;
	output wire io_round;
	wire [17:0] _full_shifted_T_43 = $signed($signed({(io_shl ? {1'h0, io_in[0], io_in[1], io_in[2], io_in[3], io_in[4], io_in[5], io_in[6], io_in[7], io_in[8], io_in[9], io_in[10], io_in[11], io_in[12], io_in[13], io_in[14], io_in[15]} : {io_sign, io_in}), 1'h0}) >>> io_shamt);
	wire [31:0] _io_round_T_2 = 32'h00000001 << io_shamt;
	wire [16:0] _io_round_T_3 = _io_round_T_2[16:0] - 17'h00001;
	wire [15:0] _io_round_T_7 = io_in & _io_round_T_3[16:1];
	assign io_out = (io_shl ? {_full_shifted_T_43[1], _full_shifted_T_43[2], _full_shifted_T_43[3], _full_shifted_T_43[4], _full_shifted_T_43[5], _full_shifted_T_43[6], _full_shifted_T_43[7], _full_shifted_T_43[8], _full_shifted_T_43[9], _full_shifted_T_43[10], _full_shifted_T_43[11], _full_shifted_T_43[12], _full_shifted_T_43[13], _full_shifted_T_43[14], _full_shifted_T_43[15], _full_shifted_T_43[16]} : _full_shifted_T_43[16:1]);
	assign io_round = (&io_rm ? ~_full_shifted_T_43[1] & |{_full_shifted_T_43[0], _io_round_T_7} : ((io_rm != 2'h2) & (((io_rm != 2'h1) | (|_io_round_T_7)) | _full_shifted_T_43[1])) & _full_shifted_T_43[0]);
endmodule
module ShiftBlock_8 (
	io_in,
	io_shamt,
	io_shl,
	io_sign,
	io_rm,
	io_out,
	io_round
);
	input [7:0] io_in;
	input [3:0] io_shamt;
	input io_shl;
	input io_sign;
	input [1:0] io_rm;
	output wire [7:0] io_out;
	output wire io_round;
	wire [9:0] _full_shifted_T_33 = $signed($signed({(io_shl ? {1'h0, io_in[0], io_in[1], io_in[2], io_in[3], io_in[4], io_in[5], io_in[6], io_in[7]} : {io_sign, io_in}), 1'h0}) >>> io_shamt);
	wire [15:0] _io_round_T_2 = 16'h0001 << io_shamt;
	wire [8:0] _io_round_T_3 = _io_round_T_2[8:0] - 9'h001;
	wire [7:0] _io_round_T_7 = io_in & _io_round_T_3[8:1];
	assign io_out = (io_shl ? {_full_shifted_T_33[1], _full_shifted_T_33[2], _full_shifted_T_33[3], _full_shifted_T_33[4], _full_shifted_T_33[5], _full_shifted_T_33[6], _full_shifted_T_33[7], _full_shifted_T_33[8]} : _full_shifted_T_33[8:1]);
	assign io_round = (&io_rm ? ~_full_shifted_T_33[1] & |{_full_shifted_T_33[0], _io_round_T_7} : ((io_rm != 2'h2) & (((io_rm != 2'h1) | (|_io_round_T_7)) | _full_shifted_T_33[1])) & _full_shifted_T_33[0]);
endmodule
module ShiftPipe (
	clock,
	io_set_vxsat,
	io_write_valid,
	io_write_bits_eg,
	io_write_bits_data,
	io_write_bits_mask,
	io_pipe_0_bits_eidx,
	io_pipe_0_bits_rvs1_eew,
	io_pipe_0_bits_rvs2_eew,
	io_pipe_0_bits_vd_eew,
	io_pipe_0_bits_sew,
	io_pipe_0_bits_rm,
	io_pipe_0_bits_funct3,
	io_pipe_0_bits_funct6,
	io_pipe_0_bits_rs1,
	io_pipe_0_bits_rs2,
	io_pipe_0_bits_rvs1_data,
	io_pipe_0_bits_rvs2_data,
	io_pipe_1_valid,
	io_pipe_1_bits_wvd_eg,
	io_pipe_1_bits_wmask
);
	input clock;
	output wire io_set_vxsat;
	output wire io_write_valid;
	output wire [5:0] io_write_bits_eg;
	output wire [127:0] io_write_bits_data;
	output wire [127:0] io_write_bits_mask;
	input [7:0] io_pipe_0_bits_eidx;
	input [1:0] io_pipe_0_bits_rvs1_eew;
	input [1:0] io_pipe_0_bits_rvs2_eew;
	input [1:0] io_pipe_0_bits_vd_eew;
	input [1:0] io_pipe_0_bits_sew;
	input [2:0] io_pipe_0_bits_rm;
	input [2:0] io_pipe_0_bits_funct3;
	input [5:0] io_pipe_0_bits_funct6;
	input [4:0] io_pipe_0_bits_rs1;
	input [4:0] io_pipe_0_bits_rs2;
	input [127:0] io_pipe_0_bits_rvs1_data;
	input [127:0] io_pipe_0_bits_rvs2_data;
	input io_pipe_1_valid;
	input [5:0] io_pipe_1_bits_wvd_eg;
	input [15:0] io_pipe_1_bits_wmask;
	wire [7:0] _shift_arr_io_out_0;
	wire [7:0] _shift_arr_io_out_1;
	wire [7:0] _shift_arr_io_out_2;
	wire [7:0] _shift_arr_io_out_3;
	wire [7:0] _shift_arr_io_out_4;
	wire [7:0] _shift_arr_io_out_5;
	wire [7:0] _shift_arr_io_out_6;
	wire [7:0] _shift_arr_io_out_7;
	wire [7:0] _shift_arr_io_out_8;
	wire [7:0] _shift_arr_io_out_9;
	wire [7:0] _shift_arr_io_out_10;
	wire [7:0] _shift_arr_io_out_11;
	wire [7:0] _shift_arr_io_out_12;
	wire [7:0] _shift_arr_io_out_13;
	wire [7:0] _shift_arr_io_out_14;
	wire [7:0] _shift_arr_io_out_15;
	wire [15:0] _shift_arr_io_set_vxsat;
	wire shift_narrowing = io_pipe_0_bits_vd_eew < io_pipe_0_bits_rvs2_eew;
	wire shift_widening = io_pipe_0_bits_vd_eew > io_pipe_0_bits_rvs2_eew;
	wire [7:0] _narrow_vs1_T_3 = io_pipe_0_bits_eidx >> (3'h4 - {1'h0, (shift_narrowing ? io_pipe_0_bits_rvs2_eew : io_pipe_0_bits_vd_eew)});
	wire [127:0] _narrow_vs1_T_5 = {8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[127:120] : io_pipe_0_bits_rvs1_data[63:56]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[119:112] : io_pipe_0_bits_rvs1_data[55:48]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[111:104] : io_pipe_0_bits_rvs1_data[47:40]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[103:96] : io_pipe_0_bits_rvs1_data[39:32]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[95:88] : io_pipe_0_bits_rvs1_data[31:24]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[87:80] : io_pipe_0_bits_rvs1_data[23:16]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[79:72] : io_pipe_0_bits_rvs1_data[15:8]), 8'h00, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[71:64] : io_pipe_0_bits_rvs1_data[7:0])};
	wire [511:0] _GEN = {_narrow_vs1_T_5, 32'h00000000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[127:96] : io_pipe_0_bits_rvs1_data[63:32]), 32'h00000000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[95:64] : io_pipe_0_bits_rvs1_data[31:0]), 16'h0000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[127:112] : io_pipe_0_bits_rvs1_data[63:48]), 16'h0000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[111:96] : io_pipe_0_bits_rvs1_data[47:32]), 16'h0000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[95:80] : io_pipe_0_bits_rvs1_data[31:16]), 16'h0000, (_narrow_vs1_T_3[0] ? io_pipe_0_bits_rvs1_data[79:64] : io_pipe_0_bits_rvs1_data[15:0]), _narrow_vs1_T_5};
	wire [7:0] _narrow_vs2_T_2 = io_pipe_0_bits_eidx >> (3'h4 - {1'h0, io_pipe_0_bits_vd_eew});
	wire [127:0] _narrow_vs2_T_4 = {8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[127:120] : io_pipe_0_bits_rvs2_data[63:56]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[119:112] : io_pipe_0_bits_rvs2_data[55:48]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[111:104] : io_pipe_0_bits_rvs2_data[47:40]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[103:96] : io_pipe_0_bits_rvs2_data[39:32]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[95:88] : io_pipe_0_bits_rvs2_data[31:24]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[87:80] : io_pipe_0_bits_rvs2_data[23:16]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[79:72] : io_pipe_0_bits_rvs2_data[15:8]), 8'h00, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[71:64] : io_pipe_0_bits_rvs2_data[7:0])};
	wire [511:0] _GEN_0 = {_narrow_vs2_T_4, 32'h00000000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[127:96] : io_pipe_0_bits_rvs2_data[63:32]), 32'h00000000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[95:64] : io_pipe_0_bits_rvs2_data[31:0]), 16'h0000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[127:112] : io_pipe_0_bits_rvs2_data[63:48]), 16'h0000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[111:96] : io_pipe_0_bits_rvs2_data[47:32]), 16'h0000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[95:80] : io_pipe_0_bits_rvs2_data[31:16]), 16'h0000, (_narrow_vs2_T_2[0] ? io_pipe_0_bits_rvs2_data[79:64] : io_pipe_0_bits_rvs2_data[15:0]), _narrow_vs2_T_4};
	wire _shift_arr_io_shamt_T = shift_narrowing | shift_widening;
	wire _shift_arr_io_rot_T = io_pipe_0_bits_funct3 == 3'h0;
	wire _shift_arr_io_rot_T_1 = io_pipe_0_bits_funct3 == 3'h3;
	wire _shift_arr_io_rot_T_2 = io_pipe_0_bits_funct3 == 3'h4;
	wire [6:0] _shift_arr_io_rori_hi_WIRE = {1'h0, io_pipe_0_bits_funct6};
	wire [6:0] _shift_arr_io_rot_T_5 = ((_shift_arr_io_rot_T | _shift_arr_io_rot_T_1) | _shift_arr_io_rot_T_2 ? _shift_arr_io_rori_hi_WIRE : 7'h40);
	ShiftArray shift_arr(
		.clock(clock),
		.io_in_eew((shift_widening ? io_pipe_0_bits_vd_eew : io_pipe_0_bits_rvs2_eew)),
		.io_in({(shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 127-:8] : io_pipe_0_bits_rvs2_data[127:120]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 119-:8] : io_pipe_0_bits_rvs2_data[119:112]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 111-:8] : io_pipe_0_bits_rvs2_data[111:104]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 103-:8] : io_pipe_0_bits_rvs2_data[103:96]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 95-:8] : io_pipe_0_bits_rvs2_data[95:88]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 87-:8] : io_pipe_0_bits_rvs2_data[87:80]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 79-:8] : io_pipe_0_bits_rvs2_data[79:72]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 71-:8] : io_pipe_0_bits_rvs2_data[71:64]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 63-:8] : io_pipe_0_bits_rvs2_data[63:56]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 55-:8] : io_pipe_0_bits_rvs2_data[55:48]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 47-:8] : io_pipe_0_bits_rvs2_data[47:40]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 39-:8] : io_pipe_0_bits_rvs2_data[39:32]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 31-:8] : io_pipe_0_bits_rvs2_data[31:24]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 23-:8] : io_pipe_0_bits_rvs2_data[23:16]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 15-:8] : io_pipe_0_bits_rvs2_data[15:8]), (shift_widening ? _GEN_0[(io_pipe_0_bits_rvs2_eew * 128) + 7-:8] : io_pipe_0_bits_rvs2_data[7:0])}),
		.io_shamt({(_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 127-:8] : io_pipe_0_bits_rvs1_data[127:120]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 119-:8] : io_pipe_0_bits_rvs1_data[119:112]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 111-:8] : io_pipe_0_bits_rvs1_data[111:104]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 103-:8] : io_pipe_0_bits_rvs1_data[103:96]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 95-:8] : io_pipe_0_bits_rvs1_data[95:88]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 87-:8] : io_pipe_0_bits_rvs1_data[87:80]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 79-:8] : io_pipe_0_bits_rvs1_data[79:72]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 71-:8] : io_pipe_0_bits_rvs1_data[71:64]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 63-:8] : io_pipe_0_bits_rvs1_data[63:56]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 55-:8] : io_pipe_0_bits_rvs1_data[55:48]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 47-:8] : io_pipe_0_bits_rvs1_data[47:40]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 39-:8] : io_pipe_0_bits_rvs1_data[39:32]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 31-:8] : io_pipe_0_bits_rvs1_data[31:24]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 23-:8] : io_pipe_0_bits_rvs1_data[23:16]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 15-:8] : io_pipe_0_bits_rvs1_data[15:8]), (_shift_arr_io_shamt_T ? _GEN[(io_pipe_0_bits_rvs1_eew * 128) + 7-:8] : io_pipe_0_bits_rvs1_data[7:0])}),
		.io_rori_hi((((_shift_arr_io_rot_T | _shift_arr_io_rot_T_1) | _shift_arr_io_rot_T_2 ? _shift_arr_io_rori_hi_WIRE : 7'h40) == 7'h15) & _shift_arr_io_rot_T_1),
		.io_rot(|{_shift_arr_io_rot_T_5 == 7'h14, _shift_arr_io_rot_T_5 == 7'h15}),
		.io_shl(&{io_pipe_0_bits_funct6[0], ~io_pipe_0_bits_funct6[3]}),
		.io_signed(io_pipe_0_bits_funct6[0]),
		.io_scaling(io_pipe_0_bits_funct6[1]),
		.io_rm(io_pipe_0_bits_rm[1:0]),
		.io_narrowing(shift_narrowing),
		.io_out_0(_shift_arr_io_out_0),
		.io_out_1(_shift_arr_io_out_1),
		.io_out_2(_shift_arr_io_out_2),
		.io_out_3(_shift_arr_io_out_3),
		.io_out_4(_shift_arr_io_out_4),
		.io_out_5(_shift_arr_io_out_5),
		.io_out_6(_shift_arr_io_out_6),
		.io_out_7(_shift_arr_io_out_7),
		.io_out_8(_shift_arr_io_out_8),
		.io_out_9(_shift_arr_io_out_9),
		.io_out_10(_shift_arr_io_out_10),
		.io_out_11(_shift_arr_io_out_11),
		.io_out_12(_shift_arr_io_out_12),
		.io_out_13(_shift_arr_io_out_13),
		.io_out_14(_shift_arr_io_out_14),
		.io_out_15(_shift_arr_io_out_15),
		.io_set_vxsat(_shift_arr_io_set_vxsat)
	);
	assign io_set_vxsat = io_pipe_1_valid & |(_shift_arr_io_set_vxsat & io_pipe_1_bits_wmask);
	assign io_write_valid = io_pipe_1_valid;
	assign io_write_bits_eg = io_pipe_1_bits_wvd_eg;
	assign io_write_bits_data = {_shift_arr_io_out_15, _shift_arr_io_out_14, _shift_arr_io_out_13, _shift_arr_io_out_12, _shift_arr_io_out_11, _shift_arr_io_out_10, _shift_arr_io_out_9, _shift_arr_io_out_8, _shift_arr_io_out_7, _shift_arr_io_out_6, _shift_arr_io_out_5, _shift_arr_io_out_4, _shift_arr_io_out_3, _shift_arr_io_out_2, _shift_arr_io_out_1, _shift_arr_io_out_0};
	assign io_write_bits_mask = {{8 {io_pipe_1_bits_wmask[15]}}, {8 {io_pipe_1_bits_wmask[14]}}, {8 {io_pipe_1_bits_wmask[13]}}, {8 {io_pipe_1_bits_wmask[12]}}, {8 {io_pipe_1_bits_wmask[11]}}, {8 {io_pipe_1_bits_wmask[10]}}, {8 {io_pipe_1_bits_wmask[9]}}, {8 {io_pipe_1_bits_wmask[8]}}, {8 {io_pipe_1_bits_wmask[7]}}, {8 {io_pipe_1_bits_wmask[6]}}, {8 {io_pipe_1_bits_wmask[5]}}, {8 {io_pipe_1_bits_wmask[4]}}, {8 {io_pipe_1_bits_wmask[3]}}, {8 {io_pipe_1_bits_wmask[2]}}, {8 {io_pipe_1_bits_wmask[1]}}, {8 {io_pipe_1_bits_wmask[0]}}};
endmodule
module ShiftUnit (
	io_in_eew,
	io_in,
	io_shamt,
	io_rot,
	io_shl,
	io_signed,
	io_rm,
	io_out,
	io_round
);
	input [1:0] io_in_eew;
	input [63:0] io_in;
	input [63:0] io_shamt;
	input io_rot;
	input io_shl;
	input io_signed;
	input [1:0] io_rm;
	output wire [63:0] io_out;
	output wire [7:0] io_round;
	wire [7:0] _rotator_7_io_out;
	wire [7:0] _shifter_7_io_out;
	wire _shifter_7_io_round;
	wire [7:0] _rotator_6_io_out;
	wire [7:0] _shifter_6_io_out;
	wire _shifter_6_io_round;
	wire [7:0] _rotator_5_io_out;
	wire [7:0] _shifter_5_io_out;
	wire _shifter_5_io_round;
	wire [7:0] _rotator_4_io_out;
	wire [7:0] _shifter_4_io_out;
	wire _shifter_4_io_round;
	wire [15:0] _rotator_3_io_out;
	wire [15:0] _shifter_3_io_out;
	wire _shifter_3_io_round;
	wire [15:0] _rotator_2_io_out;
	wire [15:0] _shifter_2_io_out;
	wire _shifter_2_io_round;
	wire [31:0] _rotator_1_io_out;
	wire [31:0] _shifter_1_io_out;
	wire _shifter_1_io_round;
	wire [63:0] _rotator_io_out;
	wire [63:0] _shifter_io_out;
	wire _shifter_io_round;
	wire [23:0] _GEN = 24'hfdf3c7;
	wire _shifter_io_sign_T_53 = io_in_eew == 2'h0;
	wire _shifter_io_sign_T_38 = io_in_eew == 2'h1;
	wire _shifter_io_sign_T_20 = io_in_eew == 2'h2;
	wire [5:0] _GEN_0 = ((((_shifter_io_sign_T_53 ? io_shamt[5:0] : 6'h00) | (_shifter_io_sign_T_38 ? io_shamt[5:0] : 6'h00)) | (_shifter_io_sign_T_20 ? io_shamt[5:0] : 6'h00)) | (&io_in_eew ? io_shamt[5:0] : 6'h00)) & _GEN[io_in_eew * 6+:6];
	wire [6:0] _rotator_io_shamt_T_21 = 7'h08 << io_in_eew;
	wire [63:0] _shift_out_3_0_T = (io_rot ? _rotator_io_out : 64'h0000000000000000);
	wire [5:0] shifter_1_io_shamt = (((_shifter_io_sign_T_53 ? io_shamt[13:8] : 6'h00) | (_shifter_io_sign_T_38 ? io_shamt[21:16] : 6'h00)) | (_shifter_io_sign_T_20 ? io_shamt[37:32] : 6'h00)) & _GEN[io_in_eew * 6+:6];
	wire [31:0] _shift_out_2_1_T = (io_rot ? _rotator_1_io_out : 32'h00000000);
	wire [4:0] shifter_2_io_shamt = ((_shifter_io_sign_T_53 ? io_shamt[20:16] : 5'h00) | (_shifter_io_sign_T_38 ? io_shamt[36:32] : 5'h00)) & _GEN[(io_in_eew * 6) + 4-:5];
	wire [15:0] _shift_out_1_2_T = (io_rot ? _rotator_2_io_out : 16'h0000);
	wire [4:0] shifter_3_io_shamt = ((_shifter_io_sign_T_53 ? io_shamt[28:24] : 5'h00) | (_shifter_io_sign_T_38 ? io_shamt[52:48] : 5'h00)) & _GEN[(io_in_eew * 6) + 4-:5];
	wire [15:0] _shift_out_1_3_T = (io_rot ? _rotator_3_io_out : 16'h0000);
	wire [3:0] shifter_4_io_shamt = io_shamt[35:32] & _GEN[(io_in_eew * 6) + 3-:4];
	wire [3:0] shifter_5_io_shamt = io_shamt[43:40] & _GEN[(io_in_eew * 6) + 3-:4];
	wire [3:0] shifter_6_io_shamt = io_shamt[51:48] & _GEN[(io_in_eew * 6) + 3-:4];
	wire [3:0] shifter_7_io_shamt = io_shamt[59:56] & _GEN[(io_in_eew * 6) + 3-:4];
	ShiftBlock shifter(
		.io_in((((_shifter_io_sign_T_53 ? {{56 {io_signed & io_in[7]}}, io_in[7:0]} : 64'h0000000000000000) | (_shifter_io_sign_T_38 ? {{48 {io_signed & io_in[15]}}, io_in[15:0]} : 64'h0000000000000000)) | (_shifter_io_sign_T_20 ? {{32 {io_signed & io_in[31]}}, io_in[31:0]} : 64'h0000000000000000)) | (&io_in_eew ? io_in : 64'h0000000000000000)),
		.io_shamt({1'h0, _GEN_0}),
		.io_shl(io_shl),
		.io_sign(io_signed & ((((_shifter_io_sign_T_53 & io_in[7]) | (_shifter_io_sign_T_38 & io_in[15])) | (_shifter_io_sign_T_20 & io_in[31])) | (&io_in_eew & io_in[63]))),
		.io_rm(io_rm),
		.io_out(_shifter_io_out),
		.io_round(_shifter_io_round)
	);
	ShiftBlock rotator(
		.io_in({32'h00000000, {16'h0000, {8'h00, (_shifter_io_sign_T_53 ? io_in[7:0] : 8'h00)} | (_shifter_io_sign_T_38 ? io_in[15:0] : 16'h0000)} | (_shifter_io_sign_T_20 ? io_in[31:0] : 32'h00000000)} | (&io_in_eew ? io_in : 64'h0000000000000000)),
		.io_shamt(_rotator_io_shamt_T_21 - {1'h0, _GEN_0}),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_io_out),
		.io_round()
	);
	ShiftBlock_2 shifter_1(
		.io_in(((_shifter_io_sign_T_53 ? {{24 {io_signed & io_in[15]}}, io_in[15:8]} : 32'h00000000) | (_shifter_io_sign_T_38 ? {{16 {io_signed & io_in[31]}}, io_in[31:16]} : 32'h00000000)) | (_shifter_io_sign_T_20 ? io_in[63:32] : 32'h00000000)),
		.io_shamt(shifter_1_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & (((_shifter_io_sign_T_53 & io_in[15]) | (_shifter_io_sign_T_38 & io_in[31])) | (_shifter_io_sign_T_20 & io_in[63]))),
		.io_rm(io_rm),
		.io_out(_shifter_1_io_out),
		.io_round(_shifter_1_io_round)
	);
	ShiftBlock_2 rotator_1(
		.io_in({16'h0000, {8'h00, (_shifter_io_sign_T_53 ? io_in[15:8] : 8'h00)} | (_shifter_io_sign_T_38 ? io_in[31:16] : 16'h0000)} | (_shifter_io_sign_T_20 ? io_in[63:32] : 32'h00000000)),
		.io_shamt(_rotator_io_shamt_T_21[5:0] - shifter_1_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_1_io_out),
		.io_round()
	);
	ShiftBlock_4 shifter_2(
		.io_in((_shifter_io_sign_T_53 ? {{8 {io_signed & io_in[23]}}, io_in[23:16]} : 16'h0000) | (_shifter_io_sign_T_38 ? io_in[47:32] : 16'h0000)),
		.io_shamt(shifter_2_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & ((_shifter_io_sign_T_53 & io_in[23]) | (_shifter_io_sign_T_38 & io_in[47]))),
		.io_rm(io_rm),
		.io_out(_shifter_2_io_out),
		.io_round(_shifter_2_io_round)
	);
	ShiftBlock_4 rotator_2(
		.io_in({8'h00, (_shifter_io_sign_T_53 ? io_in[23:16] : 8'h00)} | (_shifter_io_sign_T_38 ? io_in[47:32] : 16'h0000)),
		.io_shamt(_rotator_io_shamt_T_21[4:0] - shifter_2_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_2_io_out),
		.io_round()
	);
	ShiftBlock_4 shifter_3(
		.io_in((_shifter_io_sign_T_53 ? {{8 {io_signed & io_in[31]}}, io_in[31:24]} : 16'h0000) | (_shifter_io_sign_T_38 ? io_in[63:48] : 16'h0000)),
		.io_shamt(shifter_3_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & ((_shifter_io_sign_T_53 & io_in[31]) | (_shifter_io_sign_T_38 & io_in[63]))),
		.io_rm(io_rm),
		.io_out(_shifter_3_io_out),
		.io_round(_shifter_3_io_round)
	);
	ShiftBlock_4 rotator_3(
		.io_in({8'h00, (_shifter_io_sign_T_53 ? io_in[31:24] : 8'h00)} | (_shifter_io_sign_T_38 ? io_in[63:48] : 16'h0000)),
		.io_shamt(_rotator_io_shamt_T_21[4:0] - shifter_3_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_3_io_out),
		.io_round()
	);
	ShiftBlock_8 shifter_4(
		.io_in(io_in[39:32]),
		.io_shamt(shifter_4_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & io_in[39]),
		.io_rm(io_rm),
		.io_out(_shifter_4_io_out),
		.io_round(_shifter_4_io_round)
	);
	ShiftBlock_8 rotator_4(
		.io_in(io_in[39:32]),
		.io_shamt(_rotator_io_shamt_T_21[3:0] - shifter_4_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_4_io_out),
		.io_round()
	);
	ShiftBlock_8 shifter_5(
		.io_in(io_in[47:40]),
		.io_shamt(shifter_5_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & io_in[47]),
		.io_rm(io_rm),
		.io_out(_shifter_5_io_out),
		.io_round(_shifter_5_io_round)
	);
	ShiftBlock_8 rotator_5(
		.io_in(io_in[47:40]),
		.io_shamt(_rotator_io_shamt_T_21[3:0] - shifter_5_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_5_io_out),
		.io_round()
	);
	ShiftBlock_8 shifter_6(
		.io_in(io_in[55:48]),
		.io_shamt(shifter_6_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & io_in[55]),
		.io_rm(io_rm),
		.io_out(_shifter_6_io_out),
		.io_round(_shifter_6_io_round)
	);
	ShiftBlock_8 rotator_6(
		.io_in(io_in[55:48]),
		.io_shamt(_rotator_io_shamt_T_21[3:0] - shifter_6_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_6_io_out),
		.io_round()
	);
	ShiftBlock_8 shifter_7(
		.io_in(io_in[63:56]),
		.io_shamt(shifter_7_io_shamt),
		.io_shl(io_shl),
		.io_sign(io_signed & io_in[63]),
		.io_rm(io_rm),
		.io_out(_shifter_7_io_out),
		.io_round(_shifter_7_io_round)
	);
	ShiftBlock_8 rotator_7(
		.io_in(io_in[63:56]),
		.io_shamt(_rotator_io_shamt_T_21[3:0] - shifter_7_io_shamt),
		.io_shl(~io_shl),
		.io_sign(1'h0),
		.io_rm(2'h0),
		.io_out(_rotator_7_io_out),
		.io_round()
	);
	assign io_out = (((io_in_eew == 2'h0 ? {_shifter_7_io_out | (io_rot ? _rotator_7_io_out : 8'h00), _shifter_6_io_out | (io_rot ? _rotator_6_io_out : 8'h00), _shifter_5_io_out | (io_rot ? _rotator_5_io_out : 8'h00), _shifter_4_io_out | (io_rot ? _rotator_4_io_out : 8'h00), _shifter_3_io_out[7:0] | _shift_out_1_3_T[7:0], _shifter_2_io_out[7:0] | _shift_out_1_2_T[7:0], _shifter_1_io_out[7:0] | _shift_out_2_1_T[7:0], _shifter_io_out[7:0] | _shift_out_3_0_T[7:0]} : 64'h0000000000000000) | (io_in_eew == 2'h1 ? {_shifter_3_io_out | _shift_out_1_3_T, _shifter_2_io_out | _shift_out_1_2_T, _shifter_1_io_out[15:0] | _shift_out_2_1_T[15:0], _shifter_io_out[15:0] | _shift_out_3_0_T[15:0]} : 64'h0000000000000000)) | (io_in_eew == 2'h2 ? {_shifter_1_io_out | _shift_out_2_1_T, _shifter_io_out[31:0] | _shift_out_3_0_T[31:0]} : 64'h0000000000000000)) | (&io_in_eew ? _shifter_io_out | _shift_out_3_0_T : 64'h0000000000000000);
	assign io_round = (((io_in_eew == 2'h0 ? {_shifter_7_io_round, _shifter_6_io_round, _shifter_5_io_round, _shifter_4_io_round, _shifter_3_io_round, _shifter_2_io_round, _shifter_1_io_round, _shifter_io_round} : 8'h00) | (io_in_eew == 2'h1 ? {1'h0, _shifter_3_io_round, 1'h0, _shifter_2_io_round, 1'h0, _shifter_1_io_round, 1'h0, _shifter_io_round} : 8'h00)) | (io_in_eew == 2'h2 ? {3'h0, _shifter_1_io_round, 3'h0, _shifter_io_round} : 8'h00)) | (&io_in_eew ? {7'h00, _shifter_io_round} : 8'h00);
endmodule
module SpecialSequencer (
	clock,
	reset,
	io_dis_ready,
	io_dis_valid,
	io_dis_bits_bits,
	io_dis_bits_vconfig_vl,
	io_dis_bits_vconfig_vtype_vsew,
	io_dis_bits_vconfig_vtype_vlmul_sign,
	io_dis_bits_vconfig_vtype_vlmul_mag,
	io_dis_bits_vstart,
	io_dis_bits_rs1_data,
	io_dis_bits_vat,
	io_dis_bits_emul,
	io_dis_bits_wide_vd,
	io_dis_bits_rs1_is_rs2,
	io_dis_bits_renv2,
	io_dis_bits_renvm,
	io_seq_hazard_valid,
	io_seq_hazard_bits_vat,
	io_seq_hazard_bits_rintent,
	io_vat,
	io_older_writes,
	io_vat_head,
	io_busy,
	io_iss_ready,
	io_iss_valid,
	io_iss_bits_slide,
	io_iss_bits_renv2,
	io_iss_bits_renvm,
	io_iss_bits_eidx,
	io_iss_bits_rvs2_eew,
	io_iss_bits_sew,
	io_iss_bits_vmu,
	io_iss_bits_vl,
	io_iss_bits_tail,
	io_iss_bits_gather_vreg,
	io_rvs2_ready,
	io_rvs2_valid,
	io_rvs2_bits_eg,
	io_rvs2_bits_oldest,
	io_rvm_ready,
	io_rvm_valid,
	io_rvm_bits_eg,
	io_rvm_bits_oldest,
	io_acc_data_ready,
	io_acc_data_valid,
	io_acc_data_bits,
	io_acc_init,
	io_acc_init_resp,
	io_acc_fu_resp_valid,
	io_acc_fu_resp_bits_data,
	io_acc_fu_resp_bits_mask,
	io_acc_done
);
	input clock;
	input reset;
	output wire io_dis_ready;
	input io_dis_valid;
	input [31:0] io_dis_bits_bits;
	input [8:0] io_dis_bits_vconfig_vl;
	input [2:0] io_dis_bits_vconfig_vtype_vsew;
	input io_dis_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_dis_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_dis_bits_vstart;
	input [63:0] io_dis_bits_rs1_data;
	input [2:0] io_dis_bits_vat;
	input [1:0] io_dis_bits_emul;
	input io_dis_bits_wide_vd;
	input io_dis_bits_rs1_is_rs2;
	input io_dis_bits_renv2;
	input io_dis_bits_renvm;
	output wire io_seq_hazard_valid;
	output wire [2:0] io_seq_hazard_bits_vat;
	output wire [63:0] io_seq_hazard_bits_rintent;
	output wire [2:0] io_vat;
	input [63:0] io_older_writes;
	input [2:0] io_vat_head;
	output wire io_busy;
	input io_iss_ready;
	output wire io_iss_valid;
	output wire io_iss_bits_slide;
	output wire io_iss_bits_renv2;
	output wire io_iss_bits_renvm;
	output wire [7:0] io_iss_bits_eidx;
	output wire [1:0] io_iss_bits_rvs2_eew;
	output wire [1:0] io_iss_bits_sew;
	output wire io_iss_bits_vmu;
	output wire [8:0] io_iss_bits_vl;
	output wire io_iss_bits_tail;
	output wire [4:0] io_iss_bits_gather_vreg;
	input io_rvs2_ready;
	output wire io_rvs2_valid;
	output wire [5:0] io_rvs2_bits_eg;
	output wire io_rvs2_bits_oldest;
	input io_rvm_ready;
	output wire io_rvm_valid;
	output wire [5:0] io_rvm_bits_eg;
	output wire io_rvm_bits_oldest;
	input io_acc_data_ready;
	output wire io_acc_data_valid;
	output wire [127:0] io_acc_data_bits;
	output wire [127:0] io_acc_init;
	input [127:0] io_acc_init_resp;
	input io_acc_fu_resp_valid;
	input [127:0] io_acc_fu_resp_bits_data;
	input [127:0] io_acc_fu_resp_bits_mask;
	input io_acc_done;
	wire io_iss_valid_0;
	wire _eidx_7;
	wire [5:0] _io_rvs2_bits_eg_T_3;
	wire [511:0] _GEN = 512'hfff0000000000000fff0000000000000ff800000ff800000ff800000ff800000fc00fc00fc00fc00fc00fc00fc00fc00f8f8f8f8f8f8f8f8f8f8f8f8f8f8f8f8;
	wire [511:0] _GEN_0 = 512'h7ff00000000000007ff00000000000007f8000007f8000007f8000007f8000007c007c007c007c007c007c007c007c0078787878787878787878787878787878;
	wire [511:0] _GEN_1 = 512'h80000000000000008000000000000000800000008000000080000000800000008000800080008000800080008000800080808080808080808080808080808080;
	wire [511:0] _GEN_2 = 512'h7fffffffffffffff7fffffffffffffff7fffffff7fffffff7fffffff7fffffff7fff7fff7fff7fff7fff7fff7fff7fff7f7f7f7f7f7f7f7f7f7f7f7f7f7f7f7f;
	reg valid;
	reg acc;
	reg [31:0] inst_bits;
	reg [8:0] inst_vconfig_vl;
	reg [2:0] inst_vconfig_vtype_vsew;
	reg inst_vconfig_vtype_vlmul_sign;
	reg [1:0] inst_vconfig_vtype_vlmul_mag;
	reg [2:0] inst_vat;
	reg inst_wide_vd;
	reg inst_rs1_is_rs2;
	reg inst_renv2;
	reg inst_renvm;
	reg [7:0] eidx;
	reg [63:0] rvs2_mask;
	reg [1:0] rvm_mask;
	reg [8:0] slide_offset;
	reg acc_e0;
	reg acc_busy;
	reg [7:0] acc_reg_0;
	reg [7:0] acc_reg_1;
	reg [7:0] acc_reg_2;
	reg [7:0] acc_reg_3;
	reg [7:0] acc_reg_4;
	reg [7:0] acc_reg_5;
	reg [7:0] acc_reg_6;
	reg [7:0] acc_reg_7;
	reg [7:0] acc_reg_8;
	reg [7:0] acc_reg_9;
	reg [7:0] acc_reg_10;
	reg [7:0] acc_reg_11;
	reg [7:0] acc_reg_12;
	reg [7:0] acc_reg_13;
	reg [7:0] acc_reg_14;
	reg [7:0] acc_reg_15;
	reg acc_init_sel_1;
	reg acc_init_sel_2;
	reg acc_init_sel_3;
	reg acc_init_sel_4;
	reg acc_init_sel_5;
	wire slide = ~((inst_bits[6:0] == 7'h07) | (inst_bits[6:0] == 7'h27)) & |inst_bits[14:12];
	wire [2:0] _vd_eew_T = inst_vconfig_vtype_vsew + {2'h0, inst_wide_vd};
	wire renv2 = (acc ? acc_e0 : inst_renv2);
	wire [2:0] incr_eew = ((inst_bits[6:0] == 7'h07) | (inst_bits[6:0] == 7'h27) ? {1'h0, inst_bits[13:12]} : (~(|inst_bits[14:12]) & (((~(|inst_bits[14:12]) | (inst_bits[14:12] == 3'h3)) | (inst_bits[14:12] == 3'h4) ? {1'h0, inst_bits[31:26]} : 7'h40) == 7'h0e) ? 3'h1 : inst_vconfig_vtype_vsew));
	wire [8:0] _eff_vl_T_9 = 9'h100 >> ({1'h0, inst_vconfig_vtype_vsew} + {1'h0, inst_vconfig_vtype_vlmul_sign, ~inst_vconfig_vtype_vlmul_mag});
	wire [8:0] _eff_vl_T_10 = inst_vconfig_vl + slide_offset;
	wire [8:0] eff_vl = (slide ? (inst_bits[26] ? (_eff_vl_T_9 > _eff_vl_T_10 ? _eff_vl_T_10 : _eff_vl_T_9) : inst_vconfig_vl - slide_offset) : inst_vconfig_vl);
	wire [2:0] _offset_T_14 = 3'h4 - incr_eew;
	wire [7:0] _GEN_3 = {5'h00, _offset_T_14};
	wire [15:0] _next_eidx_next_T_13 = {7'h00, {1'h0, eidx >> _GEN_3} + 9'h001} << _offset_T_14;
	wire [8:0] _next_eidx_next_T_14 = (((inst_bits[6:0] == 7'h07) | (inst_bits[6:0] == 7'h27)) | slide ? _next_eidx_next_T_13[8:0] : {1'h0, eidx} + 9'h001);
	wire [8:0] next_eidx = (eff_vl > _next_eidx_next_T_14 ? _next_eidx_next_T_14 : eff_vl);
	wire tail = next_eidx == eff_vl;
	wire _io_dis_ready_T_1 = io_iss_ready & io_iss_valid_0;
	wire io_dis_ready_0 = ~valid | (tail & _io_dis_ready_T_1);
	wire [63:0] vs2_read_oh = (renv2 ? 64'h0000000000000001 << _io_rvs2_bits_eg_T_3 : 64'h0000000000000000);
	wire [63:0] _rvm_mask_T_2 = 64'h0000000000000001 << _eidx_7;
	wire oldest = inst_vat == io_vat_head;
	wire io_rvs2_valid_0 = valid & renv2;
	wire [2:0] io_rvs2_bits_eg_off = 3'h0 >> (3'h4 - _vd_eew_T);
	wire [7:0] io_rvs2_bits_eg_off_1 = eidx >> _GEN_3;
	assign _io_rvs2_bits_eg_T_3 = (acc ? {inst_bits[19:15], 1'h0} + {5'h00, io_rvs2_bits_eg_off[0]} : {(inst_rs1_is_rs2 ? inst_bits[19:15] : inst_bits[24:20]), 1'h0} + io_rvs2_bits_eg_off_1[5:0]);
	assign _eidx_7 = eidx[7];
	wire _io_iss_valid_T = (((inst_renvm ? _rvm_mask_T_2 : 64'h0000000000000000) | vs2_read_oh) & io_older_writes) == 64'h0000000000000000;
	assign io_iss_valid_0 = (((valid & _io_iss_valid_T) & (~inst_renvm | io_rvm_ready)) & (~renv2 | io_rvs2_ready)) & ~acc;
	wire io_acc_data_valid_0 = ((valid & acc) & ~acc_e0) & ~acc_busy;
	wire [511:0] _GEN_4 = 512'hfff0000000000000fff0000000000000ff800000ff800000ff800000ff800000fc00fc00fc00fc00fc00fc00fc00fc00f8f8f8f8f8f8f8f8f8f8f8f8f8f8f8f8;
	wire [511:0] _GEN_5 = 512'h7ff00000000000007ff00000000000007f8000007f8000007f8000007f8000007c007c007c007c007c007c007c007c0078787878787878787878787878787878;
	wire [511:0] _GEN_6 = 512'h80000000000000008000000000000000800000008000000080000000800000008000800080008000800080008000800080808080808080808080808080808080;
	wire [511:0] _GEN_7 = 512'h7fffffffffffffff7fffffffffffffff7fffffff7fffffff7fffffff7fffffff7fff7fff7fff7fff7fff7fff7fff7fff7f7f7f7f7f7f7f7f7f7f7f7f7f7f7f7f;
	wire _GEN_8 = io_dis_ready_0 & io_dis_valid;
	wire [7:0] decode_invInputs = ~{io_dis_bits_bits[13:12], io_dis_bits_bits[31:26]};
	wire [6:0] _decode_andMatrixOutputs_T_55 = {io_dis_bits_bits[26], decode_invInputs[1], decode_invInputs[2], decode_invInputs[3], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[13]};
	wire [6:0] _decode_andMatrixOutputs_T_58 = {decode_invInputs[0], decode_invInputs[1], io_dis_bits_bits[28], decode_invInputs[3], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[13]};
	wire [5:0] _decode_andMatrixOutputs_T_59 = {io_dis_bits_bits[26], decode_invInputs[1], io_dis_bits_bits[28], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[13]};
	wire [6:0] _decode_andMatrixOutputs_T_61 = {io_dis_bits_bits[26], io_dis_bits_bits[27], io_dis_bits_bits[28], decode_invInputs[3], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[13]};
	wire [1:0] _decode_orMatrixOutputs_T_6 = {&_decode_andMatrixOutputs_T_55, &_decode_andMatrixOutputs_T_58};
	wire [63:0] _offset_T_9 = (io_dis_bits_bits[14] ? io_dis_bits_rs1_data : {59'h000000000000000, io_dis_bits_bits[19:15]});
	wire [8:0] _offset_T_10 = 9'h100 >> io_dis_bits_vconfig_vtype_vsew;
	wire [8:0] offset = (((io_dis_bits_bits[14:12] == 3'h0) | (io_dis_bits_bits[14:12] == 3'h3)) | (io_dis_bits_bits[14:12] == 3'h4) ? (_offset_T_9 > {55'h00000000000000, _offset_T_10} ? _offset_T_10 : _offset_T_9[8:0]) : 9'h001);
	wire slide_1 = ~((io_dis_bits_bits[6:0] == 7'h07) | (io_dis_bits_bits[6:0] == 7'h27)) & |{&{io_dis_bits_bits[27], io_dis_bits_bits[28], io_dis_bits_bits[29], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[12]}, &{io_dis_bits_bits[27], io_dis_bits_bits[28], io_dis_bits_bits[29], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[14]}};
	wire [1:0] _dis_vd_eew_T = io_dis_bits_vconfig_vtype_vsew[1:0] + {1'h0, io_dis_bits_wide_vd};
	wire [6:0] _acc_init_fp_pos_WIRE = {1'h0, io_dis_bits_bits[31:26]};
	wire acc_init_fp_pos = ((io_dis_bits_bits[14:12] == 3'h1) | (io_dis_bits_bits[14:12] == 3'h5) ? _acc_init_fp_pos_WIRE : 7'h40) == 7'h05;
	wire acc_init_fp_neg = ((io_dis_bits_bits[14:12] == 3'h1) | (io_dis_bits_bits[14:12] == 3'h5) ? _acc_init_fp_pos_WIRE : 7'h40) == 7'h07;
	wire [127:0] _GEN_9 = ((({128 {|_decode_orMatrixOutputs_T_6}} | (&_decode_andMatrixOutputs_T_59 ? _GEN_7[_dis_vd_eew_T * 128+:128] : 128'h00000000000000000000000000000000)) | (&_decode_andMatrixOutputs_T_61 ? _GEN_6[_dis_vd_eew_T * 128+:128] : 128'h00000000000000000000000000000000)) | (acc_init_fp_pos ? _GEN_5[_dis_vd_eew_T * 128+:128] : 128'h00000000000000000000000000000000)) | (acc_init_fp_neg ? _GEN_4[_dis_vd_eew_T * 128+:128] : 128'h00000000000000000000000000000000);
	wire _GEN_10 = (io_rvs2_ready & io_rvs2_valid_0) & _io_iss_valid_T;
	wire [7:0] v0_mask = {4'h0, {2'h0, {1'h0, _vd_eew_T == 3'h0} | {2 {_vd_eew_T == 3'h1}}} | {4 {_vd_eew_T == 3'h2}}} | {8 {_vd_eew_T == 3'h3}};
	wire _GEN_11 = _io_dis_ready_T_1 & (next_eidx != eff_vl);
	wire [4:0] rs2_1 = (io_dis_bits_rs1_is_rs2 ? io_dis_bits_bits[19:15] : io_dis_bits_bits[24:20]);
	wire [127:0] _GEN_12 = {{8 {&rs2_1[4:3]}}, {8 {rs2_1[4:3] == 2'h2}}, {8 {rs2_1[4:3] == 2'h1}}, {8 {rs2_1[4:3] == 2'h0}}, {4 {&rs2_1[4:2]}}, {4 {rs2_1[4:2] == 3'h6}}, {4 {rs2_1[4:2] == 3'h5}}, {4 {rs2_1[4:2] == 3'h4}}, {4 {rs2_1[4:2] == 3'h3}}, {4 {rs2_1[4:2] == 3'h2}}, {4 {rs2_1[4:2] == 3'h1}}, {4 {rs2_1[4:2] == 3'h0}}, {2 {&rs2_1[4:1]}}, {2 {rs2_1[4:1] == 4'he}}, {2 {rs2_1[4:1] == 4'hd}}, {2 {rs2_1[4:1] == 4'hc}}, {2 {rs2_1[4:1] == 4'hb}}, {2 {rs2_1[4:1] == 4'ha}}, {2 {rs2_1[4:1] == 4'h9}}, {2 {rs2_1[4:1] == 4'h8}}, {2 {rs2_1[4:1] == 4'h7}}, {2 {rs2_1[4:1] == 4'h6}}, {2 {rs2_1[4:1] == 4'h5}}, {2 {rs2_1[4:1] == 4'h4}}, {2 {rs2_1[4:1] == 4'h3}}, {2 {rs2_1[4:1] == 4'h2}}, {2 {rs2_1[4:1] == 4'h1}}, {2 {rs2_1[4:1] == 4'h0}}, 32'h00000001 << rs2_1};
	always @(posedge clock) begin
		if (reset)
			valid <= 1'h0;
		else
			valid <= ~(io_acc_done & acc) & (_GEN_8 ? ~slide_1 | ~(io_dis_bits_bits[26] ? offset >= (9'h100 >> ({1'h0, io_dis_bits_vconfig_vtype_vsew} + {1'h0, io_dis_bits_vconfig_vtype_vlmul_sign, ~io_dis_bits_vconfig_vtype_vlmul_mag})) : io_dis_bits_vconfig_vl <= offset) : (_io_dis_ready_T_1 ? next_eidx != eff_vl : valid));
		if (_GEN_8) begin
			acc <= ~((io_dis_bits_bits[6:0] == 7'h07) | (io_dis_bits_bits[6:0] == 7'h27)) & |{&{decode_invInputs[2], io_dis_bits_bits[30], io_dis_bits_bits[31], decode_invInputs[6], decode_invInputs[7]}, &{io_dis_bits_bits[26], decode_invInputs[3], decode_invInputs[4], decode_invInputs[5], io_dis_bits_bits[12], decode_invInputs[7]}, &{io_dis_bits_bits[26], decode_invInputs[2], io_dis_bits_bits[30], io_dis_bits_bits[31], io_dis_bits_bits[12]}, &{decode_invInputs[0], decode_invInputs[2], decode_invInputs[3], decode_invInputs[4], decode_invInputs[5], decode_invInputs[6], io_dis_bits_bits[13]}, &_decode_andMatrixOutputs_T_55, &{io_dis_bits_bits[26], io_dis_bits_bits[27], decode_invInputs[2], decode_invInputs[3], decode_invInputs[5], decode_invInputs[6], io_dis_bits_bits[13]}, &_decode_andMatrixOutputs_T_58, &_decode_andMatrixOutputs_T_59, &{decode_invInputs[0], io_dis_bits_bits[27], io_dis_bits_bits[28], decode_invInputs[3], decode_invInputs[5], io_dis_bits_bits[13]}, &_decode_andMatrixOutputs_T_61};
			inst_bits <= io_dis_bits_bits;
			inst_vconfig_vl <= io_dis_bits_vconfig_vl;
			inst_vconfig_vtype_vsew <= io_dis_bits_vconfig_vtype_vsew;
			inst_vconfig_vtype_vlmul_sign <= io_dis_bits_vconfig_vtype_vlmul_sign;
			inst_vconfig_vtype_vlmul_mag <= io_dis_bits_vconfig_vtype_vlmul_mag;
			inst_vat <= io_dis_bits_vat;
			inst_wide_vd <= io_dis_bits_wide_vd;
			inst_rs1_is_rs2 <= io_dis_bits_rs1_is_rs2;
			inst_renv2 <= io_dis_bits_renv2;
			inst_renvm <= io_dis_bits_renvm;
			slide_offset <= offset;
			acc_init_sel_1 <= |_decode_orMatrixOutputs_T_6;
			acc_init_sel_2 <= &_decode_andMatrixOutputs_T_59;
			acc_init_sel_3 <= &_decode_andMatrixOutputs_T_61;
			acc_init_sel_4 <= acc_init_fp_pos;
			acc_init_sel_5 <= acc_init_fp_neg;
		end
		if (_GEN_11)
			eidx <= next_eidx[7:0];
		else if (_GEN_8)
			eidx <= (slide_1 ? (io_dis_bits_bits[26] ? offset[7:0] : 8'h00) : io_dis_bits_vstart);
		if (~_GEN_11 | ((next_eidx >> _offset_T_14) == {1'h0, eidx >> _GEN_3})) begin
			if (_GEN_8)
				rvs2_mask <= (io_dis_bits_renv2 ? {{2 {_GEN_12[(io_dis_bits_emul * 32) + 31]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 30]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 29]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 28]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 27]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 26]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 25]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 24]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 23]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 22]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 21]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 20]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 19]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 18]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 17]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 16]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 15]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 14]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 13]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 12]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 11]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 10]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 9]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 8]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 7]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 6]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 5]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 4]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 3]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 2]}}, {2 {_GEN_12[(io_dis_bits_emul * 32) + 1]}}, {2 {_GEN_12[io_dis_bits_emul * 32]}}} : 64'h0000000000000000);
		end
		else
			rvs2_mask <= rvs2_mask & ~vs2_read_oh;
		if (~_GEN_11 | ({7'h00, next_eidx[8:7]} == {8'h00, _eidx_7})) begin
			if (_GEN_8)
				rvm_mask <= {2 {io_dis_bits_renvm}};
		end
		else
			rvm_mask <= ~_rvm_mask_T_2[1:0] & rvm_mask;
		acc_e0 <= ~_GEN_10 & (_GEN_8 | acc_e0);
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[0])
			acc_reg_0 <= io_acc_fu_resp_bits_data[7:0];
		else if (_GEN_10 & v0_mask[0])
			acc_reg_0 <= io_acc_init_resp[7:0];
		else if (_GEN_8)
			acc_reg_0 <= _GEN_9[7:0];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[8])
			acc_reg_1 <= io_acc_fu_resp_bits_data[15:8];
		else if (_GEN_10 & v0_mask[1])
			acc_reg_1 <= io_acc_init_resp[15:8];
		else if (_GEN_8)
			acc_reg_1 <= _GEN_9[15:8];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[16])
			acc_reg_2 <= io_acc_fu_resp_bits_data[23:16];
		else if (_GEN_10 & v0_mask[2])
			acc_reg_2 <= io_acc_init_resp[23:16];
		else if (_GEN_8)
			acc_reg_2 <= _GEN_9[23:16];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[24])
			acc_reg_3 <= io_acc_fu_resp_bits_data[31:24];
		else if (_GEN_10 & v0_mask[3])
			acc_reg_3 <= io_acc_init_resp[31:24];
		else if (_GEN_8)
			acc_reg_3 <= _GEN_9[31:24];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[32])
			acc_reg_4 <= io_acc_fu_resp_bits_data[39:32];
		else if (_GEN_10 & v0_mask[4])
			acc_reg_4 <= io_acc_init_resp[39:32];
		else if (_GEN_8)
			acc_reg_4 <= _GEN_9[39:32];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[40])
			acc_reg_5 <= io_acc_fu_resp_bits_data[47:40];
		else if (_GEN_10 & v0_mask[5])
			acc_reg_5 <= io_acc_init_resp[47:40];
		else if (_GEN_8)
			acc_reg_5 <= _GEN_9[47:40];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[48])
			acc_reg_6 <= io_acc_fu_resp_bits_data[55:48];
		else if (_GEN_10 & v0_mask[6])
			acc_reg_6 <= io_acc_init_resp[55:48];
		else if (_GEN_8)
			acc_reg_6 <= _GEN_9[55:48];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[56])
			acc_reg_7 <= io_acc_fu_resp_bits_data[63:56];
		else if (_GEN_10 & v0_mask[7])
			acc_reg_7 <= io_acc_init_resp[63:56];
		else if (_GEN_8)
			acc_reg_7 <= _GEN_9[63:56];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[64])
			acc_reg_8 <= io_acc_fu_resp_bits_data[71:64];
		else if (_GEN_8)
			acc_reg_8 <= _GEN_9[71:64];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[72])
			acc_reg_9 <= io_acc_fu_resp_bits_data[79:72];
		else if (_GEN_8)
			acc_reg_9 <= _GEN_9[79:72];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[80])
			acc_reg_10 <= io_acc_fu_resp_bits_data[87:80];
		else if (_GEN_8)
			acc_reg_10 <= _GEN_9[87:80];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[88])
			acc_reg_11 <= io_acc_fu_resp_bits_data[95:88];
		else if (_GEN_8)
			acc_reg_11 <= _GEN_9[95:88];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[96])
			acc_reg_12 <= io_acc_fu_resp_bits_data[103:96];
		else if (_GEN_8)
			acc_reg_12 <= _GEN_9[103:96];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[104])
			acc_reg_13 <= io_acc_fu_resp_bits_data[111:104];
		else if (_GEN_8)
			acc_reg_13 <= _GEN_9[111:104];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[112])
			acc_reg_14 <= io_acc_fu_resp_bits_data[119:112];
		else if (_GEN_8)
			acc_reg_14 <= _GEN_9[119:112];
		if (io_acc_fu_resp_valid & io_acc_fu_resp_bits_mask[120])
			acc_reg_15 <= io_acc_fu_resp_bits_data[127:120];
		else if (_GEN_8)
			acc_reg_15 <= _GEN_9[127:120];
		if (io_acc_fu_resp_valid)
			acc_busy <= 1'h0;
		else
			acc_busy <= (io_acc_data_ready & io_acc_data_valid_0) | (~_GEN_8 & acc_busy);
	end
	assign io_dis_ready = io_dis_ready_0;
	assign io_seq_hazard_valid = valid & (~acc | acc_e0);
	assign io_seq_hazard_bits_vat = inst_vat;
	assign io_seq_hazard_bits_rintent = (acc ? {32'h00000000, 32'h00000001 << inst_bits[19:15]} : {rvs2_mask[63:2], rvs2_mask[1:0] | rvm_mask});
	assign io_vat = inst_vat;
	assign io_busy = valid;
	assign io_iss_valid = io_iss_valid_0;
	assign io_iss_bits_slide = slide;
	assign io_iss_bits_renv2 = renv2;
	assign io_iss_bits_renvm = inst_renvm;
	assign io_iss_bits_eidx = eidx;
	assign io_iss_bits_rvs2_eew = incr_eew[1:0];
	assign io_iss_bits_sew = inst_vconfig_vtype_vsew[1:0];
	assign io_iss_bits_vmu = (inst_bits[6:0] == 7'h07) | (inst_bits[6:0] == 7'h27);
	assign io_iss_bits_vl = eff_vl;
	assign io_iss_bits_tail = tail;
	assign io_iss_bits_gather_vreg = inst_bits[24:20];
	assign io_rvs2_valid = io_rvs2_valid_0;
	assign io_rvs2_bits_eg = _io_rvs2_bits_eg_T_3;
	assign io_rvs2_bits_oldest = oldest;
	assign io_rvm_valid = valid & inst_renvm;
	assign io_rvm_bits_eg = {5'h00, _eidx_7};
	assign io_rvm_bits_oldest = oldest;
	assign io_acc_data_valid = io_acc_data_valid_0;
	assign io_acc_data_bits = {acc_reg_15, acc_reg_14, acc_reg_13, acc_reg_12, acc_reg_11, acc_reg_10, acc_reg_9, acc_reg_8, acc_reg_7, acc_reg_6, acc_reg_5, acc_reg_4, acc_reg_3, acc_reg_2, acc_reg_1, acc_reg_0};
	assign io_acc_init = ((({128 {acc_init_sel_1}} | (acc_init_sel_2 ? _GEN_2[_vd_eew_T[1:0] * 128+:128] : 128'h00000000000000000000000000000000)) | (acc_init_sel_3 ? _GEN_1[_vd_eew_T[1:0] * 128+:128] : 128'h00000000000000000000000000000000)) | (acc_init_sel_4 ? _GEN_0[_vd_eew_T[1:0] * 128+:128] : 128'h00000000000000000000000000000000)) | (acc_init_sel_5 ? _GEN[_vd_eew_T[1:0] * 128+:128] : 128'h00000000000000000000000000000000);
endmodule
module StoreSequencer (
	clock,
	reset,
	io_dis_ready,
	io_dis_valid,
	io_dis_bits_bits,
	io_dis_bits_vconfig_vl,
	io_dis_bits_vconfig_vtype_vsew,
	io_dis_bits_vstart,
	io_dis_bits_vat,
	io_dis_bits_emul,
	io_dis_bits_debug_id,
	io_dis_bits_mop,
	io_seq_hazard_valid,
	io_seq_hazard_bits_vat,
	io_seq_hazard_bits_rintent,
	io_vat,
	io_older_writes,
	io_vat_head,
	io_busy,
	io_iss_ready,
	io_iss_valid,
	io_iss_bits_use_stmask,
	io_iss_bits_elem_size,
	io_iss_bits_eidx,
	io_iss_bits_eidx_mask,
	io_iss_bits_debug_id,
	io_iss_bits_tail,
	io_iss_bits_vat,
	io_rvd_ready,
	io_rvd_valid,
	io_rvd_bits_eg,
	io_rvd_bits_oldest,
	io_rvm_ready,
	io_rvm_valid,
	io_rvm_bits_eg,
	io_rvm_bits_oldest
);
	input clock;
	input reset;
	output wire io_dis_ready;
	input io_dis_valid;
	input [31:0] io_dis_bits_bits;
	input [8:0] io_dis_bits_vconfig_vl;
	input [2:0] io_dis_bits_vconfig_vtype_vsew;
	input [7:0] io_dis_bits_vstart;
	input [2:0] io_dis_bits_vat;
	input [1:0] io_dis_bits_emul;
	input [15:0] io_dis_bits_debug_id;
	input [1:0] io_dis_bits_mop;
	output wire io_seq_hazard_valid;
	output wire [2:0] io_seq_hazard_bits_vat;
	output wire [63:0] io_seq_hazard_bits_rintent;
	output wire [2:0] io_vat;
	input [63:0] io_older_writes;
	input [2:0] io_vat_head;
	output wire io_busy;
	input io_iss_ready;
	output wire io_iss_valid;
	output wire io_iss_bits_use_stmask;
	output wire [1:0] io_iss_bits_elem_size;
	output wire [7:0] io_iss_bits_eidx;
	output wire [15:0] io_iss_bits_eidx_mask;
	output wire [15:0] io_iss_bits_debug_id;
	output wire io_iss_bits_tail;
	output wire [2:0] io_iss_bits_vat;
	input io_rvd_ready;
	output wire io_rvd_valid;
	output wire [5:0] io_rvd_bits_eg;
	output wire io_rvd_bits_oldest;
	input io_rvm_ready;
	output wire io_rvm_valid;
	output wire [5:0] io_rvm_bits_eg;
	output wire io_rvm_bits_oldest;
	wire io_iss_valid_0;
	wire _eidx_7;
	wire [5:0] _io_rvd_bits_eg_T_7;
	reg valid;
	reg [31:0] inst_bits;
	reg [8:0] inst_vconfig_vl;
	reg [2:0] inst_vconfig_vtype_vsew;
	reg [2:0] inst_vat;
	reg [1:0] inst_emul;
	reg [15:0] inst_debug_id;
	reg [1:0] inst_mop;
	reg [7:0] eidx;
	reg [2:0] sidx;
	reg [63:0] rvd_mask;
	reg [1:0] rvm_mask;
	reg [1:0] sub_mlen;
	wire renvm = ~inst_bits[25] & (inst_mop == 2'h0);
	wire [2:0] _GEN = {1'h0, inst_bits[13:12]};
	wire [2:0] _next_eidx_next_T_8 = 3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [2:0] _GEN_0 = {1'h0, sub_mlen};
	wire [15:0] _next_eidx_next_T_14 = {7'h00, {1'h0, eidx >> (_next_eidx_next_T_8 - _GEN_0)} + 9'h001} << (_next_eidx_next_T_8 - _GEN_0);
	wire [8:0] next_eidx = (inst_vconfig_vl > _next_eidx_next_T_14[8:0] ? _next_eidx_next_T_14[8:0] : inst_vconfig_vl);
	wire tail = (next_eidx == inst_vconfig_vl) & (sidx == (~(|inst_bits[27:26]) & (inst_bits[24:20] == 5'h08) ? 3'h0 : inst_bits[31:29]));
	wire _io_dis_ready_T_1 = io_iss_ready & io_iss_valid_0;
	wire io_dis_ready_0 = ~valid | (tail & _io_dis_ready_T_1);
	wire [63:0] vd_read_oh = 64'h0000000000000001 << _io_rvd_bits_eg_T_7;
	wire [63:0] _rvm_mask_T_4 = 64'h0000000000000001 << _eidx_7;
	wire oldest = inst_vat == io_vat_head;
	wire [5:0] _io_rvd_bits_eg_T_1 = {3'h0, sidx} << inst_emul;
	wire [7:0] io_rvd_bits_eg_off = eidx >> (3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN));
	assign _io_rvd_bits_eg_T_7 = {inst_bits[11:7] + _io_rvd_bits_eg_T_1[4:0], 1'h0} + io_rvd_bits_eg_off[5:0];
	assign _eidx_7 = eidx[7];
	assign io_iss_valid_0 = ((valid & ((((renvm ? _rvm_mask_T_4 : 64'h0000000000000000) | vd_read_oh) & io_older_writes) == 64'h0000000000000000)) & (~renvm | io_rvm_ready)) & io_rvd_ready;
	wire [14:0] _head_mask_T_4 = {7'h00, eidx} << (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [30:0] head_mask = 31'h0000ffff << _head_mask_T_4[3:0];
	wire [15:0] _tail_mask_T_4 = {7'h00, next_eidx} << (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire [4:0] _GEN_1 = {3'h0, io_dis_bits_emul};
	wire [4:0] rd_group = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [1:0] group = 2'h0 >> io_dis_bits_emul;
	wire [4:0] _GEN_2 = {4'h0, group[0]};
	wire [4:0] rd_group_1 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [1:0] group_1 = 2'h1 >> io_dis_bits_emul;
	wire [4:0] _GEN_3 = {4'h0, group_1[0]};
	wire [4:0] rd_group_2 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_4 = {3'h0, 2'h2 >> io_dis_bits_emul};
	wire [4:0] rd_group_3 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_5 = {3'h0, 2'h3 >> io_dis_bits_emul};
	wire [2:0] _GEN_6 = {1'h0, io_dis_bits_emul};
	wire [4:0] rd_group_4 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_7 = {2'h0, 3'h4 >> _GEN_6};
	wire [4:0] rd_group_5 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_8 = {2'h0, 3'h5 >> _GEN_6};
	wire [4:0] rd_group_6 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_9 = {2'h0, 3'h6 >> _GEN_6};
	wire [4:0] rd_group_7 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_10 = {2'h0, 3'h7 >> _GEN_6};
	wire [3:0] _GEN_11 = {2'h0, io_dis_bits_emul};
	wire [4:0] rd_group_8 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_12 = {1'h0, 4'h8 >> _GEN_11};
	wire [4:0] rd_group_9 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_13 = {1'h0, 4'h9 >> _GEN_11};
	wire [4:0] rd_group_10 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_14 = {1'h0, 4'ha >> _GEN_11};
	wire [4:0] rd_group_11 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_15 = {1'h0, 4'hb >> _GEN_11};
	wire [4:0] rd_group_12 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_16 = {1'h0, 4'hc >> _GEN_11};
	wire [4:0] rd_group_13 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_17 = {1'h0, 4'hd >> _GEN_11};
	wire [4:0] rd_group_14 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_18 = {1'h0, 4'he >> _GEN_11};
	wire [4:0] rd_group_15 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] _GEN_19 = {1'h0, 4'hf >> _GEN_11};
	wire [4:0] group_16 = 5'h10 >> _GEN_1;
	wire [4:0] rd_group_16 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_17 = 5'h11 >> _GEN_1;
	wire [4:0] rd_group_17 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_18 = 5'h12 >> _GEN_1;
	wire [4:0] rd_group_18 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_19 = 5'h13 >> _GEN_1;
	wire [4:0] rd_group_19 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_20 = 5'h14 >> _GEN_1;
	wire [4:0] rd_group_20 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_21 = 5'h15 >> _GEN_1;
	wire [4:0] rd_group_21 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_22 = 5'h16 >> _GEN_1;
	wire [4:0] rd_group_22 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_23 = 5'h17 >> _GEN_1;
	wire [4:0] rd_group_23 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_24 = 5'h18 >> _GEN_1;
	wire [4:0] rd_group_24 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_25 = 5'h19 >> _GEN_1;
	wire [4:0] rd_group_25 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_26 = 5'h1a >> _GEN_1;
	wire [4:0] rd_group_26 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_27 = 5'h1b >> _GEN_1;
	wire [4:0] rd_group_27 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_28 = 5'h1c >> _GEN_1;
	wire [4:0] rd_group_28 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_29 = 5'h1d >> _GEN_1;
	wire [4:0] rd_group_29 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_30 = 5'h1e >> _GEN_1;
	wire [4:0] rd_group_30 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire [4:0] group_31 = 5'h1f >> _GEN_1;
	wire [4:0] rd_group_31 = io_dis_bits_bits[11:7] >> _GEN_1;
	wire _GEN_20 = io_dis_ready_0 & io_dis_valid;
	wire _GEN_21 = _io_dis_ready_T_1 & ~tail;
	wire [2:0] _offset_T = 3'h4 - (inst_mop[0] ? inst_vconfig_vtype_vsew : _GEN);
	wire _GEN_22 = sidx == (~(|inst_bits[27:26]) & (inst_bits[24:20] == 5'h08) ? 3'h0 : inst_bits[31:29]);
	wire [4:0] _GEN_23 = {2'h0, io_dis_bits_bits[31:29]};
	always @(posedge clock) begin
		if (reset)
			valid <= 1'h0;
		else
			valid <= _GEN_20 | (_io_dis_ready_T_1 ? ~tail : valid);
		if (_GEN_20) begin
			inst_bits <= io_dis_bits_bits;
			inst_vconfig_vl <= io_dis_bits_vconfig_vl;
			inst_vconfig_vtype_vsew <= io_dis_bits_vconfig_vtype_vsew;
			inst_vat <= io_dis_bits_vat;
			inst_emul <= io_dis_bits_emul;
			inst_debug_id <= io_dis_bits_debug_id;
			inst_mop <= io_dis_bits_mop;
			sub_mlen <= (|((io_dis_bits_bits[27:26] == 2'h0) & (io_dis_bits_bits[24:20] == 5'h08) ? 3'h0 : io_dis_bits_bits[31:29]) & (({1'h0, (io_dis_bits_mop[0] ? io_dis_bits_vconfig_vtype_vsew : {1'h0, io_dis_bits_bits[13:12]})} + 4'h3) < 4'h4) ? 2'h1 - (io_dis_bits_mop[0] ? io_dis_bits_vconfig_vtype_vsew[1:0] : io_dis_bits_bits[13:12]) : 2'h0);
		end
		if (_GEN_21 & _GEN_22)
			eidx <= next_eidx[7:0];
		else if (_GEN_20)
			eidx <= io_dis_bits_vstart;
		if (_GEN_21)
			sidx <= (_GEN_22 ? 3'h0 : sidx + 3'h1);
		else if (_GEN_20)
			sidx <= 3'h0;
		if (~_GEN_21 | ((next_eidx >> _offset_T) == {1'h0, eidx >> _offset_T})) begin
			if (_GEN_20)
				rvd_mask <= {{2 {(group_31 >= rd_group_31) & (group_31 <= (rd_group_31 + _GEN_23))}}, {2 {(group_30 >= rd_group_30) & (group_30 <= (rd_group_30 + _GEN_23))}}, {2 {(group_29 >= rd_group_29) & (group_29 <= (rd_group_29 + _GEN_23))}}, {2 {(group_28 >= rd_group_28) & (group_28 <= (rd_group_28 + _GEN_23))}}, {2 {(group_27 >= rd_group_27) & (group_27 <= (rd_group_27 + _GEN_23))}}, {2 {(group_26 >= rd_group_26) & (group_26 <= (rd_group_26 + _GEN_23))}}, {2 {(group_25 >= rd_group_25) & (group_25 <= (rd_group_25 + _GEN_23))}}, {2 {(group_24 >= rd_group_24) & (group_24 <= (rd_group_24 + _GEN_23))}}, {2 {(group_23 >= rd_group_23) & (group_23 <= (rd_group_23 + _GEN_23))}}, {2 {(group_22 >= rd_group_22) & (group_22 <= (rd_group_22 + _GEN_23))}}, {2 {(group_21 >= rd_group_21) & (group_21 <= (rd_group_21 + _GEN_23))}}, {2 {(group_20 >= rd_group_20) & (group_20 <= (rd_group_20 + _GEN_23))}}, {2 {(group_19 >= rd_group_19) & (group_19 <= (rd_group_19 + _GEN_23))}}, {2 {(group_18 >= rd_group_18) & (group_18 <= (rd_group_18 + _GEN_23))}}, {2 {(group_17 >= rd_group_17) & (group_17 <= (rd_group_17 + _GEN_23))}}, {2 {(group_16 >= rd_group_16) & (group_16 <= (rd_group_16 + _GEN_23))}}, {2 {(_GEN_19 >= rd_group_15) & (_GEN_19 <= (rd_group_15 + _GEN_23))}}, {2 {(_GEN_18 >= rd_group_14) & (_GEN_18 <= (rd_group_14 + _GEN_23))}}, {2 {(_GEN_17 >= rd_group_13) & (_GEN_17 <= (rd_group_13 + _GEN_23))}}, {2 {(_GEN_16 >= rd_group_12) & (_GEN_16 <= (rd_group_12 + _GEN_23))}}, {2 {(_GEN_15 >= rd_group_11) & (_GEN_15 <= (rd_group_11 + _GEN_23))}}, {2 {(_GEN_14 >= rd_group_10) & (_GEN_14 <= (rd_group_10 + _GEN_23))}}, {2 {(_GEN_13 >= rd_group_9) & (_GEN_13 <= (rd_group_9 + _GEN_23))}}, {2 {(_GEN_12 >= rd_group_8) & (_GEN_12 <= (rd_group_8 + _GEN_23))}}, {2 {(_GEN_10 >= rd_group_7) & (_GEN_10 <= (rd_group_7 + _GEN_23))}}, {2 {(_GEN_9 >= rd_group_6) & (_GEN_9 <= (rd_group_6 + _GEN_23))}}, {2 {(_GEN_8 >= rd_group_5) & (_GEN_8 <= (rd_group_5 + _GEN_23))}}, {2 {(_GEN_7 >= rd_group_4) & (_GEN_7 <= (rd_group_4 + _GEN_23))}}, {2 {(_GEN_5 >= rd_group_3) & (_GEN_5 <= (rd_group_3 + _GEN_23))}}, {2 {(_GEN_4 >= rd_group_2) & (_GEN_4 <= (rd_group_2 + _GEN_23))}}, {2 {(_GEN_3 >= rd_group_1) & (_GEN_3 <= (rd_group_1 + _GEN_23))}}, {2 {(_GEN_2 >= rd_group) & (_GEN_2 <= (rd_group + _GEN_23))}}};
		end
		else
			rvd_mask <= rvd_mask & ~vd_read_oh;
		if (~_GEN_21 | ({7'h00, next_eidx[8:7]} == {8'h00, _eidx_7})) begin
			if (_GEN_20)
				rvm_mask <= {2 {~io_dis_bits_bits[25]}};
		end
		else
			rvm_mask <= ~_rvm_mask_T_4[1:0] & rvm_mask;
	end
	assign io_dis_ready = io_dis_ready_0;
	assign io_seq_hazard_valid = valid;
	assign io_seq_hazard_bits_vat = inst_vat;
	assign io_seq_hazard_bits_rintent = {rvd_mask[63:2], rvd_mask[1:0] | rvm_mask};
	assign io_vat = inst_vat;
	assign io_busy = valid;
	assign io_iss_valid = io_iss_valid_0;
	assign io_iss_bits_use_stmask = renvm;
	assign io_iss_bits_elem_size = (inst_mop[0] ? inst_vconfig_vtype_vsew[1:0] : inst_bits[13:12]);
	assign io_iss_bits_eidx = eidx;
	assign io_iss_bits_eidx_mask = head_mask[15:0] & (16'hffff >> (4'h0 - _tail_mask_T_4[3:0]));
	assign io_iss_bits_debug_id = inst_debug_id;
	assign io_iss_bits_tail = tail;
	assign io_iss_bits_vat = inst_vat;
	assign io_rvd_valid = valid & io_iss_ready;
	assign io_rvd_bits_eg = _io_rvd_bits_eg_T_7;
	assign io_rvd_bits_oldest = oldest;
	assign io_rvm_valid = (valid & renvm) & io_iss_ready;
	assign io_rvm_bits_eg = {5'h00, _eidx_7};
	assign io_rvm_bits_oldest = oldest;
endmodule
module VFREC7 (
	io_rvs2_input,
	io_eew,
	io_frm,
	io_out,
	io_exc
);
	input [63:0] io_rvs2_input;
	input [1:0] io_eew;
	input [2:0] io_frm;
	output wire [63:0] io_out;
	output wire [4:0] io_exc;
	wire [895:0] _GEN = 896'h4082040c18408142860e1c408122450b163060d1c3878f2044892264ca152a58b973064c9a3670e1d3c7cfa042891a3489532750a14aa56b16ae5ec18b266d1ab66ee1cba76f1ebe7f020c28916347912a5cc9b3e851a752ad7b16adddbd830e3c99b469d7b7770e5d3af7f3efeff;
	wire eew_sel_0 = io_eew == 2'h1;
	wire eew_sel_1 = io_eew == 2'h2;
	wire classify_rawIn_isZeroExpIn = io_rvs2_input[14:10] == 5'h00;
	wire [3:0] classify_rawIn_normDist = (io_rvs2_input[9] ? 4'h0 : (io_rvs2_input[8] ? 4'h1 : (io_rvs2_input[7] ? 4'h2 : (io_rvs2_input[6] ? 4'h3 : (io_rvs2_input[5] ? 4'h4 : (io_rvs2_input[4] ? 4'h5 : (io_rvs2_input[3] ? 4'h6 : (io_rvs2_input[2] ? 4'h7 : {3'h4, ~io_rvs2_input[1]}))))))));
	wire [24:0] _classify_rawIn_subnormFract_T = {15'h0000, io_rvs2_input[9:0]} << classify_rawIn_normDist;
	wire [5:0] _classify_rawIn_adjustedExp_T_4 = (classify_rawIn_isZeroExpIn ? {2'h3, ~classify_rawIn_normDist} : {1'h0, io_rvs2_input[14:10]}) + {4'h4, (classify_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_2 = (classify_rawIn_isZeroExpIn ? _classify_rawIn_subnormFract_T[8] : io_rvs2_input[9]);
	wire [2:0] _classify_T_2 = (classify_rawIn_isZeroExpIn & ~(|io_rvs2_input[9:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_4[5:3]);
	wire _classify_isInf_T = _classify_T_2[0] | (&_classify_rawIn_adjustedExp_T_4[5:4] & |io_rvs2_input[9:0]);
	wire [2:0] classify_code = {_classify_T_2[2:1], _classify_isInf_T};
	wire _classify_isNormal_T = _classify_T_2[2:1] == 2'h1;
	wire classify_isSubnormal = (classify_code == 3'h1) | (_classify_isNormal_T & ({_classify_isInf_T, _classify_rawIn_adjustedExp_T_4[2:0]} < 4'h2));
	wire classify_isNormal = (_classify_isNormal_T & |{_classify_isInf_T, _classify_rawIn_adjustedExp_T_4[2:1]}) | (_classify_T_2[2:1] == 2'h2);
	wire classify_isZero = classify_code == 3'h0;
	wire classify_isInf = &_classify_T_2[2:1] & ~_classify_isInf_T;
	wire classify_rawIn_isZeroExpIn_1 = io_rvs2_input[30:23] == 8'h00;
	wire [4:0] classify_rawIn_normDist_1 = (io_rvs2_input[22] ? 5'h00 : (io_rvs2_input[21] ? 5'h01 : (io_rvs2_input[20] ? 5'h02 : (io_rvs2_input[19] ? 5'h03 : (io_rvs2_input[18] ? 5'h04 : (io_rvs2_input[17] ? 5'h05 : (io_rvs2_input[16] ? 5'h06 : (io_rvs2_input[15] ? 5'h07 : (io_rvs2_input[14] ? 5'h08 : (io_rvs2_input[13] ? 5'h09 : (io_rvs2_input[12] ? 5'h0a : (io_rvs2_input[11] ? 5'h0b : (io_rvs2_input[10] ? 5'h0c : (io_rvs2_input[9] ? 5'h0d : (io_rvs2_input[8] ? 5'h0e : (io_rvs2_input[7] ? 5'h0f : (io_rvs2_input[6] ? 5'h10 : (io_rvs2_input[5] ? 5'h11 : (io_rvs2_input[4] ? 5'h12 : (io_rvs2_input[3] ? 5'h13 : (io_rvs2_input[2] ? 5'h14 : (io_rvs2_input[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [53:0] _classify_rawIn_subnormFract_T_2 = {31'h00000000, io_rvs2_input[22:0]} << classify_rawIn_normDist_1;
	wire [8:0] _classify_rawIn_adjustedExp_T_9 = (classify_rawIn_isZeroExpIn_1 ? {4'hf, ~classify_rawIn_normDist_1} : {1'h0, io_rvs2_input[30:23]}) + {7'h20, (classify_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_6 = (classify_rawIn_isZeroExpIn_1 ? _classify_rawIn_subnormFract_T_2[21] : io_rvs2_input[22]);
	wire [2:0] _classify_T_25 = (classify_rawIn_isZeroExpIn_1 & ~(|io_rvs2_input[22:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_9[8:6]);
	wire _classify_isInf_T_2 = _classify_T_25[0] | (&_classify_rawIn_adjustedExp_T_9[8:7] & |io_rvs2_input[22:0]);
	wire [2:0] classify_code_1 = {_classify_T_25[2:1], _classify_isInf_T_2};
	wire _classify_isNormal_T_4 = _classify_T_25[2:1] == 2'h1;
	wire classify_isSubnormal_1 = (classify_code_1 == 3'h1) | (_classify_isNormal_T_4 & ({_classify_isInf_T_2, _classify_rawIn_adjustedExp_T_9[5:0]} < 7'h02));
	wire classify_isNormal_1 = (_classify_isNormal_T_4 & |{_classify_isInf_T_2, _classify_rawIn_adjustedExp_T_9[5:1]}) | (_classify_T_25[2:1] == 2'h2);
	wire classify_isZero_1 = classify_code_1 == 3'h0;
	wire classify_isInf_1 = &_classify_T_25[2:1] & ~_classify_isInf_T_2;
	wire classify_rawIn_isZeroExpIn_2 = io_rvs2_input[62:52] == 11'h000;
	wire [5:0] classify_rawIn_normDist_2 = (io_rvs2_input[51] ? 6'h00 : (io_rvs2_input[50] ? 6'h01 : (io_rvs2_input[49] ? 6'h02 : (io_rvs2_input[48] ? 6'h03 : (io_rvs2_input[47] ? 6'h04 : (io_rvs2_input[46] ? 6'h05 : (io_rvs2_input[45] ? 6'h06 : (io_rvs2_input[44] ? 6'h07 : (io_rvs2_input[43] ? 6'h08 : (io_rvs2_input[42] ? 6'h09 : (io_rvs2_input[41] ? 6'h0a : (io_rvs2_input[40] ? 6'h0b : (io_rvs2_input[39] ? 6'h0c : (io_rvs2_input[38] ? 6'h0d : (io_rvs2_input[37] ? 6'h0e : (io_rvs2_input[36] ? 6'h0f : (io_rvs2_input[35] ? 6'h10 : (io_rvs2_input[34] ? 6'h11 : (io_rvs2_input[33] ? 6'h12 : (io_rvs2_input[32] ? 6'h13 : (io_rvs2_input[31] ? 6'h14 : (io_rvs2_input[30] ? 6'h15 : (io_rvs2_input[29] ? 6'h16 : (io_rvs2_input[28] ? 6'h17 : (io_rvs2_input[27] ? 6'h18 : (io_rvs2_input[26] ? 6'h19 : (io_rvs2_input[25] ? 6'h1a : (io_rvs2_input[24] ? 6'h1b : (io_rvs2_input[23] ? 6'h1c : (io_rvs2_input[22] ? 6'h1d : (io_rvs2_input[21] ? 6'h1e : (io_rvs2_input[20] ? 6'h1f : (io_rvs2_input[19] ? 6'h20 : (io_rvs2_input[18] ? 6'h21 : (io_rvs2_input[17] ? 6'h22 : (io_rvs2_input[16] ? 6'h23 : (io_rvs2_input[15] ? 6'h24 : (io_rvs2_input[14] ? 6'h25 : (io_rvs2_input[13] ? 6'h26 : (io_rvs2_input[12] ? 6'h27 : (io_rvs2_input[11] ? 6'h28 : (io_rvs2_input[10] ? 6'h29 : (io_rvs2_input[9] ? 6'h2a : (io_rvs2_input[8] ? 6'h2b : (io_rvs2_input[7] ? 6'h2c : (io_rvs2_input[6] ? 6'h2d : (io_rvs2_input[5] ? 6'h2e : (io_rvs2_input[4] ? 6'h2f : (io_rvs2_input[3] ? 6'h30 : (io_rvs2_input[2] ? 6'h31 : {5'h19, ~io_rvs2_input[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [114:0] _classify_rawIn_subnormFract_T_4 = {63'h0000000000000000, io_rvs2_input[51:0]} << classify_rawIn_normDist_2;
	wire [11:0] _classify_rawIn_adjustedExp_T_14 = (classify_rawIn_isZeroExpIn_2 ? {6'h3f, ~classify_rawIn_normDist_2} : {1'h0, io_rvs2_input[62:52]}) + {10'h100, (classify_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_10 = (classify_rawIn_isZeroExpIn_2 ? _classify_rawIn_subnormFract_T_4[50] : io_rvs2_input[51]);
	wire [2:0] _classify_T_48 = (classify_rawIn_isZeroExpIn_2 & ~(|io_rvs2_input[51:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_14[11:9]);
	wire _classify_isInf_T_4 = _classify_T_48[0] | (&_classify_rawIn_adjustedExp_T_14[11:10] & |io_rvs2_input[51:0]);
	wire [2:0] classify_code_2 = {_classify_T_48[2:1], _classify_isInf_T_4};
	wire _classify_isNormal_T_8 = _classify_T_48[2:1] == 2'h1;
	wire classify_isSubnormal_2 = (classify_code_2 == 3'h1) | (_classify_isNormal_T_8 & ({_classify_isInf_T_4, _classify_rawIn_adjustedExp_T_14[8:0]} < 10'h002));
	wire classify_isNormal_2 = (_classify_isNormal_T_8 & |{_classify_isInf_T_4, _classify_rawIn_adjustedExp_T_14[8:1]}) | (_classify_T_48[2:1] == 2'h2);
	wire classify_isZero_2 = classify_code_2 == 3'h0;
	wire classify_isInf_2 = &_classify_T_48[2:1] & ~_classify_isInf_T_4;
	wire [9:0] classify = ((eew_sel_0 ? {&classify_code & _classify_rawIn_out_sig_T_2, &classify_code & ~_classify_rawIn_out_sig_T_2, classify_isInf & ~io_rvs2_input[15], classify_isNormal & ~io_rvs2_input[15], classify_isSubnormal & ~io_rvs2_input[15], classify_isZero & ~io_rvs2_input[15], classify_isZero & io_rvs2_input[15], classify_isSubnormal & io_rvs2_input[15], classify_isNormal & io_rvs2_input[15], classify_isInf & io_rvs2_input[15]} : 10'h000) | (eew_sel_1 ? {&classify_code_1 & _classify_rawIn_out_sig_T_6, &classify_code_1 & ~_classify_rawIn_out_sig_T_6, classify_isInf_1 & ~io_rvs2_input[31], classify_isNormal_1 & ~io_rvs2_input[31], classify_isSubnormal_1 & ~io_rvs2_input[31], classify_isZero_1 & ~io_rvs2_input[31], classify_isZero_1 & io_rvs2_input[31], classify_isSubnormal_1 & io_rvs2_input[31], classify_isNormal_1 & io_rvs2_input[31], classify_isInf_1 & io_rvs2_input[31]} : 10'h000)) | (&io_eew ? {&classify_code_2 & _classify_rawIn_out_sig_T_10, &classify_code_2 & ~_classify_rawIn_out_sig_T_10, classify_isInf_2 & ~io_rvs2_input[63], classify_isNormal_2 & ~io_rvs2_input[63], classify_isSubnormal_2 & ~io_rvs2_input[63], classify_isZero_2 & ~io_rvs2_input[63], classify_isZero_2 & io_rvs2_input[63], classify_isSubnormal_2 & io_rvs2_input[63], classify_isNormal_2 & io_rvs2_input[63], classify_isInf_2 & io_rvs2_input[63]} : 10'h000);
	wire sub = classify[2] | classify[5];
	wire [10:0] exp = {3'h0, {3'h0, (eew_sel_0 ? io_rvs2_input[14:10] : 5'h00)} | (eew_sel_1 ? io_rvs2_input[30:23] : 8'h00)} | (&io_eew ? io_rvs2_input[62:52] : 11'h000);
	wire [51:0] sig = {29'h00000000, {13'h0000, (eew_sel_0 ? io_rvs2_input[9:0] : 10'h000)} | (eew_sel_1 ? io_rvs2_input[22:0] : 23'h000000)} | (&io_eew ? io_rvs2_input[51:0] : 52'h0000000000000);
	wire sign = ((eew_sel_0 & io_rvs2_input[15]) | (eew_sel_1 & io_rvs2_input[31])) | (&io_eew & io_rvs2_input[63]);
	wire [18:0] _GEN_0 = {sig[5:4], sig[7:6], sig[9:8], sig[11:10], sig[13:12], sig[15:14], sig[17:16], sig[19:18], sig[21:20], sig[23]} & 19'h55555;
	wire [3:0] _GEN_1 = _GEN_0[18:15] | ({sig[7:6], sig[9:8]} & 4'h5);
	wire [3:0] _GEN_2 = _GEN_0[10:7] | ({sig[15:14], sig[17:16]} & 4'h5);
	wire [3:0] _GEN_3 = {_GEN_0[2:0], 1'h0} | ({sig[23:22], sig[25:24]} & 4'h5);
	wire [5:0] leading_zeros = {1'h0, {1'h0, (~eew_sel_0 | sig[9] ? 4'h0 : (sig[8] ? 4'h1 : (sig[7] ? 4'h2 : (sig[6] ? 4'h3 : (sig[5] ? 4'h4 : (sig[4] ? 4'h5 : (sig[3] ? 4'h6 : (sig[2] ? 4'h7 : {3'h4, ~sig[1]}))))))))} | (~eew_sel_1 | sig[22] ? 5'h00 : (sig[21] ? 5'h01 : (sig[20] ? 5'h02 : (sig[19] ? 5'h03 : (sig[18] ? 5'h04 : (sig[17] ? 5'h05 : (sig[16] ? 5'h06 : (sig[15] ? 5'h07 : (sig[14] ? 5'h08 : (sig[13] ? 5'h09 : (sig[12] ? 5'h0a : (sig[11] ? 5'h0b : (sig[10] ? 5'h0c : (sig[9] ? 5'h0d : (sig[8] ? 5'h0e : (sig[7] ? 5'h0f : (sig[6] ? 5'h10 : (sig[5] ? 5'h11 : (sig[4] ? 5'h12 : (sig[3] ? 5'h13 : (sig[2] ? 5'h14 : (sig[1] ? 5'h15 : 5'h16))))))))))))))))))))))} | (~(&io_eew) | sig[51] ? 6'h00 : (sig[50] ? 6'h01 : (sig[49] ? 6'h02 : (sig[48] ? 6'h03 : (sig[47] ? 6'h04 : (sig[46] ? 6'h05 : (sig[45] ? 6'h06 : (sig[44] ? 6'h07 : (sig[43] ? 6'h08 : (sig[42] ? 6'h09 : (sig[41] ? 6'h0a : (sig[40] ? 6'h0b : (sig[39] ? 6'h0c : (sig[38] ? 6'h0d : (sig[37] ? 6'h0e : (sig[36] ? 6'h0f : (sig[35] ? 6'h10 : (sig[34] ? 6'h11 : (sig[33] ? 6'h12 : (sig[32] ? 6'h13 : (sig[31] ? 6'h14 : (sig[30] ? 6'h15 : (sig[29] ? 6'h16 : (sig[28] ? 6'h17 : (sig[27] ? 6'h18 : (sig[26] ? 6'h19 : (sig[25] ? 6'h1a : (_GEN_3[0] ? 6'h1b : (_GEN_3[1] ? 6'h1c : (_GEN_3[2] ? 6'h1d : (_GEN_3[3] ? 6'h1e : (sig[20] ? 6'h1f : (sig[19] ? 6'h20 : (_GEN_0[5] | sig[18] ? 6'h21 : (sig[17] ? 6'h22 : (_GEN_2[0] ? 6'h23 : (_GEN_2[1] ? 6'h24 : (_GEN_2[2] ? 6'h25 : (_GEN_2[3] ? 6'h26 : (sig[12] ? 6'h27 : (sig[11] ? 6'h28 : (_GEN_0[13] | sig[10] ? 6'h29 : (sig[9] ? 6'h2a : (_GEN_1[0] ? 6'h2b : (_GEN_1[1] ? 6'h2c : (_GEN_1[2] ? 6'h2d : (_GEN_1[3] ? 6'h2e : (sig[4] ? 6'h2f : (sig[3] ? 6'h30 : (sig[2] ? 6'h31 : {5'h19, ~sig[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [10:0] _exp_new_T = exp - {5'h00, leading_zeros};
	wire [178:0] _sig_new_T_1 = {127'h00000000000000000000000000000000, sig} << ({1'h0, leading_zeros} + 7'h01);
	wire [10:0] norm_exp = (sub ? _exp_new_T : exp);
	wire [48:0] _GEN_4 = (sub ? _sig_new_T_1[51:3] & ({29'h00000000, {13'h0000, {7 {eew_sel_0}}} | {20 {eew_sel_1}}} | {49 {&io_eew}}) : sig[51:3]);
	wire _GEN_5 = |_exp_new_T & (_exp_new_T != 11'h7ff);
	wire round_abnormal = sub & _GEN_5;
	wire [6:0] _GEN_6 = _GEN[(((eew_sel_0 ? _GEN_4[6:0] : 7'h00) | (eew_sel_1 ? _GEN_4[19:13] : 7'h00)) | (&io_eew ? _GEN_4[48:42] : 7'h00)) * 7+:7];
	wire [51:0] default_out_sig = {29'h00000000, {13'h0000, (eew_sel_0 ? {_GEN_6, 3'h0} : 10'h000)} | (eew_sel_1 ? {_GEN_6, 16'h0000} : 23'h000000)} | (&io_eew ? {_GEN_6, 45'h000000000000} : 52'h0000000000000);
	wire [10:0] default_out_exp = ((eew_sel_0 ? ~norm_exp + 11'h01e : 11'h000) | (eew_sel_1 ? ~norm_exp + 11'h0fe : 11'h000)) | (&io_eew ? ~norm_exp - 11'h002 : 11'h000);
	wire _GEN_7 = (default_out_exp == 11'h000) | &default_out_exp;
	wire _GEN_8 = default_out_sig[23] | eew_sel_1;
	wire _GEN_9 = default_out_sig[10] | eew_sel_0;
	wire [51:0] out_sig = (_GEN_7 ? (&default_out_exp ? {1'h0, &io_eew, default_out_sig[51:24], _GEN_8, default_out_sig[22:11], _GEN_9, default_out_sig[9:2]} : {&io_eew, default_out_sig[51:24], _GEN_8, default_out_sig[22:11], _GEN_9, default_out_sig[9:1]}) : default_out_sig);
	wire [10:0] out_exp = (_GEN_7 & (&default_out_exp) ? 11'h000 : default_out_exp);
	wire [63:0] ret = (classify[0] ? {&io_eew, 31'h00000000, eew_sel_1, 15'h0000, eew_sel_0, 15'h0000} : (classify[7] ? 64'h0000000000000000 : (classify[3] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'hfc00 : 16'h0000)} | (eew_sel_1 ? 32'hff800000 : 32'h00000000)} | (&io_eew ? 64'hfff0000000000000 : 64'h0000000000000000) : (classify[4] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7c00 : 16'h0000)} | (eew_sel_1 ? 32'h7f800000 : 32'h00000000)} | (&io_eew ? 64'h7ff0000000000000 : 64'h0000000000000000) : (classify[8] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7e00 : 16'h0000)} | (eew_sel_1 ? 32'h7fc00000 : 32'h00000000)} | (&io_eew ? 64'h7ff8000000000000 : 64'h0000000000000000) : (classify[9] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7e00 : 16'h0000)} | (eew_sel_1 ? 32'h7fc00000 : 32'h00000000)} | (&io_eew ? 64'h7ff8000000000000 : 64'h0000000000000000) : (round_abnormal ? (sub & _GEN_5 ? (((io_frm == 3'h1) | ((io_frm == 3'h2) & ~sign)) | ((io_frm == 3'h3) & sign) ? ({32'h00000000, {16'h0000, (eew_sel_0 ? {sign, 15'h7c00} : 16'h0000)} | (eew_sel_1 ? {sign, 31'h7f800000} : 32'h00000000)} | (&io_eew ? {sign, 63'h7ff0000000000000} : 64'h0000000000000000)) - 64'h0000000000000001 : {32'h00000000, {16'h0000, (eew_sel_0 ? {sign, 15'h7c00} : 16'h0000)} | (eew_sel_1 ? {sign, 31'h7f800000} : 32'h00000000)} | (&io_eew ? {sign, 63'h7ff0000000000000} : 64'h0000000000000000)) : 64'h0000000000000000) : {32'h00000000, {16'h0000, (eew_sel_0 ? {sign, out_exp[4:0], out_sig[9:0]} : 16'h0000)} | (eew_sel_1 ? {sign, out_exp[7:0], out_sig[22:0]} : 32'h00000000)} | (&io_eew ? {sign, out_exp, out_sig} : 64'h0000000000000000))))))));
	wire nx = ~(((((classify[0] | classify[7]) | classify[3]) | classify[4]) | classify[8]) | classify[9]) & round_abnormal;
	assign io_out = ((eew_sel_0 ? {2 {{2 {ret[15:0]}}}} : 64'h0000000000000000) | (eew_sel_1 ? {2 {ret[31:0]}} : 64'h0000000000000000)) | (&io_eew ? ret : 64'h0000000000000000);
	assign io_exc = {~(((classify[0] | classify[7]) | classify[3]) | classify[4]) & classify[8], ~(classify[0] | classify[7]) & (classify[3] | classify[4]), nx, 1'h0, nx};
endmodule
module VFRSQRT7 (
	io_rvs2_input,
	io_eew,
	io_out,
	io_exc
);
	input [63:0] io_rvs2_input;
	input [1:0] io_eew;
	output wire [63:0] io_out;
	output wire [4:0] io_exc;
	wire [895:0] _GEN = 896'h6ad9bb870e5d3b76f1ebe7efe041850e2458d1a3c8932a5cc9b3a7d0a54ea55ad5ec5ab772edfc1871e4cd9f4ead9b77f1e5d3b77f3efeff0004082040c18408143060e1c409122850b183068e1c3c81022489932854b172e60c9a3670e9e3c7d021448d2264ea14aa56b172f60c99b4;
	wire eew_sel_0 = io_eew == 2'h1;
	wire eew_sel_1 = io_eew == 2'h2;
	wire classify_rawIn_isZeroExpIn = io_rvs2_input[14:10] == 5'h00;
	wire [3:0] classify_rawIn_normDist = (io_rvs2_input[9] ? 4'h0 : (io_rvs2_input[8] ? 4'h1 : (io_rvs2_input[7] ? 4'h2 : (io_rvs2_input[6] ? 4'h3 : (io_rvs2_input[5] ? 4'h4 : (io_rvs2_input[4] ? 4'h5 : (io_rvs2_input[3] ? 4'h6 : (io_rvs2_input[2] ? 4'h7 : {3'h4, ~io_rvs2_input[1]}))))))));
	wire [24:0] _classify_rawIn_subnormFract_T = {15'h0000, io_rvs2_input[9:0]} << classify_rawIn_normDist;
	wire [5:0] _classify_rawIn_adjustedExp_T_4 = (classify_rawIn_isZeroExpIn ? {2'h3, ~classify_rawIn_normDist} : {1'h0, io_rvs2_input[14:10]}) + {4'h4, (classify_rawIn_isZeroExpIn ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_2 = (classify_rawIn_isZeroExpIn ? _classify_rawIn_subnormFract_T[8] : io_rvs2_input[9]);
	wire [2:0] _classify_T_2 = (classify_rawIn_isZeroExpIn & ~(|io_rvs2_input[9:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_4[5:3]);
	wire _classify_isInf_T = _classify_T_2[0] | (&_classify_rawIn_adjustedExp_T_4[5:4] & |io_rvs2_input[9:0]);
	wire [2:0] classify_code = {_classify_T_2[2:1], _classify_isInf_T};
	wire _classify_isNormal_T = _classify_T_2[2:1] == 2'h1;
	wire classify_isSubnormal = (classify_code == 3'h1) | (_classify_isNormal_T & ({_classify_isInf_T, _classify_rawIn_adjustedExp_T_4[2:0]} < 4'h2));
	wire classify_isNormal = (_classify_isNormal_T & |{_classify_isInf_T, _classify_rawIn_adjustedExp_T_4[2:1]}) | (_classify_T_2[2:1] == 2'h2);
	wire classify_isZero = classify_code == 3'h0;
	wire classify_isInf = &_classify_T_2[2:1] & ~_classify_isInf_T;
	wire classify_rawIn_isZeroExpIn_1 = io_rvs2_input[30:23] == 8'h00;
	wire [4:0] classify_rawIn_normDist_1 = (io_rvs2_input[22] ? 5'h00 : (io_rvs2_input[21] ? 5'h01 : (io_rvs2_input[20] ? 5'h02 : (io_rvs2_input[19] ? 5'h03 : (io_rvs2_input[18] ? 5'h04 : (io_rvs2_input[17] ? 5'h05 : (io_rvs2_input[16] ? 5'h06 : (io_rvs2_input[15] ? 5'h07 : (io_rvs2_input[14] ? 5'h08 : (io_rvs2_input[13] ? 5'h09 : (io_rvs2_input[12] ? 5'h0a : (io_rvs2_input[11] ? 5'h0b : (io_rvs2_input[10] ? 5'h0c : (io_rvs2_input[9] ? 5'h0d : (io_rvs2_input[8] ? 5'h0e : (io_rvs2_input[7] ? 5'h0f : (io_rvs2_input[6] ? 5'h10 : (io_rvs2_input[5] ? 5'h11 : (io_rvs2_input[4] ? 5'h12 : (io_rvs2_input[3] ? 5'h13 : (io_rvs2_input[2] ? 5'h14 : (io_rvs2_input[1] ? 5'h15 : 5'h16))))))))))))))))))))));
	wire [53:0] _classify_rawIn_subnormFract_T_2 = {31'h00000000, io_rvs2_input[22:0]} << classify_rawIn_normDist_1;
	wire [8:0] _classify_rawIn_adjustedExp_T_9 = (classify_rawIn_isZeroExpIn_1 ? {4'hf, ~classify_rawIn_normDist_1} : {1'h0, io_rvs2_input[30:23]}) + {7'h20, (classify_rawIn_isZeroExpIn_1 ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_6 = (classify_rawIn_isZeroExpIn_1 ? _classify_rawIn_subnormFract_T_2[21] : io_rvs2_input[22]);
	wire [2:0] _classify_T_25 = (classify_rawIn_isZeroExpIn_1 & ~(|io_rvs2_input[22:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_9[8:6]);
	wire _classify_isInf_T_2 = _classify_T_25[0] | (&_classify_rawIn_adjustedExp_T_9[8:7] & |io_rvs2_input[22:0]);
	wire [2:0] classify_code_1 = {_classify_T_25[2:1], _classify_isInf_T_2};
	wire _classify_isNormal_T_4 = _classify_T_25[2:1] == 2'h1;
	wire classify_isSubnormal_1 = (classify_code_1 == 3'h1) | (_classify_isNormal_T_4 & ({_classify_isInf_T_2, _classify_rawIn_adjustedExp_T_9[5:0]} < 7'h02));
	wire classify_isNormal_1 = (_classify_isNormal_T_4 & |{_classify_isInf_T_2, _classify_rawIn_adjustedExp_T_9[5:1]}) | (_classify_T_25[2:1] == 2'h2);
	wire classify_isZero_1 = classify_code_1 == 3'h0;
	wire classify_isInf_1 = &_classify_T_25[2:1] & ~_classify_isInf_T_2;
	wire classify_rawIn_isZeroExpIn_2 = io_rvs2_input[62:52] == 11'h000;
	wire [5:0] classify_rawIn_normDist_2 = (io_rvs2_input[51] ? 6'h00 : (io_rvs2_input[50] ? 6'h01 : (io_rvs2_input[49] ? 6'h02 : (io_rvs2_input[48] ? 6'h03 : (io_rvs2_input[47] ? 6'h04 : (io_rvs2_input[46] ? 6'h05 : (io_rvs2_input[45] ? 6'h06 : (io_rvs2_input[44] ? 6'h07 : (io_rvs2_input[43] ? 6'h08 : (io_rvs2_input[42] ? 6'h09 : (io_rvs2_input[41] ? 6'h0a : (io_rvs2_input[40] ? 6'h0b : (io_rvs2_input[39] ? 6'h0c : (io_rvs2_input[38] ? 6'h0d : (io_rvs2_input[37] ? 6'h0e : (io_rvs2_input[36] ? 6'h0f : (io_rvs2_input[35] ? 6'h10 : (io_rvs2_input[34] ? 6'h11 : (io_rvs2_input[33] ? 6'h12 : (io_rvs2_input[32] ? 6'h13 : (io_rvs2_input[31] ? 6'h14 : (io_rvs2_input[30] ? 6'h15 : (io_rvs2_input[29] ? 6'h16 : (io_rvs2_input[28] ? 6'h17 : (io_rvs2_input[27] ? 6'h18 : (io_rvs2_input[26] ? 6'h19 : (io_rvs2_input[25] ? 6'h1a : (io_rvs2_input[24] ? 6'h1b : (io_rvs2_input[23] ? 6'h1c : (io_rvs2_input[22] ? 6'h1d : (io_rvs2_input[21] ? 6'h1e : (io_rvs2_input[20] ? 6'h1f : (io_rvs2_input[19] ? 6'h20 : (io_rvs2_input[18] ? 6'h21 : (io_rvs2_input[17] ? 6'h22 : (io_rvs2_input[16] ? 6'h23 : (io_rvs2_input[15] ? 6'h24 : (io_rvs2_input[14] ? 6'h25 : (io_rvs2_input[13] ? 6'h26 : (io_rvs2_input[12] ? 6'h27 : (io_rvs2_input[11] ? 6'h28 : (io_rvs2_input[10] ? 6'h29 : (io_rvs2_input[9] ? 6'h2a : (io_rvs2_input[8] ? 6'h2b : (io_rvs2_input[7] ? 6'h2c : (io_rvs2_input[6] ? 6'h2d : (io_rvs2_input[5] ? 6'h2e : (io_rvs2_input[4] ? 6'h2f : (io_rvs2_input[3] ? 6'h30 : (io_rvs2_input[2] ? 6'h31 : {5'h19, ~io_rvs2_input[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [114:0] _classify_rawIn_subnormFract_T_4 = {63'h0000000000000000, io_rvs2_input[51:0]} << classify_rawIn_normDist_2;
	wire [11:0] _classify_rawIn_adjustedExp_T_14 = (classify_rawIn_isZeroExpIn_2 ? {6'h3f, ~classify_rawIn_normDist_2} : {1'h0, io_rvs2_input[62:52]}) + {10'h100, (classify_rawIn_isZeroExpIn_2 ? 2'h2 : 2'h1)};
	wire _classify_rawIn_out_sig_T_10 = (classify_rawIn_isZeroExpIn_2 ? _classify_rawIn_subnormFract_T_4[50] : io_rvs2_input[51]);
	wire [2:0] _classify_T_48 = (classify_rawIn_isZeroExpIn_2 & ~(|io_rvs2_input[51:0]) ? 3'h0 : _classify_rawIn_adjustedExp_T_14[11:9]);
	wire _classify_isInf_T_4 = _classify_T_48[0] | (&_classify_rawIn_adjustedExp_T_14[11:10] & |io_rvs2_input[51:0]);
	wire [2:0] classify_code_2 = {_classify_T_48[2:1], _classify_isInf_T_4};
	wire _classify_isNormal_T_8 = _classify_T_48[2:1] == 2'h1;
	wire classify_isSubnormal_2 = (classify_code_2 == 3'h1) | (_classify_isNormal_T_8 & ({_classify_isInf_T_4, _classify_rawIn_adjustedExp_T_14[8:0]} < 10'h002));
	wire classify_isNormal_2 = (_classify_isNormal_T_8 & |{_classify_isInf_T_4, _classify_rawIn_adjustedExp_T_14[8:1]}) | (_classify_T_48[2:1] == 2'h2);
	wire classify_isZero_2 = classify_code_2 == 3'h0;
	wire classify_isInf_2 = &_classify_T_48[2:1] & ~_classify_isInf_T_4;
	wire [9:0] classify = ((eew_sel_0 ? {&classify_code & _classify_rawIn_out_sig_T_2, &classify_code & ~_classify_rawIn_out_sig_T_2, classify_isInf & ~io_rvs2_input[15], classify_isNormal & ~io_rvs2_input[15], classify_isSubnormal & ~io_rvs2_input[15], classify_isZero & ~io_rvs2_input[15], classify_isZero & io_rvs2_input[15], classify_isSubnormal & io_rvs2_input[15], classify_isNormal & io_rvs2_input[15], classify_isInf & io_rvs2_input[15]} : 10'h000) | (eew_sel_1 ? {&classify_code_1 & _classify_rawIn_out_sig_T_6, &classify_code_1 & ~_classify_rawIn_out_sig_T_6, classify_isInf_1 & ~io_rvs2_input[31], classify_isNormal_1 & ~io_rvs2_input[31], classify_isSubnormal_1 & ~io_rvs2_input[31], classify_isZero_1 & ~io_rvs2_input[31], classify_isZero_1 & io_rvs2_input[31], classify_isSubnormal_1 & io_rvs2_input[31], classify_isNormal_1 & io_rvs2_input[31], classify_isInf_1 & io_rvs2_input[31]} : 10'h000)) | (&io_eew ? {&classify_code_2 & _classify_rawIn_out_sig_T_10, &classify_code_2 & ~_classify_rawIn_out_sig_T_10, classify_isInf_2 & ~io_rvs2_input[63], classify_isNormal_2 & ~io_rvs2_input[63], classify_isSubnormal_2 & ~io_rvs2_input[63], classify_isZero_2 & ~io_rvs2_input[63], classify_isZero_2 & io_rvs2_input[63], classify_isSubnormal_2 & io_rvs2_input[63], classify_isNormal_2 & io_rvs2_input[63], classify_isInf_2 & io_rvs2_input[63]} : 10'h000);
	wire nv = ((classify[0] | classify[1]) | classify[2]) | classify[8];
	wire [51:0] sig = {29'h00000000, {13'h0000, (eew_sel_0 ? io_rvs2_input[9:0] : 10'h000)} | (eew_sel_1 ? io_rvs2_input[22:0] : 23'h000000)} | (&io_eew ? io_rvs2_input[51:0] : 52'h0000000000000);
	wire sign = ((eew_sel_0 & io_rvs2_input[15]) | (eew_sel_1 & io_rvs2_input[31])) | (&io_eew & io_rvs2_input[63]);
	wire [11:0] _GEN_0 = {1'h0, {3'h0, {3'h0, (eew_sel_0 ? io_rvs2_input[14:10] : 5'h00)} | (eew_sel_1 ? io_rvs2_input[30:23] : 8'h00)} | (&io_eew ? io_rvs2_input[62:52] : 11'h000)};
	wire [18:0] _GEN_1 = {sig[5:4], sig[7:6], sig[9:8], sig[11:10], sig[13:12], sig[15:14], sig[17:16], sig[19:18], sig[21:20], sig[23]} & 19'h55555;
	wire [3:0] _GEN_2 = _GEN_1[18:15] | ({sig[7:6], sig[9:8]} & 4'h5);
	wire [3:0] _GEN_3 = _GEN_1[10:7] | ({sig[15:14], sig[17:16]} & 4'h5);
	wire [3:0] _GEN_4 = {_GEN_1[2:0], 1'h0} | ({sig[23:22], sig[25:24]} & 4'h5);
	wire [5:0] leading_zeros = {1'h0, {1'h0, (~eew_sel_0 | sig[9] ? 4'h0 : (sig[8] ? 4'h1 : (sig[7] ? 4'h2 : (sig[6] ? 4'h3 : (sig[5] ? 4'h4 : (sig[4] ? 4'h5 : (sig[3] ? 4'h6 : (sig[2] ? 4'h7 : {3'h4, ~sig[1]}))))))))} | (~eew_sel_1 | sig[22] ? 5'h00 : (sig[21] ? 5'h01 : (sig[20] ? 5'h02 : (sig[19] ? 5'h03 : (sig[18] ? 5'h04 : (sig[17] ? 5'h05 : (sig[16] ? 5'h06 : (sig[15] ? 5'h07 : (sig[14] ? 5'h08 : (sig[13] ? 5'h09 : (sig[12] ? 5'h0a : (sig[11] ? 5'h0b : (sig[10] ? 5'h0c : (sig[9] ? 5'h0d : (sig[8] ? 5'h0e : (sig[7] ? 5'h0f : (sig[6] ? 5'h10 : (sig[5] ? 5'h11 : (sig[4] ? 5'h12 : (sig[3] ? 5'h13 : (sig[2] ? 5'h14 : (sig[1] ? 5'h15 : 5'h16))))))))))))))))))))))} | (~(&io_eew) | sig[51] ? 6'h00 : (sig[50] ? 6'h01 : (sig[49] ? 6'h02 : (sig[48] ? 6'h03 : (sig[47] ? 6'h04 : (sig[46] ? 6'h05 : (sig[45] ? 6'h06 : (sig[44] ? 6'h07 : (sig[43] ? 6'h08 : (sig[42] ? 6'h09 : (sig[41] ? 6'h0a : (sig[40] ? 6'h0b : (sig[39] ? 6'h0c : (sig[38] ? 6'h0d : (sig[37] ? 6'h0e : (sig[36] ? 6'h0f : (sig[35] ? 6'h10 : (sig[34] ? 6'h11 : (sig[33] ? 6'h12 : (sig[32] ? 6'h13 : (sig[31] ? 6'h14 : (sig[30] ? 6'h15 : (sig[29] ? 6'h16 : (sig[28] ? 6'h17 : (sig[27] ? 6'h18 : (sig[26] ? 6'h19 : (sig[25] ? 6'h1a : (_GEN_4[0] ? 6'h1b : (_GEN_4[1] ? 6'h1c : (_GEN_4[2] ? 6'h1d : (_GEN_4[3] ? 6'h1e : (sig[20] ? 6'h1f : (sig[19] ? 6'h20 : (_GEN_1[5] | sig[18] ? 6'h21 : (sig[17] ? 6'h22 : (_GEN_3[0] ? 6'h23 : (_GEN_3[1] ? 6'h24 : (_GEN_3[2] ? 6'h25 : (_GEN_3[3] ? 6'h26 : (sig[12] ? 6'h27 : (sig[11] ? 6'h28 : (_GEN_1[13] | sig[10] ? 6'h29 : (sig[9] ? 6'h2a : (_GEN_2[0] ? 6'h2b : (_GEN_2[1] ? 6'h2c : (_GEN_2[2] ? 6'h2d : (_GEN_2[3] ? 6'h2e : (sig[4] ? 6'h2f : (sig[3] ? 6'h30 : (sig[2] ? 6'h31 : {5'h19, ~sig[1]}))))))))))))))))))))))))))))))))))))))))))))))))));
	wire [178:0] _sig_new_T_1 = {127'h00000000000000000000000000000000, sig} << ({1'h0, leading_zeros} + 7'h01);
	wire [11:0] norm_exp = (classify[5] ? _GEN_0 - {6'h00, leading_zeros} : _GEN_0);
	wire [47:0] _GEN_5 = (classify[5] ? _sig_new_T_1[51:4] & ({29'h00000000, {13'h0000, {6 {eew_sel_0}}} | {19 {eew_sel_1}}} | {48 {&io_eew}}) : sig[51:4]);
	wire [6:0] _GEN_6 = ((eew_sel_0 ? _GEN_5[6:0] : 7'h00) | (eew_sel_1 ? _GEN_5[19:13] : 7'h00)) | (&io_eew ? {1'h0, _GEN_5[47:42]} : 7'h00);
	wire [6:0] _GEN_7 = _GEN[{norm_exp[0] | _GEN_6[6], _GEN_6[5:0]} * 7+:7];
	wire [51:0] out_sig = {29'h00000000, {13'h0000, (eew_sel_0 ? {_GEN_7, 3'h0} : 10'h000)} | (eew_sel_1 ? {_GEN_7, 16'h0000} : 23'h000000)} | (&io_eew ? {_GEN_7, 45'h000000000000} : 52'h0000000000000);
	wire [11:0] _out_exp_bias3_T_4 = (12'h02d - norm_exp) - 12'h001;
	wire [11:0] _out_exp_bias3_T_11 = (12'h17d - norm_exp) - 12'h001;
	wire [11:0] _out_exp_bias3_T_18 = (12'hbfd - norm_exp) - 12'h001;
	wire [10:0] out_exp = ((eew_sel_0 ? _out_exp_bias3_T_4[11:1] : 11'h000) | (eew_sel_1 ? _out_exp_bias3_T_11[11:1] : 11'h000)) | (&io_eew ? _out_exp_bias3_T_18[11:1] : 11'h000);
	wire [63:0] ret = (nv ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7e00 : 16'h0000)} | (eew_sel_1 ? 32'h7fc00000 : 32'h00000000)} | (&io_eew ? 64'h7ff8000000000000 : 64'h0000000000000000) : (classify[9] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7e00 : 16'h0000)} | (eew_sel_1 ? 32'h7fc00000 : 32'h00000000)} | (&io_eew ? 64'h7ff8000000000000 : 64'h0000000000000000) : (classify[3] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'hfc00 : 16'h0000)} | (eew_sel_1 ? 32'hff800000 : 32'h00000000)} | (&io_eew ? 64'hfff0000000000000 : 64'h0000000000000000) : (classify[4] ? {32'h00000000, {16'h0000, (eew_sel_0 ? 16'h7c00 : 16'h0000)} | (eew_sel_1 ? 32'h7f800000 : 32'h00000000)} | (&io_eew ? 64'h7ff0000000000000 : 64'h0000000000000000) : (classify[7] ? 64'h0000000000000000 : {32'h00000000, {16'h0000, (eew_sel_0 ? {sign, out_exp[4:0], out_sig[9:0]} : 16'h0000)} | (eew_sel_1 ? {sign, out_exp[7:0], out_sig[22:0]} : 32'h00000000)} | (&io_eew ? {sign, out_exp, out_sig} : 64'h0000000000000000))))));
	assign io_out = ((eew_sel_0 ? {2 {{2 {ret[15:0]}}}} : 64'h0000000000000000) | (eew_sel_1 ? {2 {ret[31:0]}} : 64'h0000000000000000)) | (&io_eew ? ret : 64'h0000000000000000);
	assign io_exc = {nv, ~(nv | classify[9]) & (classify[3] | classify[4]), 3'h0};
endmodule
module VectorBackend (
	clock,
	reset,
	io_dis_ready,
	io_dis_valid,
	io_dis_bits_bits,
	io_dis_bits_vconfig_vl,
	io_dis_bits_vconfig_vtype_vsew,
	io_dis_bits_vconfig_vtype_vlmul_sign,
	io_dis_bits_vconfig_vtype_vlmul_mag,
	io_dis_bits_vstart,
	io_dis_bits_segstart,
	io_dis_bits_segend,
	io_dis_bits_rs1_data,
	io_dis_bits_vat,
	io_dis_bits_rm,
	io_dis_bits_emul,
	io_dis_bits_debug_id,
	io_dis_bits_mop,
	io_vmu_lresp_ready,
	io_vmu_lresp_valid,
	io_vmu_lresp_bits_data,
	io_vmu_lresp_bits_debug_id,
	io_vmu_sdata_ready,
	io_vmu_sdata_valid,
	io_vmu_sdata_bits_stdata,
	io_vmu_sdata_bits_stmask,
	io_vmu_sdata_bits_debug_id,
	io_vmu_mask_pop_ready,
	io_vmu_mask_pop_valid,
	io_vmu_mask_data_0,
	io_vmu_index_pop_ready,
	io_vmu_index_pop_valid,
	io_vmu_index_pop_bits_tail,
	io_vmu_index_data_0,
	io_vmu_index_data_1,
	io_vmu_index_data_2,
	io_vmu_index_data_3,
	io_vmu_index_data_4,
	io_vmu_index_data_5,
	io_vmu_index_data_6,
	io_vmu_index_data_7,
	io_vmu_index_data_8,
	io_vmu_index_data_9,
	io_vmu_index_data_10,
	io_vmu_index_data_11,
	io_vmu_index_data_12,
	io_vmu_index_data_13,
	io_vmu_index_data_14,
	io_vmu_index_data_15,
	io_busy,
	io_index_access_ready,
	io_index_access_valid,
	io_index_access_vrs,
	io_index_access_eidx,
	io_index_access_eew,
	io_index_access_idx,
	io_mask_access_ready,
	io_mask_access_valid,
	io_mask_access_eidx,
	io_mask_access_mask,
	io_scalar_resp_ready,
	io_scalar_resp_valid,
	io_scalar_resp_bits_data,
	io_scalar_resp_bits_fp,
	io_scalar_resp_bits_size,
	io_scalar_resp_bits_rd,
	io_set_vxsat,
	io_set_fflags_valid,
	io_set_fflags_bits,
	io_fp_req_ready,
	io_fp_req_valid,
	io_fp_req_bits_ren3,
	io_fp_req_bits_swap23,
	io_fp_req_bits_typeTagIn,
	io_fp_req_bits_typeTagOut,
	io_fp_req_bits_rm,
	io_fp_req_bits_fmaCmd,
	io_fp_req_bits_in1,
	io_fp_req_bits_in2,
	io_fp_req_bits_in3,
	io_fp_resp_valid,
	io_fp_resp_bits_data,
	io_vat_tail,
	io_vat_head,
	io_vat_release_0_valid,
	io_vat_release_0_bits,
	io_vat_release_1_valid,
	io_vat_release_1_bits,
	io_vat_release_2_valid,
	io_vat_release_2_bits
);
	input clock;
	input reset;
	output wire io_dis_ready;
	input io_dis_valid;
	input [31:0] io_dis_bits_bits;
	input [8:0] io_dis_bits_vconfig_vl;
	input [2:0] io_dis_bits_vconfig_vtype_vsew;
	input io_dis_bits_vconfig_vtype_vlmul_sign;
	input [1:0] io_dis_bits_vconfig_vtype_vlmul_mag;
	input [7:0] io_dis_bits_vstart;
	input [2:0] io_dis_bits_segstart;
	input [2:0] io_dis_bits_segend;
	input [63:0] io_dis_bits_rs1_data;
	input [2:0] io_dis_bits_vat;
	input [2:0] io_dis_bits_rm;
	input [1:0] io_dis_bits_emul;
	input [15:0] io_dis_bits_debug_id;
	input [1:0] io_dis_bits_mop;
	output wire io_vmu_lresp_ready;
	input io_vmu_lresp_valid;
	input [127:0] io_vmu_lresp_bits_data;
	input [15:0] io_vmu_lresp_bits_debug_id;
	input io_vmu_sdata_ready;
	output wire io_vmu_sdata_valid;
	output wire [127:0] io_vmu_sdata_bits_stdata;
	output wire [15:0] io_vmu_sdata_bits_stmask;
	output wire [15:0] io_vmu_sdata_bits_debug_id;
	output wire io_vmu_mask_pop_ready;
	input io_vmu_mask_pop_valid;
	output wire io_vmu_mask_data_0;
	output wire io_vmu_index_pop_ready;
	input io_vmu_index_pop_valid;
	input [3:0] io_vmu_index_pop_bits_tail;
	output wire [7:0] io_vmu_index_data_0;
	output wire [7:0] io_vmu_index_data_1;
	output wire [7:0] io_vmu_index_data_2;
	output wire [7:0] io_vmu_index_data_3;
	output wire [7:0] io_vmu_index_data_4;
	output wire [7:0] io_vmu_index_data_5;
	output wire [7:0] io_vmu_index_data_6;
	output wire [7:0] io_vmu_index_data_7;
	output wire [7:0] io_vmu_index_data_8;
	output wire [7:0] io_vmu_index_data_9;
	output wire [7:0] io_vmu_index_data_10;
	output wire [7:0] io_vmu_index_data_11;
	output wire [7:0] io_vmu_index_data_12;
	output wire [7:0] io_vmu_index_data_13;
	output wire [7:0] io_vmu_index_data_14;
	output wire [7:0] io_vmu_index_data_15;
	output wire io_busy;
	output wire io_index_access_ready;
	input io_index_access_valid;
	input [4:0] io_index_access_vrs;
	input [8:0] io_index_access_eidx;
	input [1:0] io_index_access_eew;
	output wire [63:0] io_index_access_idx;
	output wire io_mask_access_ready;
	input io_mask_access_valid;
	input [8:0] io_mask_access_eidx;
	output wire io_mask_access_mask;
	input io_scalar_resp_ready;
	output wire io_scalar_resp_valid;
	output wire [63:0] io_scalar_resp_bits_data;
	output wire io_scalar_resp_bits_fp;
	output wire [1:0] io_scalar_resp_bits_size;
	output wire [4:0] io_scalar_resp_bits_rd;
	output wire io_set_vxsat;
	output wire io_set_fflags_valid;
	output wire [4:0] io_set_fflags_bits;
	input io_fp_req_ready;
	output wire io_fp_req_valid;
	output wire io_fp_req_bits_ren3;
	output wire io_fp_req_bits_swap23;
	output wire [1:0] io_fp_req_bits_typeTagIn;
	output wire [1:0] io_fp_req_bits_typeTagOut;
	output wire [2:0] io_fp_req_bits_rm;
	output wire [1:0] io_fp_req_bits_fmaCmd;
	output wire [64:0] io_fp_req_bits_in1;
	output wire [64:0] io_fp_req_bits_in2;
	output wire [64:0] io_fp_req_bits_in3;
	input io_fp_resp_valid;
	input [64:0] io_fp_resp_bits_data;
	input [2:0] io_vat_tail;
	input [2:0] io_vat_head;
	output wire io_vat_release_0_valid;
	output wire [2:0] io_vat_release_0_bits;
	output wire io_vat_release_1_valid;
	output wire [2:0] io_vat_release_1_bits;
	output wire io_vat_release_2_valid;
	output wire [2:0] io_vat_release_2_bits;
	wire vm_busy;
	wire issq_stall_3;
	wire issq_stall_2;
	wire issq_stall_1;
	wire issq_stall_0;
	wire [3:0] _dis_ctrl_decode_orMatrixOutputs_T_28;
	wire [1:0] _dis_ctrl_decode_orMatrixOutputs_T_26;
	wire _scalar_write_arb_io_in_0_ready;
	wire _vgu_io_vxs_slide_req_ready;
	wire [127:0] _vgu_io_vxs_slide_data;
	wire _vgu_io_vxs_gather_eidx_valid;
	wire [63:0] _vgu_io_vxs_gather_eidx_bits_eidx;
	wire [5:0] _vgu_io_vxs_gather_eidx_bits_eg;
	wire _vgu_io_vps_ready;
	wire _vmu_mask_q_io_push_ready;
	wire _vmu_index_q_io_push_ready;
	wire _vrf_io_vls_rvm_req_ready;
	wire [127:0] _vrf_io_vls_rvm_resp;
	wire _vrf_io_vss_rvd_req_ready;
	wire _vrf_io_vss_rvm_req_ready;
	wire [127:0] _vrf_io_vss_rvm_resp;
	wire _vrf_io_vxs_0_rvs1_req_ready;
	wire [127:0] _vrf_io_vxs_0_rvs1_resp;
	wire _vrf_io_vxs_0_rvs2_req_ready;
	wire [127:0] _vrf_io_vxs_0_rvs2_resp;
	wire _vrf_io_vxs_0_rvd_req_ready;
	wire [127:0] _vrf_io_vxs_0_rvd_resp;
	wire _vrf_io_vxs_0_rvm_req_ready;
	wire [127:0] _vrf_io_vxs_0_rvm_resp;
	wire _vrf_io_vxs_0_pipe_write_req_available;
	wire _vrf_io_vps_rvs2_req_ready;
	wire [127:0] _vrf_io_vps_rvs2_resp;
	wire _vrf_io_vps_rvm_req_ready;
	wire [127:0] _vrf_io_vps_rvm_resp;
	wire _vrf_io_frontend_rindex_req_ready;
	wire [127:0] _vrf_io_frontend_rindex_resp;
	wire _vrf_io_frontend_rmask_req_ready;
	wire [127:0] _vrf_io_frontend_rmask_resp;
	wire _vrf_io_iter_writes_0_ready;
	wire _vrf_io_load_write_ready;
	wire _vxsfp_int_io_dis_ready;
	wire _vxsfp_int_io_seq_hazard_valid;
	wire [2:0] _vxsfp_int_io_seq_hazard_bits_vat;
	wire [63:0] _vxsfp_int_io_seq_hazard_bits_rintent;
	wire [63:0] _vxsfp_int_io_seq_hazard_bits_wintent;
	wire [2:0] _vxsfp_int_io_vat;
	wire _vxsfp_int_io_busy;
	wire _vxsfp_int_io_iss_valid;
	wire [11:0] _vxsfp_int_io_iss_bits_fu_sel;
	wire [7:0] _vxsfp_int_io_iss_bits_eidx;
	wire [8:0] _vxsfp_int_io_iss_bits_vl;
	wire [1:0] _vxsfp_int_io_iss_bits_rvs1_eew;
	wire [1:0] _vxsfp_int_io_iss_bits_rvs2_eew;
	wire [1:0] _vxsfp_int_io_iss_bits_rvd_eew;
	wire [1:0] _vxsfp_int_io_iss_bits_vd_eew;
	wire [1:0] _vxsfp_int_io_iss_bits_sew;
	wire [63:0] _vxsfp_int_io_iss_bits_scalar;
	wire _vxsfp_int_io_iss_bits_use_scalar_rvs1;
	wire _vxsfp_int_io_iss_bits_use_zero_rvs2;
	wire _vxsfp_int_io_iss_bits_use_slide_rvs2;
	wire [127:0] _vxsfp_int_io_iss_bits_slide_data;
	wire _vxsfp_int_io_iss_bits_use_wmask;
	wire [15:0] _vxsfp_int_io_iss_bits_eidx_mask;
	wire [127:0] _vxsfp_int_io_iss_bits_full_tail_mask;
	wire [2:0] _vxsfp_int_io_iss_bits_rm;
	wire _vxsfp_int_io_iss_bits_acc;
	wire _vxsfp_int_io_iss_bits_acc_copy;
	wire _vxsfp_int_io_iss_bits_acc_fold;
	wire [3:0] _vxsfp_int_io_iss_bits_acc_fold_id;
	wire _vxsfp_int_io_iss_bits_acc_ew;
	wire [2:0] _vxsfp_int_io_iss_bits_pipe_depth;
	wire [5:0] _vxsfp_int_io_iss_bits_wvd_eg;
	wire [2:0] _vxsfp_int_io_iss_bits_funct3;
	wire [5:0] _vxsfp_int_io_iss_bits_funct6;
	wire [4:0] _vxsfp_int_io_iss_bits_rs1;
	wire [4:0] _vxsfp_int_io_iss_bits_rs2;
	wire [4:0] _vxsfp_int_io_iss_bits_rd;
	wire _vxsfp_int_io_iss_bits_vm;
	wire _vxsfp_int_io_iss_bits_head;
	wire _vxsfp_int_io_iss_bits_tail;
	wire [2:0] _vxsfp_int_io_iss_bits_vat;
	wire _vxsfp_int_io_rvs1_valid;
	wire [5:0] _vxsfp_int_io_rvs1_bits_eg;
	wire _vxsfp_int_io_rvs1_bits_oldest;
	wire _vxsfp_int_io_rvs2_valid;
	wire [5:0] _vxsfp_int_io_rvs2_bits_eg;
	wire _vxsfp_int_io_rvs2_bits_oldest;
	wire _vxsfp_int_io_rvd_valid;
	wire [5:0] _vxsfp_int_io_rvd_bits_eg;
	wire _vxsfp_int_io_rvd_bits_oldest;
	wire _vxsfp_int_io_rvm_valid;
	wire [5:0] _vxsfp_int_io_rvm_bits_eg;
	wire _vxsfp_int_io_rvm_bits_oldest;
	wire _vxsfp_int_io_pipe_write_req_request;
	wire _vxsfp_int_io_pipe_write_req_fire;
	wire [1:0] _vxsfp_int_io_pipe_write_req_bank_sel;
	wire [2:0] _vxsfp_int_io_pipe_write_req_pipe_depth;
	wire _vxsfp_int_io_pipe_write_req_oldest;
	wire _vxsfp_int_io_vgu_slide_req_valid;
	wire [3:0] _vxsfp_int_io_vgu_slide_req_bits_head;
	wire [3:0] _vxsfp_int_io_vgu_slide_req_bits_tail;
	wire _vxsfp_int_io_vgu_gather_eidx_ready;
	wire _vxsfp_int_io_acc_ready;
	wire _vps_io_dis_ready;
	wire _vps_io_seq_hazard_valid;
	wire [2:0] _vps_io_seq_hazard_bits_vat;
	wire [63:0] _vps_io_seq_hazard_bits_rintent;
	wire [2:0] _vps_io_vat;
	wire _vps_io_busy;
	wire _vps_io_iss_valid;
	wire _vps_io_iss_bits_slide;
	wire _vps_io_iss_bits_renv2;
	wire _vps_io_iss_bits_renvm;
	wire [7:0] _vps_io_iss_bits_eidx;
	wire [1:0] _vps_io_iss_bits_rvs2_eew;
	wire [1:0] _vps_io_iss_bits_sew;
	wire _vps_io_iss_bits_vmu;
	wire [8:0] _vps_io_iss_bits_vl;
	wire _vps_io_iss_bits_tail;
	wire [4:0] _vps_io_iss_bits_gather_vreg;
	wire _vps_io_rvs2_valid;
	wire [5:0] _vps_io_rvs2_bits_eg;
	wire _vps_io_rvs2_bits_oldest;
	wire _vps_io_rvm_valid;
	wire [5:0] _vps_io_rvm_bits_eg;
	wire _vps_io_rvm_bits_oldest;
	wire _vps_io_acc_data_valid;
	wire [127:0] _vps_io_acc_data_bits;
	wire [127:0] _vps_io_acc_init;
	wire _vss_io_dis_ready;
	wire _vss_io_seq_hazard_valid;
	wire [2:0] _vss_io_seq_hazard_bits_vat;
	wire [63:0] _vss_io_seq_hazard_bits_rintent;
	wire [2:0] _vss_io_vat;
	wire _vss_io_busy;
	wire _vss_io_iss_valid;
	wire _vss_io_iss_bits_use_stmask;
	wire [1:0] _vss_io_iss_bits_elem_size;
	wire [7:0] _vss_io_iss_bits_eidx;
	wire [15:0] _vss_io_iss_bits_eidx_mask;
	wire _vss_io_iss_bits_tail;
	wire _vss_io_rvd_valid;
	wire [5:0] _vss_io_rvd_bits_eg;
	wire _vss_io_rvd_bits_oldest;
	wire _vss_io_rvm_valid;
	wire [5:0] _vss_io_rvm_bits_eg;
	wire _vss_io_rvm_bits_oldest;
	wire _vls_io_dis_ready;
	wire _vls_io_seq_hazard_valid;
	wire [2:0] _vls_io_seq_hazard_bits_vat;
	wire [63:0] _vls_io_seq_hazard_bits_rintent;
	wire [63:0] _vls_io_seq_hazard_bits_wintent;
	wire [2:0] _vls_io_vat;
	wire _vls_io_busy;
	wire _vls_io_iss_valid;
	wire [15:0] _vls_io_iss_bits_eidx_wmask;
	wire _vls_io_iss_bits_use_rmask;
	wire [5:0] _vls_io_iss_bits_wvd_eg;
	wire [1:0] _vls_io_iss_bits_elem_size;
	wire [7:0] _vls_io_iss_bits_eidx;
	wire _vls_io_iss_bits_tail;
	wire [15:0] _vls_io_iss_bits_debug_id;
	wire _vls_io_rvm_valid;
	wire [5:0] _vls_io_rvm_bits_eg;
	wire _vls_io_rvm_bits_oldest;
	wire _vxufp_int_io_iss_ready;
	wire _vxufp_int_io_iter_hazards_0_valid;
	wire [5:0] _vxufp_int_io_iter_hazards_0_bits_eg;
	wire _vxufp_int_io_iter_hazards_1_valid;
	wire [5:0] _vxufp_int_io_iter_hazards_1_bits_eg;
	wire _vxufp_int_io_iter_write_valid;
	wire [5:0] _vxufp_int_io_iter_write_bits_eg;
	wire [127:0] _vxufp_int_io_iter_write_bits_data;
	wire [127:0] _vxufp_int_io_iter_write_bits_mask;
	wire _vxufp_int_io_pipe_write_valid;
	wire [5:0] _vxufp_int_io_pipe_write_bits_eg;
	wire [127:0] _vxufp_int_io_pipe_write_bits_data;
	wire [127:0] _vxufp_int_io_pipe_write_bits_mask;
	wire _vxufp_int_io_acc_write_valid;
	wire [127:0] _vxufp_int_io_acc_write_bits_data;
	wire [127:0] _vxufp_int_io_acc_write_bits_mask;
	wire _vxufp_int_io_scalar_write_valid;
	wire [63:0] _vxufp_int_io_scalar_write_bits_data;
	wire _vxufp_int_io_scalar_write_bits_fp;
	wire [1:0] _vxufp_int_io_scalar_write_bits_size;
	wire [4:0] _vxufp_int_io_scalar_write_bits_rd;
	wire _vxufp_int_io_pipe_hazards_0_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_0_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_0_bits_vat;
	wire _vxufp_int_io_pipe_hazards_1_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_1_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_1_bits_vat;
	wire _vxufp_int_io_pipe_hazards_2_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_2_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_2_bits_vat;
	wire _vxufp_int_io_pipe_hazards_3_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_3_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_3_bits_vat;
	wire _vxufp_int_io_pipe_hazards_4_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_4_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_4_bits_vat;
	wire _vxufp_int_io_pipe_hazards_5_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_5_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_5_bits_vat;
	wire _vxufp_int_io_pipe_hazards_6_valid;
	wire [5:0] _vxufp_int_io_pipe_hazards_6_bits_eg;
	wire [2:0] _vxufp_int_io_pipe_hazards_6_bits_vat;
	wire _vxufp_int_io_set_fflags_valid;
	wire [4:0] _vxufp_int_io_set_fflags_bits;
	wire _vxufp_int_io_busy;
	wire _vxissq_fp_int_io_enq_ready;
	wire _vxissq_fp_int_io_deq_valid;
	wire [31:0] _vxissq_fp_int_io_deq_bits_bits;
	wire [8:0] _vxissq_fp_int_io_deq_bits_vconfig_vl;
	wire [2:0] _vxissq_fp_int_io_deq_bits_vconfig_vtype_vsew;
	wire _vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_sign;
	wire [1:0] _vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_mag;
	wire [7:0] _vxissq_fp_int_io_deq_bits_vstart;
	wire [63:0] _vxissq_fp_int_io_deq_bits_rs1_data;
	wire [2:0] _vxissq_fp_int_io_deq_bits_vat;
	wire [2:0] _vxissq_fp_int_io_deq_bits_rm;
	wire [1:0] _vxissq_fp_int_io_deq_bits_emul;
	wire _vxissq_fp_int_io_deq_bits_reduction;
	wire _vxissq_fp_int_io_deq_bits_scalar_to_vd0;
	wire _vxissq_fp_int_io_deq_bits_wide_vd;
	wire _vxissq_fp_int_io_deq_bits_wide_vs2;
	wire _vxissq_fp_int_io_deq_bits_writes_mask;
	wire _vxissq_fp_int_io_deq_bits_reads_vs1_mask;
	wire _vxissq_fp_int_io_deq_bits_reads_vs2_mask;
	wire _vxissq_fp_int_io_deq_bits_renv1;
	wire _vxissq_fp_int_io_deq_bits_renv2;
	wire _vxissq_fp_int_io_deq_bits_renvd;
	wire _vxissq_fp_int_io_deq_bits_renvm;
	wire _vxissq_fp_int_io_deq_bits_wvd;
	wire _vxissq_fp_int_io_deq_bits_seq;
	wire _vpissq_io_enq_ready;
	wire _vpissq_io_deq_valid;
	wire [31:0] _vpissq_io_deq_bits_bits;
	wire [8:0] _vpissq_io_deq_bits_vconfig_vl;
	wire [2:0] _vpissq_io_deq_bits_vconfig_vtype_vsew;
	wire _vpissq_io_deq_bits_vconfig_vtype_vlmul_sign;
	wire [1:0] _vpissq_io_deq_bits_vconfig_vtype_vlmul_mag;
	wire [7:0] _vpissq_io_deq_bits_vstart;
	wire [63:0] _vpissq_io_deq_bits_rs1_data;
	wire [2:0] _vpissq_io_deq_bits_vat;
	wire [1:0] _vpissq_io_deq_bits_emul;
	wire _vpissq_io_deq_bits_wide_vd;
	wire _vpissq_io_deq_bits_rs1_is_rs2;
	wire _vpissq_io_deq_bits_renv2;
	wire _vpissq_io_deq_bits_renvm;
	wire [1:0] _vpissq_io_deq_bits_seq;
	wire _vsissq_io_enq_ready;
	wire _vsissq_io_deq_valid;
	wire [31:0] _vsissq_io_deq_bits_bits;
	wire [8:0] _vsissq_io_deq_bits_vconfig_vl;
	wire [2:0] _vsissq_io_deq_bits_vconfig_vtype_vsew;
	wire [7:0] _vsissq_io_deq_bits_vstart;
	wire [2:0] _vsissq_io_deq_bits_vat;
	wire [1:0] _vsissq_io_deq_bits_emul;
	wire [15:0] _vsissq_io_deq_bits_debug_id;
	wire [1:0] _vsissq_io_deq_bits_mop;
	wire _vsissq_io_deq_bits_seq;
	wire _vlissq_io_enq_ready;
	wire _vlissq_io_deq_valid;
	wire [31:0] _vlissq_io_deq_bits_bits;
	wire [8:0] _vlissq_io_deq_bits_vconfig_vl;
	wire [2:0] _vlissq_io_deq_bits_vconfig_vtype_vsew;
	wire [7:0] _vlissq_io_deq_bits_vstart;
	wire [2:0] _vlissq_io_deq_bits_segstart;
	wire [2:0] _vlissq_io_deq_bits_segend;
	wire [2:0] _vlissq_io_deq_bits_vat;
	wire [1:0] _vlissq_io_deq_bits_emul;
	wire [15:0] _vlissq_io_deq_bits_debug_id;
	wire [1:0] _vlissq_io_deq_bits_mop;
	wire _vlissq_io_deq_bits_seq;
	wire _vdq_io_deq_valid;
	wire [31:0] _vdq_io_deq_bits_bits;
	wire [8:0] _vdq_io_deq_bits_vconfig_vl;
	wire [2:0] _vdq_io_deq_bits_vconfig_vtype_vsew;
	wire _vdq_io_deq_bits_vconfig_vtype_vlmul_sign;
	wire [1:0] _vdq_io_deq_bits_vconfig_vtype_vlmul_mag;
	wire [7:0] _vdq_io_deq_bits_vstart;
	wire [2:0] _vdq_io_deq_bits_segstart;
	wire [2:0] _vdq_io_deq_bits_segend;
	wire [63:0] _vdq_io_deq_bits_rs1_data;
	wire [2:0] _vdq_io_deq_bits_vat;
	wire [2:0] _vdq_io_deq_bits_rm;
	wire [1:0] _vdq_io_deq_bits_emul;
	wire [15:0] _vdq_io_deq_bits_debug_id;
	wire [1:0] _vdq_io_deq_bits_mop;
	wire _vdq_io_peek_0_valid;
	wire [31:0] _vdq_io_peek_0_bits_bits;
	wire _vdq_io_peek_1_valid;
	wire [31:0] _vdq_io_peek_1_bits_bits;
	wire _vdq_io_peek_2_valid;
	wire [31:0] _vdq_io_peek_2_bits_bits;
	wire _vdq_io_peek_3_valid;
	wire [31:0] _vdq_io_peek_3_bits_bits;
	wire [18:0] dis_ctrl_decode_invInputs = ~{_vdq_io_deq_bits_bits[19:15], _vdq_io_deq_bits_bits[24:20], _vdq_io_deq_bits_bits[14:12], _vdq_io_deq_bits_bits[31:26]};
	wire [1:0] _dis_ctrl_decode_andMatrixOutputs_T = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[4]};
	wire [2:0] _dis_ctrl_decode_andMatrixOutputs_T_1 = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [2:0] _dis_ctrl_decode_andMatrixOutputs_T_33 = {_vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_47 = {_vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]};
	wire [1:0] _dis_ctrl_decode_andMatrixOutputs_T_48 = {_vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_51 = {_vdq_io_deq_bits_bits[26], dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[7]};
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_61 = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], _vdq_io_deq_bits_bits[12], dis_ctrl_decode_invInputs[7], dis_ctrl_decode_invInputs[8]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_65 = {_vdq_io_deq_bits_bits[29], dis_ctrl_decode_invInputs[4], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], dis_ctrl_decode_invInputs[7]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_73 = {dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]};
	wire [7:0] _dis_ctrl_decode_andMatrixOutputs_T_79 = {dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[2], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13], dis_ctrl_decode_invInputs[8]};
	wire [5:0] _dis_ctrl_decode_andMatrixOutputs_T_81 = {dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]};
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_82 = {dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13], dis_ctrl_decode_invInputs[18]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_84 = {_vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_97 = {_vdq_io_deq_bits_bits[29], dis_ctrl_decode_invInputs[4], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]};
	wire [2:0] _dis_ctrl_decode_andMatrixOutputs_T_101 = {dis_ctrl_decode_invInputs[1], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13]};
	wire [4:0] _dis_ctrl_decode_andMatrixOutputs_T_109 = {_vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13]};
	wire [6:0] _dis_ctrl_decode_andMatrixOutputs_T_133 = {dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13], dis_ctrl_decode_invInputs[8], _vdq_io_deq_bits_bits[19]};
	assign _dis_ctrl_decode_orMatrixOutputs_T_26 = {&_dis_ctrl_decode_andMatrixOutputs_T_48, &{dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[18]}};
	assign _dis_ctrl_decode_orMatrixOutputs_T_28 = {&{dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7]}, &_dis_ctrl_decode_andMatrixOutputs_T_51, &{_vdq_io_deq_bits_bits[26], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[4], dis_ctrl_decode_invInputs[5], _vdq_io_deq_bits_bits[12], dis_ctrl_decode_invInputs[7]}, &_dis_ctrl_decode_andMatrixOutputs_T_73};
	wire [6:0] _vpissq_io_enq_bits_rs1_is_rs2_WIRE = {1'h0, _vdq_io_deq_bits_bits[31:26]};
	wire _vxissq_fp_int_io_enq_valid_T = issq_stall_0 | issq_stall_1;
	wire _older_seq_rintents_T_74 = _vss_io_seq_hazard_bits_vat < io_vat_tail;
	wire _older_seq_rintents_T_17 = _vls_io_vat < io_vat_tail;
	wire _older_seq_rintents_T_81 = _vps_io_seq_hazard_bits_vat < io_vat_tail;
	wire _older_seq_rintents_T_14 = _vxsfp_int_io_seq_hazard_bits_vat < _vls_io_vat;
	wire _older_seq_rintents_T_59 = _vxsfp_int_io_seq_hazard_bits_vat < io_vat_tail;
	wire [63:0] _older_same_pipe_writes_T_2 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_0_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_6 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_1_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_10 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_2_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_14 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_3_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_18 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_4_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_22 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_5_bits_eg;
	wire [63:0] _older_same_pipe_writes_T_26 = 64'h0000000000000001 << _vxufp_int_io_pipe_hazards_6_bits_eg;
	wire [63:0] _older_iter_writes_T_12 = 64'h0000000000000001 << _vxufp_int_io_iter_hazards_0_bits_eg;
	wire [63:0] _older_iter_writes_T_14 = 64'h0000000000000001 << _vxufp_int_io_iter_hazards_1_bits_eg;
	wire accepts_0 = ((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & ~_vdq_io_deq_bits_bits[5];
	assign issq_stall_0 = ~_vlissq_io_enq_ready & accepts_0;
	wire chosen_seq = _vlissq_io_deq_bits_seq & _vls_io_dis_ready;
	wire _older_seq_rintents_T_67 = _vls_io_seq_hazard_bits_vat < io_vat_tail;
	wire _older_seq_rintents_T_39 = _vss_io_vat < io_vat_tail;
	wire accepts_0_1 = ((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & _vdq_io_deq_bits_bits[5];
	assign issq_stall_1 = ~_vsissq_io_enq_ready & accepts_0_1;
	wire chosen_seq_1 = _vsissq_io_deq_bits_seq & _vss_io_dis_ready;
	wire _older_seq_rintents_T_61 = _vps_io_vat < io_vat_tail;
	wire [6:0] accepts_decode_invInputs = ~{_vdq_io_deq_bits_bits[14:12], _vdq_io_deq_bits_bits[31:28]};
	wire accepts_0_2 = ((((((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & ~_vdq_io_deq_bits_bits[25]) & |_vdq_io_deq_bits_mop) | (((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & _vdq_io_deq_bits_mop[0])) | (~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & |{&{_vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs[2], accepts_decode_invInputs[3], accepts_decode_invInputs[4], accepts_decode_invInputs[6]}, &{_vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs[2], accepts_decode_invInputs[3]}})) | (~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & |{&{accepts_decode_invInputs[0], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs[4], accepts_decode_invInputs[5]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs[1], accepts_decode_invInputs[2], accepts_decode_invInputs[3], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs[5]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs[0], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12]}, &{accepts_decode_invInputs[1], accepts_decode_invInputs[2], accepts_decode_invInputs[3], accepts_decode_invInputs[4], _vdq_io_deq_bits_bits[13]}});
	assign issq_stall_2 = ~_vpissq_io_enq_ready & accepts_0_2;
	wire vpissq_io_deq_ready = _vpissq_io_deq_bits_seq[0] & _vps_io_dis_ready;
	wire _older_seq_rintents_T_66 = _vls_io_seq_hazard_bits_vat < _vxsfp_int_io_vat;
	wire _older_seq_rintents_T_83 = _vxsfp_int_io_vat < io_vat_tail;
	wire [20:0] accepts_decode_invInputs_1 = ~{_vdq_io_deq_bits_bits[19:15], _vdq_io_deq_bits_bits[24:20], _vdq_io_deq_bits_bits[14:12], _vdq_io_deq_bits_bits[31:26], _vdq_io_deq_bits_vconfig_vtype_vsew[1:0]};
	wire [91:0] _accepts_decode_orMatrixOutputs_T_6 = {&{accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[16], accepts_decode_invInputs_1[20]}, &{accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[20]}, &{accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[1], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[19]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[1], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[20]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[19]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[8]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[16], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[16], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[16], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{accepts_decode_invInputs_1[0], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[1], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8]}, &{accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[0], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[1], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{_vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[26], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[0], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{accepts_decode_invInputs_1[1], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[13]}, &{_vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{accepts_decode_invInputs_1[0], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13], accepts_decode_invInputs_1[10]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], accepts_decode_invInputs_1[6], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], _vdq_io_deq_bits_bits[14], accepts_decode_invInputs_1[11], accepts_decode_invInputs_1[12], accepts_decode_invInputs_1[13], accepts_decode_invInputs_1[14], accepts_decode_invInputs_1[15]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14], accepts_decode_invInputs_1[11], accepts_decode_invInputs_1[12], accepts_decode_invInputs_1[13], accepts_decode_invInputs_1[14], accepts_decode_invInputs_1[15]}, &{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], accepts_decode_invInputs_1[3], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], accepts_decode_invInputs_1[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], accepts_decode_invInputs_1[5], accepts_decode_invInputs_1[6], _vdq_io_deq_bits_bits[31], accepts_decode_invInputs_1[9], _vdq_io_deq_bits_bits[14]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], _vdq_io_deq_bits_bits[15], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], _vdq_io_deq_bits_bits[16], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[0], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[17], _vdq_io_deq_bits_bits[17], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{_vdq_io_deq_bits_vconfig_vtype_vsew[1], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[17], _vdq_io_deq_bits_bits[17], accepts_decode_invInputs_1[19], accepts_decode_invInputs_1[20]}, &{accepts_decode_invInputs_1[0], accepts_decode_invInputs_1[2], _vdq_io_deq_bits_bits[27], accepts_decode_invInputs_1[4], accepts_decode_invInputs_1[5], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[9], accepts_decode_invInputs_1[10], _vdq_io_deq_bits_bits[18], accepts_decode_invInputs_1[20]}, &{accepts_decode_invInputs_1[2], accepts_decode_invInputs_1[3], _vdq_io_deq_bits_bits[30], accepts_decode_invInputs_1[7], accepts_decode_invInputs_1[8], accepts_decode_invInputs_1[10], accepts_decode_invInputs_1[17], accepts_decode_invInputs_1[18], accepts_decode_invInputs_1[19], _vdq_io_deq_bits_bits[19]}};
	wire accepts_0_3 = ~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & |_accepts_decode_orMatrixOutputs_T_6;
	assign issq_stall_3 = ~_vxissq_fp_int_io_enq_ready & accepts_0_3;
	wire chosen_seq_3 = _vxissq_fp_int_io_deq_bits_seq & _vxsfp_int_io_dis_ready;
	wire [127:0] rvs1_data = (_vxsfp_int_io_iss_bits_use_scalar_rvs1 ? (((_vxsfp_int_io_iss_bits_rvs1_eew == 2'h0 ? {2 {{2 {{2 {{2 {_vxsfp_int_io_iss_bits_scalar[7:0]}}}}}}}} : 128'h00000000000000000000000000000000) | (_vxsfp_int_io_iss_bits_rvs1_eew == 2'h1 ? {2 {{2 {{2 {_vxsfp_int_io_iss_bits_scalar[15:0]}}}}}} : 128'h00000000000000000000000000000000)) | (_vxsfp_int_io_iss_bits_rvs1_eew == 2'h2 ? {2 {{2 {_vxsfp_int_io_iss_bits_scalar[31:0]}}}} : 128'h00000000000000000000000000000000)) | (&_vxsfp_int_io_iss_bits_rvs1_eew ? {2 {_vxsfp_int_io_iss_bits_scalar}} : 128'h00000000000000000000000000000000) : 128'h00000000000000000000000000000000) | (_vxsfp_int_io_iss_bits_use_scalar_rvs1 ? 128'h00000000000000000000000000000000 : _vrf_io_vxs_0_rvs1_resp);
	wire [127:0] rvs2_data = (_vxsfp_int_io_iss_bits_use_slide_rvs2 ? _vxsfp_int_io_iss_bits_slide_data : 128'h00000000000000000000000000000000) | (_vxsfp_int_io_iss_bits_use_zero_rvs2 | _vxsfp_int_io_iss_bits_use_slide_rvs2 ? 128'h00000000000000000000000000000000 : _vrf_io_vxs_0_rvs2_resp);
	wire [127:0] _GEN = {rvs1_data[127:120], rvs1_data[119:112], rvs1_data[111:104], rvs1_data[103:96], rvs1_data[95:88], rvs1_data[87:80], rvs1_data[79:72], rvs1_data[71:64], rvs1_data[63:56], rvs1_data[55:48], rvs1_data[47:40], rvs1_data[39:32], rvs1_data[31:24], rvs1_data[23:16], rvs1_data[15:8], rvs1_data[7:0]};
	wire [127:0] _GEN_0 = {rvs1_data[127:112], rvs1_data[111:96], rvs1_data[95:80], rvs1_data[79:64], rvs1_data[63:48], rvs1_data[47:32], rvs1_data[31:16], rvs1_data[15:0]};
	wire [127:0] _GEN_1 = {rvs1_data[127:96], rvs1_data[95:64], rvs1_data[63:32], rvs1_data[31:0]};
	wire [127:0] _GEN_2 = {rvs2_data[127:120], rvs2_data[119:112], rvs2_data[111:104], rvs2_data[103:96], rvs2_data[95:88], rvs2_data[87:80], rvs2_data[79:72], rvs2_data[71:64], rvs2_data[63:56], rvs2_data[55:48], rvs2_data[47:40], rvs2_data[39:32], rvs2_data[31:24], rvs2_data[23:16], rvs2_data[15:8], rvs2_data[7:0]};
	wire [127:0] _GEN_3 = {rvs2_data[127:112], rvs2_data[111:96], rvs2_data[95:80], rvs2_data[79:64], rvs2_data[63:48], rvs2_data[47:32], rvs2_data[31:16], rvs2_data[15:0]};
	wire [127:0] _GEN_4 = {rvs2_data[127:96], rvs2_data[95:64], rvs2_data[63:32], rvs2_data[31:0]};
	wire [127:0] _GEN_5 = {_vrf_io_vxs_0_rvd_resp[127:120], _vrf_io_vxs_0_rvd_resp[119:112], _vrf_io_vxs_0_rvd_resp[111:104], _vrf_io_vxs_0_rvd_resp[103:96], _vrf_io_vxs_0_rvd_resp[95:88], _vrf_io_vxs_0_rvd_resp[87:80], _vrf_io_vxs_0_rvd_resp[79:72], _vrf_io_vxs_0_rvd_resp[71:64], _vrf_io_vxs_0_rvd_resp[63:56], _vrf_io_vxs_0_rvd_resp[55:48], _vrf_io_vxs_0_rvd_resp[47:40], _vrf_io_vxs_0_rvd_resp[39:32], _vrf_io_vxs_0_rvd_resp[31:24], _vrf_io_vxs_0_rvd_resp[23:16], _vrf_io_vxs_0_rvd_resp[15:8], _vrf_io_vxs_0_rvd_resp[7:0]};
	wire [127:0] _GEN_6 = {_vrf_io_vxs_0_rvd_resp[127:112], _vrf_io_vxs_0_rvd_resp[111:96], _vrf_io_vxs_0_rvd_resp[95:80], _vrf_io_vxs_0_rvd_resp[79:64], _vrf_io_vxs_0_rvd_resp[63:48], _vrf_io_vxs_0_rvd_resp[47:32], _vrf_io_vxs_0_rvd_resp[31:16], _vrf_io_vxs_0_rvd_resp[15:0]};
	wire [127:0] _GEN_7 = {_vrf_io_vxs_0_rvd_resp[127:96], _vrf_io_vxs_0_rvd_resp[95:64], _vrf_io_vxs_0_rvd_resp[63:32], _vrf_io_vxs_0_rvd_resp[31:0]};
	wire [255:0] _GEN_8 = {(_vxsfp_int_io_iss_bits_eidx[0] ? rvs1_data[127:64] : rvs1_data[63:0]), 32'h00000000, _GEN_1[_vxsfp_int_io_iss_bits_eidx[1:0] * 32+:32], 48'h000000000000, _GEN_0[_vxsfp_int_io_iss_bits_eidx[2:0] * 16+:16], 56'h00000000000000, _GEN[_vxsfp_int_io_iss_bits_eidx[3:0] * 8+:8]};
	wire [63:0] _GEN_9 = _GEN_8[_vxsfp_int_io_iss_bits_rvs1_eew * 64+:64];
	wire [255:0] _GEN_10 = {(_vxsfp_int_io_iss_bits_eidx[0] ? rvs2_data[127:64] : rvs2_data[63:0]), 32'h00000000, _GEN_4[_vxsfp_int_io_iss_bits_eidx[1:0] * 32+:32], 48'h000000000000, _GEN_3[_vxsfp_int_io_iss_bits_eidx[2:0] * 16+:16], 56'h00000000000000, _GEN_2[_vxsfp_int_io_iss_bits_eidx[3:0] * 8+:8]};
	wire [63:0] _GEN_11 = _GEN_10[_vxsfp_int_io_iss_bits_rvs2_eew * 64+:64];
	wire [255:0] _GEN_12 = {(_vxsfp_int_io_iss_bits_eidx[0] ? _vrf_io_vxs_0_rvd_resp[127:64] : _vrf_io_vxs_0_rvd_resp[63:0]), 32'h00000000, _GEN_7[_vxsfp_int_io_iss_bits_eidx[1:0] * 32+:32], 48'h000000000000, _GEN_6[_vxsfp_int_io_iss_bits_eidx[2:0] * 16+:16], 56'h00000000000000, _GEN_5[_vxsfp_int_io_iss_bits_eidx[3:0] * 8+:8]};
	wire [127:0] _vm_resp_T = _vrf_io_vxs_0_rvm_resp >> (_vxsfp_int_io_iss_bits_eidx[6:0] & ~(7'h0f >> _vxsfp_int_io_iss_bits_vd_eew));
	wire [63:0] _GEN_13 = {{8 {_vm_resp_T[1]}}, {8 {_vm_resp_T[0]}}, {4 {_vm_resp_T[3]}}, {4 {_vm_resp_T[2]}}, {4 {_vm_resp_T[1]}}, {4 {_vm_resp_T[0]}}, {2 {_vm_resp_T[7]}}, {2 {_vm_resp_T[6]}}, {2 {_vm_resp_T[5]}}, {2 {_vm_resp_T[4]}}, {2 {_vm_resp_T[3]}}, {2 {_vm_resp_T[2]}}, {2 {_vm_resp_T[1]}}, {2 {_vm_resp_T[0]}}, _vm_resp_T[15:0]};
	wire [15:0] _vxufp_int_io_iss_bits_wmask_T = _vxsfp_int_io_iss_bits_eidx_mask & (_vxsfp_int_io_iss_bits_use_wmask ? _GEN_13[_vxsfp_int_io_iss_bits_vd_eew * 16+:16] : 16'hffff);
	wire [255:0] _GEN_14 = {56'h00000000000000, _vps_io_acc_data_bits[15:8], 48'h000000000000, _vps_io_acc_data_bits[31:16], 32'h00000000, _vps_io_acc_data_bits[63:32], _vps_io_acc_data_bits[127:64]};
	wire [127:0] _vxufp_int_io_iss_bits_rvs1_data_T = (_vxsfp_int_io_iss_bits_acc_copy ? _vps_io_acc_init : {64'h0000000000000000, _GEN_14[_vxsfp_int_io_iss_bits_acc_fold_id[1:0] * 64+:64]});
	wire _GEN_15 = _vxsfp_int_io_iss_bits_acc & _vxsfp_int_io_iss_bits_acc_fold;
	wire [127:0] _mask_bit_T_1 = _vrf_io_vxs_0_rvm_resp >> _vxsfp_int_io_iss_bits_eidx[6:0];
	wire io_vmu_lresp_ready_0 = _vls_io_iss_valid & _vrf_io_load_write_ready;
	wire vls_io_iss_ready = io_vmu_lresp_valid & _vrf_io_load_write_ready;
	wire [127:0] _load_wmask_vm_resp_T = _vrf_io_vls_rvm_resp >> (_vls_io_iss_bits_eidx[6:0] & ~(7'h0f >> _vls_io_iss_bits_elem_size));
	wire [15:0] _GEN_16 = (_vls_io_iss_bits_use_rmask ? (((_vls_io_iss_bits_elem_size == 2'h0 ? _load_wmask_vm_resp_T[15:0] : 16'h0000) | (_vls_io_iss_bits_elem_size == 2'h1 ? {{2 {_load_wmask_vm_resp_T[7]}}, {2 {_load_wmask_vm_resp_T[6]}}, {2 {_load_wmask_vm_resp_T[5]}}, {2 {_load_wmask_vm_resp_T[4]}}, {2 {_load_wmask_vm_resp_T[3]}}, {2 {_load_wmask_vm_resp_T[2]}}, {2 {_load_wmask_vm_resp_T[1]}}, {2 {_load_wmask_vm_resp_T[0]}}} : 16'h0000)) | (_vls_io_iss_bits_elem_size == 2'h2 ? {{4 {_load_wmask_vm_resp_T[3]}}, {4 {_load_wmask_vm_resp_T[2]}}, {4 {_load_wmask_vm_resp_T[1]}}, {4 {_load_wmask_vm_resp_T[0]}}} : 16'h0000)) | (&_vls_io_iss_bits_elem_size ? {{8 {_load_wmask_vm_resp_T[1]}}, {8 {_load_wmask_vm_resp_T[0]}}} : 16'h0000) : 16'hffff) & _vls_io_iss_bits_eidx_wmask;
	wire [9:0] index_access_eg = {4'h0, io_index_access_vrs, 1'h0} + {1'h0, io_index_access_eidx >> (3'h4 - {1'h0, io_index_access_eew})};
	wire [1023:0] index_access_eg_oh = 1024'h1 << index_access_eg;
	wire [11:0] _io_index_access_idx_T = {3'h0, io_index_access_eidx} << io_index_access_eew;
	wire [127:0] _io_index_access_idx_T_3 = _vrf_io_frontend_rindex_resp >> {121'h0000000000000000000000000000000, _io_index_access_idx_T[3:0], 3'h0};
	wire [7:0] _io_index_access_idx_T_15 = {4'h0, {2'h0, {1'h0, io_index_access_eew == 2'h0} | {2 {io_index_access_eew == 2'h1}}} | {4 {io_index_access_eew == 2'h2}}} | {8 {&io_index_access_eew}};
	wire [127:0] _io_mask_access_mask_T_1 = _vrf_io_frontend_rmask_resp >> io_mask_access_eidx[6:0];
	wire [10:0] _vmu_index_q_io_push_bits_head_T = {3'h0, _vps_io_iss_bits_eidx} << _vps_io_iss_bits_rvs2_eew;
	wire [11:0] _vmu_index_q_io_push_bits_tail_T = {3'h0, _vps_io_iss_bits_vl} << _vps_io_iss_bits_rvs2_eew;
	wire [3:0] _vmu_index_q_io_push_bits_tail_T_1 = (_vps_io_iss_bits_tail ? _vmu_index_q_io_push_bits_tail_T[3:0] : 4'h0);
	wire [127:0] _GEN_17 = _vrf_io_vps_rvm_resp >> _vps_io_iss_bits_eidx[6:0];
	wire [15:0] _GEN_18 = (_vps_io_iss_bits_renvm ? _GEN_17[15:0] : 16'hffff);
	wire [4:0] _vmu_mask_q_io_push_bits_tail_T_4 = ((_vmu_index_q_io_push_bits_tail_T_1 == 4'h0 ? 5'h10 : {1'h0, _vmu_index_q_io_push_bits_tail_T_1}) - {1'h0, _vmu_index_q_io_push_bits_head_T[3:0]}) >> _vps_io_iss_bits_rvs2_eew;
	wire vps_io_iss_ready = (_vps_io_iss_bits_vmu ? _vmu_index_q_io_push_ready & _vmu_mask_q_io_push_ready : _vgu_io_vps_ready);
	wire _vmu_mask_q_io_push_valid_T = _vps_io_iss_valid & _vps_io_iss_bits_vmu;
	wire [127:0] _io_vmu_sdata_bits_stmask_vm_resp_T = _vrf_io_vss_rvm_resp >> (_vss_io_iss_bits_eidx[6:0] & ~(7'h0f >> _vss_io_iss_bits_elem_size));
	wire _GEN_19 = (_vxsfp_int_io_vat == _vps_io_vat) & _vxsfp_int_io_busy;
	wire io_vat_release_2_valid_0 = (_vxufp_int_io_iss_ready & _vxsfp_int_io_iss_valid) & _vxsfp_int_io_iss_bits_tail;
	assign vm_busy = ((((((((((((((_vls_io_seq_hazard_valid & |_vls_io_seq_hazard_bits_wintent[1:0]) | (_vxsfp_int_io_seq_hazard_valid & |_vxsfp_int_io_seq_hazard_bits_wintent[1:0])) | (_vxufp_int_io_pipe_hazards_0_valid & (_vxufp_int_io_pipe_hazards_0_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_1_valid & (_vxufp_int_io_pipe_hazards_1_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_2_valid & (_vxufp_int_io_pipe_hazards_2_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_3_valid & (_vxufp_int_io_pipe_hazards_3_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_4_valid & (_vxufp_int_io_pipe_hazards_4_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_5_valid & (_vxufp_int_io_pipe_hazards_5_bits_eg < 6'h02))) | (_vxufp_int_io_pipe_hazards_6_valid & (_vxufp_int_io_pipe_hazards_6_bits_eg < 6'h02))) | (_vxufp_int_io_iter_hazards_0_valid & (_vxufp_int_io_iter_hazards_0_bits_eg < 6'h02))) | (_vxufp_int_io_iter_hazards_1_valid & (_vxufp_int_io_iter_hazards_1_bits_eg < 6'h02))) | ((_vdq_io_peek_0_valid & (_vdq_io_peek_0_bits_bits[11:7] == 5'h00)) & (_vdq_io_peek_0_bits_bits[6:0] != 7'h27))) | ((_vdq_io_peek_1_valid & (_vdq_io_peek_1_bits_bits[11:7] == 5'h00)) & (_vdq_io_peek_1_bits_bits[6:0] != 7'h27))) | ((_vdq_io_peek_2_valid & (_vdq_io_peek_2_bits_bits[11:7] == 5'h00)) & (_vdq_io_peek_2_bits_bits[6:0] != 7'h27))) | ((_vdq_io_peek_3_valid & (_vdq_io_peek_3_bits_bits[11:7] == 5'h00)) & (_vdq_io_peek_3_bits_bits[6:0] != 7'h27));
	DCEQueue vdq(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_dis_ready),
		.io_enq_valid(io_dis_valid),
		.io_enq_bits_bits(io_dis_bits_bits),
		.io_enq_bits_vconfig_vl(io_dis_bits_vconfig_vl),
		.io_enq_bits_vconfig_vtype_vsew(io_dis_bits_vconfig_vtype_vsew),
		.io_enq_bits_vconfig_vtype_vlmul_sign(io_dis_bits_vconfig_vtype_vlmul_sign),
		.io_enq_bits_vconfig_vtype_vlmul_mag(io_dis_bits_vconfig_vtype_vlmul_mag),
		.io_enq_bits_vstart(io_dis_bits_vstart),
		.io_enq_bits_segstart(io_dis_bits_segstart),
		.io_enq_bits_segend(io_dis_bits_segend),
		.io_enq_bits_rs1_data(io_dis_bits_rs1_data),
		.io_enq_bits_vat(io_dis_bits_vat),
		.io_enq_bits_rm(io_dis_bits_rm),
		.io_enq_bits_emul(io_dis_bits_emul),
		.io_enq_bits_debug_id(io_dis_bits_debug_id),
		.io_enq_bits_mop(io_dis_bits_mop),
		.io_deq_ready(~((_vxissq_fp_int_io_enq_valid_T | issq_stall_2) | issq_stall_3)),
		.io_deq_valid(_vdq_io_deq_valid),
		.io_deq_bits_bits(_vdq_io_deq_bits_bits),
		.io_deq_bits_vconfig_vl(_vdq_io_deq_bits_vconfig_vl),
		.io_deq_bits_vconfig_vtype_vsew(_vdq_io_deq_bits_vconfig_vtype_vsew),
		.io_deq_bits_vconfig_vtype_vlmul_sign(_vdq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_deq_bits_vconfig_vtype_vlmul_mag(_vdq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_deq_bits_vstart(_vdq_io_deq_bits_vstart),
		.io_deq_bits_segstart(_vdq_io_deq_bits_segstart),
		.io_deq_bits_segend(_vdq_io_deq_bits_segend),
		.io_deq_bits_rs1_data(_vdq_io_deq_bits_rs1_data),
		.io_deq_bits_vat(_vdq_io_deq_bits_vat),
		.io_deq_bits_rm(_vdq_io_deq_bits_rm),
		.io_deq_bits_emul(_vdq_io_deq_bits_emul),
		.io_deq_bits_debug_id(_vdq_io_deq_bits_debug_id),
		.io_deq_bits_mop(_vdq_io_deq_bits_mop),
		.io_peek_0_valid(_vdq_io_peek_0_valid),
		.io_peek_0_bits_bits(_vdq_io_peek_0_bits_bits),
		.io_peek_1_valid(_vdq_io_peek_1_valid),
		.io_peek_1_bits_bits(_vdq_io_peek_1_bits_bits),
		.io_peek_2_valid(_vdq_io_peek_2_valid),
		.io_peek_2_bits_bits(_vdq_io_peek_2_bits_bits),
		.io_peek_3_valid(_vdq_io_peek_3_valid),
		.io_peek_3_bits_bits(_vdq_io_peek_3_bits_bits)
	);
	IssueQueue vlissq(
		.io_enq_ready(_vlissq_io_enq_ready),
		.io_enq_valid((_vdq_io_deq_valid & ~((_vxissq_fp_int_io_enq_valid_T | issq_stall_2) | issq_stall_3)) & accepts_0),
		.io_enq_bits_bits(_vdq_io_deq_bits_bits),
		.io_enq_bits_vconfig_vl(_vdq_io_deq_bits_vconfig_vl),
		.io_enq_bits_vconfig_vtype_vsew(_vdq_io_deq_bits_vconfig_vtype_vsew),
		.io_enq_bits_vconfig_vtype_vlmul_sign(_vdq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_enq_bits_vconfig_vtype_vlmul_mag(_vdq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_enq_bits_vstart(_vdq_io_deq_bits_vstart),
		.io_enq_bits_segstart(_vdq_io_deq_bits_segstart),
		.io_enq_bits_segend(_vdq_io_deq_bits_segend),
		.io_enq_bits_rs1_data(_vdq_io_deq_bits_rs1_data),
		.io_enq_bits_vat(_vdq_io_deq_bits_vat),
		.io_enq_bits_rm(_vdq_io_deq_bits_rm),
		.io_enq_bits_emul(_vdq_io_deq_bits_emul),
		.io_enq_bits_debug_id(_vdq_io_deq_bits_debug_id),
		.io_enq_bits_mop(_vdq_io_deq_bits_mop),
		.io_enq_bits_reduction(1'h0),
		.io_enq_bits_scalar_to_vd0(1'h0),
		.io_enq_bits_wide_vd(1'h0),
		.io_enq_bits_wide_vs2(1'h0),
		.io_enq_bits_writes_mask(1'h0),
		.io_enq_bits_reads_vs1_mask(1'h0),
		.io_enq_bits_reads_vs2_mask(1'h0),
		.io_enq_bits_renv1(1'h0),
		.io_enq_bits_renv2(1'h0),
		.io_enq_bits_renvd(1'h0),
		.io_enq_bits_renvm(~_vdq_io_deq_bits_bits[25]),
		.io_enq_bits_wvd(1'h1),
		.io_enq_bits_seq(accepts_0),
		.io_deq_ready(chosen_seq),
		.io_deq_valid(_vlissq_io_deq_valid),
		.io_deq_bits_bits(_vlissq_io_deq_bits_bits),
		.io_deq_bits_vconfig_vl(_vlissq_io_deq_bits_vconfig_vl),
		.io_deq_bits_vconfig_vtype_vsew(_vlissq_io_deq_bits_vconfig_vtype_vsew),
		.io_deq_bits_vconfig_vtype_vlmul_sign(),
		.io_deq_bits_vconfig_vtype_vlmul_mag(),
		.io_deq_bits_vstart(_vlissq_io_deq_bits_vstart),
		.io_deq_bits_segstart(_vlissq_io_deq_bits_segstart),
		.io_deq_bits_segend(_vlissq_io_deq_bits_segend),
		.io_deq_bits_rs1_data(),
		.io_deq_bits_vat(_vlissq_io_deq_bits_vat),
		.io_deq_bits_rm(),
		.io_deq_bits_emul(_vlissq_io_deq_bits_emul),
		.io_deq_bits_debug_id(_vlissq_io_deq_bits_debug_id),
		.io_deq_bits_mop(_vlissq_io_deq_bits_mop),
		.io_deq_bits_reduction(),
		.io_deq_bits_scalar_to_vd0(),
		.io_deq_bits_wide_vd(),
		.io_deq_bits_wide_vs2(),
		.io_deq_bits_writes_mask(),
		.io_deq_bits_reads_vs1_mask(),
		.io_deq_bits_reads_vs2_mask(),
		.io_deq_bits_renv1(),
		.io_deq_bits_renv2(),
		.io_deq_bits_renvd(),
		.io_deq_bits_renvm(),
		.io_deq_bits_wvd(),
		.io_deq_bits_seq(_vlissq_io_deq_bits_seq)
	);
	IssueQueue vsissq(
		.io_enq_ready(_vsissq_io_enq_ready),
		.io_enq_valid((_vdq_io_deq_valid & ~((_vxissq_fp_int_io_enq_valid_T | issq_stall_2) | issq_stall_3)) & accepts_0_1),
		.io_enq_bits_bits(_vdq_io_deq_bits_bits),
		.io_enq_bits_vconfig_vl(_vdq_io_deq_bits_vconfig_vl),
		.io_enq_bits_vconfig_vtype_vsew(_vdq_io_deq_bits_vconfig_vtype_vsew),
		.io_enq_bits_vconfig_vtype_vlmul_sign(_vdq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_enq_bits_vconfig_vtype_vlmul_mag(_vdq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_enq_bits_vstart(_vdq_io_deq_bits_vstart),
		.io_enq_bits_segstart(_vdq_io_deq_bits_segstart),
		.io_enq_bits_segend(_vdq_io_deq_bits_segend),
		.io_enq_bits_rs1_data(_vdq_io_deq_bits_rs1_data),
		.io_enq_bits_vat(_vdq_io_deq_bits_vat),
		.io_enq_bits_rm(_vdq_io_deq_bits_rm),
		.io_enq_bits_emul(_vdq_io_deq_bits_emul),
		.io_enq_bits_debug_id(_vdq_io_deq_bits_debug_id),
		.io_enq_bits_mop(_vdq_io_deq_bits_mop),
		.io_enq_bits_reduction(1'h0),
		.io_enq_bits_scalar_to_vd0(1'h0),
		.io_enq_bits_wide_vd(1'h0),
		.io_enq_bits_wide_vs2(1'h0),
		.io_enq_bits_writes_mask(1'h0),
		.io_enq_bits_reads_vs1_mask(1'h0),
		.io_enq_bits_reads_vs2_mask(1'h0),
		.io_enq_bits_renv1(1'h0),
		.io_enq_bits_renv2(1'h0),
		.io_enq_bits_renvd(1'h1),
		.io_enq_bits_renvm(~_vdq_io_deq_bits_bits[25] & (_vdq_io_deq_bits_mop == 2'h0)),
		.io_enq_bits_wvd(1'h0),
		.io_enq_bits_seq(accepts_0_1),
		.io_deq_ready(chosen_seq_1),
		.io_deq_valid(_vsissq_io_deq_valid),
		.io_deq_bits_bits(_vsissq_io_deq_bits_bits),
		.io_deq_bits_vconfig_vl(_vsissq_io_deq_bits_vconfig_vl),
		.io_deq_bits_vconfig_vtype_vsew(_vsissq_io_deq_bits_vconfig_vtype_vsew),
		.io_deq_bits_vconfig_vtype_vlmul_sign(),
		.io_deq_bits_vconfig_vtype_vlmul_mag(),
		.io_deq_bits_vstart(_vsissq_io_deq_bits_vstart),
		.io_deq_bits_segstart(),
		.io_deq_bits_segend(),
		.io_deq_bits_rs1_data(),
		.io_deq_bits_vat(_vsissq_io_deq_bits_vat),
		.io_deq_bits_rm(),
		.io_deq_bits_emul(_vsissq_io_deq_bits_emul),
		.io_deq_bits_debug_id(_vsissq_io_deq_bits_debug_id),
		.io_deq_bits_mop(_vsissq_io_deq_bits_mop),
		.io_deq_bits_reduction(),
		.io_deq_bits_scalar_to_vd0(),
		.io_deq_bits_wide_vd(),
		.io_deq_bits_wide_vs2(),
		.io_deq_bits_writes_mask(),
		.io_deq_bits_reads_vs1_mask(),
		.io_deq_bits_reads_vs2_mask(),
		.io_deq_bits_renv1(),
		.io_deq_bits_renv2(),
		.io_deq_bits_renvd(),
		.io_deq_bits_renvm(),
		.io_deq_bits_wvd(),
		.io_deq_bits_seq(_vsissq_io_deq_bits_seq)
	);
	IssueQueue_2 vpissq(
		.io_enq_ready(_vpissq_io_enq_ready),
		.io_enq_valid((_vdq_io_deq_valid & ~((_vxissq_fp_int_io_enq_valid_T | issq_stall_2) | issq_stall_3)) & accepts_0_2),
		.io_enq_bits_bits(_vdq_io_deq_bits_bits),
		.io_enq_bits_vconfig_vl(_vdq_io_deq_bits_vconfig_vl),
		.io_enq_bits_vconfig_vtype_vsew(_vdq_io_deq_bits_vconfig_vtype_vsew),
		.io_enq_bits_vconfig_vtype_vlmul_sign(_vdq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_enq_bits_vconfig_vtype_vlmul_mag(_vdq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_enq_bits_vstart(_vdq_io_deq_bits_vstart),
		.io_enq_bits_rs1_data(_vdq_io_deq_bits_rs1_data),
		.io_enq_bits_vat(_vdq_io_deq_bits_vat),
		.io_enq_bits_emul(_vdq_io_deq_bits_emul),
		.io_enq_bits_wide_vd(|_dis_ctrl_decode_orMatrixOutputs_T_26 & ~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27))),
		.io_enq_bits_rs1_is_rs2(~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & ((((~(|_vdq_io_deq_bits_bits[14:12]) | (_vdq_io_deq_bits_bits[14:12] == 3'h3)) | (_vdq_io_deq_bits_bits[14:12] == 3'h4) ? _vpissq_io_enq_bits_rs1_is_rs2_WIRE : 7'h40) == 7'h0c) | (~(|_vdq_io_deq_bits_bits[14:12]) & (((~(|_vdq_io_deq_bits_bits[14:12]) | (_vdq_io_deq_bits_bits[14:12] == 3'h3)) | (_vdq_io_deq_bits_bits[14:12] == 3'h4) ? _vpissq_io_enq_bits_rs1_is_rs2_WIRE : 7'h40) == 7'h0e)))),
		.io_enq_bits_renv2(_vdq_io_deq_bits_mop[0] | (~((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27)) & ~(|_dis_ctrl_decode_orMatrixOutputs_T_28))),
		.io_enq_bits_renvm((~_vdq_io_deq_bits_bits[25] & |_vdq_io_deq_bits_mop) & ((_vdq_io_deq_bits_bits[6:0] == 7'h07) | (_vdq_io_deq_bits_bits[6:0] == 7'h27))),
		.io_enq_bits_seq({1'h0, accepts_0_2}),
		.io_deq_ready(vpissq_io_deq_ready),
		.io_deq_valid(_vpissq_io_deq_valid),
		.io_deq_bits_bits(_vpissq_io_deq_bits_bits),
		.io_deq_bits_vconfig_vl(_vpissq_io_deq_bits_vconfig_vl),
		.io_deq_bits_vconfig_vtype_vsew(_vpissq_io_deq_bits_vconfig_vtype_vsew),
		.io_deq_bits_vconfig_vtype_vlmul_sign(_vpissq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_deq_bits_vconfig_vtype_vlmul_mag(_vpissq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_deq_bits_vstart(_vpissq_io_deq_bits_vstart),
		.io_deq_bits_rs1_data(_vpissq_io_deq_bits_rs1_data),
		.io_deq_bits_vat(_vpissq_io_deq_bits_vat),
		.io_deq_bits_emul(_vpissq_io_deq_bits_emul),
		.io_deq_bits_wide_vd(_vpissq_io_deq_bits_wide_vd),
		.io_deq_bits_rs1_is_rs2(_vpissq_io_deq_bits_rs1_is_rs2),
		.io_deq_bits_renv2(_vpissq_io_deq_bits_renv2),
		.io_deq_bits_renvm(_vpissq_io_deq_bits_renvm),
		.io_deq_bits_seq(_vpissq_io_deq_bits_seq)
	);
	IssueQueue vxissq_fp_int(
		.io_enq_ready(_vxissq_fp_int_io_enq_ready),
		.io_enq_valid((_vdq_io_deq_valid & ~((_vxissq_fp_int_io_enq_valid_T | issq_stall_2) | issq_stall_3)) & accepts_0_3),
		.io_enq_bits_bits(_vdq_io_deq_bits_bits),
		.io_enq_bits_vconfig_vl(_vdq_io_deq_bits_vconfig_vl),
		.io_enq_bits_vconfig_vtype_vsew(_vdq_io_deq_bits_vconfig_vtype_vsew),
		.io_enq_bits_vconfig_vtype_vlmul_sign(_vdq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_enq_bits_vconfig_vtype_vlmul_mag(_vdq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_enq_bits_vstart(_vdq_io_deq_bits_vstart),
		.io_enq_bits_segstart(_vdq_io_deq_bits_segstart),
		.io_enq_bits_segend(_vdq_io_deq_bits_segend),
		.io_enq_bits_rs1_data(_vdq_io_deq_bits_rs1_data),
		.io_enq_bits_vat(_vdq_io_deq_bits_vat),
		.io_enq_bits_rm(_vdq_io_deq_bits_rm),
		.io_enq_bits_emul(_vdq_io_deq_bits_emul),
		.io_enq_bits_debug_id(_vdq_io_deq_bits_debug_id),
		.io_enq_bits_mop(_vdq_io_deq_bits_mop),
		.io_enq_bits_reduction(|_dis_ctrl_decode_orMatrixOutputs_T_28),
		.io_enq_bits_scalar_to_vd0(|{&{dis_ctrl_decode_invInputs[0], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[14]}, &{dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[5], _vdq_io_deq_bits_bits[13], _vdq_io_deq_bits_bits[14]}}),
		.io_enq_bits_wide_vd(|_dis_ctrl_decode_orMatrixOutputs_T_26),
		.io_enq_bits_wide_vs2(|{&_dis_ctrl_decode_andMatrixOutputs_T_47, &{dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[28], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31]}, &{_vdq_io_deq_bits_bits[28], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]}, &_dis_ctrl_decode_andMatrixOutputs_T_109, &{dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[19]}}),
		.io_enq_bits_writes_mask(|{&{_vdq_io_deq_bits_bits[26], dis_ctrl_decode_invInputs[1], dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5]}, &{_vdq_io_deq_bits_bits[26], dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6]}, &_dis_ctrl_decode_andMatrixOutputs_T_33, &_dis_ctrl_decode_andMatrixOutputs_T_82}),
		.io_enq_bits_reads_vs1_mask(|{&{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[5], dis_ctrl_decode_invInputs[6], _vdq_io_deq_bits_bits[13]}, &_dis_ctrl_decode_andMatrixOutputs_T_84}),
		.io_enq_bits_reads_vs2_mask(|{&_dis_ctrl_decode_andMatrixOutputs_T_81, &_dis_ctrl_decode_andMatrixOutputs_T_84, &_dis_ctrl_decode_andMatrixOutputs_T_133}),
		.io_enq_bits_renv1(|{&{dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[7], dis_ctrl_decode_invInputs[8]}, &{_vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[3], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[8]}, &{dis_ctrl_decode_invInputs[2], _vdq_io_deq_bits_bits[29], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[8]}, &{_vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[7], dis_ctrl_decode_invInputs[8]}, &{_vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[8]}, &{dis_ctrl_decode_invInputs[0], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31], dis_ctrl_decode_invInputs[8]}, &_dis_ctrl_decode_andMatrixOutputs_T_51, &{dis_ctrl_decode_invInputs[4], _vdq_io_deq_bits_bits[12], dis_ctrl_decode_invInputs[7], dis_ctrl_decode_invInputs[8]}, &_dis_ctrl_decode_andMatrixOutputs_T_73, &_dis_ctrl_decode_andMatrixOutputs_T_84} & ~(|_dis_ctrl_decode_orMatrixOutputs_T_28)),
		.io_enq_bits_renv2(|{&_dis_ctrl_decode_andMatrixOutputs_T, &_dis_ctrl_decode_andMatrixOutputs_T_1, &{_vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[2]}, &{_vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[3]}, &{_vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[6], dis_ctrl_decode_invInputs[8]}, &{dis_ctrl_decode_invInputs[1], _vdq_io_deq_bits_bits[28], dis_ctrl_decode_invInputs[14]}, &_dis_ctrl_decode_andMatrixOutputs_T_33, &_dis_ctrl_decode_andMatrixOutputs_T_47, &_dis_ctrl_decode_andMatrixOutputs_T_48, &_dis_ctrl_decode_andMatrixOutputs_T_61, &_dis_ctrl_decode_andMatrixOutputs_T_65, &_dis_ctrl_decode_andMatrixOutputs_T_79, &_dis_ctrl_decode_andMatrixOutputs_T_82, &_dis_ctrl_decode_andMatrixOutputs_T_97, &_dis_ctrl_decode_andMatrixOutputs_T_101, &_dis_ctrl_decode_andMatrixOutputs_T_109}),
		.io_enq_bits_renvd(|{&{_vdq_io_deq_bits_bits[28], _vdq_io_deq_bits_bits[29], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[31]}, &_dis_ctrl_decode_andMatrixOutputs_T_65, &_dis_ctrl_decode_andMatrixOutputs_T_97}),
		.io_enq_bits_renvm((~_vdq_io_deq_bits_bits[25] & |{&_dis_ctrl_decode_andMatrixOutputs_T, &_dis_ctrl_decode_andMatrixOutputs_T_1, _vdq_io_deq_bits_bits[27], &_dis_ctrl_decode_andMatrixOutputs_T_33, &_dis_ctrl_decode_andMatrixOutputs_T_48, &_dis_ctrl_decode_andMatrixOutputs_T_81, &_dis_ctrl_decode_andMatrixOutputs_T_101, &_dis_ctrl_decode_andMatrixOutputs_T_133}) | (|{&{_vdq_io_deq_bits_bits[26], _vdq_io_deq_bits_bits[27], _vdq_io_deq_bits_bits[28], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], dis_ctrl_decode_invInputs[7]}, &{_vdq_io_deq_bits_bits[27], dis_ctrl_decode_invInputs[3], _vdq_io_deq_bits_bits[30], _vdq_io_deq_bits_bits[12], _vdq_io_deq_bits_bits[13]}})),
		.io_enq_bits_wvd({&_dis_ctrl_decode_andMatrixOutputs_T_61, &_dis_ctrl_decode_andMatrixOutputs_T_79} == 2'h0),
		.io_enq_bits_seq(accepts_0_3),
		.io_deq_ready(chosen_seq_3),
		.io_deq_valid(_vxissq_fp_int_io_deq_valid),
		.io_deq_bits_bits(_vxissq_fp_int_io_deq_bits_bits),
		.io_deq_bits_vconfig_vl(_vxissq_fp_int_io_deq_bits_vconfig_vl),
		.io_deq_bits_vconfig_vtype_vsew(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vsew),
		.io_deq_bits_vconfig_vtype_vlmul_sign(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_deq_bits_vconfig_vtype_vlmul_mag(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_deq_bits_vstart(_vxissq_fp_int_io_deq_bits_vstart),
		.io_deq_bits_segstart(),
		.io_deq_bits_segend(),
		.io_deq_bits_rs1_data(_vxissq_fp_int_io_deq_bits_rs1_data),
		.io_deq_bits_vat(_vxissq_fp_int_io_deq_bits_vat),
		.io_deq_bits_rm(_vxissq_fp_int_io_deq_bits_rm),
		.io_deq_bits_emul(_vxissq_fp_int_io_deq_bits_emul),
		.io_deq_bits_debug_id(),
		.io_deq_bits_mop(),
		.io_deq_bits_reduction(_vxissq_fp_int_io_deq_bits_reduction),
		.io_deq_bits_scalar_to_vd0(_vxissq_fp_int_io_deq_bits_scalar_to_vd0),
		.io_deq_bits_wide_vd(_vxissq_fp_int_io_deq_bits_wide_vd),
		.io_deq_bits_wide_vs2(_vxissq_fp_int_io_deq_bits_wide_vs2),
		.io_deq_bits_writes_mask(_vxissq_fp_int_io_deq_bits_writes_mask),
		.io_deq_bits_reads_vs1_mask(_vxissq_fp_int_io_deq_bits_reads_vs1_mask),
		.io_deq_bits_reads_vs2_mask(_vxissq_fp_int_io_deq_bits_reads_vs2_mask),
		.io_deq_bits_renv1(_vxissq_fp_int_io_deq_bits_renv1),
		.io_deq_bits_renv2(_vxissq_fp_int_io_deq_bits_renv2),
		.io_deq_bits_renvd(_vxissq_fp_int_io_deq_bits_renvd),
		.io_deq_bits_renvm(_vxissq_fp_int_io_deq_bits_renvm),
		.io_deq_bits_wvd(_vxissq_fp_int_io_deq_bits_wvd),
		.io_deq_bits_seq(_vxissq_fp_int_io_deq_bits_seq)
	);
	ExecutionUnitfp_int vxufp_int(
		.clock(clock),
		.reset(reset),
		.io_iss_ready(_vxufp_int_io_iss_ready),
		.io_iss_valid(_vxsfp_int_io_iss_valid),
		.io_iss_bits_fu_sel(_vxsfp_int_io_iss_bits_fu_sel),
		.io_iss_bits_eidx(_vxsfp_int_io_iss_bits_eidx),
		.io_iss_bits_vl(_vxsfp_int_io_iss_bits_vl),
		.io_iss_bits_rvs1_eew((_vxsfp_int_io_iss_bits_acc ? _vxsfp_int_io_iss_bits_vd_eew : _vxsfp_int_io_iss_bits_rvs1_eew)),
		.io_iss_bits_rvs2_eew((_GEN_15 ? _vxsfp_int_io_iss_bits_vd_eew : _vxsfp_int_io_iss_bits_rvs2_eew)),
		.io_iss_bits_rvd_eew(_vxsfp_int_io_iss_bits_rvd_eew),
		.io_iss_bits_vd_eew(_vxsfp_int_io_iss_bits_vd_eew),
		.io_iss_bits_sew(_vxsfp_int_io_iss_bits_sew),
		.io_iss_bits_full_tail_mask(_vxsfp_int_io_iss_bits_full_tail_mask),
		.io_iss_bits_rm(_vxsfp_int_io_iss_bits_rm),
		.io_iss_bits_acc(_vxsfp_int_io_iss_bits_acc),
		.io_iss_bits_pipe_depth(_vxsfp_int_io_iss_bits_pipe_depth),
		.io_iss_bits_wvd_eg(_vxsfp_int_io_iss_bits_wvd_eg),
		.io_iss_bits_funct3(_vxsfp_int_io_iss_bits_funct3),
		.io_iss_bits_funct6(_vxsfp_int_io_iss_bits_funct6),
		.io_iss_bits_rs1(_vxsfp_int_io_iss_bits_rs1),
		.io_iss_bits_rs2(_vxsfp_int_io_iss_bits_rs2),
		.io_iss_bits_rd(_vxsfp_int_io_iss_bits_rd),
		.io_iss_bits_vm(_vxsfp_int_io_iss_bits_vm),
		.io_iss_bits_head(_vxsfp_int_io_iss_bits_head),
		.io_iss_bits_tail(_vxsfp_int_io_iss_bits_tail),
		.io_iss_bits_vat(_vxsfp_int_io_iss_bits_vat),
		.io_iss_bits_rmask((_vxsfp_int_io_iss_bits_vm ? 16'hffff : _vm_resp_T[15:0])),
		.io_iss_bits_wmask((_vxsfp_int_io_iss_bits_acc ? (_vxsfp_int_io_iss_bits_acc_fold ? (_vxsfp_int_io_iss_bits_tail ? {8'h00, {4'h0, {2'h0, {1'h0, ~(|_vxsfp_int_io_iss_bits_vd_eew)} | {2 {_vxsfp_int_io_iss_bits_vd_eew == 2'h1}}} | {4 {_vxsfp_int_io_iss_bits_vd_eew == 2'h2}}} | {8 {&_vxsfp_int_io_iss_bits_vd_eew}}} : 16'hffff) : (_vxsfp_int_io_iss_bits_acc_ew ? {8'h00, (~_vxsfp_int_io_iss_bits_use_wmask | _mask_bit_T_1[0] ? {4'h0, {2'h0, {1'h0, ~(|_vxsfp_int_io_iss_bits_vd_eew)} | {2 {_vxsfp_int_io_iss_bits_vd_eew == 2'h1}}} | {4 {_vxsfp_int_io_iss_bits_vd_eew == 2'h2}}} | {8 {&_vxsfp_int_io_iss_bits_vd_eew}} : 8'h00)} : _vxufp_int_io_iss_bits_wmask_T)) : _vxufp_int_io_iss_bits_wmask_T)),
		.io_iss_bits_rvs1_data((_vxsfp_int_io_iss_bits_acc ? (_vxsfp_int_io_iss_bits_acc_fold ? _vxufp_int_io_iss_bits_rvs1_data_T : _vps_io_acc_data_bits) : rvs1_data)),
		.io_iss_bits_rvs2_data((_vxsfp_int_io_iss_bits_acc ? (_vxsfp_int_io_iss_bits_acc_fold ? _vps_io_acc_data_bits : (_vxsfp_int_io_iss_bits_acc_ew ? {64'h0000000000000000, _GEN_11} : rvs2_data)) : rvs2_data)),
		.io_iss_bits_rvm_data((_vxsfp_int_io_iss_bits_vm ? 128'hffffffffffffffffffffffffffffffff : _vrf_io_vxs_0_rvm_resp)),
		.io_iss_bits_rvs1_elem((_vxsfp_int_io_iss_bits_acc ? (_vxsfp_int_io_iss_bits_acc_fold ? _vxufp_int_io_iss_bits_rvs1_data_T[63:0] : (_vxsfp_int_io_iss_bits_acc_ew ? _vps_io_acc_data_bits[63:0] : _GEN_9)) : _GEN_9)),
		.io_iss_bits_rvs2_elem((_GEN_15 ? _vps_io_acc_data_bits[63:0] : _GEN_11)),
		.io_iss_bits_rvd_elem(_GEN_12[_vxsfp_int_io_iss_bits_rvd_eew * 64+:64]),
		.io_iter_hazards_0_valid(_vxufp_int_io_iter_hazards_0_valid),
		.io_iter_hazards_0_bits_eg(_vxufp_int_io_iter_hazards_0_bits_eg),
		.io_iter_hazards_1_valid(_vxufp_int_io_iter_hazards_1_valid),
		.io_iter_hazards_1_bits_eg(_vxufp_int_io_iter_hazards_1_bits_eg),
		.io_iter_write_ready(_vrf_io_iter_writes_0_ready),
		.io_iter_write_valid(_vxufp_int_io_iter_write_valid),
		.io_iter_write_bits_eg(_vxufp_int_io_iter_write_bits_eg),
		.io_iter_write_bits_data(_vxufp_int_io_iter_write_bits_data),
		.io_iter_write_bits_mask(_vxufp_int_io_iter_write_bits_mask),
		.io_pipe_write_valid(_vxufp_int_io_pipe_write_valid),
		.io_pipe_write_bits_eg(_vxufp_int_io_pipe_write_bits_eg),
		.io_pipe_write_bits_data(_vxufp_int_io_pipe_write_bits_data),
		.io_pipe_write_bits_mask(_vxufp_int_io_pipe_write_bits_mask),
		.io_acc_write_valid(_vxufp_int_io_acc_write_valid),
		.io_acc_write_bits_data(_vxufp_int_io_acc_write_bits_data),
		.io_acc_write_bits_mask(_vxufp_int_io_acc_write_bits_mask),
		.io_scalar_write_ready(_scalar_write_arb_io_in_0_ready),
		.io_scalar_write_valid(_vxufp_int_io_scalar_write_valid),
		.io_scalar_write_bits_data(_vxufp_int_io_scalar_write_bits_data),
		.io_scalar_write_bits_fp(_vxufp_int_io_scalar_write_bits_fp),
		.io_scalar_write_bits_size(_vxufp_int_io_scalar_write_bits_size),
		.io_scalar_write_bits_rd(_vxufp_int_io_scalar_write_bits_rd),
		.io_pipe_hazards_0_valid(_vxufp_int_io_pipe_hazards_0_valid),
		.io_pipe_hazards_0_bits_eg(_vxufp_int_io_pipe_hazards_0_bits_eg),
		.io_pipe_hazards_0_bits_vat(_vxufp_int_io_pipe_hazards_0_bits_vat),
		.io_pipe_hazards_1_valid(_vxufp_int_io_pipe_hazards_1_valid),
		.io_pipe_hazards_1_bits_eg(_vxufp_int_io_pipe_hazards_1_bits_eg),
		.io_pipe_hazards_1_bits_vat(_vxufp_int_io_pipe_hazards_1_bits_vat),
		.io_pipe_hazards_2_valid(_vxufp_int_io_pipe_hazards_2_valid),
		.io_pipe_hazards_2_bits_eg(_vxufp_int_io_pipe_hazards_2_bits_eg),
		.io_pipe_hazards_2_bits_vat(_vxufp_int_io_pipe_hazards_2_bits_vat),
		.io_pipe_hazards_3_valid(_vxufp_int_io_pipe_hazards_3_valid),
		.io_pipe_hazards_3_bits_eg(_vxufp_int_io_pipe_hazards_3_bits_eg),
		.io_pipe_hazards_3_bits_vat(_vxufp_int_io_pipe_hazards_3_bits_vat),
		.io_pipe_hazards_4_valid(_vxufp_int_io_pipe_hazards_4_valid),
		.io_pipe_hazards_4_bits_eg(_vxufp_int_io_pipe_hazards_4_bits_eg),
		.io_pipe_hazards_4_bits_vat(_vxufp_int_io_pipe_hazards_4_bits_vat),
		.io_pipe_hazards_5_valid(_vxufp_int_io_pipe_hazards_5_valid),
		.io_pipe_hazards_5_bits_eg(_vxufp_int_io_pipe_hazards_5_bits_eg),
		.io_pipe_hazards_5_bits_vat(_vxufp_int_io_pipe_hazards_5_bits_vat),
		.io_pipe_hazards_6_valid(_vxufp_int_io_pipe_hazards_6_valid),
		.io_pipe_hazards_6_bits_eg(_vxufp_int_io_pipe_hazards_6_bits_eg),
		.io_pipe_hazards_6_bits_vat(_vxufp_int_io_pipe_hazards_6_bits_vat),
		.io_shared_fp_req_ready(io_fp_req_ready),
		.io_shared_fp_req_valid(io_fp_req_valid),
		.io_shared_fp_req_bits_ren3(io_fp_req_bits_ren3),
		.io_shared_fp_req_bits_swap23(io_fp_req_bits_swap23),
		.io_shared_fp_req_bits_typeTagIn(io_fp_req_bits_typeTagIn),
		.io_shared_fp_req_bits_typeTagOut(io_fp_req_bits_typeTagOut),
		.io_shared_fp_req_bits_rm(io_fp_req_bits_rm),
		.io_shared_fp_req_bits_fmaCmd(io_fp_req_bits_fmaCmd),
		.io_shared_fp_req_bits_in1(io_fp_req_bits_in1),
		.io_shared_fp_req_bits_in2(io_fp_req_bits_in2),
		.io_shared_fp_req_bits_in3(io_fp_req_bits_in3),
		.io_shared_fp_resp_valid(io_fp_resp_valid),
		.io_shared_fp_resp_bits_data(io_fp_resp_bits_data),
		.io_set_vxsat(io_set_vxsat),
		.io_set_fflags_valid(_vxufp_int_io_set_fflags_valid),
		.io_set_fflags_bits(_vxufp_int_io_set_fflags_bits),
		.io_busy(_vxufp_int_io_busy)
	);
	LoadSequencer vls(
		.clock(clock),
		.reset(reset),
		.io_dis_ready(_vls_io_dis_ready),
		.io_dis_valid(_vlissq_io_deq_valid & chosen_seq),
		.io_dis_bits_bits(_vlissq_io_deq_bits_bits),
		.io_dis_bits_vconfig_vl(_vlissq_io_deq_bits_vconfig_vl),
		.io_dis_bits_vconfig_vtype_vsew(_vlissq_io_deq_bits_vconfig_vtype_vsew),
		.io_dis_bits_vstart(_vlissq_io_deq_bits_vstart),
		.io_dis_bits_segstart(_vlissq_io_deq_bits_segstart),
		.io_dis_bits_segend(_vlissq_io_deq_bits_segend),
		.io_dis_bits_vat(_vlissq_io_deq_bits_vat),
		.io_dis_bits_emul(_vlissq_io_deq_bits_emul),
		.io_dis_bits_debug_id(_vlissq_io_deq_bits_debug_id),
		.io_dis_bits_mop(_vlissq_io_deq_bits_mop),
		.io_seq_hazard_valid(_vls_io_seq_hazard_valid),
		.io_seq_hazard_bits_vat(_vls_io_seq_hazard_bits_vat),
		.io_seq_hazard_bits_rintent(_vls_io_seq_hazard_bits_rintent),
		.io_seq_hazard_bits_wintent(_vls_io_seq_hazard_bits_wintent),
		.io_vat(_vls_io_vat),
		.io_older_writes((((((((((_vxufp_int_io_pipe_hazards_0_valid ? _older_same_pipe_writes_T_2 : 64'h0000000000000000) | (_vxufp_int_io_pipe_hazards_1_valid ? _older_same_pipe_writes_T_6 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_2_valid ? _older_same_pipe_writes_T_10 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_3_valid ? _older_same_pipe_writes_T_14 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_4_valid ? _older_same_pipe_writes_T_18 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_5_valid ? _older_same_pipe_writes_T_22 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_6_valid ? _older_same_pipe_writes_T_26 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_0_valid ? _older_iter_writes_T_12 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_1_valid ? _older_iter_writes_T_14 : 64'h0000000000000000)) | (((_older_seq_rintents_T_14 ^ _older_seq_rintents_T_59) ^ _older_seq_rintents_T_17) & _vxsfp_int_io_seq_hazard_valid ? _vxsfp_int_io_seq_hazard_bits_wintent : 64'h0000000000000000)),
		.io_older_reads((((((_vss_io_seq_hazard_bits_vat < _vls_io_vat) ^ _older_seq_rintents_T_74) ^ _older_seq_rintents_T_17) & _vss_io_seq_hazard_valid ? _vss_io_seq_hazard_bits_rintent : 64'h0000000000000000) | ((((_vps_io_seq_hazard_bits_vat < _vls_io_vat) ^ _older_seq_rintents_T_81) ^ _older_seq_rintents_T_17) & _vps_io_seq_hazard_valid ? _vps_io_seq_hazard_bits_rintent : 64'h0000000000000000)) | (((_older_seq_rintents_T_14 ^ _older_seq_rintents_T_59) ^ _older_seq_rintents_T_17) & _vxsfp_int_io_seq_hazard_valid ? _vxsfp_int_io_seq_hazard_bits_rintent : 64'h0000000000000000)),
		.io_vat_head(io_vat_head),
		.io_busy(_vls_io_busy),
		.io_iss_ready(vls_io_iss_ready),
		.io_iss_valid(_vls_io_iss_valid),
		.io_iss_bits_eidx_wmask(_vls_io_iss_bits_eidx_wmask),
		.io_iss_bits_use_rmask(_vls_io_iss_bits_use_rmask),
		.io_iss_bits_wvd_eg(_vls_io_iss_bits_wvd_eg),
		.io_iss_bits_elem_size(_vls_io_iss_bits_elem_size),
		.io_iss_bits_eidx(_vls_io_iss_bits_eidx),
		.io_iss_bits_tail(_vls_io_iss_bits_tail),
		.io_iss_bits_debug_id(_vls_io_iss_bits_debug_id),
		.io_iss_bits_vat(io_vat_release_0_bits),
		.io_rvm_ready(_vrf_io_vls_rvm_req_ready),
		.io_rvm_valid(_vls_io_rvm_valid),
		.io_rvm_bits_eg(_vls_io_rvm_bits_eg),
		.io_rvm_bits_oldest(_vls_io_rvm_bits_oldest)
	);
	StoreSequencer vss(
		.clock(clock),
		.reset(reset),
		.io_dis_ready(_vss_io_dis_ready),
		.io_dis_valid(_vsissq_io_deq_valid & chosen_seq_1),
		.io_dis_bits_bits(_vsissq_io_deq_bits_bits),
		.io_dis_bits_vconfig_vl(_vsissq_io_deq_bits_vconfig_vl),
		.io_dis_bits_vconfig_vtype_vsew(_vsissq_io_deq_bits_vconfig_vtype_vsew),
		.io_dis_bits_vstart(_vsissq_io_deq_bits_vstart),
		.io_dis_bits_vat(_vsissq_io_deq_bits_vat),
		.io_dis_bits_emul(_vsissq_io_deq_bits_emul),
		.io_dis_bits_debug_id(_vsissq_io_deq_bits_debug_id),
		.io_dis_bits_mop(_vsissq_io_deq_bits_mop),
		.io_seq_hazard_valid(_vss_io_seq_hazard_valid),
		.io_seq_hazard_bits_vat(_vss_io_seq_hazard_bits_vat),
		.io_seq_hazard_bits_rintent(_vss_io_seq_hazard_bits_rintent),
		.io_vat(_vss_io_vat),
		.io_older_writes(((((((((((_vxufp_int_io_pipe_hazards_0_valid ? _older_same_pipe_writes_T_2 : 64'h0000000000000000) | (_vxufp_int_io_pipe_hazards_1_valid ? _older_same_pipe_writes_T_6 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_2_valid ? _older_same_pipe_writes_T_10 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_3_valid ? _older_same_pipe_writes_T_14 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_4_valid ? _older_same_pipe_writes_T_18 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_5_valid ? _older_same_pipe_writes_T_22 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_6_valid ? _older_same_pipe_writes_T_26 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_0_valid ? _older_iter_writes_T_12 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_1_valid ? _older_iter_writes_T_14 : 64'h0000000000000000)) | ((((_vls_io_seq_hazard_bits_vat < _vss_io_vat) ^ _older_seq_rintents_T_67) ^ _older_seq_rintents_T_39) & _vls_io_seq_hazard_valid ? _vls_io_seq_hazard_bits_wintent : 64'h0000000000000000)) | ((((_vxsfp_int_io_seq_hazard_bits_vat < _vss_io_vat) ^ _older_seq_rintents_T_59) ^ _older_seq_rintents_T_39) & _vxsfp_int_io_seq_hazard_valid ? _vxsfp_int_io_seq_hazard_bits_wintent : 64'h0000000000000000)),
		.io_vat_head(io_vat_head),
		.io_busy(_vss_io_busy),
		.io_iss_ready(io_vmu_sdata_ready),
		.io_iss_valid(_vss_io_iss_valid),
		.io_iss_bits_use_stmask(_vss_io_iss_bits_use_stmask),
		.io_iss_bits_elem_size(_vss_io_iss_bits_elem_size),
		.io_iss_bits_eidx(_vss_io_iss_bits_eidx),
		.io_iss_bits_eidx_mask(_vss_io_iss_bits_eidx_mask),
		.io_iss_bits_debug_id(io_vmu_sdata_bits_debug_id),
		.io_iss_bits_tail(_vss_io_iss_bits_tail),
		.io_iss_bits_vat(io_vat_release_1_bits),
		.io_rvd_ready(_vrf_io_vss_rvd_req_ready),
		.io_rvd_valid(_vss_io_rvd_valid),
		.io_rvd_bits_eg(_vss_io_rvd_bits_eg),
		.io_rvd_bits_oldest(_vss_io_rvd_bits_oldest),
		.io_rvm_ready(_vrf_io_vss_rvm_req_ready),
		.io_rvm_valid(_vss_io_rvm_valid),
		.io_rvm_bits_eg(_vss_io_rvm_bits_eg),
		.io_rvm_bits_oldest(_vss_io_rvm_bits_oldest)
	);
	SpecialSequencer vps(
		.clock(clock),
		.reset(reset),
		.io_dis_ready(_vps_io_dis_ready),
		.io_dis_valid(_vpissq_io_deq_valid & vpissq_io_deq_ready),
		.io_dis_bits_bits(_vpissq_io_deq_bits_bits),
		.io_dis_bits_vconfig_vl(_vpissq_io_deq_bits_vconfig_vl),
		.io_dis_bits_vconfig_vtype_vsew(_vpissq_io_deq_bits_vconfig_vtype_vsew),
		.io_dis_bits_vconfig_vtype_vlmul_sign(_vpissq_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_dis_bits_vconfig_vtype_vlmul_mag(_vpissq_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_dis_bits_vstart(_vpissq_io_deq_bits_vstart),
		.io_dis_bits_rs1_data(_vpissq_io_deq_bits_rs1_data),
		.io_dis_bits_vat(_vpissq_io_deq_bits_vat),
		.io_dis_bits_emul(_vpissq_io_deq_bits_emul),
		.io_dis_bits_wide_vd(_vpissq_io_deq_bits_wide_vd),
		.io_dis_bits_rs1_is_rs2(_vpissq_io_deq_bits_rs1_is_rs2),
		.io_dis_bits_renv2(_vpissq_io_deq_bits_renv2),
		.io_dis_bits_renvm(_vpissq_io_deq_bits_renvm),
		.io_seq_hazard_valid(_vps_io_seq_hazard_valid),
		.io_seq_hazard_bits_vat(_vps_io_seq_hazard_bits_vat),
		.io_seq_hazard_bits_rintent(_vps_io_seq_hazard_bits_rintent),
		.io_vat(_vps_io_vat),
		.io_older_writes(((((((((((_vxufp_int_io_pipe_hazards_0_valid ? _older_same_pipe_writes_T_2 : 64'h0000000000000000) | (_vxufp_int_io_pipe_hazards_1_valid ? _older_same_pipe_writes_T_6 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_2_valid ? _older_same_pipe_writes_T_10 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_3_valid ? _older_same_pipe_writes_T_14 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_4_valid ? _older_same_pipe_writes_T_18 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_5_valid ? _older_same_pipe_writes_T_22 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_6_valid ? _older_same_pipe_writes_T_26 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_0_valid ? _older_iter_writes_T_12 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_1_valid ? _older_iter_writes_T_14 : 64'h0000000000000000)) | ((((_vls_io_seq_hazard_bits_vat < _vps_io_vat) ^ _older_seq_rintents_T_67) ^ _older_seq_rintents_T_61) & _vls_io_seq_hazard_valid ? _vls_io_seq_hazard_bits_wintent : 64'h0000000000000000)) | ((((_vxsfp_int_io_seq_hazard_bits_vat < _vps_io_vat) ^ _older_seq_rintents_T_59) ^ _older_seq_rintents_T_61) & _vxsfp_int_io_seq_hazard_valid ? _vxsfp_int_io_seq_hazard_bits_wintent : 64'h0000000000000000)),
		.io_vat_head(io_vat_head),
		.io_busy(_vps_io_busy),
		.io_iss_ready(vps_io_iss_ready),
		.io_iss_valid(_vps_io_iss_valid),
		.io_iss_bits_slide(_vps_io_iss_bits_slide),
		.io_iss_bits_renv2(_vps_io_iss_bits_renv2),
		.io_iss_bits_renvm(_vps_io_iss_bits_renvm),
		.io_iss_bits_eidx(_vps_io_iss_bits_eidx),
		.io_iss_bits_rvs2_eew(_vps_io_iss_bits_rvs2_eew),
		.io_iss_bits_sew(_vps_io_iss_bits_sew),
		.io_iss_bits_vmu(_vps_io_iss_bits_vmu),
		.io_iss_bits_vl(_vps_io_iss_bits_vl),
		.io_iss_bits_tail(_vps_io_iss_bits_tail),
		.io_iss_bits_gather_vreg(_vps_io_iss_bits_gather_vreg),
		.io_rvs2_ready(_vrf_io_vps_rvs2_req_ready),
		.io_rvs2_valid(_vps_io_rvs2_valid),
		.io_rvs2_bits_eg(_vps_io_rvs2_bits_eg),
		.io_rvs2_bits_oldest(_vps_io_rvs2_bits_oldest),
		.io_rvm_ready(_vrf_io_vps_rvm_req_ready),
		.io_rvm_valid(_vps_io_rvm_valid),
		.io_rvm_bits_eg(_vps_io_rvm_bits_eg),
		.io_rvm_bits_oldest(_vps_io_rvm_bits_oldest),
		.io_acc_data_ready(_GEN_19 & _vxsfp_int_io_acc_ready),
		.io_acc_data_valid(_vps_io_acc_data_valid),
		.io_acc_data_bits(_vps_io_acc_data_bits),
		.io_acc_init(_vps_io_acc_init),
		.io_acc_init_resp(_vrf_io_vps_rvs2_resp),
		.io_acc_fu_resp_valid(_vxufp_int_io_acc_write_valid),
		.io_acc_fu_resp_bits_data(_vxufp_int_io_acc_write_bits_data),
		.io_acc_fu_resp_bits_mask(_vxufp_int_io_acc_write_bits_mask),
		.io_acc_done(_GEN_19 & io_vat_release_2_valid_0)
	);
	ExecuteSequencer vxsfp_int(
		.clock(clock),
		.reset(reset),
		.io_dis_ready(_vxsfp_int_io_dis_ready),
		.io_dis_valid(_vxissq_fp_int_io_deq_valid & chosen_seq_3),
		.io_dis_bits_bits(_vxissq_fp_int_io_deq_bits_bits),
		.io_dis_bits_vconfig_vl(_vxissq_fp_int_io_deq_bits_vconfig_vl),
		.io_dis_bits_vconfig_vtype_vsew(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vsew),
		.io_dis_bits_vconfig_vtype_vlmul_sign(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_sign),
		.io_dis_bits_vconfig_vtype_vlmul_mag(_vxissq_fp_int_io_deq_bits_vconfig_vtype_vlmul_mag),
		.io_dis_bits_vstart(_vxissq_fp_int_io_deq_bits_vstart),
		.io_dis_bits_rs1_data(_vxissq_fp_int_io_deq_bits_rs1_data),
		.io_dis_bits_vat(_vxissq_fp_int_io_deq_bits_vat),
		.io_dis_bits_rm(_vxissq_fp_int_io_deq_bits_rm),
		.io_dis_bits_emul(_vxissq_fp_int_io_deq_bits_emul),
		.io_dis_bits_reduction(_vxissq_fp_int_io_deq_bits_reduction),
		.io_dis_bits_scalar_to_vd0(_vxissq_fp_int_io_deq_bits_scalar_to_vd0),
		.io_dis_bits_wide_vd(_vxissq_fp_int_io_deq_bits_wide_vd),
		.io_dis_bits_wide_vs2(_vxissq_fp_int_io_deq_bits_wide_vs2),
		.io_dis_bits_writes_mask(_vxissq_fp_int_io_deq_bits_writes_mask),
		.io_dis_bits_reads_vs1_mask(_vxissq_fp_int_io_deq_bits_reads_vs1_mask),
		.io_dis_bits_reads_vs2_mask(_vxissq_fp_int_io_deq_bits_reads_vs2_mask),
		.io_dis_bits_renv1(_vxissq_fp_int_io_deq_bits_renv1),
		.io_dis_bits_renv2(_vxissq_fp_int_io_deq_bits_renv2),
		.io_dis_bits_renvd(_vxissq_fp_int_io_deq_bits_renvd),
		.io_dis_bits_renvm(_vxissq_fp_int_io_deq_bits_renvm),
		.io_dis_bits_wvd(_vxissq_fp_int_io_deq_bits_wvd),
		.io_seq_hazard_valid(_vxsfp_int_io_seq_hazard_valid),
		.io_seq_hazard_bits_vat(_vxsfp_int_io_seq_hazard_bits_vat),
		.io_seq_hazard_bits_rintent(_vxsfp_int_io_seq_hazard_bits_rintent),
		.io_seq_hazard_bits_wintent(_vxsfp_int_io_seq_hazard_bits_wintent),
		.io_vat(_vxsfp_int_io_vat),
		.io_older_writes((((((((((_vxufp_int_io_pipe_hazards_0_valid & (_vxufp_int_io_pipe_hazards_0_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_2 : 64'h0000000000000000) | (_vxufp_int_io_pipe_hazards_1_valid & (_vxufp_int_io_pipe_hazards_1_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_6 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_2_valid & (_vxufp_int_io_pipe_hazards_2_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_10 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_3_valid & (_vxufp_int_io_pipe_hazards_3_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_14 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_4_valid & (_vxufp_int_io_pipe_hazards_4_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_18 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_5_valid & (_vxufp_int_io_pipe_hazards_5_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_22 : 64'h0000000000000000)) | (_vxufp_int_io_pipe_hazards_6_valid & (_vxufp_int_io_pipe_hazards_6_bits_vat != _vxsfp_int_io_vat) ? _older_same_pipe_writes_T_26 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_0_valid ? _older_iter_writes_T_12 : 64'h0000000000000000)) | (_vxufp_int_io_iter_hazards_1_valid ? _older_iter_writes_T_14 : 64'h0000000000000000)) | (((_older_seq_rintents_T_66 ^ _older_seq_rintents_T_67) ^ _older_seq_rintents_T_83) & _vls_io_seq_hazard_valid ? _vls_io_seq_hazard_bits_wintent : 64'h0000000000000000)),
		.io_older_reads(((((_older_seq_rintents_T_66 ^ _older_seq_rintents_T_67) ^ _older_seq_rintents_T_83) & _vls_io_seq_hazard_valid ? _vls_io_seq_hazard_bits_rintent : 64'h0000000000000000) | ((((_vss_io_seq_hazard_bits_vat < _vxsfp_int_io_vat) ^ _older_seq_rintents_T_74) ^ _older_seq_rintents_T_83) & _vss_io_seq_hazard_valid ? _vss_io_seq_hazard_bits_rintent : 64'h0000000000000000)) | ((((_vps_io_seq_hazard_bits_vat < _vxsfp_int_io_vat) ^ _older_seq_rintents_T_81) ^ _older_seq_rintents_T_83) & _vps_io_seq_hazard_valid ? _vps_io_seq_hazard_bits_rintent : 64'h0000000000000000)),
		.io_vat_head(io_vat_head),
		.io_busy(_vxsfp_int_io_busy),
		.io_iss_ready(_vxufp_int_io_iss_ready),
		.io_iss_valid(_vxsfp_int_io_iss_valid),
		.io_iss_bits_fu_sel(_vxsfp_int_io_iss_bits_fu_sel),
		.io_iss_bits_eidx(_vxsfp_int_io_iss_bits_eidx),
		.io_iss_bits_vl(_vxsfp_int_io_iss_bits_vl),
		.io_iss_bits_rvs1_eew(_vxsfp_int_io_iss_bits_rvs1_eew),
		.io_iss_bits_rvs2_eew(_vxsfp_int_io_iss_bits_rvs2_eew),
		.io_iss_bits_rvd_eew(_vxsfp_int_io_iss_bits_rvd_eew),
		.io_iss_bits_vd_eew(_vxsfp_int_io_iss_bits_vd_eew),
		.io_iss_bits_sew(_vxsfp_int_io_iss_bits_sew),
		.io_iss_bits_scalar(_vxsfp_int_io_iss_bits_scalar),
		.io_iss_bits_use_scalar_rvs1(_vxsfp_int_io_iss_bits_use_scalar_rvs1),
		.io_iss_bits_use_zero_rvs2(_vxsfp_int_io_iss_bits_use_zero_rvs2),
		.io_iss_bits_use_slide_rvs2(_vxsfp_int_io_iss_bits_use_slide_rvs2),
		.io_iss_bits_slide_data(_vxsfp_int_io_iss_bits_slide_data),
		.io_iss_bits_use_wmask(_vxsfp_int_io_iss_bits_use_wmask),
		.io_iss_bits_eidx_mask(_vxsfp_int_io_iss_bits_eidx_mask),
		.io_iss_bits_full_tail_mask(_vxsfp_int_io_iss_bits_full_tail_mask),
		.io_iss_bits_rm(_vxsfp_int_io_iss_bits_rm),
		.io_iss_bits_acc(_vxsfp_int_io_iss_bits_acc),
		.io_iss_bits_acc_copy(_vxsfp_int_io_iss_bits_acc_copy),
		.io_iss_bits_acc_fold(_vxsfp_int_io_iss_bits_acc_fold),
		.io_iss_bits_acc_fold_id(_vxsfp_int_io_iss_bits_acc_fold_id),
		.io_iss_bits_acc_ew(_vxsfp_int_io_iss_bits_acc_ew),
		.io_iss_bits_pipe_depth(_vxsfp_int_io_iss_bits_pipe_depth),
		.io_iss_bits_wvd_eg(_vxsfp_int_io_iss_bits_wvd_eg),
		.io_iss_bits_funct3(_vxsfp_int_io_iss_bits_funct3),
		.io_iss_bits_funct6(_vxsfp_int_io_iss_bits_funct6),
		.io_iss_bits_rs1(_vxsfp_int_io_iss_bits_rs1),
		.io_iss_bits_rs2(_vxsfp_int_io_iss_bits_rs2),
		.io_iss_bits_rd(_vxsfp_int_io_iss_bits_rd),
		.io_iss_bits_vm(_vxsfp_int_io_iss_bits_vm),
		.io_iss_bits_head(_vxsfp_int_io_iss_bits_head),
		.io_iss_bits_tail(_vxsfp_int_io_iss_bits_tail),
		.io_iss_bits_vat(_vxsfp_int_io_iss_bits_vat),
		.io_rvs1_ready(_vrf_io_vxs_0_rvs1_req_ready),
		.io_rvs1_valid(_vxsfp_int_io_rvs1_valid),
		.io_rvs1_bits_eg(_vxsfp_int_io_rvs1_bits_eg),
		.io_rvs1_bits_oldest(_vxsfp_int_io_rvs1_bits_oldest),
		.io_rvs2_ready(_vrf_io_vxs_0_rvs2_req_ready),
		.io_rvs2_valid(_vxsfp_int_io_rvs2_valid),
		.io_rvs2_bits_eg(_vxsfp_int_io_rvs2_bits_eg),
		.io_rvs2_bits_oldest(_vxsfp_int_io_rvs2_bits_oldest),
		.io_rvd_ready(_vrf_io_vxs_0_rvd_req_ready),
		.io_rvd_valid(_vxsfp_int_io_rvd_valid),
		.io_rvd_bits_eg(_vxsfp_int_io_rvd_bits_eg),
		.io_rvd_bits_oldest(_vxsfp_int_io_rvd_bits_oldest),
		.io_rvm_ready(_vrf_io_vxs_0_rvm_req_ready),
		.io_rvm_valid(_vxsfp_int_io_rvm_valid),
		.io_rvm_bits_eg(_vxsfp_int_io_rvm_bits_eg),
		.io_rvm_bits_oldest(_vxsfp_int_io_rvm_bits_oldest),
		.io_pipe_write_req_request(_vxsfp_int_io_pipe_write_req_request),
		.io_pipe_write_req_available(_vrf_io_vxs_0_pipe_write_req_available),
		.io_pipe_write_req_fire(_vxsfp_int_io_pipe_write_req_fire),
		.io_pipe_write_req_bank_sel(_vxsfp_int_io_pipe_write_req_bank_sel),
		.io_pipe_write_req_pipe_depth(_vxsfp_int_io_pipe_write_req_pipe_depth),
		.io_pipe_write_req_oldest(_vxsfp_int_io_pipe_write_req_oldest),
		.io_vgu_slide_req_ready(_vgu_io_vxs_slide_req_ready),
		.io_vgu_slide_req_valid(_vxsfp_int_io_vgu_slide_req_valid),
		.io_vgu_slide_req_bits_head(_vxsfp_int_io_vgu_slide_req_bits_head),
		.io_vgu_slide_req_bits_tail(_vxsfp_int_io_vgu_slide_req_bits_tail),
		.io_vgu_slide_data(_vgu_io_vxs_slide_data),
		.io_vgu_gather_eidx_ready(_vxsfp_int_io_vgu_gather_eidx_ready),
		.io_vgu_gather_eidx_valid(_vgu_io_vxs_gather_eidx_valid),
		.io_vgu_gather_eidx_bits_eidx(_vgu_io_vxs_gather_eidx_bits_eidx),
		.io_vgu_gather_eidx_bits_eg(_vgu_io_vxs_gather_eidx_bits_eg),
		.io_acc_valid(_GEN_19 & _vps_io_acc_data_valid),
		.io_acc_ready(_vxsfp_int_io_acc_ready)
	);
	RegisterAccess vrf(
		.clock(clock),
		.reset(reset),
		.io_vls_rvm_req_ready(_vrf_io_vls_rvm_req_ready),
		.io_vls_rvm_req_valid(_vls_io_rvm_valid),
		.io_vls_rvm_req_bits_eg(_vls_io_rvm_bits_eg),
		.io_vls_rvm_req_bits_oldest(_vls_io_rvm_bits_oldest),
		.io_vls_rvm_resp(_vrf_io_vls_rvm_resp),
		.io_vss_rvd_req_ready(_vrf_io_vss_rvd_req_ready),
		.io_vss_rvd_req_valid(_vss_io_rvd_valid),
		.io_vss_rvd_req_bits_eg(_vss_io_rvd_bits_eg),
		.io_vss_rvd_req_bits_oldest(_vss_io_rvd_bits_oldest),
		.io_vss_rvd_resp(io_vmu_sdata_bits_stdata),
		.io_vss_rvm_req_ready(_vrf_io_vss_rvm_req_ready),
		.io_vss_rvm_req_valid(_vss_io_rvm_valid),
		.io_vss_rvm_req_bits_eg(_vss_io_rvm_bits_eg),
		.io_vss_rvm_req_bits_oldest(_vss_io_rvm_bits_oldest),
		.io_vss_rvm_resp(_vrf_io_vss_rvm_resp),
		.io_vxs_0_rvs1_req_ready(_vrf_io_vxs_0_rvs1_req_ready),
		.io_vxs_0_rvs1_req_valid(_vxsfp_int_io_rvs1_valid),
		.io_vxs_0_rvs1_req_bits_eg(_vxsfp_int_io_rvs1_bits_eg),
		.io_vxs_0_rvs1_req_bits_oldest(_vxsfp_int_io_rvs1_bits_oldest),
		.io_vxs_0_rvs1_resp(_vrf_io_vxs_0_rvs1_resp),
		.io_vxs_0_rvs2_req_ready(_vrf_io_vxs_0_rvs2_req_ready),
		.io_vxs_0_rvs2_req_valid(_vxsfp_int_io_rvs2_valid),
		.io_vxs_0_rvs2_req_bits_eg(_vxsfp_int_io_rvs2_bits_eg),
		.io_vxs_0_rvs2_req_bits_oldest(_vxsfp_int_io_rvs2_bits_oldest),
		.io_vxs_0_rvs2_resp(_vrf_io_vxs_0_rvs2_resp),
		.io_vxs_0_rvd_req_ready(_vrf_io_vxs_0_rvd_req_ready),
		.io_vxs_0_rvd_req_valid(_vxsfp_int_io_rvd_valid),
		.io_vxs_0_rvd_req_bits_eg(_vxsfp_int_io_rvd_bits_eg),
		.io_vxs_0_rvd_req_bits_oldest(_vxsfp_int_io_rvd_bits_oldest),
		.io_vxs_0_rvd_resp(_vrf_io_vxs_0_rvd_resp),
		.io_vxs_0_rvm_req_ready(_vrf_io_vxs_0_rvm_req_ready),
		.io_vxs_0_rvm_req_valid(_vxsfp_int_io_rvm_valid),
		.io_vxs_0_rvm_req_bits_eg(_vxsfp_int_io_rvm_bits_eg),
		.io_vxs_0_rvm_req_bits_oldest(_vxsfp_int_io_rvm_bits_oldest),
		.io_vxs_0_rvm_resp(_vrf_io_vxs_0_rvm_resp),
		.io_vxs_0_pipe_write_req_request(_vxsfp_int_io_pipe_write_req_request),
		.io_vxs_0_pipe_write_req_available(_vrf_io_vxs_0_pipe_write_req_available),
		.io_vxs_0_pipe_write_req_fire(_vxsfp_int_io_pipe_write_req_fire),
		.io_vxs_0_pipe_write_req_bank_sel(_vxsfp_int_io_pipe_write_req_bank_sel),
		.io_vxs_0_pipe_write_req_pipe_depth(_vxsfp_int_io_pipe_write_req_pipe_depth),
		.io_vxs_0_pipe_write_req_oldest(_vxsfp_int_io_pipe_write_req_oldest),
		.io_vps_rvs2_req_ready(_vrf_io_vps_rvs2_req_ready),
		.io_vps_rvs2_req_valid(_vps_io_rvs2_valid),
		.io_vps_rvs2_req_bits_eg(_vps_io_rvs2_bits_eg),
		.io_vps_rvs2_req_bits_oldest(_vps_io_rvs2_bits_oldest),
		.io_vps_rvs2_resp(_vrf_io_vps_rvs2_resp),
		.io_vps_rvm_req_ready(_vrf_io_vps_rvm_req_ready),
		.io_vps_rvm_req_valid(_vps_io_rvm_valid),
		.io_vps_rvm_req_bits_eg(_vps_io_rvm_bits_eg),
		.io_vps_rvm_req_bits_oldest(_vps_io_rvm_bits_oldest),
		.io_vps_rvm_resp(_vrf_io_vps_rvm_resp),
		.io_frontend_rindex_req_ready(_vrf_io_frontend_rindex_req_ready),
		.io_frontend_rindex_req_valid(io_index_access_valid),
		.io_frontend_rindex_req_bits_eg(index_access_eg[5:0]),
		.io_frontend_rindex_resp(_vrf_io_frontend_rindex_resp),
		.io_frontend_rmask_req_ready(_vrf_io_frontend_rmask_req_ready),
		.io_frontend_rmask_req_valid(io_mask_access_valid),
		.io_frontend_rmask_req_bits_eg({4'h0, io_mask_access_eidx[8:7]}),
		.io_frontend_rmask_resp(_vrf_io_frontend_rmask_resp),
		.io_pipe_writes_0_valid(_vxufp_int_io_pipe_write_valid),
		.io_pipe_writes_0_bits_eg(_vxufp_int_io_pipe_write_bits_eg),
		.io_pipe_writes_0_bits_data(_vxufp_int_io_pipe_write_bits_data),
		.io_pipe_writes_0_bits_mask(_vxufp_int_io_pipe_write_bits_mask),
		.io_iter_writes_0_ready(_vrf_io_iter_writes_0_ready),
		.io_iter_writes_0_valid(_vxufp_int_io_iter_write_valid),
		.io_iter_writes_0_bits_eg(_vxufp_int_io_iter_write_bits_eg),
		.io_iter_writes_0_bits_data(_vxufp_int_io_iter_write_bits_data),
		.io_iter_writes_0_bits_mask(_vxufp_int_io_iter_write_bits_mask),
		.io_load_write_ready(_vrf_io_load_write_ready),
		.io_load_write_valid(_vls_io_iss_valid & io_vmu_lresp_valid),
		.io_load_write_bits_eg(_vls_io_iss_bits_wvd_eg),
		.io_load_write_bits_data(io_vmu_lresp_bits_data),
		.io_load_write_bits_mask({{8 {_GEN_16[15]}}, {8 {_GEN_16[14]}}, {8 {_GEN_16[13]}}, {8 {_GEN_16[12]}}, {8 {_GEN_16[11]}}, {8 {_GEN_16[10]}}, {8 {_GEN_16[9]}}, {8 {_GEN_16[8]}}, {8 {_GEN_16[7]}}, {8 {_GEN_16[6]}}, {8 {_GEN_16[5]}}, {8 {_GEN_16[4]}}, {8 {_GEN_16[3]}}, {8 {_GEN_16[2]}}, {8 {_GEN_16[1]}}, {8 {_GEN_16[0]}}})
	);
	Compactor vmu_index_q(
		.clock(clock),
		.reset(reset),
		.io_push_ready(_vmu_index_q_io_push_ready),
		.io_push_valid((_vmu_mask_q_io_push_valid_T & _vps_io_iss_bits_renv2) & vps_io_iss_ready),
		.io_push_bits_head(_vmu_index_q_io_push_bits_head_T[3:0]),
		.io_push_bits_tail(_vmu_index_q_io_push_bits_tail_T_1),
		.io_push_data_0(_vrf_io_vps_rvs2_resp[7:0]),
		.io_push_data_1(_vrf_io_vps_rvs2_resp[15:8]),
		.io_push_data_2(_vrf_io_vps_rvs2_resp[23:16]),
		.io_push_data_3(_vrf_io_vps_rvs2_resp[31:24]),
		.io_push_data_4(_vrf_io_vps_rvs2_resp[39:32]),
		.io_push_data_5(_vrf_io_vps_rvs2_resp[47:40]),
		.io_push_data_6(_vrf_io_vps_rvs2_resp[55:48]),
		.io_push_data_7(_vrf_io_vps_rvs2_resp[63:56]),
		.io_push_data_8(_vrf_io_vps_rvs2_resp[71:64]),
		.io_push_data_9(_vrf_io_vps_rvs2_resp[79:72]),
		.io_push_data_10(_vrf_io_vps_rvs2_resp[87:80]),
		.io_push_data_11(_vrf_io_vps_rvs2_resp[95:88]),
		.io_push_data_12(_vrf_io_vps_rvs2_resp[103:96]),
		.io_push_data_13(_vrf_io_vps_rvs2_resp[111:104]),
		.io_push_data_14(_vrf_io_vps_rvs2_resp[119:112]),
		.io_push_data_15(_vrf_io_vps_rvs2_resp[127:120]),
		.io_pop_ready(io_vmu_index_pop_ready),
		.io_pop_valid(io_vmu_index_pop_valid),
		.io_pop_bits_head(4'h0),
		.io_pop_bits_tail(io_vmu_index_pop_bits_tail),
		.io_pop_data_0(io_vmu_index_data_0),
		.io_pop_data_1(io_vmu_index_data_1),
		.io_pop_data_2(io_vmu_index_data_2),
		.io_pop_data_3(io_vmu_index_data_3),
		.io_pop_data_4(io_vmu_index_data_4),
		.io_pop_data_5(io_vmu_index_data_5),
		.io_pop_data_6(io_vmu_index_data_6),
		.io_pop_data_7(io_vmu_index_data_7),
		.io_pop_data_8(io_vmu_index_data_8),
		.io_pop_data_9(io_vmu_index_data_9),
		.io_pop_data_10(io_vmu_index_data_10),
		.io_pop_data_11(io_vmu_index_data_11),
		.io_pop_data_12(io_vmu_index_data_12),
		.io_pop_data_13(io_vmu_index_data_13),
		.io_pop_data_14(io_vmu_index_data_14),
		.io_pop_data_15(io_vmu_index_data_15)
	);
	Compactor_1 vmu_mask_q(
		.clock(clock),
		.reset(reset),
		.io_push_ready(_vmu_mask_q_io_push_ready),
		.io_push_valid((_vmu_mask_q_io_push_valid_T & _vps_io_iss_bits_renvm) & vps_io_iss_ready),
		.io_push_bits_tail(_vmu_mask_q_io_push_bits_tail_T_4[3:0]),
		.io_push_data_0(_GEN_18[0]),
		.io_push_data_1(_GEN_18[1]),
		.io_push_data_2(_GEN_18[2]),
		.io_push_data_3(_GEN_18[3]),
		.io_push_data_4(_GEN_18[4]),
		.io_push_data_5(_GEN_18[5]),
		.io_push_data_6(_GEN_18[6]),
		.io_push_data_7(_GEN_18[7]),
		.io_push_data_8(_GEN_18[8]),
		.io_push_data_9(_GEN_18[9]),
		.io_push_data_10(_GEN_18[10]),
		.io_push_data_11(_GEN_18[11]),
		.io_push_data_12(_GEN_18[12]),
		.io_push_data_13(_GEN_18[13]),
		.io_push_data_14(_GEN_18[14]),
		.io_push_data_15(_GEN_18[15]),
		.io_pop_ready(io_vmu_mask_pop_ready),
		.io_pop_valid(io_vmu_mask_pop_valid),
		.io_pop_data_0(io_vmu_mask_data_0)
	);
	GatherUnit vgu(
		.clock(clock),
		.reset(reset),
		.io_vxs_slide_req_ready(_vgu_io_vxs_slide_req_ready),
		.io_vxs_slide_req_valid(_vxsfp_int_io_vgu_slide_req_valid),
		.io_vxs_slide_req_bits_head(_vxsfp_int_io_vgu_slide_req_bits_head),
		.io_vxs_slide_req_bits_tail(_vxsfp_int_io_vgu_slide_req_bits_tail),
		.io_vxs_slide_data(_vgu_io_vxs_slide_data),
		.io_vxs_gather_eidx_ready(_vxsfp_int_io_vgu_gather_eidx_ready),
		.io_vxs_gather_eidx_valid(_vgu_io_vxs_gather_eidx_valid),
		.io_vxs_gather_eidx_bits_eidx(_vgu_io_vxs_gather_eidx_bits_eidx),
		.io_vxs_gather_eidx_bits_eg(_vgu_io_vxs_gather_eidx_bits_eg),
		.io_vps_ready(_vgu_io_vps_ready),
		.io_vps_valid(_vps_io_iss_valid & ~_vps_io_iss_bits_vmu),
		.io_vps_bits_slide(_vps_io_iss_bits_slide),
		.io_vps_bits_eidx(_vps_io_iss_bits_eidx),
		.io_vps_bits_rvs2_eew(_vps_io_iss_bits_rvs2_eew),
		.io_vps_bits_sew(_vps_io_iss_bits_sew),
		.io_vps_bits_vmu(_vps_io_iss_bits_vmu),
		.io_vps_bits_vl(_vps_io_iss_bits_vl),
		.io_vps_bits_tail(_vps_io_iss_bits_tail),
		.io_vps_bits_gather_vreg(_vps_io_iss_bits_gather_vreg),
		.io_vps_bits_rvs2_data(_vrf_io_vps_rvs2_resp)
	);
	Arbiter1_ScalarWrite scalar_write_arb(
		.io_in_0_ready(_scalar_write_arb_io_in_0_ready),
		.io_in_0_valid(_vxufp_int_io_scalar_write_valid),
		.io_in_0_bits_data(_vxufp_int_io_scalar_write_bits_data),
		.io_in_0_bits_fp(_vxufp_int_io_scalar_write_bits_fp),
		.io_in_0_bits_size(_vxufp_int_io_scalar_write_bits_size),
		.io_in_0_bits_rd(_vxufp_int_io_scalar_write_bits_rd),
		.io_out_ready(io_scalar_resp_ready),
		.io_out_valid(io_scalar_resp_valid),
		.io_out_bits_data(io_scalar_resp_bits_data),
		.io_out_bits_fp(io_scalar_resp_bits_fp),
		.io_out_bits_size(io_scalar_resp_bits_size),
		.io_out_bits_rd(io_scalar_resp_bits_rd)
	);
	assign io_vmu_lresp_ready = io_vmu_lresp_ready_0;
	assign io_vmu_sdata_valid = _vss_io_iss_valid;
	assign io_vmu_sdata_bits_stmask = (_vss_io_iss_bits_use_stmask ? (((_vss_io_iss_bits_elem_size == 2'h0 ? _io_vmu_sdata_bits_stmask_vm_resp_T[15:0] : 16'h0000) | (_vss_io_iss_bits_elem_size == 2'h1 ? {{2 {_io_vmu_sdata_bits_stmask_vm_resp_T[7]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[6]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[5]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[4]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[3]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[2]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[1]}}, {2 {_io_vmu_sdata_bits_stmask_vm_resp_T[0]}}} : 16'h0000)) | (_vss_io_iss_bits_elem_size == 2'h2 ? {{4 {_io_vmu_sdata_bits_stmask_vm_resp_T[3]}}, {4 {_io_vmu_sdata_bits_stmask_vm_resp_T[2]}}, {4 {_io_vmu_sdata_bits_stmask_vm_resp_T[1]}}, {4 {_io_vmu_sdata_bits_stmask_vm_resp_T[0]}}} : 16'h0000)) | (&_vss_io_iss_bits_elem_size ? {{8 {_io_vmu_sdata_bits_stmask_vm_resp_T[1]}}, {8 {_io_vmu_sdata_bits_stmask_vm_resp_T[0]}}} : 16'h0000) : 16'hffff) & _vss_io_iss_bits_eidx_mask;
	assign io_busy = ((((_vdq_io_deq_valid | _vls_io_busy) | _vss_io_busy) | _vps_io_busy) | _vxsfp_int_io_busy) | _vxufp_int_io_busy;
	assign io_index_access_ready = _vrf_io_frontend_rindex_req_ready & ~(((((((((((((((_vls_io_seq_hazard_valid & |(index_access_eg_oh[63:0] & _vls_io_seq_hazard_bits_wintent)) | (_vxsfp_int_io_seq_hazard_valid & |(index_access_eg_oh[63:0] & _vxsfp_int_io_seq_hazard_bits_wintent))) | (_vxufp_int_io_pipe_hazards_0_valid & ({4'h0, _vxufp_int_io_pipe_hazards_0_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_1_valid & ({4'h0, _vxufp_int_io_pipe_hazards_1_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_2_valid & ({4'h0, _vxufp_int_io_pipe_hazards_2_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_3_valid & ({4'h0, _vxufp_int_io_pipe_hazards_3_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_4_valid & ({4'h0, _vxufp_int_io_pipe_hazards_4_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_5_valid & ({4'h0, _vxufp_int_io_pipe_hazards_5_bits_eg} == index_access_eg))) | (_vxufp_int_io_pipe_hazards_6_valid & ({4'h0, _vxufp_int_io_pipe_hazards_6_bits_eg} == index_access_eg))) | (_vxufp_int_io_iter_hazards_0_valid & ({4'h0, _vxufp_int_io_iter_hazards_0_bits_eg} == index_access_eg))) | (_vxufp_int_io_iter_hazards_1_valid & ({4'h0, _vxufp_int_io_iter_hazards_1_bits_eg} == index_access_eg))) | (_vdq_io_peek_0_valid & ~(((_vdq_io_peek_0_bits_bits[6:0] == 7'h07) | (_vdq_io_peek_0_bits_bits[6:0] == 7'h27)) & _vdq_io_peek_0_bits_bits[5]))) | (_vdq_io_peek_1_valid & ~(((_vdq_io_peek_1_bits_bits[6:0] == 7'h07) | (_vdq_io_peek_1_bits_bits[6:0] == 7'h27)) & _vdq_io_peek_1_bits_bits[5]))) | (_vdq_io_peek_2_valid & ~(((_vdq_io_peek_2_bits_bits[6:0] == 7'h07) | (_vdq_io_peek_2_bits_bits[6:0] == 7'h27)) & _vdq_io_peek_2_bits_bits[5]))) | (_vdq_io_peek_3_valid & ~(((_vdq_io_peek_3_bits_bits[6:0] == 7'h07) | (_vdq_io_peek_3_bits_bits[6:0] == 7'h27)) & _vdq_io_peek_3_bits_bits[5])));
	assign io_index_access_idx = _io_index_access_idx_T_3[63:0] & {{8 {_io_index_access_idx_T_15[7]}}, {8 {_io_index_access_idx_T_15[6]}}, {8 {_io_index_access_idx_T_15[5]}}, {8 {_io_index_access_idx_T_15[4]}}, {8 {_io_index_access_idx_T_15[3]}}, {8 {_io_index_access_idx_T_15[2]}}, {8 {_io_index_access_idx_T_15[1]}}, {8 {_io_index_access_idx_T_15[0]}}};
	assign io_mask_access_ready = _vrf_io_frontend_rmask_req_ready & ~vm_busy;
	assign io_mask_access_mask = _io_mask_access_mask_T_1[0];
	assign io_set_fflags_valid = _vxufp_int_io_set_fflags_valid;
	assign io_set_fflags_bits = (_vxufp_int_io_set_fflags_valid ? _vxufp_int_io_set_fflags_bits : 5'h00);
	assign io_vat_release_0_valid = (vls_io_iss_ready & _vls_io_iss_valid) & _vls_io_iss_bits_tail;
	assign io_vat_release_1_valid = (io_vmu_sdata_ready & _vss_io_iss_valid) & _vss_io_iss_bits_tail;
	assign io_vat_release_2_valid = io_vat_release_2_valid_0;
	assign io_vat_release_2_bits = _vxsfp_int_io_iss_bits_vat;
endmodule
module ram_2x70 (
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
	output wire [69:0] R0_data;
	input W0_addr;
	input W0_en;
	input W0_clk;
	input [69:0] W0_data;
	reg [69:0] Memory [0:1];
	always @(posedge W0_clk)
		if (W0_en & 1'h1)
			Memory[W0_addr] <= W0_data;
	assign R0_data = (R0_en ? Memory[R0_addr] : 70'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
endmodule
module vrf_32x128 (
	R0_addr,
	R0_en,
	R0_clk,
	R0_data,
	R1_addr,
	R1_en,
	R1_clk,
	R1_data,
	R2_addr,
	R2_en,
	R2_clk,
	R2_data,
	R3_addr,
	R3_en,
	R3_clk,
	R3_data,
	R4_addr,
	R4_en,
	R4_clk,
	R4_data,
	R5_addr,
	R5_en,
	R5_clk,
	R5_data,
	W0_addr,
	W0_en,
	W0_clk,
	W0_data,
	W0_mask
);
	input [4:0] R0_addr;
	input R0_en;
	input R0_clk;
	output wire [127:0] R0_data;
	input [4:0] R1_addr;
	input R1_en;
	input R1_clk;
	output wire [127:0] R1_data;
	input [4:0] R2_addr;
	input R2_en;
	input R2_clk;
	output wire [127:0] R2_data;
	input [4:0] R3_addr;
	input R3_en;
	input R3_clk;
	output wire [127:0] R3_data;
	input [4:0] R4_addr;
	input R4_en;
	input R4_clk;
	output wire [127:0] R4_data;
	input [4:0] R5_addr;
	input R5_en;
	input R5_clk;
	output wire [127:0] R5_data;
	input [4:0] W0_addr;
	input W0_en;
	input W0_clk;
	input [127:0] W0_data;
	input [127:0] W0_mask;
	reg [127:0] Memory [0:31];
	always @(posedge W0_clk) begin
		if (W0_en & W0_mask[0])
			Memory[W0_addr][32'h00000000+:1] <= W0_data[0];
		if (W0_en & W0_mask[1])
			Memory[W0_addr][32'h00000001+:1] <= W0_data[1];
		if (W0_en & W0_mask[2])
			Memory[W0_addr][32'h00000002+:1] <= W0_data[2];
		if (W0_en & W0_mask[3])
			Memory[W0_addr][32'h00000003+:1] <= W0_data[3];
		if (W0_en & W0_mask[4])
			Memory[W0_addr][32'h00000004+:1] <= W0_data[4];
		if (W0_en & W0_mask[5])
			Memory[W0_addr][32'h00000005+:1] <= W0_data[5];
		if (W0_en & W0_mask[6])
			Memory[W0_addr][32'h00000006+:1] <= W0_data[6];
		if (W0_en & W0_mask[7])
			Memory[W0_addr][32'h00000007+:1] <= W0_data[7];
		if (W0_en & W0_mask[8])
			Memory[W0_addr][32'h00000008+:1] <= W0_data[8];
		if (W0_en & W0_mask[9])
			Memory[W0_addr][32'h00000009+:1] <= W0_data[9];
		if (W0_en & W0_mask[10])
			Memory[W0_addr][32'h0000000a+:1] <= W0_data[10];
		if (W0_en & W0_mask[11])
			Memory[W0_addr][32'h0000000b+:1] <= W0_data[11];
		if (W0_en & W0_mask[12])
			Memory[W0_addr][32'h0000000c+:1] <= W0_data[12];
		if (W0_en & W0_mask[13])
			Memory[W0_addr][32'h0000000d+:1] <= W0_data[13];
		if (W0_en & W0_mask[14])
			Memory[W0_addr][32'h0000000e+:1] <= W0_data[14];
		if (W0_en & W0_mask[15])
			Memory[W0_addr][32'h0000000f+:1] <= W0_data[15];
		if (W0_en & W0_mask[16])
			Memory[W0_addr][32'h00000010+:1] <= W0_data[16];
		if (W0_en & W0_mask[17])
			Memory[W0_addr][32'h00000011+:1] <= W0_data[17];
		if (W0_en & W0_mask[18])
			Memory[W0_addr][32'h00000012+:1] <= W0_data[18];
		if (W0_en & W0_mask[19])
			Memory[W0_addr][32'h00000013+:1] <= W0_data[19];
		if (W0_en & W0_mask[20])
			Memory[W0_addr][32'h00000014+:1] <= W0_data[20];
		if (W0_en & W0_mask[21])
			Memory[W0_addr][32'h00000015+:1] <= W0_data[21];
		if (W0_en & W0_mask[22])
			Memory[W0_addr][32'h00000016+:1] <= W0_data[22];
		if (W0_en & W0_mask[23])
			Memory[W0_addr][32'h00000017+:1] <= W0_data[23];
		if (W0_en & W0_mask[24])
			Memory[W0_addr][32'h00000018+:1] <= W0_data[24];
		if (W0_en & W0_mask[25])
			Memory[W0_addr][32'h00000019+:1] <= W0_data[25];
		if (W0_en & W0_mask[26])
			Memory[W0_addr][32'h0000001a+:1] <= W0_data[26];
		if (W0_en & W0_mask[27])
			Memory[W0_addr][32'h0000001b+:1] <= W0_data[27];
		if (W0_en & W0_mask[28])
			Memory[W0_addr][32'h0000001c+:1] <= W0_data[28];
		if (W0_en & W0_mask[29])
			Memory[W0_addr][32'h0000001d+:1] <= W0_data[29];
		if (W0_en & W0_mask[30])
			Memory[W0_addr][32'h0000001e+:1] <= W0_data[30];
		if (W0_en & W0_mask[31])
			Memory[W0_addr][32'h0000001f+:1] <= W0_data[31];
		if (W0_en & W0_mask[32])
			Memory[W0_addr][32'h00000020+:1] <= W0_data[32];
		if (W0_en & W0_mask[33])
			Memory[W0_addr][32'h00000021+:1] <= W0_data[33];
		if (W0_en & W0_mask[34])
			Memory[W0_addr][32'h00000022+:1] <= W0_data[34];
		if (W0_en & W0_mask[35])
			Memory[W0_addr][32'h00000023+:1] <= W0_data[35];
		if (W0_en & W0_mask[36])
			Memory[W0_addr][32'h00000024+:1] <= W0_data[36];
		if (W0_en & W0_mask[37])
			Memory[W0_addr][32'h00000025+:1] <= W0_data[37];
		if (W0_en & W0_mask[38])
			Memory[W0_addr][32'h00000026+:1] <= W0_data[38];
		if (W0_en & W0_mask[39])
			Memory[W0_addr][32'h00000027+:1] <= W0_data[39];
		if (W0_en & W0_mask[40])
			Memory[W0_addr][32'h00000028+:1] <= W0_data[40];
		if (W0_en & W0_mask[41])
			Memory[W0_addr][32'h00000029+:1] <= W0_data[41];
		if (W0_en & W0_mask[42])
			Memory[W0_addr][32'h0000002a+:1] <= W0_data[42];
		if (W0_en & W0_mask[43])
			Memory[W0_addr][32'h0000002b+:1] <= W0_data[43];
		if (W0_en & W0_mask[44])
			Memory[W0_addr][32'h0000002c+:1] <= W0_data[44];
		if (W0_en & W0_mask[45])
			Memory[W0_addr][32'h0000002d+:1] <= W0_data[45];
		if (W0_en & W0_mask[46])
			Memory[W0_addr][32'h0000002e+:1] <= W0_data[46];
		if (W0_en & W0_mask[47])
			Memory[W0_addr][32'h0000002f+:1] <= W0_data[47];
		if (W0_en & W0_mask[48])
			Memory[W0_addr][32'h00000030+:1] <= W0_data[48];
		if (W0_en & W0_mask[49])
			Memory[W0_addr][32'h00000031+:1] <= W0_data[49];
		if (W0_en & W0_mask[50])
			Memory[W0_addr][32'h00000032+:1] <= W0_data[50];
		if (W0_en & W0_mask[51])
			Memory[W0_addr][32'h00000033+:1] <= W0_data[51];
		if (W0_en & W0_mask[52])
			Memory[W0_addr][32'h00000034+:1] <= W0_data[52];
		if (W0_en & W0_mask[53])
			Memory[W0_addr][32'h00000035+:1] <= W0_data[53];
		if (W0_en & W0_mask[54])
			Memory[W0_addr][32'h00000036+:1] <= W0_data[54];
		if (W0_en & W0_mask[55])
			Memory[W0_addr][32'h00000037+:1] <= W0_data[55];
		if (W0_en & W0_mask[56])
			Memory[W0_addr][32'h00000038+:1] <= W0_data[56];
		if (W0_en & W0_mask[57])
			Memory[W0_addr][32'h00000039+:1] <= W0_data[57];
		if (W0_en & W0_mask[58])
			Memory[W0_addr][32'h0000003a+:1] <= W0_data[58];
		if (W0_en & W0_mask[59])
			Memory[W0_addr][32'h0000003b+:1] <= W0_data[59];
		if (W0_en & W0_mask[60])
			Memory[W0_addr][32'h0000003c+:1] <= W0_data[60];
		if (W0_en & W0_mask[61])
			Memory[W0_addr][32'h0000003d+:1] <= W0_data[61];
		if (W0_en & W0_mask[62])
			Memory[W0_addr][32'h0000003e+:1] <= W0_data[62];
		if (W0_en & W0_mask[63])
			Memory[W0_addr][32'h0000003f+:1] <= W0_data[63];
		if (W0_en & W0_mask[64])
			Memory[W0_addr][32'h00000040+:1] <= W0_data[64];
		if (W0_en & W0_mask[65])
			Memory[W0_addr][32'h00000041+:1] <= W0_data[65];
		if (W0_en & W0_mask[66])
			Memory[W0_addr][32'h00000042+:1] <= W0_data[66];
		if (W0_en & W0_mask[67])
			Memory[W0_addr][32'h00000043+:1] <= W0_data[67];
		if (W0_en & W0_mask[68])
			Memory[W0_addr][32'h00000044+:1] <= W0_data[68];
		if (W0_en & W0_mask[69])
			Memory[W0_addr][32'h00000045+:1] <= W0_data[69];
		if (W0_en & W0_mask[70])
			Memory[W0_addr][32'h00000046+:1] <= W0_data[70];
		if (W0_en & W0_mask[71])
			Memory[W0_addr][32'h00000047+:1] <= W0_data[71];
		if (W0_en & W0_mask[72])
			Memory[W0_addr][32'h00000048+:1] <= W0_data[72];
		if (W0_en & W0_mask[73])
			Memory[W0_addr][32'h00000049+:1] <= W0_data[73];
		if (W0_en & W0_mask[74])
			Memory[W0_addr][32'h0000004a+:1] <= W0_data[74];
		if (W0_en & W0_mask[75])
			Memory[W0_addr][32'h0000004b+:1] <= W0_data[75];
		if (W0_en & W0_mask[76])
			Memory[W0_addr][32'h0000004c+:1] <= W0_data[76];
		if (W0_en & W0_mask[77])
			Memory[W0_addr][32'h0000004d+:1] <= W0_data[77];
		if (W0_en & W0_mask[78])
			Memory[W0_addr][32'h0000004e+:1] <= W0_data[78];
		if (W0_en & W0_mask[79])
			Memory[W0_addr][32'h0000004f+:1] <= W0_data[79];
		if (W0_en & W0_mask[80])
			Memory[W0_addr][32'h00000050+:1] <= W0_data[80];
		if (W0_en & W0_mask[81])
			Memory[W0_addr][32'h00000051+:1] <= W0_data[81];
		if (W0_en & W0_mask[82])
			Memory[W0_addr][32'h00000052+:1] <= W0_data[82];
		if (W0_en & W0_mask[83])
			Memory[W0_addr][32'h00000053+:1] <= W0_data[83];
		if (W0_en & W0_mask[84])
			Memory[W0_addr][32'h00000054+:1] <= W0_data[84];
		if (W0_en & W0_mask[85])
			Memory[W0_addr][32'h00000055+:1] <= W0_data[85];
		if (W0_en & W0_mask[86])
			Memory[W0_addr][32'h00000056+:1] <= W0_data[86];
		if (W0_en & W0_mask[87])
			Memory[W0_addr][32'h00000057+:1] <= W0_data[87];
		if (W0_en & W0_mask[88])
			Memory[W0_addr][32'h00000058+:1] <= W0_data[88];
		if (W0_en & W0_mask[89])
			Memory[W0_addr][32'h00000059+:1] <= W0_data[89];
		if (W0_en & W0_mask[90])
			Memory[W0_addr][32'h0000005a+:1] <= W0_data[90];
		if (W0_en & W0_mask[91])
			Memory[W0_addr][32'h0000005b+:1] <= W0_data[91];
		if (W0_en & W0_mask[92])
			Memory[W0_addr][32'h0000005c+:1] <= W0_data[92];
		if (W0_en & W0_mask[93])
			Memory[W0_addr][32'h0000005d+:1] <= W0_data[93];
		if (W0_en & W0_mask[94])
			Memory[W0_addr][32'h0000005e+:1] <= W0_data[94];
		if (W0_en & W0_mask[95])
			Memory[W0_addr][32'h0000005f+:1] <= W0_data[95];
		if (W0_en & W0_mask[96])
			Memory[W0_addr][32'h00000060+:1] <= W0_data[96];
		if (W0_en & W0_mask[97])
			Memory[W0_addr][32'h00000061+:1] <= W0_data[97];
		if (W0_en & W0_mask[98])
			Memory[W0_addr][32'h00000062+:1] <= W0_data[98];
		if (W0_en & W0_mask[99])
			Memory[W0_addr][32'h00000063+:1] <= W0_data[99];
		if (W0_en & W0_mask[100])
			Memory[W0_addr][32'h00000064+:1] <= W0_data[100];
		if (W0_en & W0_mask[101])
			Memory[W0_addr][32'h00000065+:1] <= W0_data[101];
		if (W0_en & W0_mask[102])
			Memory[W0_addr][32'h00000066+:1] <= W0_data[102];
		if (W0_en & W0_mask[103])
			Memory[W0_addr][32'h00000067+:1] <= W0_data[103];
		if (W0_en & W0_mask[104])
			Memory[W0_addr][32'h00000068+:1] <= W0_data[104];
		if (W0_en & W0_mask[105])
			Memory[W0_addr][32'h00000069+:1] <= W0_data[105];
		if (W0_en & W0_mask[106])
			Memory[W0_addr][32'h0000006a+:1] <= W0_data[106];
		if (W0_en & W0_mask[107])
			Memory[W0_addr][32'h0000006b+:1] <= W0_data[107];
		if (W0_en & W0_mask[108])
			Memory[W0_addr][32'h0000006c+:1] <= W0_data[108];
		if (W0_en & W0_mask[109])
			Memory[W0_addr][32'h0000006d+:1] <= W0_data[109];
		if (W0_en & W0_mask[110])
			Memory[W0_addr][32'h0000006e+:1] <= W0_data[110];
		if (W0_en & W0_mask[111])
			Memory[W0_addr][32'h0000006f+:1] <= W0_data[111];
		if (W0_en & W0_mask[112])
			Memory[W0_addr][32'h00000070+:1] <= W0_data[112];
		if (W0_en & W0_mask[113])
			Memory[W0_addr][32'h00000071+:1] <= W0_data[113];
		if (W0_en & W0_mask[114])
			Memory[W0_addr][32'h00000072+:1] <= W0_data[114];
		if (W0_en & W0_mask[115])
			Memory[W0_addr][32'h00000073+:1] <= W0_data[115];
		if (W0_en & W0_mask[116])
			Memory[W0_addr][32'h00000074+:1] <= W0_data[116];
		if (W0_en & W0_mask[117])
			Memory[W0_addr][32'h00000075+:1] <= W0_data[117];
		if (W0_en & W0_mask[118])
			Memory[W0_addr][32'h00000076+:1] <= W0_data[118];
		if (W0_en & W0_mask[119])
			Memory[W0_addr][32'h00000077+:1] <= W0_data[119];
		if (W0_en & W0_mask[120])
			Memory[W0_addr][32'h00000078+:1] <= W0_data[120];
		if (W0_en & W0_mask[121])
			Memory[W0_addr][32'h00000079+:1] <= W0_data[121];
		if (W0_en & W0_mask[122])
			Memory[W0_addr][32'h0000007a+:1] <= W0_data[122];
		if (W0_en & W0_mask[123])
			Memory[W0_addr][32'h0000007b+:1] <= W0_data[123];
		if (W0_en & W0_mask[124])
			Memory[W0_addr][32'h0000007c+:1] <= W0_data[124];
		if (W0_en & W0_mask[125])
			Memory[W0_addr][32'h0000007d+:1] <= W0_data[125];
		if (W0_en & W0_mask[126])
			Memory[W0_addr][32'h0000007e+:1] <= W0_data[126];
		if (W0_en & W0_mask[127])
			Memory[W0_addr][32'h0000007f+:1] <= W0_data[127];
	end
	assign R0_data = (R0_en ? Memory[R0_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
	assign R1_data = (R1_en ? Memory[R1_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
	assign R2_data = (R2_en ? Memory[R2_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
	assign R3_data = (R3_en ? Memory[R3_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
	assign R4_data = (R4_en ? Memory[R4_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
	assign R5_data = (R5_en ? Memory[R5_addr] : 128'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx);
endmodule
