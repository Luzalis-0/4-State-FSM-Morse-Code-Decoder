module morse_decoder (
    input  wire       clk,
    input  wire       rst,
    input  wire       morse_in,
    output reg  [7:0] letter,
    output reg        done
);
    localparam [1:0] S_IDLE  = 2'd0;
    localparam [1:0] S_PULSE = 2'd1;
    localparam [1:0] S_GAP   = 2'd2;
    localparam [1:0] S_DONE  = 2'd3;

    reg [1:0] state;
    reg [3:0] pulse_cnt;
    reg [3:0] gap_cnt;
    reg [2:0] sym_cnt;
    reg       s0, s1, s2, s3;
    reg       sym_val;

    always @(posedge clk) begin
        if (rst) begin
            state     <= S_IDLE;
            pulse_cnt <= 4'd0;
            gap_cnt   <= 4'd0;
            sym_cnt   <= 3'd0;
            s0 <= 1'b0; s1 <= 1'b0; s2 <= 1'b0; s3 <= 1'b0;
            letter    <= 8'd32; // space
            done      <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                S_IDLE: begin
                    pulse_cnt <= 4'd0;
                    gap_cnt   <= 4'd0;
                    if (morse_in == 1'b1) begin
                        pulse_cnt <= 4'd1;
                        state     <= S_PULSE;
                    end
                end

                S_PULSE: begin
                    if (morse_in == 1'b1) begin
                        if (pulse_cnt < 4'd15) pulse_cnt <= pulse_cnt + 4'd1;
                    end else begin
                        if (pulse_cnt >= 4'd3) sym_val = 1'b1; // dash
                        else                   sym_val = 1'b0; // dot

                        if (sym_cnt == 3'd0) s0 <= sym_val;
                        if (sym_cnt == 3'd1) s1 <= sym_val;
                        if (sym_cnt == 3'd2) s2 <= sym_val;
                        if (sym_cnt == 3'd3) s3 <= sym_val;
                        if (sym_cnt <  3'd4) sym_cnt <= sym_cnt + 3'd1;

                        pulse_cnt <= 4'd0;
                        gap_cnt   <= 4'd1;
                        state     <= S_GAP;
                    end
                end

                S_GAP: begin
                    if (morse_in == 1'b1) begin
                        pulse_cnt <= 4'd1;
                        state     <= S_PULSE;
                    end else begin
                        if (gap_cnt < 4'd15) gap_cnt <= gap_cnt + 4'd1;

                        if ((gap_cnt >= 4'd3) && (sym_cnt > 3'd0)) begin
                            letter <= "?";
                            if (sym_cnt == 3'd1 && s0 == 1'b0) letter <= "E";
                            if (sym_cnt == 3'd1 && s0 == 1'b1) letter <= "T";
                            if (sym_cnt == 3'd2 && s0 == 1'b0 && s1 == 1'b0) letter <= "I";
                            if (sym_cnt == 3'd2 && s0 == 1'b0 && s1 == 1'b1) letter <= "A";
                            if (sym_cnt == 3'd2 && s0 == 1'b1 && s1 == 1'b0) letter <= "N";
                            if (sym_cnt == 3'd2 && s0 == 1'b1 && s1 == 1'b1) letter <= "M";
                            if (sym_cnt == 3'd3 && s0 == 1'b0 && s1 == 1'b0 && s2 == 1'b0) letter <= "S";
                            if (sym_cnt == 3'd3 && s0 == 1'b1 && s1 == 1'b1 && s2 == 1'b1) letter <= "O";
                            if (sym_cnt == 3'd4 && s0 == 1'b0 && s1 == 1'b0 && s2 == 1'b0 && s3 == 1'b0) letter <= "H";
                            if (sym_cnt == 3'd4 && s0 == 1'b0 && s1 == 1'b1 && s2 == 1'b0 && s3 == 1'b0) letter <= "L";

                            done  <= 1'b1;
                            state <= S_DONE;
                        end
                    end
                end

                S_DONE: begin
                    sym_cnt <= 3'd0;
                    gap_cnt <= 4'd0;
                    s0 <= 1'b0; s1 <= 1'b0; s2 <= 1'b0; s3 <= 1'b0;
                    if (morse_in == 1'b1) begin
                        pulse_cnt <= 4'd1;
                        state     <= S_PULSE;
                    end else begin
                        state <= S_IDLE;
                    end
                end
            endcase
        end
    end
endmodule
