module axis_slave (
    input  wire       ACLK,
    input  wire       ARESETn,


    input  wire [7:0] TDATA,
    input  wire       TVALID,
    input  wire       TLAST,
    output reg        TREADY,

    output reg  [7:0] received_count,
    output reg  [7:0] last_data,
    output reg        packet_done
);

    always @(posedge ACLK) begin

        if (!ARESETn) begin
            TREADY  <= 1'b0;
            received_count <= 8'd0;
            last_data   <= 8'd0;
            packet_done <= 1'b0;
        end

        else begin

            // backpressure pattern ..... alternate between ready and not ready.
            TREADY <= ~TREADY;

            // only successful transfers counted
            if (TVALID && TREADY) begin
                received_count <= received_count + 1'b1;
                last_data <= TDATA;

                if (TLAST)
                    packet_done <= 1'b1;
    end
    end
    end

endmodule
