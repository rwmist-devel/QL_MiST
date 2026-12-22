//
// rtc_ql.sv - the time of the MiST firmware (BCD, user_io "rtc") in seconds since 1970, as
// the zx8302 of the MiSTer core wants it. secs[32] changes when there is a new value: once
// after each reset, then the clock of the QL goes on alone.
//
// Shaeon (Carlos Palmero) for rwmist-devel. GPL v3 or later.
//
module rtc_ql
(
	input             clk,
	input             reset,
	input      [63:0] bcd,       // {flag, weekday, year, month, day, hour, minute, second}
	output reg [32:0] secs = 33'd0
);

function [6:0] bin(input [7:0] b);
	bin = {b[7:4], 3'd0} + {2'd0, b[7:4], 1'b0} + {3'd0, b[3:0]};
endfunction

reg [63:0] last = 64'd0;
reg  [9:0] quiet = 10'd0;
reg        done = 1'b0;
reg  [2:0] st = 3'd0;
reg  [1:0] pace = 2'd0;          // a step each 4 clocks: the .sdc counts on it
reg [31:0] acc;
reg  [6:0] y, mo, d, h, mi, s;

reg [8:0] mdays;                // days before the month
always @(*) case (mo[3:0])
	4'd2:  mdays = 9'd31;   4'd3:  mdays = 9'd59;   4'd4:  mdays = 9'd90;
	4'd5:  mdays = 9'd120;  4'd6:  mdays = 9'd151;  4'd7:  mdays = 9'd181;
	4'd8:  mdays = 9'd212;  4'd9:  mdays = 9'd243;  4'd10: mdays = 9'd273;
	4'd11: mdays = 9'd304;  4'd12: mdays = 9'd334;  default: mdays = 9'd0;
endcase
wire [6:0] y3   = y + 7'd3;
wire       leap = (y[1:0] == 2'd0) && (mo > 7'd2);

always @(posedge clk) begin
	last <= bcd;
	if (bcd != last) quiet <= 10'd0;                 // it comes byte by byte
	else if (!(&quiet)) quiet <= quiet + 10'd1;

	pace <= pace + 2'd1;
	if (&pace) case (st)
	3'd0: if ((&quiet) && !done && last[63:56] == 8'h40) begin
		s  <= bin(last[7:0]);    mi <= bin(last[15:8]);   h <= bin(last[23:16]);
		d  <= bin(last[31:24]);  mo <= bin(last[39:32]);  y <= bin(last[47:40]);
		st <= 3'd1;
	end
	// days from 1970 (10957 up to 2000)
	3'd1: begin acc <= 32'd10956 + {25'd0, d} + {23'd0, mdays} + {31'd0, leap} + {27'd0, y3[6:2]}; st <= 3'd2; end
	3'd2: begin acc <= acc + {17'd0, y, 8'd0} + {19'd0, y, 6'd0} + {20'd0, y, 5'd0} + {22'd0, y, 3'd0} + {23'd0, y, 2'd0} + {25'd0, y}; st <= 3'd3; end
	3'd3: begin acc <= {acc[27:0], 4'd0} + {acc[28:0], 3'd0} + {25'd0, h};  st <= 3'd4; end
	3'd4: begin acc <= {acc[25:0], 6'd0} - {acc[29:0], 2'd0} + {25'd0, mi}; st <= 3'd5; end
	3'd5: begin acc <= {acc[25:0], 6'd0} - {acc[29:0], 2'd0} + {25'd0, s};  st <= 3'd6; end
	default: begin secs <= {~secs[32], acc}; done <= 1'b1; st <= 3'd0; end
	endcase
	if (reset) done <= 1'b0;
end

endmodule
