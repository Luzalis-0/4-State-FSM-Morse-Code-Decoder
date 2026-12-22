module tb_morse_decoder;
    reg        clk;
    reg        rst;
    reg        morse_in;
    wire [7:0] letter;
    wire       done;

    morse_decoder dut (
        .clk(clk),
        .rst(rst),
        .morse_in(morse_in),
        .letter(letter),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;
    // Separate block (outside initial)
    always @(posedge clk) begin
        if (done) begin
            $display("t=%0t decoded: %s", $time, letter);
        end
    end
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_morse_decoder);


        rst = 1; morse_in = 0; #10;
        rst = 0;               #10;

        // HI -> H (....), I (..)
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #40;

        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #60;

        // HELLO -> H (....), E (.), L (.-..), L (.-..), O (---)
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #40;

        morse_in = 1; #10; morse_in = 0; #40;

        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #30; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #40;

        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #30; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #10;
        morse_in = 1; #10; morse_in = 0; #40;

        morse_in = 1; #30; morse_in = 0; #10;
        morse_in = 1; #30; morse_in = 0; #10;
        morse_in = 1; #30; morse_in = 0; #50;

        $finish;
    end
endmodule
