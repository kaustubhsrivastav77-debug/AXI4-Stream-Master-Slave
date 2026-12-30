module axis_master (
    input  wire ACLK,
    input  wire ARESETn,

    output reg  [7:0] TDATA,
    output reg  TVALID,
    output reg  TLAST,
    input  wire TREADY,
  
    output reg done
);

    reg [1:0] index;

    always @(posedge ACLK) begin

        if (!ARESETn) begin
            TDATA  <= 8'd0;
            TVALID <= 1'b0;
            TLAST  <= 1'b0;
            index  <= 2'd0;
            done   <= 1'b0;
        end

        else begin

            if (!TVALID && !done) begin
                TVALID <= 1'b1;
                TDATA  <= 8'd10;
                TLAST  <= 1'b0;
                index  <= 2'd0;
            end
           
            else if (TVALID && TREADY) begin

                if (index == 2'd3) begin
                    // Transfer containing 40 has completed.
                    TVALID <= 1'b0;
                    TLAST  <= 1'b0;
                    done   <= 1'b1;
                end

                else begin
                    index <= index + 1'b1;

                    case (index + 1'b1)
                        2'd1: TDATA <= 8'd20;
                        2'd2: TDATA <= 8'd30;
                        2'd3: TDATA <= 8'd40;
                    endcase

                    //final transfer.
                    if (index == 2'd2)
                        TLAST <= 1'b1;
    end
    end
    end
    end

endmodule
