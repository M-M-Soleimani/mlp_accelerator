LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
PACKAGE fixed_point_pkg IS

    --------------------------------------------------------------------------
    -- Overflow behavior
    --------------------------------------------------------------------------

    TYPE overflow_mode_t IS (
        WRAP,
        SATURATE
    );

    --------------------------------------------------------------------------
    -- Signed integer range utilities
    --------------------------------------------------------------------------

    FUNCTION signed_min(
        width : POSITIVE
    ) RETURN signed;
    FUNCTION signed_max(
        width : POSITIVE
    ) RETURN signed;
    FUNCTION max_positive(
        a : POSITIVE;
        b : POSITIVE
    ) RETURN POSITIVE;

    --------------------------------------------------------------------------
    -- Signed multiplication
    --
    -- The result width is:
    --
    --     A_WIDTH + B_WIDTH
    --
    -- This preserves the complete multiplication result before any
    -- accumulator-width limitation is applied.
    --------------------------------------------------------------------------

    FUNCTION multiply_signed(
        a : signed;
        b : signed
    ) RETURN signed;
    
    --------------------------------------------------------------------------
    -- Fixed-width accumulation
    --
    -- Adds "addend" to "accumulator" and checks whether the result is
    -- outside the representable range of the result signal.
    --
    -- WRAP:
    --     Keep the lower result bits.
    --
    -- SATURATE:
    --     Clamp to signed minimum or maximum.
    --------------------------------------------------------------------------

    PROCEDURE accumulate_signed(
        accumulator : IN signed;
        addend : IN signed;
        mode : IN overflow_mode_t;

        result : OUT signed;

        overflow : OUT BOOLEAN;
        overflow_low : OUT BOOLEAN;
        overflow_high : OUT BOOLEAN
    );

    --------------------------------------------------------------------------
    -- Resize with overflow detection
    --
    -- Useful for operations such as bias alignment where a value may need
    -- to be reduced to the accumulator width.
    --------------------------------------------------------------------------

    PROCEDURE resize_fixed(
        value : IN signed;
        target_width : IN POSITIVE;
        mode : IN overflow_mode_t;

        result : OUT signed;

        overflow : OUT BOOLEAN;
        overflow_low : OUT BOOLEAN;
        overflow_high : OUT BOOLEAN
    );

END PACKAGE fixed_point_pkg;

