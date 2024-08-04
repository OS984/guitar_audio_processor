library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity soft_limiter is
    generic (
        LIMIT : unsigned(MONO_BITDEPTH - 2 downto 0) := (26 => '1', others => '0')
    );
    port (
        sclk             : in std_logic;

        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;

        buffer_out       : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : out std_logic
    );
end entity soft_limiter;

architecture rtl of soft_limiter is
    signal working_buffer_L    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_L          : std_logic := '0';
    signal working_buffer_R    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_R          : std_logic := '0';
    signal operation_completed : std_logic := '0';
begin
    
    process(sclk)
    begin
        if rising_edge(sclk) then
        
            -- don't latch buffer_out_valid
            buffer_out_valid <= '0';
            
            if buffer_in_valid = '1' then
                -- format new buffer
                working_buffer_L <= buffer_in(2 * MONO_BITDEPTH - 2 downto MONO_BITDEPTH);
                sign_bit_L       <= buffer_in(2 * MONO_BITDEPTH - 1);
                working_buffer_R <= buffer_in(MONO_BITDEPTH - 2 downto 0);
                sign_bit_R       <= buffer_in(MONO_BITDEPTH - 1);

                -- output completed buffer
                buffer_out_valid     <= '1';
                buffer_out           <= sign_bit_L & working_buffer_L & sign_bit_R & working_buffer_R;

                -- operate on buffer
                operation_completed  <= '0';
            
            elsif operation_completed /= '1' then

                -- for the sake of simplicity - let's just do a simple averaging to smooth out the peak
                if sign_bit_L = '0' then
                    if unsigned(working_buffer_L) > LIMIT then
                        working_buffer_L <= std_logic_vector(shift_right(unsigned(working_buffer_L) + LIMIT, 1));
                    end if;
                else
                    if unsigned(not working_buffer_L) > LIMIT then
                        working_buffer_L <= not std_logic_vector( shift_right( (not unsigned(working_buffer_L)) + LIMIT, 1) );
                    end if;
                end if;

                if sign_bit_R = '0' then
                    if unsigned(working_buffer_R) > LIMIT then
                        working_buffer_R <= std_logic_vector(shift_right(unsigned(working_buffer_R) + LIMIT, 1));
                    end if;
                else
                    if unsigned(not working_buffer_R) > LIMIT then
                        working_buffer_R <= not std_logic_vector( shift_right( (not unsigned(working_buffer_R)) + LIMIT, 1) );
                    end if;
                end if;
                operation_completed <= '1';
            end if;

        end if;
    end process;
    
    
end architecture rtl;