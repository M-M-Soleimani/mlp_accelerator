LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

----------------------------------------------------------------------------
-- tb_weight_rom
--
-- Sanity-checks weight_rom against known values from
-- weights_quantized/int8/w1.npy (neuron 0, transposed / neuron-major
-- layout, see export_vhdl_mem.py):
--
--     neuron 0, inputs 0..4 = [1, -1, -1, -1, -1]
--
-- Run this from the vhdl/ directory so the relative INIT_FILE path
-- ("mem/w1_int8.mem") resolves correctly, or adjust INIT_FILE below
-- to an absolute path.
----------------------------------------------------------------------------

ENTITY tb_weight_rom IS
END ENTITY tb_weight_rom;

ARCHITECTURE sim OF tb_weight_rom IS

    CONSTANT DATA_WIDTH : POSITIVE := 8;
    CONSTANT DEPTH : POSITIVE := 16 * 784;
    CONSTANT CLK_PERIOD : TIME := 10 ns;

    SIGNAL clk : STD_LOGIC := '0';
    SIGNAL addr : NATURAL RANGE 0 TO DEPTH - 1 := 0;
    SIGNAL data : signed(DATA_WIDTH - 1 DOWNTO 0);

    SIGNAL sim_done : BOOLEAN := false;

BEGIN

    dut : ENTITY work.weight_rom
        GENERIC MAP(
            DATA_WIDTH => DATA_WIDTH,
            DEPTH => DEPTH,
            INIT_FILE => "mem/w1_int8.mem"
        )
        PORT MAP(
            clk => clk,
            addr => addr,
            data => data
        );

    clk_process : PROCESS
    BEGIN
        WHILE NOT sim_done LOOP
            clk <= '0';
            WAIT FOR CLK_PERIOD / 2;
            clk <= '1';
            WAIT FOR CLK_PERIOD / 2;
        END LOOP;
        WAIT;
    END PROCESS;

    stimulus : PROCESS

        TYPE expected_array_t IS ARRAY (0 TO 4) OF INTEGER;

        -- neuron 0, inputs 0..4 (see docstring above)
        CONSTANT expected : expected_array_t := (1, -1, -1, -1, -1);

    BEGIN

        WAIT UNTIL rising_edge(clk);

        FOR i IN 0 TO 4 LOOP

            addr <= i;

            WAIT UNTIL rising_edge(clk);
            -- Registered ROM: data for this address is valid one
            -- cycle after addr is applied.
            WAIT UNTIL rising_edge(clk);

            ASSERT to_integer(data) = expected(i)
            REPORT "tb_weight_rom: mismatch at address " &
                INTEGER'image(i) &
                " expected " & INTEGER'image(expected(i)) &
                " got " & INTEGER'image(to_integer(data))
                SEVERITY error;

            REPORT "addr=" & INTEGER'image(i) &
                " data=" & INTEGER'image(to_integer(data));

        END LOOP;

        REPORT "tb_weight_rom: test completed.";

        sim_done <= true;

        WAIT;

    END PROCESS;

END ARCHITECTURE sim;
