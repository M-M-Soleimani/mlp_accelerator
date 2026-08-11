LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

USE work.fixed_point_pkg.ALL;
ENTITY mac_unit IS

    GENERIC (

        ----------------------------------------------------------------------
        -- Input / weight width.
        --
        -- INT8  -> 8
        -- INT16 -> 16
        ----------------------------------------------------------------------

        DATA_WIDTH : POSITIVE := 8;

        ----------------------------------------------------------------------
        -- Number of fractional bits.
        --
        -- INT8  -> Q(4,4)
        -- INT16 -> Q(8,8)
        ----------------------------------------------------------------------

        FRACTIONAL_BITS : NATURAL := 4;

        ----------------------------------------------------------------------
        -- Accumulator width.
        --
        -- Supported project configurations:
        --
        -- INT8_ACC16
        -- INT8_ACC32
        -- INT16_ACC16
        -- INT16_ACC32
        ----------------------------------------------------------------------

        ACC_WIDTH : POSITIVE := 32;

        ----------------------------------------------------------------------
        -- Overflow behavior.
        --
        -- SATURATE:
        --     Clamp to minimum / maximum.
        --
        -- WRAP:
        --     Keep lower bits.
        ----------------------------------------------------------------------

        OVERFLOW_MODE : overflow_mode_t := SATURATE

    );
    PORT (

        ----------------------------------------------------------------------
        -- Clock and reset.
        ----------------------------------------------------------------------

        clk : IN STD_LOGIC;
        rst : IN STD_LOGIC;

        ----------------------------------------------------------------------
        -- Control signals.
        ----------------------------------------------------------------------

        enable : IN STD_LOGIC;
        clear_acc : IN STD_LOGIC;
        load_bias : IN STD_LOGIC;

        ----------------------------------------------------------------------
        -- Fixed-point operands.
        ----------------------------------------------------------------------

        a : IN signed(DATA_WIDTH - 1 DOWNTO 0);

        b : IN signed(DATA_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Bias.
        --
        -- Bias uses the same fixed-point representation as weights.
        -- It is shifted by FRACTIONAL_BITS before entering the
        -- multiplication/product domain.
        ----------------------------------------------------------------------

        bias : IN signed(DATA_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Accumulator output.
        ----------------------------------------------------------------------

        acc_out : OUT signed(ACC_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Overflow information for the most recent operation.
        ----------------------------------------------------------------------

        overflow : OUT STD_LOGIC;

        overflow_low : OUT STD_LOGIC;

        overflow_high : OUT STD_LOGIC;

        ----------------------------------------------------------------------
        -- Sticky overflow flag.
        --
        -- Once asserted, remains asserted until reset or clear_acc.
        ----------------------------------------------------------------------

        overflow_sticky : OUT STD_LOGIC

    );

END ENTITY mac_unit;

ARCHITECTURE rtl OF mac_unit IS

    --------------------------------------------------------------------------
    -- Accumulator register.
    --------------------------------------------------------------------------

    SIGNAL accumulator_reg :
    signed(ACC_WIDTH - 1 DOWNTO 0)
    := (OTHERS => '0');

    --------------------------------------------------------------------------
    -- Overflow status registers.
    --------------------------------------------------------------------------

    SIGNAL overflow_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_low_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_high_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_sticky_reg :
    STD_LOGIC := '0';
BEGIN
    --------------------------------------------------------------------------
    -- Generic parameter validation.
    --------------------------------------------------------------------------

    ASSERT DATA_WIDTH >= 2
    REPORT "DATA_WIDTH must be at least 2."
        SEVERITY failure;
    ASSERT FRACTIONAL_BITS < DATA_WIDTH
    REPORT "FRACTIONAL_BITS must be smaller than DATA_WIDTH."
        SEVERITY failure;
    ASSERT ACC_WIDTH >= 2
    REPORT "ACC_WIDTH must be at least 2."
        SEVERITY failure;

    --------------------------------------------------------------------------
    -- Output assignments.
    --------------------------------------------------------------------------

    acc_out <= accumulator_reg;

    overflow <= overflow_reg;

    overflow_low <= overflow_low_reg;

    overflow_high <= overflow_high_reg;

    overflow_sticky <= overflow_sticky_reg;

    --------------------------------------------------------------------------
    -- Sequential MAC datapath.
    --------------------------------------------------------------------------

    PROCESS (clk)

        ----------------------------------------------------------------------
        -- Product width.
        --
        -- Multiplying two DATA_WIDTH signed values produces a
        -- 2 * DATA_WIDTH result.
        ----------------------------------------------------------------------

        CONSTANT PRODUCT_WIDTH :
        POSITIVE := 2 * DATA_WIDTH;

        ----------------------------------------------------------------------
        -- Extra width used while aligning the bias.
        ----------------------------------------------------------------------

        CONSTANT BIAS_WIDTH :
        POSITIVE := ACC_WIDTH + FRACTIONAL_BITS;

        ----------------------------------------------------------------------
        -- Multiplication result.
        ----------------------------------------------------------------------

        VARIABLE product :
        signed(PRODUCT_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Next accumulator value.
        ----------------------------------------------------------------------

        VARIABLE next_acc :
        signed(ACC_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Bias alignment signals.
        ----------------------------------------------------------------------

        VARIABLE bias_extended :
        signed(BIAS_WIDTH - 1 DOWNTO 0);

        VARIABLE bias_aligned :
        signed(BIAS_WIDTH - 1 DOWNTO 0);

        VARIABLE bias_result :
        signed(ACC_WIDTH - 1 DOWNTO 0);

        ----------------------------------------------------------------------
        -- Temporary overflow information.
        ----------------------------------------------------------------------

        VARIABLE event_overflow :
        BOOLEAN;

        VARIABLE event_overflow_low :
        BOOLEAN;

        VARIABLE event_overflow_high :
        BOOLEAN;

    BEGIN

        IF rising_edge(clk) THEN
        
            ------------------------------------------------------------------
            -- Reset.
            ------------------------------------------------------------------

            IF rst = '1' THEN

                accumulator_reg <=
                    (OTHERS => '0');

                overflow_reg <=
                    '0';

                overflow_low_reg <=
                    '0';

                overflow_high_reg <=
                    '0';

                overflow_sticky_reg <=
                    '0';
                ------------------------------------------------------------------
                -- Explicit accumulator clear.
                ------------------------------------------------------------------

            ELSIF clear_acc = '1' THEN

                accumulator_reg <=
                    (OTHERS => '0');

                overflow_reg <=
                    '0';

                overflow_low_reg <=
                    '0';

                overflow_high_reg <=
                    '0';

                overflow_sticky_reg <=
                    '0';
                ------------------------------------------------------------------
                -- Load bias.
                --
                -- Python reference:
                --
                --     bias_aligned = bias << FRACTIONAL_BITS
                --
                ------------------------------------------------------------------

            ELSIF load_bias = '1' THEN

                bias_extended :=
                    resize(
                    bias,
                    BIAS_WIDTH
                    );
                bias_aligned :=
                    shift_left(
                    bias_extended,
                    FRACTIONAL_BITS
                    );
                resize_fixed(

                value =>
                bias_aligned,

                target_width =>
                ACC_WIDTH,

                mode =>
                OVERFLOW_MODE,

                result =>
                bias_result,

                overflow =>
                event_overflow,

                overflow_low =>
                event_overflow_low,

                overflow_high =>
                event_overflow_high

                );
                accumulator_reg <=
                    bias_result;
                IF event_overflow THEN
                    overflow_reg <= '1';
                ELSE
                    overflow_reg <= '0';
                END IF;
                IF event_overflow_low THEN
                    overflow_low_reg <= '1';
                ELSE
                    overflow_low_reg <= '0';
                END IF;
                IF event_overflow_high THEN
                    overflow_high_reg <= '1';
                ELSE
                    overflow_high_reg <= '0';
                END IF;
                IF event_overflow THEN
                    overflow_sticky_reg <= '1';
                END IF;
                ------------------------------------------------------------------
                -- Normal MAC operation.
                ------------------------------------------------------------------

            ELSIF enable = '1' THEN
                ----------------------------------------------------------------
                -- Full-width multiplication.
                ----------------------------------------------------------------

                product :=
                    multiply_signed(
                    a,
                    b
                    );
                ----------------------------------------------------------------
                -- Accumulate while checking overflow.
                ----------------------------------------------------------------

                accumulate_signed(

                accumulator =>
                accumulator_reg,

                addend =>
                product,

                mode =>
                OVERFLOW_MODE,

                result =>
                next_acc,

                overflow =>
                event_overflow,

                overflow_low =>
                event_overflow_low,

                overflow_high =>
                event_overflow_high

                );
                accumulator_reg <=
                    next_acc;
                ----------------------------------------------------------------
                -- Per-operation overflow status.
                ----------------------------------------------------------------

                IF event_overflow THEN
                    overflow_reg <= '1';
                ELSE
                    overflow_reg <= '0';
                END IF;
                IF event_overflow_low THEN
                    overflow_low_reg <= '1';
                ELSE
                    overflow_low_reg <= '0';
                END IF;
                IF event_overflow_high THEN
                    overflow_high_reg <= '1';
                ELSE
                    overflow_high_reg <= '0';
                END IF;
                ----------------------------------------------------------------
                -- Sticky overflow.
                ----------------------------------------------------------------

                IF event_overflow THEN
                    overflow_sticky_reg <= '1';
                END IF;

            END IF;

        END IF;

    END PROCESS;

END ARCHITECTURE rtl;