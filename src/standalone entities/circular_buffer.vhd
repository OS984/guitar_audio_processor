library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity circular_buffer is
    generic (
        BUFFER_RAM_DEPTH : natural := 1
    );
    port (

        sclk             : in std_logic;

        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;

        buffer_out       : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : out std_logic
    );
end entity circular_buffer;

architecture rtl of circular_buffer is
    type buffer_ram_t is array (0 to BUFFER_RAM_DEPTH - 1) of std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
    
    signal buffer_ram     : buffer_ram_t                            := (others => (others => '0'));
    signal working_buffer : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal re             : std_logic := '0';
    signal address        : integer   := 0;
begin
    
    process(sclk)
    begin
        if rising_edge(sclk) then
            buffer_out_valid <= '0';
            re <= '0';
            if buffer_in_valid = '1' then
                
                re <= '1';
                
                -- read out from address
                working_buffer   <= buffer_in;
                buffer_out       <= buffer_ram(address);
                buffer_out_valid <= '1';

            end if;

            -- write into address
            if re = '1' then
                
                buffer_ram(address) <= working_buffer;
                
                -- increment address
                if address = BUFFER_RAM_DEPTH - 1 then
                    address <= 0;
                else
                    address <= address + 1;
                end if;
            
            end if;
        end if;
    end process;
    
    
end architecture rtl;