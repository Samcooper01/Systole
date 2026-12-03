// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb.h for the primary calling header

#include "Vtb__pch.h"
#include "Vtb___024root.h"

VlCoroutine Vtb___024root___eval_initial__TOP__Vtiming__0(Vtb___024root* vlSelf);

void Vtb___024root___eval_initial(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_initial\n"); );
    // Body
    Vtb___024root___eval_initial__TOP__Vtiming__0(vlSelf);
}

VL_INLINE_OPT VlCoroutine Vtb___024root___eval_initial__TOP__Vtiming__0(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_initial__TOP__Vtiming__0\n"); );
    // Init
    IData/*31:0*/ tb__DOT__i;
    tb__DOT__i = 0;
    IData/*31:0*/ tb__DOT__f;
    tb__DOT__f = 0;
    VlWide<3>/*95:0*/ __Vtemp_1;
    // Body
    __Vtemp_1[0U] = 0x2e747874U;
    __Vtemp_1[1U] = 0x5f6f7574U;
    __Vtemp_1[2U] = 0x636f6e76U;
    tb__DOT__f = VL_FOPEN_NN(VL_CVT_PACK_STR_NW(3, __Vtemp_1)
                             , std::string{"w"});
    ;
    tb__DOT__i = 0U;
    while (VL_GTS_III(32, 0x100000U, tb__DOT__i)) {
        vlSelf->tb__DOT__x = (0xfffffU & tb__DOT__i);
        co_await vlSelf->__VdlySched.delay(1ULL, nullptr, 
                                           "tb.sv", 
                                           7);
        VL_FWRITEF_NX(tb__DOT__f,"%0d %0#\n",0,20,vlSelf->tb__DOT__x,
                      16,(IData)(vlSelf->tb__DOT__y));
        tb__DOT__i = ((IData)(1U) + tb__DOT__i);
    }
    VL_FCLOSE_I(tb__DOT__f); VL_FINISH_MT("tb.sv", 8, "");
}

