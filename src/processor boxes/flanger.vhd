library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity flanger is
    port (

        sclk             : in std_logic;

        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;

        buffer_out       : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : out std_logic

    );
end entity flanger;

architecture rtl of flanger is
    signal delayed_buffer       : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal delayed_buffer_valid : std_logic := '0';
    signal buffer_in_r          : std_logic_vector(buffer_in'range);
    signal buffer_in_valid_r    : std_logic;
begin
    
    align_w_delay_buf : process(sclk)
    begin
        buffer_in_r       <= buffer_in;
        buffer_in_valid_r <= buffer_in_valid;
    end process;

    delay_line_inst : entity work.circular_buffer
    generic map (
        -- roughly 1 ms delay
        BUFFER_RAM_DEPTH => 45
    )
    port map (
        
        sclk             => sclk,
        
        buffer_in        => buffer_in,
        buffer_in_valid  => buffer_in_valid,
        
        buffer_out       => delayed_buffer,
        buffer_out_valid => delayed_buffer_valid

    );
    
    signal_adder_inst : entity work.buffer_adder
    port map (
        
        sclk              => sclk,

        buffer_in_1       => buffer_in_r,
        buffer_in_valid_1 => buffer_in_valid_r,

        buffer_in_2       => delayed_buffer,
        buffer_in_valid_2 => delayed_buffer_valid,
        
        buffer_out        => buffer_out,
        buffer_out_valid  => buffer_out_valid
    );
    
end architecture rtl;