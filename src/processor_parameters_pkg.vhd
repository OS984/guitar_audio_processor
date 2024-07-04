library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

package processor_parameters_pkg is
    
    constant MONO_BITDEPTH     : integer := 32;
    
    -- MCLK / SCLK period  = 2 ^ (SLCK_COUNTER_BITS + 1) 
    constant SCLK_COUNTER_BITS : integer := 2;
    
    -- LRCK / SCLK period  = 2 ^ (LRCK_COUNTER_BITS + 1)
    constant LRCK_COUNTER_BITS : integer := 5;

end package;