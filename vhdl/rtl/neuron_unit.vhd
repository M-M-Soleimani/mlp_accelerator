LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

USE work.fixed_point_pkg.ALL;
ENTITY neuron_unit IS

    GENERIC (

        ----------------------------------------------------------------------
        -- Input / weight width.
        --
        -- INT8  -> 8
        -- INT16 -> 16
        ----------------------------------------------------------------------

        DATA_WIDTH : POSITIVE := 8;
        ----------------------------------------------------------------------
        -- Number of fractional bits in input / weight / bias domain.
        --
        -- INT8  -> Q4.4
        -- INT16 -> Q8.8
        ----------------------------------------------------------------------

        FRACTIONAL_BITS : NATURAL := 4;
        ----------------------------------------------------------------------
        -- Accumulator width.
        ----------------------------------------------------------------------

        ACC_WIDTH : POSITIVE := 32;
        ----------------------------------------------------------------------
        -- Overflow behavior of internal MAC.
        ----------------------------------------------------------------------

        OVERFLOW_MODE : overflow_mode_t := SATURATE;
        ----------------------------------------------------------------------
        -- Number of input/weight pairs.
        --
        -- MNIST first layer:
        --
        --     INPUT_COUNT = 784
        ----------------------------------------------------------------------

        INPUT_COUNT : POSITIVE := 784;
        ----------------------------------------------------------------------
        -- Enable ReLU after the final accumulation.
        --
        -- Hidden layer:
        --
        --     true
        --
        -- Output layer:
        --
        --     false
        ----------------------------------------------------------------------

        APPLY_RELU : BOOLEAN := true

    );
    PORT (

        ----------------------------------------------------------------------
        -- Clock and reset.
        ----------------------------------------------------------------------

        clk : IN STD_LOGIC;

        rst : IN STD_LOGIC;
        ----------------------------------------------------------------------
        -- Operation control.
        --
        -- start:
        --     Starts a new neuron calculation.
        --
        -- valid:
        --     input_data and weight are valid on this clock cycle.
        --
        -- last:
        --     Marks the final input/weight pair.
        ----------------------------------------------------------------------

        start : IN STD_LOGIC;

        valid : IN STD_LOGIC;

        last : IN STD_LOGIC;
        ----------------------------------------------------------------------
        -- Fixed-point operands.
        ----------------------------------------------------------------------

        input_data :
        IN signed(DATA_WIDTH - 1 DOWNTO 0);

        weight :
        IN signed(DATA_WIDTH - 1 DOWNTO 0);

        bias :
        IN signed(DATA_WIDTH - 1 DOWNTO 0);
        ----------------------------------------------------------------------
        -- Status.
        ----------------------------------------------------------------------

        busy : OUT STD_LOGIC;

        done : OUT STD_LOGIC;
        ----------------------------------------------------------------------
        -- Final neuron result.
        ----------------------------------------------------------------------

        output_data :
        OUT signed(ACC_WIDTH - 1 DOWNTO 0);
        ----------------------------------------------------------------------
        -- Overflow information.
        ----------------------------------------------------------------------

        overflow :
        OUT STD_LOGIC;

        overflow_low :
        OUT STD_LOGIC;

        overflow_high :
        OUT STD_LOGIC;

        overflow_sticky :
        OUT STD_LOGIC

    );

END ENTITY neuron_unit;

