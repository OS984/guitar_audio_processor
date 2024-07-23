-- first effects component! :)
library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity bitlimiter is
    generic (
        LOWER_BOUND_L   : natural := 23;
        UPPER_BOUND_L   : natural := 30;
        LOWER_BOUND_R   : natural := 23;
        UPPER_BOUND_R   : natural := 30
    );
    port (
        sclk            : in std_logic;
        input_buffer    : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        input_valid     : in std_logic;
        output_buffer   : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        output_valid    : out std_logic
    );
end entity bitlimiter;

architecture rtl of bitlimiter is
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
                working_buffer_L(LOWER_BOUND_L - 1 downto 0) <= (others => '0');
                working_buffer_L(MONO_BITDEPTH - 2 downto UPPER_BOUND_L) <= (others => '0');
            else
                working_buffer_L(LOWER_BOUND_L - 1 downto 0) <= (others => '1');
                working_buffer_L(MONO_BITDEPTH - 2 downto UPPER_BOUND_L) <= (others => '1');
            end if;

            if sign_bit_R = '0' then
                working_buffer_R(LOWER_BOUND_R - 1 downto 0) <= (others => '0');
                working_buffer_R(MONO_BITDEPTH - 2 downto UPPER_BOUND_R) <= (others => '0');
            else
                working_buffer_R(LOWER_BOUND_R - 1 downto 0) <= (others => '1');
                working_buffer_R(MONO_BITDEPTH - 2 downto UPPER_BOUND_R) <= (others => '0');
            end if;

            operation_completed <= '1';
        end if;
    end if;
    end process;
    
end architecture rtl;