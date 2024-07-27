library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity hard_limiter is
    generic (
        LIMIT : unsigned(MONO_BITDEPTH - 2 downto 0) := (26 => '1', others => '0')
    );
    port (
        sclk             : in std_logic;

        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;

        buffer_out       : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : in std_logic;
    );
end entity hard_limiter;

architecture rtl of hard_limiter is
    signal working_buffer_L    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_L          : std_logic := '0';
    signal working_buffer_R    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_R          : std_logic := '0';
    signal operation_completed : std_logic := '0';
begin
    
    process(sclk)
    begin
        if rising_edge(sclk) then
        
            -- don't latch output_valid
            output_valid <= '0';
            
            if input_valid = '1' then
                -- format new buffer
                working_buffer_L <= input_buffer(2 * MONO_BITDEPTH - 2 downto MONO_BITDEPTH);
                sign_bit_L       <= input_buffer(2 * MONO_BITDEPTH - 1);
                working_buffer_R <= input_buffer(MONO_BITDEPTH - 2 downto 0);
                sign_bit_R       <= input_buffer(MONO_BITDEPTH - 1);

                -- output completed buffer
                output_valid     <= '1';
                output_buffer    <= sign_bit_L & working_buffer_L & sign_bit_R & working_buffer_R;

                -- operate on buffer
                operation_completed <= '0';
            
            elsif operation_completed /= '1' then

                if sign_bit_L = '0' then
                    if working_buffer_L > LIMIT then
                        working_buffer_L <= LIMIT;
                    end if;
                else
                    if not working_buffer_L > LIMIT then
                        working_buffer_L <= not LIMIT;
                    end if;
                end if;

                if sign_bit_R = '0' then
                    if working_buffer_R > LIMIT then
                        working_buffer_R <= LIMIT;
                    end if;
                else
                    if not working_buffer_R > LIMIT then
                        working_buffer_R <= not LIMIT;
                    end if;
                end if;

                operation_completed <= '1';
            end if;

        end if;
    end process;
    
    
end architecture rtl;