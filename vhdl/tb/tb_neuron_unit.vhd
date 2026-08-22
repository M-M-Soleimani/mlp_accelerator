LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

USE work.fixed_point_pkg.ALL;
ENTITY tb_neuron_unit IS
END ENTITY;
ARCHITECTURE sim OF tb_neuron_unit IS

    CONSTANT CLK_PERIOD : TIME := 10 ns;

    --------------------------------------------------------------------------
    -- Primary configuration
    --
    -- INT8 / Q4.4 / INT32 accumulator
    --------------------------------------------------------------------------

    CONSTANT DATA_WIDTH : POSITIVE := 8;
    CONSTANT FRACTIONAL_BITS : NATURAL := 4;
    CONSTANT ACC_WIDTH : POSITIVE := 32;
    CONSTANT INPUT_COUNT : POSITIVE := 4;

    --------------------------------------------------------------------------
    -- Small accumulator used to force overflow conditions.
    --------------------------------------------------------------------------

    CONSTANT SMALL_ACC_WIDTH : POSITIVE := 16;
    SIGNAL clk : STD_LOGIC := '0';
    SIGNAL rst : STD_LOGIC := '0';
    --------------------------------------------------------------------------
    -- ReLU-enabled DUT
    --------------------------------------------------------------------------

    SIGNAL start_relu : STD_LOGIC := '0';
    SIGNAL valid_relu : STD_LOGIC := '0';
    SIGNAL last_relu : STD_LOGIC := '0';

    SIGNAL x_relu :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL w_relu :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b_relu :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL busy_relu : STD_LOGIC;
    SIGNAL done_relu : STD_LOGIC;

    SIGNAL y_relu :
    signed(ACC_WIDTH - 1 DOWNTO 0);

    SIGNAL ov_relu : STD_LOGIC;
    SIGNAL ovl_relu : STD_LOGIC;
    SIGNAL ovh_relu : STD_LOGIC;
    SIGNAL ovs_relu : STD_LOGIC;
    --------------------------------------------------------------------------
    -- ReLU-disabled DUT
    --------------------------------------------------------------------------

    SIGNAL start_raw : STD_LOGIC := '0';
    SIGNAL valid_raw : STD_LOGIC := '0';
    SIGNAL last_raw : STD_LOGIC := '0';

    SIGNAL x_raw :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL w_raw :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b_raw :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL busy_raw : STD_LOGIC;
    SIGNAL done_raw : STD_LOGIC;

    SIGNAL y_raw :
    signed(ACC_WIDTH - 1 DOWNTO 0);

    SIGNAL ov_raw : STD_LOGIC;
    SIGNAL ovl_raw : STD_LOGIC;
    SIGNAL ovh_raw : STD_LOGIC;
    SIGNAL ovs_raw : STD_LOGIC;
    --------------------------------------------------------------------------
    -- SATURATE DUT
    --
    -- INT8 data + INT16 accumulator.
    --------------------------------------------------------------------------

    SIGNAL start_sat : STD_LOGIC := '0';
    SIGNAL valid_sat : STD_LOGIC := '0';
    SIGNAL last_sat : STD_LOGIC := '0';

    SIGNAL x_sat :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL w_sat :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b_sat :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL busy_sat : STD_LOGIC;
    SIGNAL done_sat : STD_LOGIC;

    SIGNAL y_sat :
    signed(SMALL_ACC_WIDTH - 1 DOWNTO 0);

    SIGNAL ov_sat : STD_LOGIC;
    SIGNAL ovl_sat : STD_LOGIC;
    SIGNAL ovh_sat : STD_LOGIC;
    SIGNAL ovs_sat : STD_LOGIC;
    --------------------------------------------------------------------------
    -- WRAP DUT
    --
    -- INT8 data + INT16 accumulator.
    --------------------------------------------------------------------------

    SIGNAL start_wrap : STD_LOGIC := '0';
    SIGNAL valid_wrap : STD_LOGIC := '0';
    SIGNAL last_wrap : STD_LOGIC := '0';

    SIGNAL x_wrap :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL w_wrap :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b_wrap :
    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL busy_wrap : STD_LOGIC;
    SIGNAL done_wrap : STD_LOGIC;

    SIGNAL y_wrap :
    signed(SMALL_ACC_WIDTH - 1 DOWNTO 0);

    SIGNAL ov_wrap : STD_LOGIC;
    SIGNAL ovl_wrap : STD_LOGIC;
    SIGNAL ovh_wrap : STD_LOGIC;
    SIGNAL ovs_wrap : STD_LOGIC;