VL_INLINE_OPT void Vtb___024root___act_sequent__TOP__0(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___act_sequent__TOP__0\n"); );
    // Init
    IData/*19:0*/ tb__DOT__dut__DOT__mag;
    tb__DOT__dut__DOT__mag = 0;
    CData/*4:0*/ tb__DOT__dut__DOT__lead;
    tb__DOT__dut__DOT__lead = 0;
    IData/*19:0*/ tb__DOT__dut__DOT__norm;
    tb__DOT__dut__DOT__norm = 0;
    SData/*10:0*/ tb__DOT__dut__DOT__frac_r;
    tb__DOT__dut__DOT__frac_r = 0;
    CData/*5:0*/ tb__DOT__dut__DOT__exp_r;
    tb__DOT__dut__DOT__exp_r = 0;
    // Body
    tb__DOT__dut__DOT__mag = (0xfffffU & ((0x80000U 
                                           & vlSelf->tb__DOT__x)
                                           ? ((IData)(1U) 
                                              + (~ vlSelf->tb__DOT__x))
                                           : vlSelf->tb__DOT__x));
    tb__DOT__dut__DOT__lead = 0U;
    if ((1U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0U;
    }
    if ((2U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 1U;
    }
    if ((4U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 2U;
    }
    if ((8U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 3U;
    }
    if ((0x10U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 4U;
    }
    if ((0x20U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 5U;
    }
    if ((0x40U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 6U;
    }
    if ((0x80U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 7U;
    }
    if ((0x100U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 8U;
    }
    if ((0x200U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 9U;
    }
    if ((0x400U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xaU;
    }
    if ((0x800U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xbU;
    }
    if ((0x1000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xcU;
    }
    if ((0x2000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xdU;
    }
    if ((0x4000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xeU;
    }
    if ((0x8000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0xfU;
    }
    if ((0x10000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0x10U;
    }
    if ((0x20000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0x11U;
    }
    if ((0x40000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0x12U;
    }
    if ((0x80000U & tb__DOT__dut__DOT__mag)) {
        tb__DOT__dut__DOT__lead = 0x13U;
    }
    tb__DOT__dut__DOT__norm = (0xfffffU & (tb__DOT__dut__DOT__mag 
                                           << (0x1fU 
                                               & ((IData)(0x13U) 
                                                  - (IData)(tb__DOT__dut__DOT__lead)))));
    tb__DOT__dut__DOT__frac_r = (0x7ffU & ((0x3ffU 
                                            & (tb__DOT__dut__DOT__norm 
                                               >> 9U)) 
                                           + (1U & 
                                              ((tb__DOT__dut__DOT__norm 
                                                >> 8U) 
                                               & ((0U 
                                                   != 
                                                   (0xffU 
                                                    & (tb__DOT__dut__DOT__mag 
                                                       << 
                                                       (0x1fU 
                                                        & ((IData)(0x13U) 
                                                           - (IData)(tb__DOT__dut__DOT__lead)))))) 
                                                  | (tb__DOT__dut__DOT__norm 
                                                     >> 9U))))));
    tb__DOT__dut__DOT__exp_r = (0x3fU & ((IData)(0xfU) 
                                         + ((IData)(tb__DOT__dut__DOT__lead) 
                                            + (1U & 
                                               ((IData)(tb__DOT__dut__DOT__frac_r) 
                                                >> 0xaU)))));
    vlSelf->tb__DOT__y = ((0U == tb__DOT__dut__DOT__mag)
                           ? 0U : ((0x1fU <= (IData)(tb__DOT__dut__DOT__exp_r))
                                    ? (0x7c00U | (0x8000U 
                                                  & (vlSelf->tb__DOT__x 
                                                     >> 4U)))
                                    : ((0x8000U & (vlSelf->tb__DOT__x 
                                                   >> 4U)) 
                                       | ((0x7c00U 
                                           & ((IData)(tb__DOT__dut__DOT__exp_r) 
                                              << 0xaU)) 
                                          | (0x3ffU 
                                             & (IData)(tb__DOT__dut__DOT__frac_r))))));
}

void Vtb___024root___eval_act(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_act\n"); );
    // Body
    if ((1ULL & vlSelf->__VactTriggered.word(0U))) {
        Vtb___024root___act_sequent__TOP__0(vlSelf);
    }
}

void Vtb___024root___eval_nba(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_nba\n"); );
    // Body
    if ((1ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb___024root___act_sequent__TOP__0(vlSelf);
    }
}

void Vtb___024root___timing_resume(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___timing_resume\n"); );
    // Body
    if ((1ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VdlySched.resume();
    }
}

void Vtb___024root___eval_triggers__act(Vtb___024root* vlSelf);

bool Vtb___024root___eval_phase__act(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_phase__act\n"); );
    // Init
    VlTriggerVec<1> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vtb___024root___eval_triggers__act(vlSelf);
    __VactExecute = vlSelf->__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelf->__VactTriggered, vlSelf->__VnbaTriggered);
        vlSelf->__VnbaTriggered.thisOr(vlSelf->__VactTriggered);
        Vtb___024root___timing_resume(vlSelf);
        Vtb___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtb___024root___eval_phase__nba(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_phase__nba\n"); );
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelf->__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vtb___024root___eval_nba(vlSelf);
        vlSelf->__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb___024root___dump_triggers__nba(Vtb___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb___024root___dump_triggers__act(Vtb___024root* vlSelf);
#endif  // VL_DEBUG

void Vtb___024root___eval(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval\n"); );
    // Init
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY((0x64U < __VnbaIterCount))) {
#ifdef VL_DEBUG
            Vtb___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("tb.sv", 2, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelf->__VactIterCount = 0U;
        vlSelf->__VactContinue = 1U;
        while (vlSelf->__VactContinue) {
            if (VL_UNLIKELY((0x64U < vlSelf->__VactIterCount))) {
#ifdef VL_DEBUG
                Vtb___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("tb.sv", 2, "", "Active region did not converge.");
            }
            vlSelf->__VactIterCount = ((IData)(1U) 
                                       + vlSelf->__VactIterCount);
            vlSelf->__VactContinue = 0U;
            if (Vtb___024root___eval_phase__act(vlSelf)) {
                vlSelf->__VactContinue = 1U;
            }
        }
        if (Vtb___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vtb___024root___eval_debug_assertions(Vtb___024root* vlSelf) {
    (void)vlSelf;  // Prevent unused variable warning
    Vtb__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb___024root___eval_debug_assertions\n"); );
}
#endif  // VL_DEBUG
