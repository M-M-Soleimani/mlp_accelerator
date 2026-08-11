LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

USE work.fixed_point_pkg.ALL;
ENTITY tb_mac_unit IS
END ENTITY tb_mac_unit;

ARCHITECTURE sim OF tb_mac_unit IS
    --------------------------------------------------------------------------
    -- Project fixed-point configurations.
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
    -- INT8_ACC16.
    --------------------------------------------------------------------------

    SIGNAL enable8_16 :
    STD_LOGIC := '0';

    SIGNAL clear8_16 :
    STD_LOGIC := '0';

    SIGNAL bias8_16 :
    STD_LOGIC := '0';
    SIGNAL a8_16 :
    signed(7 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b8_16 :
    signed(7 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias8_16_value :
    signed(7 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc8_16 :
    signed(15 DOWNTO 0);

    SIGNAL ov8_16 :
    STD_LOGIC;

    SIGNAL ov8_16_low :
    STD_LOGIC;

    SIGNAL ov8_16_high :
    STD_LOGIC;

    SIGNAL ov8_16_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT8_ACC32.
    --------------------------------------------------------------------------

    SIGNAL enable8_32 :
    STD_LOGIC := '0';

    SIGNAL clear8_32 :
    STD_LOGIC := '0';

    SIGNAL bias8_32 :
    STD_LOGIC := '0';
    SIGNAL a8_32 :
    signed(7 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b8_32 :
    signed(7 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias8_32_value :
    signed(7 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc8_32 :
    signed(31 DOWNTO 0);

    SIGNAL ov8_32 :
    STD_LOGIC;

    SIGNAL ov8_32_low :
    STD_LOGIC;

    SIGNAL ov8_32_high :
    STD_LOGIC;

    SIGNAL ov8_32_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC16.
    --------------------------------------------------------------------------

    SIGNAL enable16_16 :
    STD_LOGIC := '0';

    SIGNAL clear16_16 :
    STD_LOGIC := '0';

    SIGNAL bias16_16 :
    STD_LOGIC := '0';
    SIGNAL a16_16 :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_16 :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_16_value :
    signed(15 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_16 :
    signed(15 DOWNTO 0);

    SIGNAL ov16_16 :
    STD_LOGIC;

    SIGNAL ov16_16_low :
    STD_LOGIC;

    SIGNAL ov16_16_high :
    STD_LOGIC;

    SIGNAL ov16_16_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC32.
    --------------------------------------------------------------------------

    SIGNAL enable16_32 :
    STD_LOGIC := '0';

    SIGNAL clear16_32 :
    STD_LOGIC := '0';

    SIGNAL bias16_32 :
    STD_LOGIC := '0';
    SIGNAL a16_32 :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_32 :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_32_value :
    signed(15 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_32 :
    signed(31 DOWNTO 0);

    SIGNAL ov16_32 :
    STD_LOGIC;

    SIGNAL ov16_32_low :
    STD_LOGIC;

    SIGNAL ov16_32_high :
    STD_LOGIC;

    SIGNAL ov16_32_sticky :
    STD_LOGIC;

    --------------------------------------------------------------------------
    -- INT16_ACC16 with WRAP mode.
    --------------------------------------------------------------------------

    SIGNAL enable16_16_wrap :
    STD_LOGIC := '0';

    SIGNAL clear16_16_wrap :
    STD_LOGIC := '0';

    SIGNAL bias16_16_wrap :
    STD_LOGIC := '0';
    SIGNAL a16_16_wrap :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL b16_16_wrap :
    signed(15 DOWNTO 0) := (OTHERS => '0');

    SIGNAL bias16_16_wrap_value :
    signed(15 DOWNTO 0) := (OTHERS => '0');
    SIGNAL acc16_16_wrap :
    signed(15 DOWNTO 0);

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
    -- Clock.
    --------------------------------------------------------------------------

    clk <= NOT clk AFTER 5 ns;

    --------------------------------------------------------------------------
    -- INT8_ACC16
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
            bias8_16,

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
        -- INT8_ACC32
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
                bias8_32,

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
            -- INT16_ACC16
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
                    bias16_16,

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
                -- INT16_ACC32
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
                        bias16_32,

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
                            bias16_16_wrap,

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
                            -- Signed-value assertion helper.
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
                            -- std_logic assertion helper.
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
                        BEGIN
                            REPORT "========================================"
                                SEVERITY note;

                            REPORT "Starting MAC unit verification"
                                SEVERITY note;

                            REPORT "========================================"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- RESET TEST
                            ----------------------------------------------------------------------

                            rst <= '1';

                            WAIT UNTIL rising_edge(clk);

                            WAIT UNTIL rising_edge(clk);

                            rst <= '0';

                            WAIT UNTIL rising_edge(clk);

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_16,
                            to_signed(0, 16),
                            "INT8_ACC16 reset FAILED"
                            );
                            check_signed(
                            acc8_32,
                            to_signed(0, 32),
                            "INT8_ACC32 reset FAILED"
                            );
                            check_signed(
                            acc16_16,
                            to_signed(0, 16),
                            "INT16_ACC16 reset FAILED"
                            );
                            check_signed(
                            acc16_32,
                            to_signed(0, 32),
                            "INT16_ACC32 reset FAILED"
                            );
                            check_signed(
                            acc16_16_wrap,
                            to_signed(0, 16),
                            "INT16_ACC16_WRAP reset FAILED"
                            );
                            REPORT "Reset test PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- BIAS TEST
                            --
                            -- INT8 Q4:
                            --
                            --     bias = 2
                            --
                            -- aligned:
                            --
                            --     2 << 4 = 32
                            ----------------------------------------------------------------------

                            clear8_16 <= '1';

                            clear8_32 <= '1';

                            clear16_16 <= '1';

                            clear16_32 <= '1';

                            clear16_16_wrap <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_16 <= '0';

                            clear8_32 <= '0';

                            clear16_16 <= '0';

                            clear16_32 <= '0';

                            clear16_16_wrap <= '0';
                            bias8_16_value <=
                                to_signed(2, 8);

                            bias8_16 <= '1';

                            WAIT UNTIL rising_edge(clk);

                            bias8_16 <= '0';

                            WAIT UNTIL rising_edge(clk);

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_16,
                            to_signed(32, 16),
                            "INT8_ACC16 bias alignment FAILED"
                            );
                            REPORT "Bias alignment test PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- NORMAL MAC TEST
                            ----------------------------------------------------------------------

                            clear8_16 <= '1';

                            clear8_32 <= '1';

                            clear16_16 <= '1';

                            clear16_32 <= '1';

                            clear16_16_wrap <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_16 <= '0';

                            clear8_32 <= '0';

                            clear16_16 <= '0';

                            clear16_32 <= '0';

                            clear16_16_wrap <= '0';
                            a8_16 <= to_signed(10, 8);
                            b8_16 <= to_signed(20, 8);
                            enable8_16 <= '1';
                            a8_32 <= to_signed(10, 8);
                            b8_32 <= to_signed(20, 8);
                            enable8_32 <= '1';
                            a16_16 <= to_signed(10, 16);
                            b16_16 <= to_signed(20, 16);
                            enable16_16 <= '1';
                            a16_32 <= to_signed(10, 16);
                            b16_32 <= to_signed(20, 16);
                            enable16_32 <= '1';
                            a16_16_wrap <= to_signed(10, 16);
                            b16_16_wrap <= to_signed(20, 16);
                            enable16_16_wrap <= '1';
                            WAIT UNTIL rising_edge(clk);

                            enable8_16 <= '0';

                            enable8_32 <= '0';

                            enable16_16 <= '0';

                            enable16_32 <= '0';

                            enable16_16_wrap <= '0';

                            WAIT FOR 1 ns;
                            check_signed(
                            acc8_16,
                            to_signed(200, 16),
                            "INT8_ACC16 normal MAC FAILED"
                            );
                            check_signed(
                            acc8_32,
                            to_signed(200, 32),
                            "INT8_ACC32 normal MAC FAILED"
                            );
                            check_signed(
                            acc16_16,
                            to_signed(200, 16),
                            "INT16_ACC16 normal MAC FAILED"
                            );
                            check_signed(
                            acc16_32,
                            to_signed(200, 32),
                            "INT16_ACC32 normal MAC FAILED"
                            );
                            check_signed(
                            acc16_16_wrap,
                            to_signed(200, 16),
                            "INT16_ACC16_WRAP normal MAC FAILED"
                            );
                            REPORT "Normal MAC tests PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- POSITIVE OVERFLOW TEST
                            ----------------------------------------------------------------------

                            clear8_16 <= '1';

                            clear8_32 <= '1';

                            clear16_16 <= '1';

                            clear16_32 <= '1';

                            clear16_16_wrap <= '1';

                            WAIT UNTIL rising_edge(clk);

                            clear8_16 <= '0';

                            clear8_32 <= '0';

                            clear16_16 <= '0';

                            clear16_32 <= '0';

                            clear16_16_wrap <= '0';
                            ----------------------------------------------------------------------
                            -- INT8_ACC16:
                            --
                            -- 127 * 127 = 16129
                            --
                            -- 3 * 16129 = 48387
                            --
                            -- 48387 > 32767
                            ----------------------------------------------------------------------

                            a8_16 <= to_signed(127, 8);

                            b8_16 <= to_signed(127, 8);

                            enable8_16 <= '1';
                            ----------------------------------------------------------------------
                            -- INT8_ACC32:
                            --
                            -- 48387 fits comfortably inside 32 bits.
                            ----------------------------------------------------------------------

                            a8_32 <= to_signed(127, 8);

                            b8_32 <= to_signed(127, 8);

                            enable8_32 <= '1';
                            ----------------------------------------------------------------------
                            -- INT16_ACC16:
                            --
                            -- 32767 * 32767 is already outside signed 16-bit range.
                            ----------------------------------------------------------------------

                            a16_16 <= to_signed(32767, 16);

                            b16_16 <= to_signed(32767, 16);

                            enable16_16 <= '1';
                            ----------------------------------------------------------------------
                            -- INT16_ACC32:
                            --
                            -- One product fits.
                            --
                            -- Three products exceed signed 32-bit range.
                            ----------------------------------------------------------------------

                            a16_32 <= to_signed(32767, 16);

                            b16_32 <= to_signed(32767, 16);

                            enable16_32 <= '1';
                            ----------------------------------------------------------------------
                            -- WRAP mode.
                            --
                            -- 32767 * 32767 modulo 2^16 = 1
                            ----------------------------------------------------------------------

                            a16_16_wrap <= to_signed(32767, 16);

                            b16_16_wrap <= to_signed(32767, 16);

                            enable16_16_wrap <= '1';
                            WAIT UNTIL rising_edge(clk);

                            WAIT FOR 1 ns;
                            ----------------------------------------------------------------------
                            -- INT16_ACC16 saturation.
                            ----------------------------------------------------------------------

                            check_signed(
                            acc16_16,
                            signed_max(16),
                            "INT16_ACC16 positive saturation FAILED"
                            );
                            check_flag(
                            ov16_16,
                            '1',
                            "INT16_ACC16 overflow flag FAILED"
                            );
                            check_flag(
                            ov16_16_high,
                            '1',
                            "INT16_ACC16 high-overflow flag FAILED"
                            );
                            check_flag(
                            ov16_16_low,
                            '0',
                            "INT16_ACC16 low-overflow flag FAILED"
                            );
                            ----------------------------------------------------------------------
                            -- WRAP mode.
                            ----------------------------------------------------------------------

                            check_signed(
                            acc16_16_wrap,
                            to_signed(1, 16),
                            "INT16_ACC16 WRAP result FAILED"
                            );
                            check_flag(
                            ov16_16_wrap,
                            '1',
                            "INT16_ACC16 WRAP overflow flag FAILED"
                            );
                            ----------------------------------------------------------------------
                            -- Continue accumulating.
                            ----------------------------------------------------------------------

                            WAIT UNTIL rising_edge(clk);

                            WAIT UNTIL rising_edge(clk);

                            enable8_16 <= '0';

                            enable8_32 <= '0';

                            enable16_16 <= '0';

                            enable16_32 <= '0';

                            enable16_16_wrap <= '0';

                            WAIT FOR 1 ns;
                            ----------------------------------------------------------------------
                            -- INT8_ACC16.
                            ----------------------------------------------------------------------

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
                            "INT8_ACC16 high-overflow flag FAILED"
                            );
                            check_flag(
                            ov8_16_sticky,
                            '1',
                            "INT8_ACC16 sticky overflow FAILED"
                            );
                            ----------------------------------------------------------------------
                            -- INT8_ACC32.
                            ----------------------------------------------------------------------

                            check_signed(
                            acc8_32,
                            to_signed(48387, 32),
                            "INT8_ACC32 unexpected saturation"
                            );
                            check_flag(
                            ov8_32,
                            '0',
                            "INT8_ACC32 unexpected overflow"
                            );
                            ----------------------------------------------------------------------
                            -- INT16_ACC32.
                            ----------------------------------------------------------------------

                            check_signed(
                            acc16_32,
                            signed_max(32),
                            "INT16_ACC32 positive saturation FAILED"
                            );
                            check_flag(
                            ov16_32,
                            '1',
                            "INT16_ACC32 overflow flag FAILED"
                            );
                            check_flag(
                            ov16_32_high,
                            '1',
                            "INT16_ACC32 high-overflow flag FAILED"
                            );
                            REPORT "Positive overflow tests PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- NEGATIVE OVERFLOW TEST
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
                            "INT16_ACC16 negative overflow flag FAILED"
                            );
                            check_flag(
                            ov16_16_low,
                            '1',
                            "INT16_ACC16 low-overflow flag FAILED"
                            );
                            check_flag(
                            ov16_16_high,
                            '0',
                            "INT16_ACC16 high-overflow flag FAILED"
                            );
                            REPORT "Negative overflow test PASSED"
                                SEVERITY note;

                            ----------------------------------------------------------------------
                            -- FINAL RESULT
                            ----------------------------------------------------------------------

                            REPORT "========================================"
                                SEVERITY note;

                            REPORT "MAC unit verification PASSED"
                                SEVERITY note;

                            REPORT "========================================"
                                SEVERITY note;
                            WAIT;

                        END PROCESS;

                    END ARCHITECTURE sim;