ARCHITECTURE rtl OF neuron_unit IS
    --------------------------------------------------------------------------
    -- Controller FSM.
    --
    -- IDLE
    --     Wait for start.
    --
    -- CLEAR_ACC
    --     Clear internal MAC accumulator.
    --
    -- LOAD_BIAS
    --     Load bias into accumulator.
    --
    -- ACCUMULATE
    --     Accept one valid x/w pair per clock.
    --
    -- FINISH
    --     Register final result and generate done pulse.
    --------------------------------------------------------------------------

    TYPE state_t IS (

        IDLE,

        CLEAR_ACC,

        LOAD_BIAS,

        ACCUMULATE,

        FINISH

    );
    SIGNAL state :
    state_t := IDLE;
    --------------------------------------------------------------------------
    -- Input counter.
    --
    -- Number of input/weight pairs already accepted.
    --------------------------------------------------------------------------

    SIGNAL input_index :
    NATURAL RANGE 0 TO INPUT_COUNT := 0;
    --------------------------------------------------------------------------
    -- Internal MAC control signals.
    --------------------------------------------------------------------------

    SIGNAL mac_enable :
    STD_LOGIC;

    SIGNAL mac_clear_acc :
    STD_LOGIC;

    SIGNAL mac_load_bias :
    STD_LOGIC;
    --------------------------------------------------------------------------
    -- Internal MAC outputs.
    --------------------------------------------------------------------------

    SIGNAL mac_acc_out :
    signed(ACC_WIDTH - 1 DOWNTO 0);
    SIGNAL mac_overflow :
    STD_LOGIC;

    SIGNAL mac_overflow_low :
    STD_LOGIC;

    SIGNAL mac_overflow_high :
    STD_LOGIC;

    SIGNAL mac_overflow_sticky :
    STD_LOGIC;
    --------------------------------------------------------------------------
    -- Registered final result.
    --------------------------------------------------------------------------

    SIGNAL result_reg :
    signed(ACC_WIDTH - 1 DOWNTO 0)
    := (OTHERS => '0');
    --------------------------------------------------------------------------
    -- Status registers.
    --------------------------------------------------------------------------

    SIGNAL done_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_low_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_high_reg :
    STD_LOGIC := '0';

    SIGNAL overflow_sticky_reg :
    STD_LOGIC := '0';
    --------------------------------------------------------------------------
    -- ReLU helper function.
    --
    -- IMPORTANT:
    --
    -- The function cannot be named "apply_relu" because VHDL identifiers
    -- are case-insensitive and APPLY_RELU is already a generic.
    --------------------------------------------------------------------------

    FUNCTION relu_value(
        value : signed
    ) RETURN signed IS

        VARIABLE result :
        signed(value'RANGE);

    BEGIN

        result := value;
        IF APPLY_RELU THEN

            ------------------------------------------------------------------
            -- For signed two's-complement numbers:
            --
            -- MSB = 1 -> negative
            ------------------------------------------------------------------

            IF value(value'high) = '1' THEN

                result :=
                    (OTHERS => '0');

            END IF;

        END IF;
        RETURN result;

    END FUNCTION relu_value;
BEGIN
    --------------------------------------------------------------------------
    -- Generic validation.
    --------------------------------------------------------------------------

    ASSERT DATA_WIDTH >= 2
    REPORT
        "NEURON: DATA_WIDTH must be at least 2."
        SEVERITY failure;
    ASSERT FRACTIONAL_BITS < DATA_WIDTH
    REPORT
        "NEURON: FRACTIONAL_BITS must be smaller than DATA_WIDTH."
        SEVERITY failure;
    ASSERT ACC_WIDTH >= 2
    REPORT
        "NEURON: ACC_WIDTH must be at least 2."
        SEVERITY failure;
    --------------------------------------------------------------------------
    -- Internal MAC instance.
    --------------------------------------------------------------------------

    mac_inst :
    ENTITY work.mac_unit

        GENERIC MAP(

            DATA_WIDTH =>
            DATA_WIDTH,

            FRACTIONAL_BITS =>
            FRACTIONAL_BITS,

            ACC_WIDTH =>
            ACC_WIDTH,

            OVERFLOW_MODE =>
            OVERFLOW_MODE

        )

        PORT MAP(

            clk =>
            clk,

            rst =>
            rst,

            enable =>
            mac_enable,

            clear_acc =>
            mac_clear_acc,

            load_bias =>
            mac_load_bias,

            a =>
            input_data,

            b =>
            weight,

            bias =>
            bias,

            acc_out =>
            mac_acc_out,

            overflow =>
            mac_overflow,

            overflow_low =>
            mac_overflow_low,

            overflow_high =>
            mac_overflow_high,

            overflow_sticky =>
            mac_overflow_sticky

        );
        --------------------------------------------------------------------------
        -- MAC control.
        --------------------------------------------------------------------------

        mac_clear_acc <=

            '1'

            WHEN state = CLEAR_ACC

            ELSE
            '0';
        mac_load_bias <=

            '1'

            WHEN state = LOAD_BIAS

            ELSE
            '0';
        mac_enable <=

            '1'

            WHEN (
            state = ACCUMULATE AND
            valid = '1'
            )

            ELSE
            '0';
        --------------------------------------------------------------------------
        -- Output assignments.
        --------------------------------------------------------------------------

        output_data <=
            result_reg;
        done <=
            done_reg;
        busy <=

            '1'

            WHEN (
            state /= IDLE AND
            state /= FINISH
            )

            ELSE
            '0';
        overflow <=
            overflow_reg;
        overflow_low <=
            overflow_low_reg;
        overflow_high <=
            overflow_high_reg;
        overflow_sticky <=
            overflow_sticky_reg;

        --------------------------------------------------------------------------
        -- Main controller.
        --------------------------------------------------------------------------

        PROCESS (clk)

            VARIABLE final_result :
            signed(ACC_WIDTH - 1 DOWNTO 0);

        BEGIN

            IF rising_edge(clk) THEN
                ------------------------------------------------------------------
                -- DONE is a one-cycle pulse.
                ------------------------------------------------------------------

                done_reg <=
                    '0';
                CASE state IS
                        ----------------------------------------------------------------
                        -- IDLE
                        ----------------------------------------------------------------

                    WHEN IDLE =>

                        IF start = '1' THEN
                            input_index <=
                                0;
                            result_reg <=
                                (OTHERS => '0');
                            overflow_reg <=
                                '0';

                            overflow_low_reg <=
                                '0';

                            overflow_high_reg <=
                                '0';

                            overflow_sticky_reg <=
                                '0';
                            state <=
                                CLEAR_ACC;

                        END IF;

                        ----------------------------------------------------------------
                        -- CLEAR_ACC
                        ----------------------------------------------------------------

                    WHEN CLEAR_ACC =>

                        state <=
                            LOAD_BIAS;

                        ----------------------------------------------------------------
                        -- LOAD_BIAS
                        ----------------------------------------------------------------

                    WHEN LOAD_BIAS =>

                        state <=
                            ACCUMULATE;

                        ----------------------------------------------------------------
                        -- ACCUMULATE
                        ----------------------------------------------------------------

                    WHEN ACCUMULATE =>

                        IF valid = '1' THEN
                            --------------------------------------------------------
                            -- Capture overflow information generated by the
                            -- previous MAC operation.
                            --------------------------------------------------------

                            IF mac_overflow = '1' THEN

                                overflow_reg <=
                                    '1';

                            END IF;
                            IF mac_overflow_low = '1' THEN

                                overflow_low_reg <=
                                    '1';

                            END IF;
                            IF mac_overflow_high = '1' THEN

                                overflow_high_reg <=
                                    '1';

                            END IF;
                            IF mac_overflow_sticky = '1' THEN

                                overflow_sticky_reg <=
                                    '1';

                            END IF;
                            --------------------------------------------------------
                            -- End of dot product.
                            --
                            -- last is the normal termination mechanism.
                            --
                            -- INPUT_COUNT is also enforced as a safety mechanism.
                            --------------------------------------------------------

                            IF (
                                last = '1' OR
                                input_index = INPUT_COUNT - 1
                                ) THEN

                                state <=
                                    FINISH;

                            ELSE

                                input_index <=
                                    input_index + 1;

                            END IF;

                        END IF;

                        ----------------------------------------------------------------
                        -- FINISH
                        ----------------------------------------------------------------

                    WHEN FINISH =>
                        ------------------------------------------------------------
                        -- MAC accumulator already contains the complete dot
                        -- product at this point.
                        ------------------------------------------------------------

                        final_result :=
                            relu_value(
                            mac_acc_out
                            );
                        result_reg <=
                            final_result;
                        ------------------------------------------------------------
                        -- Capture overflow generated by the final MAC operation.
                        ------------------------------------------------------------

                        IF mac_overflow = '1' THEN

                            overflow_reg <=
                                '1';

                        END IF;
                        IF mac_overflow_low = '1' THEN

                            overflow_low_reg <=
                                '1';

                        END IF;
                        IF mac_overflow_high = '1' THEN

                            overflow_high_reg <=
                                '1';

                        END IF;
                        IF mac_overflow_sticky = '1' THEN

                            overflow_sticky_reg <=
                                '1';

                        END IF;
                        ------------------------------------------------------------
                        -- Operation completed.
                        ------------------------------------------------------------

                        done_reg <=
                            '1';
                        state <=
                            IDLE;
                END CASE;

            END IF;

        END PROCESS;

    END ARCHITECTURE rtl;