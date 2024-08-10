library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity buffer_adder is
    generic (
        BUFFER_2_SHIFT     : natural := 0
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
    signal buffer_1_ready        : std_logic := '0';
    signal buffer_2_ready        : std_logic := '0';
    signal output_buffer_L       : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal output_buffer_R       : signed(MONO_BITDEPTH - 1 downto 0) := (others => '0');
begin
    
    process(sclk)
    begin
        if rising_edge(sclk) then
        
            -- don't latch buffer_out_valid
            buffer_out_valid <= '0';
            
            if buffer_in_valid_1 = '1' then
                buffer_1_ready <= '1';
                working_buffer_L_1 <= signed(buffer_in_1(2 * MONO_BITDEPTH - 1 downto MONO_BITDEPTH));
                working_buffer_R_1 <= signed(buffer_in_1(MONO_BITDEPTH - 1 downto 0));
            end if;

            if buffer_in_valid_2 = '1' then
                buffer_2_ready <= '1';
                working_buffer_L_2 <= signed(buffer_in_2(2 * MONO_BITDEPTH - 1 downto MONO_BITDEPTH));
                working_buffer_R_2 <= signed(buffer_in_2(MONO_BITDEPTH - 1 downto 0));
            end if;

            if buffer_1_ready = '1' and buffer_2_ready = '1' then

                buffer_1_ready <= '0';
                buffer_2_ready <= '0';

                -- preserve buffer lengths - store result of addition in buffer_1
                output_buffer_L  <= shift_right(working_buffer_L_1 + shift_right(working_buffer_L_2, BUFFER_2_SHIFT), 1);
                output_buffer_R  <= shift_right(working_buffer_R_1 + shift_right(working_buffer_R_2, BUFFER_2_SHIFT), 1);

                operation_completed <= '1';

            end if;    
            
            if operation_completed = '1' then
                operation_completed <= '0';
                buffer_out_valid    <= '1';
                buffer_out          <= std_logic_vector(output_buffer_L & output_buffer_R);
            end if;

        end if;
    end process;
    
    
end architecture rtl;