BEGIN

    --------------------------------------------------------------------------
    -- Clock generator
    --------------------------------------------------------------------------

    clk <= NOT clk AFTER CLK_PERIOD / 2;
    --------------------------------------------------------------------------
    -- ReLU-enabled neuron
    --------------------------------------------------------------------------

    dut_relu :

    ENTITY work.neuron_unit

        GENERIC MAP(

            DATA_WIDTH =>
            DATA_WIDTH,

            FRACTIONAL_BITS =>
            FRACTIONAL_BITS,

            ACC_WIDTH =>
            ACC_WIDTH,

            OVERFLOW_MODE =>
            SATURATE,

            INPUT_COUNT =>
            INPUT_COUNT,

            APPLY_RELU =>
            true

        )

        PORT MAP(

            clk =>
            clk,

            rst =>
            rst,

            start =>
            start_relu,

            valid =>
            valid_relu,

            last =>
            last_relu,

            input_data =>
            x_relu,

            weight =>
            w_relu,

            bias =>
            b_relu,

            busy =>
            busy_relu,

            done =>
            done_relu,

            output_data =>
            y_relu,

            overflow =>
            ov_relu,

            overflow_low =>
            ovl_relu,

            overflow_high =>
            ovh_relu,

            overflow_sticky =>
            ovs_relu

        );
        --------------------------------------------------------------------------
        -- ReLU-disabled neuron
        --------------------------------------------------------------------------

        dut_raw :

        ENTITY work.neuron_unit

            GENERIC MAP(

                DATA_WIDTH =>
                DATA_WIDTH,

                FRACTIONAL_BITS =>
                FRACTIONAL_BITS,

                ACC_WIDTH =>
                ACC_WIDTH,

                OVERFLOW_MODE =>
                SATURATE,

                INPUT_COUNT =>
                INPUT_COUNT,

                APPLY_RELU =>
                false

            )

            PORT MAP(

                clk =>
                clk,

                rst =>
                rst,

                start =>
                start_raw,

                valid =>
                valid_raw,

                last =>
                last_raw,

                input_data =>
                x_raw,

                weight =>
                w_raw,

                bias =>
                b_raw,

                busy =>
                busy_raw,

                done =>
                done_raw,

                output_data =>
                y_raw,

                overflow =>
                ov_raw,

                overflow_low =>
                ovl_raw,

                overflow_high =>
                ovh_raw,

                overflow_sticky =>
                ovs_raw

            );
            --------------------------------------------------------------------------
            -- SATURATE neuron
            --------------------------------------------------------------------------

            dut_sat :

            ENTITY work.neuron_unit

                GENERIC MAP(

                    DATA_WIDTH =>
                    DATA_WIDTH,

                    FRACTIONAL_BITS =>
                    FRACTIONAL_BITS,

                    ACC_WIDTH =>
                    SMALL_ACC_WIDTH,

                    OVERFLOW_MODE =>
                    SATURATE,

                    INPUT_COUNT =>
                    INPUT_COUNT,

                    APPLY_RELU =>
                    false

                )

                PORT MAP(

                    clk =>
                    clk,

                    rst =>
                    rst,

                    start =>
                    start_sat,

                    valid =>
                    valid_sat,

                    last =>
                    last_sat,

                    input_data =>
                    x_sat,

                    weight =>
                    w_sat,

                    bias =>
                    b_sat,

                    busy =>
                    busy_sat,

                    done =>
                    done_sat,

                    output_data =>
                    y_sat,

                    overflow =>
                    ov_sat,

                    overflow_low =>
                    ovl_sat,

                    overflow_high =>
                    ovh_sat,

                    overflow_sticky =>
                    ovs_sat

                );
                --------------------------------------------------------------------------
                -- WRAP neuron
                --------------------------------------------------------------------------

                dut_wrap :

                ENTITY work.neuron_unit

                    GENERIC MAP(

                        DATA_WIDTH =>
                        DATA_WIDTH,

                        FRACTIONAL_BITS =>
                        FRACTIONAL_BITS,

                        ACC_WIDTH =>
                        SMALL_ACC_WIDTH,

                        OVERFLOW_MODE =>
                        WRAP,

                        INPUT_COUNT =>
                        INPUT_COUNT,

                        APPLY_RELU =>
                        false

                    )

                    PORT MAP(

                        clk =>
                        clk,

                        rst =>
                        rst,

                        start =>
                        start_wrap,

                        valid =>
                        valid_wrap,

                        last =>
                        last_wrap,

                        input_data =>
                        x_wrap,

                        weight =>
                        w_wrap,

                        bias =>
                        b_wrap,

                        busy =>
                        busy_wrap,

                        done =>
                        done_wrap,

                        output_data =>
                        y_wrap,

                        overflow =>
                        ov_wrap,

                        overflow_low =>
                        ovl_wrap,

                        overflow_high =>
                        ovh_wrap,

                        overflow_sticky =>
                        ovs_wrap

                    );
                    --------------------------------------------------------------------------
                    -- Test stimulus
                    --------------------------------------------------------------------------

                    stimulus :

                    PROCESS

                        VARIABLE failures :
                        NATURAL := 0;
                        ----------------------------------------------------------------------
                        -- Generic test checker.
                        --
                        -- Unlike the previous testbench, a failed test does NOT print PASSED.
                        ----------------------------------------------------------------------

                        PROCEDURE check(

                            condition :
                            BOOLEAN;

                            message :
                            STRING

                        ) IS

                        BEGIN

                            IF NOT condition THEN

                                failures := failures + 1;

                                REPORT
                                    message & " FAILED."
                                    SEVERITY error;

                            ELSE

                                REPORT
                                    message & " PASSED."
                                    SEVERITY note;

                            END IF;

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Reset.
                        ----------------------------------------------------------------------

                        PROCEDURE pulse_reset IS

                        BEGIN

                            rst <= '1';

                            WAIT FOR
                            2 * CLK_PERIOD;

                            rst <= '0';

                            WAIT UNTIL
                            rising_edge(clk);

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Start ReLU neuron.
                        --
                        -- IDLE
                        --   ↓
                        -- CLEAR_ACC
                        --   ↓
                        -- LOAD_BIAS
                        --   ↓
                        -- ACCUMULATE
                        ----------------------------------------------------------------------

                        PROCEDURE start_relu_neuron IS

                        BEGIN

                            start_relu <= '1';

                            WAIT UNTIL
                            rising_edge(clk);

                            start_relu <= '0';

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Start raw neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE start_raw_neuron IS

                        BEGIN

                            start_raw <= '1';

                            WAIT UNTIL
                            rising_edge(clk);

                            start_raw <= '0';

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Start saturation neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE start_sat_neuron IS

                        BEGIN

                            start_sat <= '1';

                            WAIT UNTIL
                            rising_edge(clk);

                            start_sat <= '0';

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Start wrap neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE start_wrap_neuron IS

                        BEGIN

                            start_wrap <= '1';

                            WAIT UNTIL
                            rising_edge(clk);

                            start_wrap <= '0';

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                            WAIT UNTIL
                            rising_edge(clk);

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Send one pair to ReLU neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE send_relu(

                            xv :
                            INTEGER;

                            wv :
                            INTEGER;

                            is_last :
                            BOOLEAN

                        ) IS

                        BEGIN

                            x_relu <=
                                to_signed(
                                xv,
                                DATA_WIDTH
                                );

                            w_relu <=
                                to_signed(
                                wv,
                                DATA_WIDTH
                                );

                            valid_relu <=
                                '1';

                            IF is_last THEN

                                last_relu <=
                                    '1';

                            ELSE

                                last_relu <=
                                    '0';

                            END IF;

                            WAIT UNTIL
                            rising_edge(clk);

                            valid_relu <=
                                '0';

                            last_relu <=
                                '0';

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Send one pair to raw neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE send_raw(

                            xv :
                            INTEGER;

                            wv :
                            INTEGER;

                            is_last :
                            BOOLEAN

                        ) IS

                        BEGIN

                            x_raw <=
                                to_signed(
                                xv,
                                DATA_WIDTH
                                );

                            w_raw <=
                                to_signed(
                                wv,
                                DATA_WIDTH
                                );

                            valid_raw <=
                                '1';

                            IF is_last THEN

                                last_raw <=
                                    '1';

                            ELSE

                                last_raw <=
                                    '0';

                            END IF;

                            WAIT UNTIL
                            rising_edge(clk);

                            valid_raw <=
                                '0';

                            last_raw <=
                                '0';

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Send one pair to saturation neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE send_sat(

                            xv :
                            INTEGER;

                            wv :
                            INTEGER;

                            is_last :
                            BOOLEAN

                        ) IS

                        BEGIN

                            x_sat <=
                                to_signed(
                                xv,
                                DATA_WIDTH
                                );

                            w_sat <=
                                to_signed(
                                wv,
                                DATA_WIDTH
                                );

                            valid_sat <=
                                '1';

                            IF is_last THEN

                                last_sat <=
                                    '1';

                            ELSE

                                last_sat <=
                                    '0';

                            END IF;

                            WAIT UNTIL
                            rising_edge(clk);

                            valid_sat <=
                                '0';

                            last_sat <=
                                '0';

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Send one pair to wrap neuron.
                        ----------------------------------------------------------------------

                        PROCEDURE send_wrap(

                            xv :
                            INTEGER;

                            wv :
                            INTEGER;

                            is_last :
                            BOOLEAN

                        ) IS

                        BEGIN

                            x_wrap <=
                                to_signed(
                                xv,
                                DATA_WIDTH
                                );

                            w_wrap <=
                                to_signed(
                                wv,
                                DATA_WIDTH
                                );

                            valid_wrap <=
                                '1';

                            IF is_last THEN

                                last_wrap <=
                                    '1';

                            ELSE

                                last_wrap <=
                                    '0';

                            END IF;

                            WAIT UNTIL
                            rising_edge(clk);

                            valid_wrap <=
                                '0';

                            last_wrap <=
                                '0';

                        END PROCEDURE;
                        ----------------------------------------------------------------------
                        -- Wait for DONE with timeout.
                        ----------------------------------------------------------------------

                        PROCEDURE wait_done(

                            SIGNAL done_signal :
                            IN STD_LOGIC;

                            SIGNAL clk_signal :
                            IN STD_LOGIC;

                            timeout_cycles :
                            POSITIVE;

                            test_name :
                            STRING

                        ) IS

                        BEGIN

                            FOR i IN 1 TO timeout_cycles LOOP

                                IF done_signal = '1' THEN

                                    RETURN;

                                END IF;

                                WAIT UNTIL
                                rising_edge(clk_signal);

                            END LOOP;

                            failures := failures + 1;

                            REPORT
                                test_name &
                                " FAILED: timeout waiting for DONE."
                                SEVERITY error;

                        END PROCEDURE;
                    BEGIN

                        ----------------------------------------------------------------------
                        -- Header
                        ----------------------------------------------------------------------

                        REPORT
                            "========================================"
                            SEVERITY note;

                        REPORT
                            "Starting neuron unit verification"
                            SEVERITY note;

                        REPORT
                            "========================================"
                            SEVERITY note;
                        ----------------------------------------------------------------------
                        -- TEST 1
                        --
                        -- Reset / idle state.
                        ----------------------------------------------------------------------

                        pulse_reset;

                        check(

                        busy_relu = '0' AND
                        done_relu = '0' AND
                        to_integer(y_relu) = 0 AND
                        ovs_relu = '0',

                        "Test 1: reset / idle state"

                        );
                        ----------------------------------------------------------------------
                        -- TEST 2
                        --
                        -- Positive MAC + bias + ReLU.
                        --
                        -- 1*2 + 2*3 + 3*4 + 4*5 + (1 << 4)
                        --
                        -- = 2 + 6 + 12 + 20 + 16
                        --
                        -- = 56
                        ----------------------------------------------------------------------

                        b_relu <=
                            to_signed(
                            1,
                            DATA_WIDTH
                            );

                        start_relu_neuron;

                        check(
                        busy_relu = '1',
                        "Test 2: busy asserted during operation"
                        );

                        send_relu(1, 2, false);
                        send_relu(2, 3, false);
                        send_relu(3, 4, false);
                        send_relu(4, 5, true);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 2"
                        );

                        check(
                        to_integer(y_relu) = 56,
                        "Test 2: positive MAC + bias + ReLU"
                        );

                        check(
                        ovs_relu = '0',
                        "Test 2: no overflow"
                        );

                        check(
                        done_relu = '1',
                        "Test 2: DONE asserted"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 3
                        --
                        -- VALID stall.
                        --
                        -- Two invalid cycles are inserted between inputs.
                        --
                        -- 2*3 + 4*5 + 1*2 + 0*0 = 28
                        ----------------------------------------------------------------------

                        b_relu <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_relu_neuron;

                        send_relu(2, 3, false);

                        valid_relu <= '0';

                        WAIT UNTIL
                        rising_edge(clk);

                        WAIT UNTIL
                        rising_edge(clk);

                        send_relu(4, 5, false);
                        send_relu(1, 2, false);
                        send_relu(0, 0, true);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 3"
                        );

                        check(
                        to_integer(y_relu) = 28,
                        "Test 3: VALID stall handling"
                        );

                        check(
                        ovs_relu = '0',
                        "Test 3: no overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 4
                        --
                        -- Early LAST termination.
                        --
                        -- Only two inputs are supplied although INPUT_COUNT = 4.
                        --
                        -- 7*3 + 2*4 = 29
                        ----------------------------------------------------------------------

                        start_relu_neuron;

                        send_relu(7, 3, false);
                        send_relu(2, 4, true);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 4"
                        );

                        check(
                        to_integer(y_relu) = 29,
                        "Test 4: early LAST termination"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 5
                        --
                        -- INPUT_COUNT safety termination.
                        --
                        -- LAST remains low for all four inputs.
                        --
                        -- 4 * (3*4) = 48
                        ----------------------------------------------------------------------

                        start_relu_neuron;

                        send_relu(3, 4, false);
                        send_relu(3, 4, false);
                        send_relu(3, 4, false);
                        send_relu(3, 4, false);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 5"
                        );

                        check(
                        to_integer(y_relu) = 48,
                        "Test 5: INPUT_COUNT termination"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 6
                        --
                        -- Negative result + ReLU.
                        --
                        -- -2 - 6 - 12 - 20 - 16 = -56
                        --
                        -- ReLU(-56) = 0
                        ----------------------------------------------------------------------

                        b_relu <=
                            to_signed(
                            - 1,
                            DATA_WIDTH
                            );

                        start_relu_neuron;

                        send_relu(1, -2, false);
                        send_relu(2, -3, false);
                        send_relu(3, -4, false);
                        send_relu(4, -5, true);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 6"
                        );

                        check(
                        to_integer(y_relu) = 0,
                        "Test 6: negative result + ReLU"
                        );

                        check(
                        ovs_relu = '0',
                        "Test 6: no overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 7
                        --
                        -- ReLU disabled.
                        --
                        -- 2*(-1) + 1*(-2) = -4
                        ----------------------------------------------------------------------

                        b_raw <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_raw_neuron;

                        send_raw(2, -1, false);
                        send_raw(1, -2, false);
                        send_raw(0, 0, false);
                        send_raw(0, 0, true);

                        wait_done(
                        done_raw,
                        clk,
                        10,
                        "Test 7"
                        );

                        check(
                        to_integer(y_raw) =- 4,
                        "Test 7: ReLU disabled preserves negative result"
                        );

                        check(
                        ovs_raw = '0',
                        "Test 7: no overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 8
                        --
                        -- Reset during an active calculation.
                        ----------------------------------------------------------------------

                        b_relu <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_relu_neuron;

                        send_relu(
                        10,
                        10,
                        false
                        );

                        rst <= '1';

                        WAIT UNTIL
                        rising_edge(clk);

                        WAIT UNTIL
                        rising_edge(clk);

                        rst <= '0';

                        WAIT UNTIL
                        rising_edge(clk);

                        check(

                        busy_relu = '0' AND
                        done_relu = '0' AND
                        to_integer(y_relu) = 0 AND
                        ovs_relu = '0',

                        "Test 8: reset during operation"

                        );
                        ----------------------------------------------------------------------
                        -- TEST 9
                        --
                        -- Positive saturation.
                        --
                        -- 4 * (127*127)
                        -- = 64516
                        --
                        -- INT16 max = 32767
                        ----------------------------------------------------------------------

                        b_sat <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_sat_neuron;

                        send_sat(127, 127, false);
                        send_sat(127, 127, false);
                        send_sat(127, 127, false);
                        send_sat(127, 127, true);

                        wait_done(
                        done_sat,
                        clk,
                        10,
                        "Test 9"
                        );

                        check(
                        to_integer(y_sat) = 32767,
                        "Test 9: positive saturation"
                        );

                        check(

                        ov_sat = '1' AND
                        ovh_sat = '1' AND
                        ovl_sat = '0',

                        "Test 9: positive overflow direction"

                        );

                        check(
                        ovs_sat = '1',
                        "Test 9: sticky overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 10
                        --
                        -- Negative saturation.
                        --
                        -- 4 * (-128*127)
                        -- = -65024
                        --
                        -- INT16 min = -32768
                        ----------------------------------------------------------------------

                        start_sat_neuron;

                        send_sat(-128, 127, false);
                        send_sat(-128, 127, false);
                        send_sat(-128, 127, false);
                        send_sat(-128, 127, true);

                        wait_done(
                        done_sat,
                        clk,
                        10,
                        "Test 10"
                        );

                        check(
                        to_integer(y_sat) =- 32768,
                        "Test 10: negative saturation"
                        );

                        check(

                        ov_sat = '1' AND
                        ovl_sat = '1' AND
                        ovh_sat = '0',

                        "Test 10: negative overflow direction"

                        );

                        check(
                        ovs_sat = '1',
                        "Test 10: sticky overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 11
                        --
                        -- WRAP mode.
                        --
                        -- 4 * (127*127) = 64516
                        --
                        -- 16-bit signed wrap:
                        --
                        -- 64516 - 65536 = -1020
                        ----------------------------------------------------------------------

                        b_wrap <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_wrap_neuron;

                        send_wrap(127, 127, false);
                        send_wrap(127, 127, false);
                        send_wrap(127, 127, false);
                        send_wrap(127, 127, true);

                        wait_done(
                        done_wrap,
                        clk,
                        10,
                        "Test 11"
                        );

                        check(
                        to_integer(y_wrap) =- 1020,
                        "Test 11: WRAP result"
                        );

                        check(

                        ov_wrap = '1' AND
                        ovh_wrap = '1' AND
                        ovl_wrap = '0',

                        "Test 11: WRAP overflow direction"

                        );

                        check(
                        ovs_wrap = '1',
                        "Test 11: WRAP sticky overflow"
                        );
                        ----------------------------------------------------------------------
                        -- TEST 12
                        --
                        -- Reuse neuron after a completed operation.
                        --
                        -- 5*5 + 1*2 = 27
                        ----------------------------------------------------------------------

                        b_relu <=
                            to_signed(
                            0,
                            DATA_WIDTH
                            );

                        start_relu_neuron;

                        send_relu(5, 5, false);
                        send_relu(1, 2, true);

                        wait_done(
                        done_relu,
                        clk,
                        10,
                        "Test 12"
                        );

                        check(
                        to_integer(y_relu) = 27,
                        "Test 12: neuron reuse"
                        );

                        check(
                        ovs_relu = '0',
                        "Test 12: overflow state cleared for new operation"
                        );
                        ----------------------------------------------------------------------
                        -- Final report.
                        ----------------------------------------------------------------------

                        REPORT
                            "========================================"
                            SEVERITY note;

                        REPORT
                            "Neuron unit verification completed"
                            SEVERITY note;

                        IF failures = 0 THEN

                            REPORT
                                "ALL NEURON UNIT TESTS PASSED."
                                SEVERITY note;

                        ELSE

                            REPORT
                                "NEURON UNIT VERIFICATION FAILED: " &
                                INTEGER'image(failures) &
                                " test(s) failed."
                                SEVERITY failure;

                        END IF;

                        REPORT
                            "========================================"
                            SEVERITY note;

                        WAIT;

                    END PROCESS;

                END ARCHITECTURE;
                LIBRARY ieee;
                USE ieee.std_logic_1164.ALL;
                USE ieee.numeric_std.ALL;

                USE work.fixed_point_pkg.ALL;
                ENTITY tb_neuron_unit IS
                END ENTITY;
                ARCHITECTURE sim OF tb_neuron_unit IS

                    CONSTANT CLK_PERIOD : TIME := 10 ns;

                    --------------------------------------------------------------------------
                    -- Primary configuration
                    --
                    -- INT8 / Q4.4 / INT32 accumulator
                    --------------------------------------------------------------------------

                    CONSTANT DATA_WIDTH : POSITIVE := 8;
                    CONSTANT FRACTIONAL_BITS : NATURAL := 4;
                    CONSTANT ACC_WIDTH : POSITIVE := 32;
                    CONSTANT INPUT_COUNT : POSITIVE := 4;

                    --------------------------------------------------------------------------
                    -- Small accumulator used to force overflow conditions.
                    --------------------------------------------------------------------------

                    CONSTANT SMALL_ACC_WIDTH : POSITIVE := 16;
                    SIGNAL clk : STD_LOGIC := '0';
                    SIGNAL rst : STD_LOGIC := '0';
                    --------------------------------------------------------------------------
                    -- ReLU-enabled DUT
                    --------------------------------------------------------------------------

                    SIGNAL start_relu : STD_LOGIC := '0';
                    SIGNAL valid_relu : STD_LOGIC := '0';
                    SIGNAL last_relu : STD_LOGIC := '0';

                    SIGNAL x_relu :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL w_relu :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL b_relu :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL busy_relu : STD_LOGIC;
                    SIGNAL done_relu : STD_LOGIC;

                    SIGNAL y_relu :
                    signed(ACC_WIDTH - 1 DOWNTO 0);

                    SIGNAL ov_relu : STD_LOGIC;
                    SIGNAL ovl_relu : STD_LOGIC;
                    SIGNAL ovh_relu : STD_LOGIC;
                    SIGNAL ovs_relu : STD_LOGIC;
                    --------------------------------------------------------------------------
                    -- ReLU-disabled DUT
                    --------------------------------------------------------------------------

                    SIGNAL start_raw : STD_LOGIC := '0';
                    SIGNAL valid_raw : STD_LOGIC := '0';
                    SIGNAL last_raw : STD_LOGIC := '0';

                    SIGNAL x_raw :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL w_raw :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL b_raw :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL busy_raw : STD_LOGIC;
                    SIGNAL done_raw : STD_LOGIC;

                    SIGNAL y_raw :
                    signed(ACC_WIDTH - 1 DOWNTO 0);

                    SIGNAL ov_raw : STD_LOGIC;
                    SIGNAL ovl_raw : STD_LOGIC;
                    SIGNAL ovh_raw : STD_LOGIC;
                    SIGNAL ovs_raw : STD_LOGIC;
                    --------------------------------------------------------------------------
                    -- SATURATE DUT
                    --
                    -- INT8 data + INT16 accumulator.
                    --------------------------------------------------------------------------

                    SIGNAL start_sat : STD_LOGIC := '0';
                    SIGNAL valid_sat : STD_LOGIC := '0';
                    SIGNAL last_sat : STD_LOGIC := '0';

                    SIGNAL x_sat :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL w_sat :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL b_sat :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL busy_sat : STD_LOGIC;
                    SIGNAL done_sat : STD_LOGIC;

                    SIGNAL y_sat :
                    signed(SMALL_ACC_WIDTH - 1 DOWNTO 0);

                    SIGNAL ov_sat : STD_LOGIC;
                    SIGNAL ovl_sat : STD_LOGIC;
                    SIGNAL ovh_sat : STD_LOGIC;
                    SIGNAL ovs_sat : STD_LOGIC;
                    --------------------------------------------------------------------------
                    -- WRAP DUT
                    --
                    -- INT8 data + INT16 accumulator.
                    --------------------------------------------------------------------------

                    SIGNAL start_wrap : STD_LOGIC := '0';
                    SIGNAL valid_wrap : STD_LOGIC := '0';
                    SIGNAL last_wrap : STD_LOGIC := '0';

                    SIGNAL x_wrap :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL w_wrap :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL b_wrap :
                    signed(DATA_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

                    SIGNAL busy_wrap : STD_LOGIC;
                    SIGNAL done_wrap : STD_LOGIC;

                    SIGNAL y_wrap :
                    signed(SMALL_ACC_WIDTH - 1 DOWNTO 0);

                    SIGNAL ov_wrap : STD_LOGIC;
                    SIGNAL ovl_wrap : STD_LOGIC;
                    SIGNAL ovh_wrap : STD_LOGIC;
                    SIGNAL ovs_wrap : STD_LOGIC;
                BEGIN

                    --------------------------------------------------------------------------
                    -- Clock generator
                    --------------------------------------------------------------------------

                    clk <= NOT clk AFTER CLK_PERIOD / 2;
                    --------------------------------------------------------------------------
                    -- ReLU-enabled neuron
                    --------------------------------------------------------------------------

                    dut_relu :

                    ENTITY work.neuron_unit

                        GENERIC MAP(

                            DATA_WIDTH =>
                            DATA_WIDTH,

                            FRACTIONAL_BITS =>
                            FRACTIONAL_BITS,

                            ACC_WIDTH =>
                            ACC_WIDTH,

                            OVERFLOW_MODE =>
                            SATURATE,

                            INPUT_COUNT =>
                            INPUT_COUNT,

                            APPLY_RELU =>
                            true

                        )

                        PORT MAP(

                            clk =>
                            clk,

                            rst =>
                            rst,

                            start =>
                            start_relu,

                            valid =>
                            valid_relu,

                            last =>
                            last_relu,

                            input_data =>
                            x_relu,

                            weight =>
                            w_relu,

                            bias =>
                            b_relu,

                            busy =>
                            busy_relu,

                            done =>
                            done_relu,

                            output_data =>
                            y_relu,

                            overflow =>
                            ov_relu,

                            overflow_low =>
                            ovl_relu,

                            overflow_high =>
                            ovh_relu,

                            overflow_sticky =>
                            ovs_relu

                        );
                        --------------------------------------------------------------------------
                        -- ReLU-disabled neuron
                        --------------------------------------------------------------------------

                        dut_raw :

                        ENTITY work.neuron_unit

                            GENERIC MAP(

                                DATA_WIDTH =>
                                DATA_WIDTH,

                                FRACTIONAL_BITS =>
                                FRACTIONAL_BITS,

                                ACC_WIDTH =>
                                ACC_WIDTH,

                                OVERFLOW_MODE =>
                                SATURATE,

                                INPUT_COUNT =>
                                INPUT_COUNT,

                                APPLY_RELU =>
                                false

                            )

                            PORT MAP(

                                clk =>
                                clk,

                                rst =>
                                rst,

                                start =>
                                start_raw,

                                valid =>
                                valid_raw,

                                last =>
                                last_raw,

                                input_data =>
                                x_raw,

                                weight =>
                                w_raw,

                                bias =>
                                b_raw,

                                busy =>
                                busy_raw,

                                done =>
                                done_raw,

                                output_data =>
                                y_raw,

                                overflow =>
                                ov_raw,

                                overflow_low =>
                                ovl_raw,

                                overflow_high =>
                                ovh_raw,

                                overflow_sticky =>
                                ovs_raw

                            );
                            --------------------------------------------------------------------------
                            -- SATURATE neuron
                            --------------------------------------------------------------------------

                            dut_sat :

                            ENTITY work.neuron_unit

                                GENERIC MAP(

                                    DATA_WIDTH =>
                                    DATA_WIDTH,

                                    FRACTIONAL_BITS =>
                                    FRACTIONAL_BITS,

                                    ACC_WIDTH =>
                                    SMALL_ACC_WIDTH,

                                    OVERFLOW_MODE =>
                                    SATURATE,

                                    INPUT_COUNT =>
                                    INPUT_COUNT,

                                    APPLY_RELU =>
                                    false

                                )

                                PORT MAP(

                                    clk =>
                                    clk,

                                    rst =>
                                    rst,

                                    start =>
                                    start_sat,

                                    valid =>
                                    valid_sat,

                                    last =>
                                    last_sat,

                                    input_data =>
                                    x_sat,

                                    weight =>
                                    w_sat,

                                    bias =>
                                    b_sat,

                                    busy =>
                                    busy_sat,

                                    done =>
                                    done_sat,

                                    output_data =>
                                    y_sat,

                                    overflow =>
                                    ov_sat,

                                    overflow_low =>
                                    ovl_sat,

                                    overflow_high =>
                                    ovh_sat,

                                    overflow_sticky =>
                                    ovs_sat

                                );
                                --------------------------------------------------------------------------
                                -- WRAP neuron
                                --------------------------------------------------------------------------

                                dut_wrap :

                                ENTITY work.neuron_unit

                                    GENERIC MAP(

                                        DATA_WIDTH =>
                                        DATA_WIDTH,

                                        FRACTIONAL_BITS =>
                                        FRACTIONAL_BITS,

                                        ACC_WIDTH =>
                                        SMALL_ACC_WIDTH,

                                        OVERFLOW_MODE =>
                                        WRAP,

                                        INPUT_COUNT =>
                                        INPUT_COUNT,

                                        APPLY_RELU =>
                                        false

                                    )

                                    PORT MAP(

                                        clk =>
                                        clk,

                                        rst =>
                                        rst,

                                        start =>
                                        start_wrap,

                                        valid =>
                                        valid_wrap,

                                        last =>
                                        last_wrap,

                                        input_data =>
                                        x_wrap,

                                        weight =>
                                        w_wrap,

                                        bias =>
                                        b_wrap,

                                        busy =>
                                        busy_wrap,

                                        done =>
                                        done_wrap,

                                        output_data =>
                                        y_wrap,

                                        overflow =>
                                        ov_wrap,

                                        overflow_low =>
                                        ovl_wrap,

                                        overflow_high =>
                                        ovh_wrap,

                                        overflow_sticky =>
                                        ovs_wrap

                                    );
                                    --------------------------------------------------------------------------
                                    -- Test stimulus
                                    --------------------------------------------------------------------------

                                    stimulus :

                                    PROCESS

                                        VARIABLE failures :
                                        NATURAL := 0;
                                        ----------------------------------------------------------------------
                                        -- Generic test checker.
                                        --
                                        -- Unlike the previous testbench, a failed test does NOT print PASSED.
                                        ----------------------------------------------------------------------

                                        PROCEDURE check(

                                            condition :
                                            BOOLEAN;

                                            message :
                                            STRING

                                        ) IS

                                        BEGIN

                                            IF NOT condition THEN

                                                failures := failures + 1;

                                                REPORT
                                                    message & " FAILED."
                                                    SEVERITY error;

                                            ELSE

                                                REPORT
                                                    message & " PASSED."
                                                    SEVERITY note;

                                            END IF;

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Reset.
                                        ----------------------------------------------------------------------

                                        PROCEDURE pulse_reset IS

                                        BEGIN

                                            rst <= '1';

                                            WAIT FOR
                                            2 * CLK_PERIOD;

                                            rst <= '0';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Start ReLU neuron.
                                        --
                                        -- IDLE
                                        --   ↓
                                        -- CLEAR_ACC
                                        --   ↓
                                        -- LOAD_BIAS
                                        --   ↓
                                        -- ACCUMULATE
                                        ----------------------------------------------------------------------

                                        PROCEDURE start_relu_neuron IS

                                        BEGIN

                                            start_relu <= '1';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            start_relu <= '0';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Start raw neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE start_raw_neuron IS

                                        BEGIN

                                            start_raw <= '1';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            start_raw <= '0';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Start saturation neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE start_sat_neuron IS

                                        BEGIN

                                            start_sat <= '1';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            start_sat <= '0';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Start wrap neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE start_wrap_neuron IS

                                        BEGIN

                                            start_wrap <= '1';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            start_wrap <= '0';

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            WAIT UNTIL
                                            rising_edge(clk);

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Send one pair to ReLU neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE send_relu(

                                            xv :
                                            INTEGER;

                                            wv :
                                            INTEGER;

                                            is_last :
                                            BOOLEAN

                                        ) IS

                                        BEGIN

                                            x_relu <=
                                                to_signed(
                                                xv,
                                                DATA_WIDTH
                                                );

                                            w_relu <=
                                                to_signed(
                                                wv,
                                                DATA_WIDTH
                                                );

                                            valid_relu <=
                                                '1';

                                            IF is_last THEN

                                                last_relu <=
                                                    '1';

                                            ELSE

                                                last_relu <=
                                                    '0';

                                            END IF;

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            valid_relu <=
                                                '0';

                                            last_relu <=
                                                '0';

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Send one pair to raw neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE send_raw(

                                            xv :
                                            INTEGER;

                                            wv :
                                            INTEGER;

                                            is_last :
                                            BOOLEAN

                                        ) IS

                                        BEGIN

                                            x_raw <=
                                                to_signed(
                                                xv,
                                                DATA_WIDTH
                                                );

                                            w_raw <=
                                                to_signed(
                                                wv,
                                                DATA_WIDTH
                                                );

                                            valid_raw <=
                                                '1';

                                            IF is_last THEN

                                                last_raw <=
                                                    '1';

                                            ELSE

                                                last_raw <=
                                                    '0';

                                            END IF;

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            valid_raw <=
                                                '0';

                                            last_raw <=
                                                '0';

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Send one pair to saturation neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE send_sat(

                                            xv :
                                            INTEGER;

                                            wv :
                                            INTEGER;

                                            is_last :
                                            BOOLEAN

                                        ) IS

                                        BEGIN

                                            x_sat <=
                                                to_signed(
                                                xv,
                                                DATA_WIDTH
                                                );

                                            w_sat <=
                                                to_signed(
                                                wv,
                                                DATA_WIDTH
                                                );

                                            valid_sat <=
                                                '1';

                                            IF is_last THEN

                                                last_sat <=
                                                    '1';

                                            ELSE

                                                last_sat <=
                                                    '0';

                                            END IF;

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            valid_sat <=
                                                '0';

                                            last_sat <=
                                                '0';

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Send one pair to wrap neuron.
                                        ----------------------------------------------------------------------

                                        PROCEDURE send_wrap(

                                            xv :
                                            INTEGER;

                                            wv :
                                            INTEGER;

                                            is_last :
                                            BOOLEAN

                                        ) IS

                                        BEGIN

                                            x_wrap <=
                                                to_signed(
                                                xv,
                                                DATA_WIDTH
                                                );

                                            w_wrap <=
                                                to_signed(
                                                wv,
                                                DATA_WIDTH
                                                );

                                            valid_wrap <=
                                                '1';

                                            IF is_last THEN

                                                last_wrap <=
                                                    '1';

                                            ELSE

                                                last_wrap <=
                                                    '0';

                                            END IF;

                                            WAIT UNTIL
                                            rising_edge(clk);

                                            valid_wrap <=
                                                '0';

                                            last_wrap <=
                                                '0';

                                        END PROCEDURE;
                                        ----------------------------------------------------------------------
                                        -- Wait for DONE with timeout.
                                        ----------------------------------------------------------------------

                                        PROCEDURE wait_done(

                                            SIGNAL done_signal :
                                            IN STD_LOGIC;

                                            SIGNAL clk_signal :
                                            IN STD_LOGIC;

                                            timeout_cycles :
                                            POSITIVE;

                                            test_name :
                                            STRING

                                        ) IS

                                        BEGIN

                                            FOR i IN 1 TO timeout_cycles LOOP

                                                IF done_signal = '1' THEN

                                                    RETURN;

                                                END IF;

                                                WAIT UNTIL
                                                rising_edge(clk_signal);

                                            END LOOP;

                                            failures := failures + 1;

                                            REPORT
                                                test_name &
                                                " FAILED: timeout waiting for DONE."
                                                SEVERITY error;

                                        END PROCEDURE;
                                    BEGIN

                                        ----------------------------------------------------------------------
                                        -- Header
                                        ----------------------------------------------------------------------

                                        REPORT
                                            "========================================"
                                            SEVERITY note;

                                        REPORT
                                            "Starting neuron unit verification"
                                            SEVERITY note;

                                        REPORT
                                            "========================================"
                                            SEVERITY note;
                                        ----------------------------------------------------------------------
                                        -- TEST 1
                                        --
                                        -- Reset / idle state.
                                        ----------------------------------------------------------------------

                                        pulse_reset;

                                        check(

                                        busy_relu = '0' AND
                                        done_relu = '0' AND
                                        to_integer(y_relu) = 0 AND
                                        ovs_relu = '0',

                                        "Test 1: reset / idle state"

                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 2
                                        --
                                        -- Positive MAC + bias + ReLU.
                                        --
                                        -- 1*2 + 2*3 + 3*4 + 4*5 + (1 << 4)
                                        --
                                        -- = 2 + 6 + 12 + 20 + 16
                                        --
                                        -- = 56
                                        ----------------------------------------------------------------------

                                        b_relu <=
                                            to_signed(
                                            1,
                                            DATA_WIDTH
                                            );

                                        start_relu_neuron;

                                        check(
                                        busy_relu = '1',
                                        "Test 2: busy asserted during operation"
                                        );

                                        send_relu(1, 2, false);
                                        send_relu(2, 3, false);
                                        send_relu(3, 4, false);
                                        send_relu(4, 5, true);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 2"
                                        );

                                        check(
                                        to_integer(y_relu) = 56,
                                        "Test 2: positive MAC + bias + ReLU"
                                        );

                                        check(
                                        ovs_relu = '0',
                                        "Test 2: no overflow"
                                        );

                                        check(
                                        done_relu = '1',
                                        "Test 2: DONE asserted"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 3
                                        --
                                        -- VALID stall.
                                        --
                                        -- Two invalid cycles are inserted between inputs.
                                        --
                                        -- 2*3 + 4*5 + 1*2 + 0*0 = 28
                                        ----------------------------------------------------------------------

                                        b_relu <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_relu_neuron;

                                        send_relu(2, 3, false);

                                        valid_relu <= '0';

                                        WAIT UNTIL
                                        rising_edge(clk);

                                        WAIT UNTIL
                                        rising_edge(clk);

                                        send_relu(4, 5, false);
                                        send_relu(1, 2, false);
                                        send_relu(0, 0, true);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 3"
                                        );

                                        check(
                                        to_integer(y_relu) = 28,
                                        "Test 3: VALID stall handling"
                                        );

                                        check(
                                        ovs_relu = '0',
                                        "Test 3: no overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 4
                                        --
                                        -- Early LAST termination.
                                        --
                                        -- Only two inputs are supplied although INPUT_COUNT = 4.
                                        --
                                        -- 7*3 + 2*4 = 29
                                        ----------------------------------------------------------------------

                                        start_relu_neuron;

                                        send_relu(7, 3, false);
                                        send_relu(2, 4, true);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 4"
                                        );

                                        check(
                                        to_integer(y_relu) = 29,
                                        "Test 4: early LAST termination"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 5
                                        --
                                        -- INPUT_COUNT safety termination.
                                        --
                                        -- LAST remains low for all four inputs.
                                        --
                                        -- 4 * (3*4) = 48
                                        ----------------------------------------------------------------------

                                        start_relu_neuron;

                                        send_relu(3, 4, false);
                                        send_relu(3, 4, false);
                                        send_relu(3, 4, false);
                                        send_relu(3, 4, false);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 5"
                                        );

                                        check(
                                        to_integer(y_relu) = 48,
                                        "Test 5: INPUT_COUNT termination"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 6
                                        --
                                        -- Negative result + ReLU.
                                        --
                                        -- -2 - 6 - 12 - 20 - 16 = -56
                                        --
                                        -- ReLU(-56) = 0
                                        ----------------------------------------------------------------------

                                        b_relu <=
                                            to_signed(
                                            - 1,
                                            DATA_WIDTH
                                            );

                                        start_relu_neuron;

                                        send_relu(1, -2, false);
                                        send_relu(2, -3, false);
                                        send_relu(3, -4, false);
                                        send_relu(4, -5, true);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 6"
                                        );

                                        check(
                                        to_integer(y_relu) = 0,
                                        "Test 6: negative result + ReLU"
                                        );

                                        check(
                                        ovs_relu = '0',
                                        "Test 6: no overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 7
                                        --
                                        -- ReLU disabled.
                                        --
                                        -- 2*(-1) + 1*(-2) = -4
                                        ----------------------------------------------------------------------

                                        b_raw <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_raw_neuron;

                                        send_raw(2, -1, false);
                                        send_raw(1, -2, false);
                                        send_raw(0, 0, false);
                                        send_raw(0, 0, true);

                                        wait_done(
                                        done_raw,
                                        clk,
                                        10,
                                        "Test 7"
                                        );

                                        check(
                                        to_integer(y_raw) =- 4,
                                        "Test 7: ReLU disabled preserves negative result"
                                        );

                                        check(
                                        ovs_raw = '0',
                                        "Test 7: no overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 8
                                        --
                                        -- Reset during an active calculation.
                                        ----------------------------------------------------------------------

                                        b_relu <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_relu_neuron;

                                        send_relu(
                                        10,
                                        10,
                                        false
                                        );

                                        rst <= '1';

                                        WAIT UNTIL
                                        rising_edge(clk);

                                        WAIT UNTIL
                                        rising_edge(clk);

                                        rst <= '0';

                                        WAIT UNTIL
                                        rising_edge(clk);

                                        check(

                                        busy_relu = '0' AND
                                        done_relu = '0' AND
                                        to_integer(y_relu) = 0 AND
                                        ovs_relu = '0',

                                        "Test 8: reset during operation"

                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 9
                                        --
                                        -- Positive saturation.
                                        --
                                        -- 4 * (127*127)
                                        -- = 64516
                                        --
                                        -- INT16 max = 32767
                                        ----------------------------------------------------------------------

                                        b_sat <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_sat_neuron;

                                        send_sat(127, 127, false);
                                        send_sat(127, 127, false);
                                        send_sat(127, 127, false);
                                        send_sat(127, 127, true);

                                        wait_done(
                                        done_sat,
                                        clk,
                                        10,
                                        "Test 9"
                                        );

                                        check(
                                        to_integer(y_sat) = 32767,
                                        "Test 9: positive saturation"
                                        );

                                        check(

                                        ov_sat = '1' AND
                                        ovh_sat = '1' AND
                                        ovl_sat = '0',

                                        "Test 9: positive overflow direction"

                                        );

                                        check(
                                        ovs_sat = '1',
                                        "Test 9: sticky overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 10
                                        --
                                        -- Negative saturation.
                                        --
                                        -- 4 * (-128*127)
                                        -- = -65024
                                        --
                                        -- INT16 min = -32768
                                        ----------------------------------------------------------------------

                                        start_sat_neuron;

                                        send_sat(-128, 127, false);
                                        send_sat(-128, 127, false);
                                        send_sat(-128, 127, false);
                                        send_sat(-128, 127, true);

                                        wait_done(
                                        done_sat,
                                        clk,
                                        10,
                                        "Test 10"
                                        );

                                        check(
                                        to_integer(y_sat) =- 32768,
                                        "Test 10: negative saturation"
                                        );

                                        check(

                                        ov_sat = '1' AND
                                        ovl_sat = '1' AND
                                        ovh_sat = '0',

                                        "Test 10: negative overflow direction"

                                        );

                                        check(
                                        ovs_sat = '1',
                                        "Test 10: sticky overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 11
                                        --
                                        -- WRAP mode.
                                        --
                                        -- 4 * (127*127) = 64516
                                        --
                                        -- 16-bit signed wrap:
                                        --
                                        -- 64516 - 65536 = -1020
                                        ----------------------------------------------------------------------

                                        b_wrap <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_wrap_neuron;

                                        send_wrap(127, 127, false);
                                        send_wrap(127, 127, false);
                                        send_wrap(127, 127, false);
                                        send_wrap(127, 127, true);

                                        wait_done(
                                        done_wrap,
                                        clk,
                                        10,
                                        "Test 11"
                                        );

                                        check(
                                        to_integer(y_wrap) =- 1020,
                                        "Test 11: WRAP result"
                                        );

                                        check(

                                        ov_wrap = '1' AND
                                        ovh_wrap = '1' AND
                                        ovl_wrap = '0',

                                        "Test 11: WRAP overflow direction"

                                        );

                                        check(
                                        ovs_wrap = '1',
                                        "Test 11: WRAP sticky overflow"
                                        );
                                        ----------------------------------------------------------------------
                                        -- TEST 12
                                        --
                                        -- Reuse neuron after a completed operation.
                                        --
                                        -- 5*5 + 1*2 = 27
                                        ----------------------------------------------------------------------

                                        b_relu <=
                                            to_signed(
                                            0,
                                            DATA_WIDTH
                                            );

                                        start_relu_neuron;

                                        send_relu(5, 5, false);
                                        send_relu(1, 2, true);

                                        wait_done(
                                        done_relu,
                                        clk,
                                        10,
                                        "Test 12"
                                        );

                                        check(
                                        to_integer(y_relu) = 27,
                                        "Test 12: neuron reuse"
                                        );

                                        check(
                                        ovs_relu = '0',
                                        "Test 12: overflow state cleared for new operation"
                                        );
                                        ----------------------------------------------------------------------
                                        -- Final report.
                                        ----------------------------------------------------------------------

                                        REPORT
                                            "========================================"
                                            SEVERITY note;

                                        REPORT
                                            "Neuron unit verification completed"
                                            SEVERITY note;

                                        IF failures = 0 THEN

                                            REPORT
                                                "ALL NEURON UNIT TESTS PASSED."
                                                SEVERITY note;

                                        ELSE

                                            REPORT
                                                "NEURON UNIT VERIFICATION FAILED: " &
                                                INTEGER'image(failures) &
                                                " test(s) failed."
                                                SEVERITY failure;

                                        END IF;

                                        REPORT
                                            "========================================"
                                            SEVERITY note;

                                        WAIT;

                                    END PROCESS;

                                END ARCHITECTURE;