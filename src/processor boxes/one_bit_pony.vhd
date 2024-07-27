library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity one_bit_pony is
    port (
        sclk             : in std_logic;
        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;
        buffer_out       : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : out std_logic
    );
end entity one_bit_pony;

architecture rtl of one_bit_pony is
    
begin
    
    bitcrusher : entity work.bitcrusher
    generic map (
        BINARY_REDUCTION => 1
    )
    port map (
        sclk            => sclk,
        input_buffer    => buffer_in,
        input_valid     => buffer_in_valid,
        output_buffer   => bitcrusher_output,
        output_valid    => bitcrusher_output_valid
    ); 

    bitlimiter_input       <= bitcrusher_output;
    bitlimiter_input_valid <= bitcrusher_output_valid;

    bitlimiter : entity work.bitlimiter
    generic map (
        LOWER_BOUND_L   => 24,
        LOWER_BOUND_R   => 24,
        UPPER_BOUND_L   => 26,
        UPPER_BOUND_R   => 26
    )
    port map (
        sclk            => sclk,
        input_buffer    => bitlimiter_input, 
        input_valid     => bitlimiter_input_valid,
        output_buffer   => buffer_out,
        output_valid    => buffer_out_valid
    );
    
    
end architecture rtl;