PACKAGE BODY fixed_point_pkg IS

    --------------------------------------------------------------------------
    -- Return signed minimum value for a given width.
    --
    -- Example:
    --
    --     signed_min(8)  = -128
    --     signed_min(16) = -32768
    --------------------------------------------------------------------------

    FUNCTION signed_min(
        width : POSITIVE
    ) RETURN signed IS

        VARIABLE value : signed(width - 1 DOWNTO 0);

    BEGIN

        value := (OTHERS => '0');

        value(width - 1) := '1';

        RETURN value;

    END FUNCTION;

    --------------------------------------------------------------------------
    -- Return signed maximum value for a given width.
    --
    -- Example:
    --
    --     signed_max(8)  = 127
    --     signed_max(16) = 32767
    --------------------------------------------------------------------------

    FUNCTION signed_max(
        width : POSITIVE
    ) RETURN signed IS

        VARIABLE value : signed(width - 1 DOWNTO 0);

    BEGIN

        value := (OTHERS => '1');

        value(width - 1) := '0';

        RETURN value;

    END FUNCTION;

    --------------------------------------------------------------------------
    -- Maximum of two positive integers.
    --------------------------------------------------------------------------

    FUNCTION max_positive(
        a : POSITIVE;
        b : POSITIVE
    ) RETURN POSITIVE IS

    BEGIN

        IF a >= b THEN
            RETURN a;
        ELSE
            RETURN b;
        END IF;

    END FUNCTION;

    --------------------------------------------------------------------------
    -- Full-width signed multiplication.
    --------------------------------------------------------------------------

    FUNCTION multiply_signed(
        a : signed;
        b : signed
    ) RETURN signed IS

        VARIABLE result :
        signed(a'length + b'length - 1 DOWNTO 0);

    BEGIN

        result := a * b;

        RETURN result;

    END FUNCTION;

    --------------------------------------------------------------------------
    -- Accumulate with overflow detection.
    --------------------------------------------------------------------------

    PROCEDURE accumulate_signed(
        accumulator : IN signed;
        addend : IN signed;
        mode : IN overflow_mode_t;

        result : OUT signed;

        overflow : OUT BOOLEAN;
        overflow_low : OUT BOOLEAN;
        overflow_high : OUT BOOLEAN
    ) IS

        ----------------------------------------------------------------------
        -- One extra bit is used so that the addition itself cannot overflow
        -- before we perform the range comparison.
        ----------------------------------------------------------------------

        CONSTANT WORK_WIDTH : POSITIVE :=
        max_positive(
        accumulator'length,
        addend'length
        ) + 1;
        VARIABLE accumulator_ext :
        signed(WORK_WIDTH - 1 DOWNTO 0);

        VARIABLE addend_ext :
        signed(WORK_WIDTH - 1 DOWNTO 0);

        VARIABLE sum_ext :
        signed(WORK_WIDTH - 1 DOWNTO 0);

        VARIABLE min_ext :
        signed(WORK_WIDTH - 1 DOWNTO 0);

        VARIABLE max_ext :
        signed(WORK_WIDTH - 1 DOWNTO 0);

    BEGIN

        ----------------------------------------------------------------------
        -- Extend both operands before addition.
        ----------------------------------------------------------------------

        accumulator_ext :=
            resize(
            accumulator,
            WORK_WIDTH
            );

        addend_ext :=
            resize(
            addend,
            WORK_WIDTH
            );
        ----------------------------------------------------------------------
        -- Perform the addition at the wider internal precision.
        ----------------------------------------------------------------------

        sum_ext :=
            accumulator_ext + addend_ext;
        ----------------------------------------------------------------------
        -- Extend the destination range to the same working width.
        ----------------------------------------------------------------------

        min_ext :=
            resize(
            signed_min(result'length),
            WORK_WIDTH
            );

        max_ext :=
            resize(
            signed_max(result'length),
            WORK_WIDTH
            );
        ----------------------------------------------------------------------
        -- Detect overflow.
        ----------------------------------------------------------------------

        overflow_low :=
            sum_ext < min_ext;

        overflow_high :=
            sum_ext > max_ext;

        overflow :=
            overflow_low OR overflow_high;
        ----------------------------------------------------------------------
        -- Generate the final result.
        ----------------------------------------------------------------------

        IF NOT overflow THEN

            result :=
                resize(
                sum_ext,
                result'length
                );

        ELSIF mode = SATURATE THEN

            IF overflow_low THEN

                result :=
                    signed_min(
                    result'length
                    );

            ELSE

                result :=
                    signed_max(
                    result'length
                    );

            END IF;

        ELSE

            ------------------------------------------------------------------
            -- WRAP:
            --
            -- resize() keeps the lower bits and therefore implements the
            -- two's-complement fixed-width wrap behavior.
            ------------------------------------------------------------------

            result :=
                resize(
                sum_ext,
                result'length
                );

        END IF;

    END PROCEDURE;

    --------------------------------------------------------------------------
    -- Resize a signed value while explicitly detecting overflow.
    --------------------------------------------------------------------------

    PROCEDURE resize_fixed(
        value : IN signed;
        target_width : IN POSITIVE;
        mode : IN overflow_mode_t;

        result : OUT signed;

        overflow : OUT BOOLEAN;
        overflow_low : OUT BOOLEAN;
        overflow_high : OUT BOOLEAN
    ) IS

        VARIABLE value_ext :
        signed(value'length DOWNTO 0);

        VARIABLE min_ext :
        signed(value'length DOWNTO 0);

        VARIABLE max_ext :
        signed(value'length DOWNTO 0);

    BEGIN

        ----------------------------------------------------------------------
        -- No narrowing is required.
        ----------------------------------------------------------------------

        IF target_width >= value'length THEN

            result :=
                resize(
                value,
                result'length
                );

            overflow :=
                false;

            overflow_low :=
                false;

            overflow_high :=
                false;

            RETURN;

        END IF;
        ----------------------------------------------------------------------
        -- Extend before comparison.
        ----------------------------------------------------------------------

        value_ext :=
            resize(
            value,
            value'length + 1
            );

        min_ext :=
            resize(
            signed_min(target_width),
            value'length + 1
            );

        max_ext :=
            resize(
            signed_max(target_width),
            value'length + 1
            );
        ----------------------------------------------------------------------
        -- Detect overflow.
        ----------------------------------------------------------------------

        overflow_low :=
            value_ext < min_ext;

        overflow_high :=
            value_ext > max_ext;

        overflow :=
            overflow_low OR overflow_high;
        ----------------------------------------------------------------------
        -- Generate output.
        ----------------------------------------------------------------------

        IF NOT overflow THEN

            result :=
                resize(
                value,
                result'length
                );

        ELSIF mode = SATURATE THEN

            IF overflow_low THEN

                result :=
                    signed_min(
                    result'length
                    );

            ELSE

                result :=
                    signed_max(
                    result'length
                    );

            END IF;

        ELSE

            result :=
                resize(
                value,
                result'length
                );

        END IF;

    END PROCEDURE;

END PACKAGE BODY fixed_point_pkg;