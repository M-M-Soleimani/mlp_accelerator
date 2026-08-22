LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE std.textio.ALL;
USE ieee.std_logic_textio.ALL;

----------------------------------------------------------------------------
-- weight_rom
--
-- Generic, synthesizable single-port ROM used to store quantized
-- weights or biases. Contents are loaded from a plain-text hex file
-- (one zero-padded two's-complement word per line) at elaboration
-- time, so the same entity is reused for w1 / b1 / w2 / b2, for any
-- precision (INT8 / INT16), by only changing generics.
--
-- File format:
--
--     01
--     ff
--     ff
--     ...
--
-- (one line per address, DATA_WIDTH/4 hex digits per line)
--
-- Address layout for weight matrices (see export_vhdl_mem.py):
--
--     address = neuron_index * INPUT_COUNT + input_index
--
-- so that a single neuron's weights are contiguous and can be
-- streamed with a simple up-counter.
----------------------------------------------------------------------------

ENTITY weight_rom IS

    GENERIC (

        --------------------------------------------------------------------
        -- Word width.
        --
        --     INT8  -> 8
        --     INT16 -> 16
        --------------------------------------------------------------------

        DATA_WIDTH : POSITIVE := 8;
        --------------------------------------------------------------------
        -- Number of words stored in this ROM.
        --
        -- Examples (see export_vhdl_mem.py print-out):
        --
        --     w1 -> 16 * 784 = 12544
        --     b1 -> 16
        --     w2 -> 10 * 16  = 160
        --     b2 -> 10
        --------------------------------------------------------------------

        DEPTH : POSITIVE := 12544;
        --------------------------------------------------------------------
        -- Path to the .mem hex file, relative to the simulator /
        -- synthesizer working directory.
        --------------------------------------------------------------------

        INIT_FILE : STRING := "w1_int8.mem"

    );
    PORT (

        clk : IN STD_LOGIC;
        --------------------------------------------------------------------
        -- Registered (synchronous) read address / data, matching
        -- standard BRAM inference templates.
        --------------------------------------------------------------------

        addr : IN NATURAL RANGE 0 TO DEPTH - 1;

        data : OUT signed(DATA_WIDTH - 1 DOWNTO 0)

    );

END ENTITY weight_rom;

ARCHITECTURE rtl OF weight_rom IS

    ----------------------------------------------------------------------
    -- ROM storage type.
    ----------------------------------------------------------------------

    TYPE rom_array_t IS ARRAY (0 TO DEPTH - 1) OF signed(DATA_WIDTH - 1 DOWNTO 0);

    ----------------------------------------------------------------------
    -- Read the hex file and build the initial ROM contents.
    --
    -- Marked impure because it performs file I/O; this is the
    -- standard, tool-supported way (Vivado / Quartus / ModelSim) to
    -- initialize a synthesizable ROM/BRAM from an external file.
    ----------------------------------------------------------------------

    IMPURE FUNCTION init_rom_from_file(
        file_name : STRING
    ) RETURN rom_array_t IS

        FILE rom_file : text OPEN read_mode IS file_name;

        VARIABLE rom_line : line;

        VARIABLE rom_data : rom_array_t;

        VARIABLE word_bits : STD_LOGIC_VECTOR(DATA_WIDTH - 1 DOWNTO 0);

    BEGIN

        FOR i IN 0 TO DEPTH - 1 LOOP

            ASSERT NOT endfile(rom_file)
            REPORT "weight_rom: " & file_name &
                " has fewer than DEPTH lines."
                SEVERITY failure;

            readline(rom_file, rom_line);

            hread(rom_line, word_bits);

            rom_data(i) := signed(word_bits);

        END LOOP;

        RETURN rom_data;

    END FUNCTION init_rom_from_file;

    ----------------------------------------------------------------------
    -- ROM contents, initialized once at elaboration.
    ----------------------------------------------------------------------

    SIGNAL rom : rom_array_t := init_rom_from_file(INIT_FILE);

BEGIN

    --------------------------------------------------------------------------
    -- Generic parameter validation.
    --------------------------------------------------------------------------

    ASSERT DATA_WIDTH >= 2
    REPORT "weight_rom: DATA_WIDTH must be at least 2."
        SEVERITY failure;
    ASSERT DATA_WIDTH MOD 4 = 0
    REPORT "weight_rom: DATA_WIDTH must be a multiple of 4 (hex words)."
        SEVERITY failure;

    --------------------------------------------------------------------------
    -- Synchronous read (matches standard BRAM read-through template).
    --------------------------------------------------------------------------

    PROCESS (clk)
    BEGIN

        IF rising_edge(clk) THEN

            data <= rom(addr);

        END IF;

    END PROCESS;

END ARCHITECTURE rtl;
