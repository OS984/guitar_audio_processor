library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity buffer_adder is
    generic (
        BUFFER_2_SHIFT     : positive := 1
    );
    port (

        sclk               : in std_logic;

        buffer_in_1        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid_1  : in std_logic;
        buffer_in_2        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid_2  : in std_logic;

        buffer_out         : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid   : out std_logic
    );
end entity buffer_adder;

architecture rtl of buffer_adder is
    signal working_buffer_L_1    : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal working_buffer_R_1    : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal working_buffer_L_2    : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal working_buffer_R_2    : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal operation_completed   : std_logic := '0';
begin
    
    process(sclk)
    begin
        if rising_edge(sclk) then
        
            -- don't latch buffer_out_valid
            buffer_out_valid <= '0';
            
            if buffer_in_valid_1 = '1' and buffer_in_valid_2 = '1' then
                
                -- format new buffers
                working_buffer_L_1   <= signed(buffer_in_1(2 * MONO_BITDEPTH - 1 downto MONO_BITDEPTH));
                working_buffer_R_1   <= signed(buffer_in_1(MONO_BITDEPTH - 1 downto 0));
                working_buffer_L_2   <= signed(buffer_in_2(2 * MONO_BITDEPTH - 1 downto MONO_BITDEPTH));
                working_buffer_R_2   <= signed(buffer_in_2(MONO_BITDEPTH - 1 downto 0));

                -- output completed buffer
                buffer_out_valid     <= '1';
                buffer_out           <= std_logic_vector(working_buffer_L_1) & std_logic_vector(working_buffer_R_1);

                -- operate on new buffers
                operation_completed  <= '0';
            
            elsif operation_completed /= '1' then

                -- preserve buffer lengths - store result of addition in buffer_1
                working_buffer_L_1   <= shift_right(working_buffer_L_1 + shift_right(working_buffer_L_2, BUFFER_2_SHIFT), 1);
                working_buffer_R_1   <= shift_right(working_buffer_R_1 + shift_right(working_buffer_R_2, BUFFER_2_SHIFT), 1);

                operation_completed <= '1';

            end if;    
            
        end if;
    end process;
    
    
end architecture rtl;