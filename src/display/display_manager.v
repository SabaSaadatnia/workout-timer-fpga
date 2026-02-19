module display_manager(
    input clk, rst,
    input [1:0] state_code,
    input [8:0] round_idx, T,
    input [7:0] secs_left,
    input [2:0] W, [1:0] Cal, MET,
    input G,
    output [7:0] seg_data,
    output [4:0] seg_sel,
    output LCD_RS, LCD_E, LCD_RW,
    output [7:0] LCD_D
);
    // 7-Segment logic
    wire [3:0] r_t, r_o, s_t, s_o;
    wire [8:0] display_round = (state_code == 2'd1 || state_code == 2'd2) ? round_idx + 1 : round_idx;
    
    num_to_digits rd(display_round[7:0], r_t, r_o);
    num_to_digits sd(secs_left, s_t, s_o);

    seven_segment sev(.clk(clk), .d3(r_t), .d2(r_o), .d1(s_t), .d0(s_o), .seg_data(seg_data), .seg_sel(seg_sel));

    // LCD logic
    wire ce_1ms;
    CePulse_1kHz pulse(.clk(clk), .rst(rst), .ce(ce_1ms));
    
    wire [127:0] l1, l2;
    LCD_UI_Composer composer(.state_code(state_code), .W(W), .Cal_in(Cal), .MET_in(MET), .G(G),
                             .T_preview(T), .T_locked(T), .currentExercise(round_idx),
                             .sec_disp(secs_left), .line1(l1), .line2(l2));

    LCD1602_8bit_CE driver(.clk(clk), .rst(rst), .ce_1ms(ce_1ms), .line1(l1), .line2(l2),
                          .lcd_rs(LCD_RS), .lcd_e(LCD_E), .lcd_rw(LCD_RW), .lcd_d(LCD_D));
endmodule