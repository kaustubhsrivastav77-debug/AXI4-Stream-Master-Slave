`timescale 1ns / 1ps

module tb_axis;

    reg ACLK;
    reg ARESETn;

    wire [7:0] TDATA;
    wire TVALID;
    wire TREADY;
    wire TLAST;

    wire master_done;

    wire [7:0] received_count;
    wire [7:0] last_data;
    wire packet_done;

    // AXI4-Stream Master
    axis_master master (
        .ACLK(ACLK),
        .ARESETn(ARESETn),
        .TDATA(TDATA),
        .TVALID(TVALID),
        .TREADY(TREADY),
        .TLAST(TLAST),
        .done(master_done)
    );

    // AXI4-Stream Slave
    axis_slave slave (
        .ACLK(ACLK),
        .ARESETn(ARESETn),
        .TDATA(TDATA),
        .TVALID(TVALID),
        .TREADY(TREADY),
        .TLAST(TLAST),
        .received_count(received_count),
        .last_data(last_data),
        .packet_done(packet_done)
    );

    // 10 ns clock period
    initial begin
        ACLK = 1'b0;
        forever #5 ACLK = ~ACLK;
    end

    // Reset
    initial begin
        ARESETn = 1'b0;

        repeat (3) @(negedge ACLK);

        ARESETn = 1'b1;
    end

    // Monitor successful transfers
    always @(posedge ACLK) begin
        if (ARESETn && TVALID && TREADY) begin
            $display(
                "Time=%0t | DATA=%0d | TLAST=%b",
                $time, TDATA, TLAST
            );
        end
    end

    // End simulation after completion
    initial begin
        wait (master_done);

        // Allow final nonblocking updates to settle.
        @(negedge ACLK);

        $display("--------------------------------");
        $display("Master done       = %b", master_done);
        $display("Received transfers= %0d", received_count);
        $display("Last received data= %0d", last_data);
        $display("Packet completed  = %b", packet_done);
        $display("--------------------------------");

        if (received_count == 4 &&
            last_data == 40 &&
            packet_done == 1'b1) begin

            $display("TEST PASSED");

        end
        else begin
            $display("TEST FAILED");
        end

        $finish;
    end

    // Safety timeout
    initial begin
        #1000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
