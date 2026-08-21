LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE ieee.math_real.ALL;

USE work.fixed_point_pkg.ALL;
ENTITY tb_mac_unit IS
END ENTITY tb_mac_unit;

ARCHITECTURE sim OF tb_mac_unit IS
    --------------------------------------------------------------------------
    -- Project configurations.
    --------------------------------------------------------------------------

    CONSTANT INT8_WIDTH :
    POSITIVE := 8;

    CONSTANT INT8_FRAC :
    NATURAL := 4;
    CONSTANT INT16_WIDTH :
    POSITIVE := 16;

    CONSTANT INT16_FRAC :
    NATURAL := 8;
    CONSTANT ACC16_WIDTH :
    POSITIVE := 16;

    CONSTANT ACC32_WIDTH :
    POSITIVE := 32;
    --------------------------------------------------------------------------
    -- Clock / reset.
    --------------------------------------------------------------------------

    SIGNAL clk :
    STD_LOGIC := '0';

    SIGNAL rst :
    STD_LOGIC := '0';

    --------------------------------------------------------------------------
    -- Main project configuration:
    --
    -- INT8 Q4.4 -> ACC32
    --------------------------------------------------------------------------

    SIGNAL enable8_32 :
    STD_LOGIC := '0';

    SIGNAL clear8_32 :
    STD_LOGIC := '0';

    SIGNAL load_bias8_32 :
    STD_LOGIC := '0';
    SIGNAL a8_32 :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b8_32 :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias8_32_value :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc8_32 :
    signed(ACC32_WIDTH - 1 DOWNTO 0);

    SIGNAL ov8_32 :
    STD_LOGIC;

    SIGNAL ov8_32_low :
    STD_LOGIC;

    SIGNAL ov8_32_high :
    STD_LOGIC;

    SIGNAL ov8_32_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT8_ACC16 configuration.
    --------------------------------------------------------------------------

    SIGNAL enable8_16 :
    STD_LOGIC := '0';

    SIGNAL clear8_16 :
    STD_LOGIC := '0';

    SIGNAL load_bias8_16 :
    STD_LOGIC := '0';
    SIGNAL a8_16 :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b8_16 :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias8_16_value :
    signed(INT8_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc8_16 :
    signed(ACC16_WIDTH - 1 DOWNTO 0);

    SIGNAL ov8_16 :
    STD_LOGIC;

    SIGNAL ov8_16_low :
    STD_LOGIC;

    SIGNAL ov8_16_high :
    STD_LOGIC;

    SIGNAL ov8_16_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC32 configuration.
    --------------------------------------------------------------------------

    SIGNAL enable16_32 :
    STD_LOGIC := '0';

    SIGNAL clear16_32 :
    STD_LOGIC := '0';

    SIGNAL load_bias16_32 :
    STD_LOGIC := '0';
    SIGNAL a16_32 :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_32 :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_32_value :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_32 :
    signed(ACC32_WIDTH - 1 DOWNTO 0);

    SIGNAL ov16_32 :
    STD_LOGIC;

    SIGNAL ov16_32_low :
    STD_LOGIC;

    SIGNAL ov16_32_high :
    STD_LOGIC;

    SIGNAL ov16_32_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC16 SATURATE.
    --------------------------------------------------------------------------

    SIGNAL enable16_16 :
    STD_LOGIC := '0';

    SIGNAL clear16_16 :
    STD_LOGIC := '0';

    SIGNAL load_bias16_16 :
    STD_LOGIC := '0';
    SIGNAL a16_16 :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_16 :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_16_value :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_16 :
    signed(ACC16_WIDTH - 1 DOWNTO 0);

    SIGNAL ov16_16 :
    STD_LOGIC;

    SIGNAL ov16_16_low :
    STD_LOGIC;

    SIGNAL ov16_16_high :
    STD_LOGIC;

    SIGNAL ov16_16_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC16 WRAP.
    --------------------------------------------------------------------------

    SIGNAL enable16_16_wrap :
    STD_LOGIC := '0';

    SIGNAL clear16_16_wrap :
    STD_LOGIC := '0';

    SIGNAL load_bias16_16_wrap :
    STD_LOGIC := '0';
    SIGNAL a16_16_wrap :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_16_wrap :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_16_wrap_value :
    signed(INT16_WIDTH - 1 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_16_wrap :
    signed(ACC16_WIDTH - 1 DOWNTO 0);

    SIGNAL ov16_16_wrap :
    STD_LOGIC;

    SIGNAL ov16_16_wrap_low :
    STD_LOGIC;

    SIGNAL ov16_16_wrap_high :
    STD_LOGIC;

    SIGNAL ov16_16_wrap_sticky :
    STD_LOGIC;

BEGIN
    --------------------------------------------------------------------------
    -- 100 MHz simulation clock.
    --------------------------------------------------------------------------

    clk <= NOT clk AFTER 5 ns;

    --------------------------------------------------------------------------
    -- INT8_ACC32 SATURATE
    --------------------------------------------------------------------------

    mac_int8_acc32 :

    ENTITY work.mac_unit

        GENERIC MAP(

            DATA_WIDTH =>
            INT8_WIDTH,

            FRACTIONAL_BITS =>
            INT8_FRAC,

            ACC_WIDTH =>
            ACC32_WIDTH,

            OVERFLOW_MODE =>
            SATURATE

        )

        PORT MAP(

            clk =>
            clk,

            rst =>
            rst,

            enable =>
            enable8_32,

            clear_acc =>
            clear8_32,

            load_bias =>
            load_bias8_32,

            a =>
            a8_32,

            b =>
            b8_32,

            bias =>
            bias8_32_value,

            acc_out =>
            acc8_32,

            overflow =>
            ov8_32,

            overflow_low =>
            ov8_32_low,

            overflow_high =>
            ov8_32_high,

            overflow_sticky =>
            ov8_32_sticky

        );

        --------------------------------------------------------------------------
        -- INT8_ACC16 SATURATE
        --------------------------------------------------------------------------

        mac_int8_acc16 :

        ENTITY work.mac_unit

            GENERIC MAP(

                DATA_WIDTH =>
                INT8_WIDTH,

                FRACTIONAL_BITS =>
                INT8_FRAC,

                ACC_WIDTH =>
                ACC16_WIDTH,

                OVERFLOW_MODE =>
                SATURATE

            )

            PORT MAP(

                clk =>
                clk,

                rst =>
                rst,

                enable =>
                enable8_16,

                clear_acc =>
                clear8_16,

                load_bias =>
                load_bias8_16,

                a =>
                a8_16,

                b =>
                b8_16,

                bias =>
                bias8_16_value,

                acc_out =>
                acc8_16,

                overflow =>
                ov8_16,

                overflow_low =>
                ov8_16_low,

                overflow_high =>
                ov8_16_high,

                overflow_sticky =>
                ov8_16_sticky

            );

            --------------------------------------------------------------------------
            -- INT16_ACC32 SATURATE
            --------------------------------------------------------------------------

            mac_int16_acc32 :

            ENTITY work.mac_unit

                GENERIC MAP(

                    DATA_WIDTH =>
                    INT16_WIDTH,

                    FRACTIONAL_BITS =>
                    INT16_FRAC,

                    ACC_WIDTH =>
                    ACC32_WIDTH,

                    OVERFLOW_MODE =>
                    SATURATE

                )

                PORT MAP(

                    clk =>
                    clk,

                    rst =>
                    rst,

                    enable =>
                    enable16_32,

                    clear_acc =>
                    clear16_32,

                    load_bias =>
                    load_bias16_32,

                    a =>
                    a16_32,

                    b =>
                    b16_32,

                    bias =>
                    bias16_32_value,

                    acc_out =>
                    acc16_32,

                    overflow =>
                    ov16_32,

                    overflow_low =>
                    ov16_32_low,

                    overflow_high =>
                    ov16_32_high,

                    overflow_sticky =>
                    ov16_32_sticky

                );

                --------------------------------------------------------------------------
                -- INT16_ACC16 SATURATE
                --------------------------------------------------------------------------

                mac_int16_acc16 :

                ENTITY work.mac_unit

                    GENERIC MAP(

                        DATA_WIDTH =>
                        INT16_WIDTH,

                        FRACTIONAL_BITS =>
                        INT16_FRAC,

                        ACC_WIDTH =>
                        ACC16_WIDTH,

                        OVERFLOW_MODE =>
                        SATURATE

                    )

                    PORT MAP(

                        clk =>
                        clk,

                        rst =>
                        rst,

                        enable =>
                        enable16_16,

                        clear_acc =>
                        clear16_16,

                        load_bias =>
                        load_bias16_16,

                        a =>
                        a16_16,

                        b =>
                        b16_16,

                        bias =>
                        bias16_16_value,

                        acc_out =>
                        acc16_16,

                        overflow =>
                        ov16_16,

                        overflow_low =>
                        ov16_16_low,

                        overflow_high =>
                        ov16_16_high,

                        overflow_sticky =>
                        ov16_16_sticky

                    );

                    --------------------------------------------------------------------------
                    -- INT16_ACC16 WRAP
                    --------------------------------------------------------------------------

                    mac_int16_acc16_wrap :

                    ENTITY work.mac_unit

                        GENERIC MAP(

                            DATA_WIDTH =>
                            INT16_WIDTH,

                            FRACTIONAL_BITS =>
                            INT16_FRAC,

                            ACC_WIDTH =>
                            ACC16_WIDTH,

                            OVERFLOW_MODE =>
                            WRAP

                        )

                        PORT MAP(

                            clk =>
                            clk,

                            rst =>
                            rst,

                            enable =>
                            enable16_16_wrap,

                            clear_acc =>
                            clear16_16_wrap,

                            load_bias =>
                            load_bias16_16_wrap,

                            a =>
                            a16_16_wrap,

                            b =>
                            b16_16_wrap,

                            bias =>
                            bias16_16_wrap_value,

                            acc_out =>
                            acc16_16_wrap,

                            overflow =>
                            ov16_16_wrap,

                            overflow_low =>
                            ov16_16_wrap_low,

                            overflow_high =>
                            ov16_16_wrap_high,

                            overflow_sticky =>
                            ov16_16_wrap_sticky

                        );

                        --------------------------------------------------------------------------
                        -- Verification process.
                        --------------------------------------------------------------------------

                        verification : PROCESS

                            ----------------------------------------------------------------------
                            -- Expected accumulator for the reference model.
                            ----------------------------------------------------------------------

                            VARIABLE reference_acc :
                            INTEGER := 0;
                            ----------------------------------------------------------------------
                            -- Random generator variables.
                            ----------------------------------------------------------------------

                            VARIABLE seed1 :
                            POSITIVE := 12345;

                            VARIABLE seed2 :
                            POSITIVE := 67890;

                            VARIABLE random_real :
                            real;
                            VARIABLE random_a :
                            INTEGER;

                            VARIABLE random_b :
                            INTEGER;
                            ----------------------------------------------------------------------
                            -- Helper procedure.
                            ----------------------------------------------------------------------

                            PROCEDURE check_signed(

                                CONSTANT actual :
                                IN signed;

                                CONSTANT expected :
                                IN signed;

                                CONSTANT message :
                                IN STRING

                            ) IS

                            BEGIN

                                ASSERT actual = expected

                                REPORT message

                                    SEVERITY failure;

                            END PROCEDURE;

                            ----------------------------------------------------------------------
                            -- Flag checking helper.
                            ----------------------------------------------------------------------

                            PROCEDURE check_flag(

                                CONSTANT actual :
                                IN STD_LOGIC;

                                CONSTANT expected :
                                IN STD_LOGIC;

                                CONSTANT message :
                                IN STRING

                            ) IS

                            BEGIN

                                ASSERT actual = expected

                                REPORT message

                                    SEVERITY failure;

                            END PROCEDURE;

                            ----------------------------------------------------------------------
                            -- Convert integer to signed.
                            ----------------------------------------------------------------------

                            PROCEDURE apply_int8_mac(

                                CONSTANT value_a :
                                IN INTEGER;

                                CONSTANT value_b :
                                IN INTEGER

                            ) IS

                            BEGIN

                                a8_32 <=
                                    to_signed(value_a, INT8_WIDTH);

                                b8_32 <=
                                    to_signed(value_b, INT8_WIDTH);

                                enable8_32 <=
                                    '1';

                                WAIT UNTIL rising_edge(clk);

                                enable8_32 <=
                                    '0';

                                WAIT FOR 1 ns;

                            END PROCEDURE;

                        BEGIN
                            ----------------------------------------------------------------------
                            -- START
                            ----------------------------------------------------------------------

                            REPORT "========================================"
                                SEVERITY note;

                            REPORT "MAC UNIT VERIFICATION START"
                                SEVERITY note;

                            REPORT "========================================"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- RESET
                            ----------------------------------------------------------------------

                            rst <= '1';

                            WAIT UNTIL rising_edge(clk);

                            WAIT UNTIL rising_edge(clk);

                            rst <= '0';

                            WAIT UNTIL rising_edge(clk);

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_32,
                            to_signed(0, 32),
                            "INT8_ACC32 reset FAILED"
                            );
                            check_signed(
                            acc8_16,
                            to_signed(0, 16),
                            "INT8_ACC16 reset FAILED"
                            );
                            REPORT "RESET TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- BIAS TEST
                            --
                            -- Q4.4:
                            --
                            -- bias = 2
                            --
                            -- aligned value:
                            --
                            -- 2 << 4 = 32
                            ----------------------------------------------------------------------

                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            bias8_32_value <=
                                to_signed(2, 8);

                            load_bias8_32 <=
                                '1';

                            WAIT UNTIL rising_edge(clk);

                            load_bias8_32 <=
                                '0';

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_32,
                            to_signed(32, 32),
                            "INT8_ACC32 bias alignment FAILED"
                            );
                            REPORT "BIAS TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- NORMAL MAC
                            --
                            -- 10 * 20 = 200
                            ----------------------------------------------------------------------

                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            apply_int8_mac(
                            10,
                            20
                            );
                            check_signed(
                            acc8_32,
                            to_signed(200, 32),
                            "INT8_ACC32 normal MAC FAILED"
                            );
                            REPORT "NORMAL MAC TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- MULTIPLE ACCUMULATIONS
                            --
                            -- 10*20 + 5*4 + (-3)*10
                            --
                            -- = 200 + 20 - 30
                            --
                            -- = 190
                            ----------------------------------------------------------------------

                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            apply_int8_mac(10, 20);

                            apply_int8_mac(5, 4);

                            apply_int8_mac(-3, 10);
                            check_signed(
                            acc8_32,
                            to_signed(190, 32),
                            "INT8_ACC32 multiple accumulation FAILED"
                            );
                            REPORT "ACCUMULATION TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- POSITIVE SATURATION
                            --
                            -- 127 * 127 = 16129
                            --
                            -- 3 operations:
                            --
                            -- 3 * 16129 = 48387
                            --
                            -- INT16 max = 32767
                            ----------------------------------------------------------------------

                            clear8_16 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_16 <= '0';
                            a8_16 <= to_signed(127, 8);

                            b8_16 <= to_signed(127, 8);

                            enable8_16 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            WAIT UNTIL rising_edge(clk);

                            WAIT UNTIL rising_edge(clk);

                            enable8_16 <= '0';

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_16,
                            signed_max(16),
                            "INT8_ACC16 positive saturation FAILED"
                            );
                            check_flag(
                            ov8_16,
                            '1',
                            "INT8_ACC16 overflow flag FAILED"
                            );
                            check_flag(
                            ov8_16_high,
                            '1',
                            "INT8_ACC16 high overflow FAILED"
                            );
                            check_flag(
                            ov8_16_low,
                            '0',
                            "INT8_ACC16 low overflow unexpectedly asserted"
                            );
                            check_flag(
                            ov8_16_sticky,
                            '1',
                            "INT8_ACC16 sticky overflow FAILED"
                            );
                            REPORT "POSITIVE SATURATION TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- NEGATIVE SATURATION
                            ----------------------------------------------------------------------

                            clear16_16 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear16_16 <= '0';
                            a16_16 <=
                                to_signed(-32768, 16);

                            b16_16 <=
                                to_signed(32767, 16);

                            enable16_16 <=
                                '1';

                            WAIT UNTIL rising_edge(clk);

                            enable16_16 <=
                                '0';

                            WAIT FOR 1 ns;
                            check_signed(
                            acc16_16,
                            signed_min(16),
                            "INT16_ACC16 negative saturation FAILED"
                            );
                            check_flag(
                            ov16_16,
                            '1',
                            "INT16_ACC16 negative overflow FAILED"
                            );
                            check_flag(
                            ov16_16_low,
                            '1',
                            "INT16_ACC16 low overflow FAILED"
                            );
                            check_flag(
                            ov16_16_high,
                            '0',
                            "INT16_ACC16 high overflow unexpectedly asserted"
                            );
                            REPORT "NEGATIVE SATURATION TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- WRAP TEST
                            --
                            -- 32767 * 32767
                            --
                            -- Low 16 bits = 1
                            ----------------------------------------------------------------------

                            clear16_16_wrap <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear16_16_wrap <= '0';
                            a16_16_wrap <=
                                to_signed(32767, 16);

                            b16_16_wrap <=
                                to_signed(32767, 16);

                            enable16_16_wrap <=
                                '1';

                            WAIT UNTIL rising_edge(clk);

                            enable16_16_wrap <=
                                '0';

                            WAIT FOR 1 ns;
                            check_signed(
                            acc16_16_wrap,
                            to_signed(1, 16),
                            "INT16_ACC16 WRAP result FAILED"
                            );
                            check_flag(
                            ov16_16_wrap,
                            '1',
                            "INT16_ACC16 WRAP overflow FAILED"
                            );
                            REPORT "WRAP TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- STICKY OVERFLOW CLEAR TEST
                            ----------------------------------------------------------------------

                            clear8_16 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_16 <= '0';

                            WAIT FOR 1 ns;
                            check_flag(
                            ov8_16_sticky,
                            '0',
                            "Sticky overflow was not cleared"
                            );
                            REPORT "STICKY OVERFLOW CLEAR TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- INT8 x INT8 -> INT32 RANGE TEST
                            ----------------------------------------------------------------------
                            --
                            -- Maximum possible single product:
                            --
                            -- 127 * 127 = 16129
                            --
                            -- Minimum possible product:
                            --
                            -- (-128) * 127 = -16256
                            ----------------------------------------------------------------------

                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            apply_int8_mac(127, 127);
                            check_signed(
                            acc8_32,
                            to_signed(16129, 32),
                            "INT8_ACC32 maximum product FAILED"
                            );
                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            apply_int8_mac(-128, 127);
                            check_signed(
                            acc8_32,
                            to_signed(-16256, 32),
                            "INT8_ACC32 minimum product FAILED"
                            );
                            REPORT "INT8 RANGE TEST PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- RANDOMIZED TEST
                            --
                            -- 100 random INT8 products.
                            --
                            -- INT32 accumulator is intentionally used here because it can hold
                            -- all products generated by this test without saturation.
                            ----------------------------------------------------------------------

                            clear8_32 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_32 <= '0';
                            reference_acc := 0;
                            FOR i IN 0 TO 99 LOOP
                                uniform(
                                seed1,
                                seed2,
                                random_real
                                );
                                random_a :=
                                    INTEGER(
                                    random_real * 256.0
                                    ) - 128;
                                uniform(
                                seed1,
                                seed2,
                                random_real
                                );
                                random_b :=
                                    INTEGER(
                                    random_real * 256.0
                                    ) - 128;
                                reference_acc :=
                                    reference_acc +
                                    (random_a * random_b);
                                apply_int8_mac(
                                random_a,
                                random_b
                                );
                                check_signed(

                                acc8_32,

                                to_signed(
                                reference_acc,
                                32
                                ),

                                "INT8_ACC32 RANDOM TEST FAILED"

                                );

                            END LOOP;
                            REPORT "100 RANDOM MAC TESTS PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- FINAL RESULT
                            ----------------------------------------------------------------------

                            REPORT "========================================"
                                SEVERITY note;

                            REPORT "ALL MAC UNIT TESTS PASSED"
                                SEVERITY note;

                            REPORT "========================================"
                                SEVERITY note;
                            WAIT;

                        END PROCESS verification;
                    END ARCHITECTURE sim;