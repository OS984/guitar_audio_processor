library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity fancy_circular_buffer is
    generic (
        MAX_BUFFER_RAM_DEPTH : natural := 1
    );
    port (

        sclk             : in std_logic;

        depth_reduction  : in natural range 0 to MAX_BUFFER_RAM_DEPTH - 1;

        buffer_in        : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_in_valid  : in std_logic;

        buffer_out       : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_out_valid : out std_logic

    );
end entity fancy_circular_buffer;

architecture rtl of fancy_circular_buffer is
    type buffer_ram_t is array (0 to MAX_BUFFER_RAM_DEPTH) of std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
    
    signal buffer_ram        : buffer_ram_t := (others => (others => '0'));
    signal working_buffer    : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal we                : std_logic := '0';
    signal address           : natural range 0 to MAX_BUFFER_RAM_DEPTH := 0;
    signal working_depth     : natural range 0 to MAX_BUFFER_RAM_DEPTH := MAX_BUFFER_RAM_DEPTH;
    signal working_depth_r   : natural range 0 to MAX_BUFFER_RAM_DEPTH := MAX_BUFFER_RAM_DEPTH;
    signal buffer_resize     : std_logic := '1';
    signal buffer_increasing : std_logic := '1';
begin
    
    read_writing_proc : process(sclk)
    begin
        if rising_edge(sclk) then
            buffer_out_valid <= '0';
            we <= '0';
            if buffer_in_valid = '1' then  
            
                if address = working_depth_r and buffer_resize = '1' and buffer_increasing = '0' then
                    -- working_depth_r > working_depth
                    we <= '0';
                    -- read out from address
                    working_buffer   <= buffer_in;
                    buffer_out       <= buffer_ram(address);
                    buffer_out_valid <= '1';
                    address          <= 0;
                elsif address = working_depth and buffer_resize = '1' and buffer_increasing = '1' then
                    -- working_depth > working_depth_r
                    we <= '1';
                    -- write but don't read out
                else 
                    we <= '1';
                    -- read out from address
                    working_buffer   <= buffer_in;
                    buffer_out       <= buffer_ram(address);
                    buffer_out_valid <= '1';
                end if; 
            end if;

            -- write into address
            if we = '1' then
                
                if address = working_depth then
                    if buffer_resize = '1' and buffer_increasing = '0' then
                        -- working_depth < working_depth_r so loop in read block
                        address <= address + 1;
                    else
                        address <= 0;
                    end if;
                else
                    address <= address + 1;
                end if;  
                buffer_ram(address) <= working_buffer;

            
            end if;
        end if;
    end process;

    working_depth_update_proc : process(sclk)
    begin
        if rising_edge(sclk) then
            -- try to update at sane time
            if buffer_in_valid = '1' then
                if address = 0 then
                    working_depth <= MAX_BUFFER_RAM_DEPTH - depth_reduction;
                    working_depth_r <= working_depth;
                end if;
            end if;
        end if;
    end process;

    -- make sure we don't write into final slot of working buffer and strand data
    depth_change_safe_proc : process(sclk)
    begin
        if rising_edge(sclk) then
            buffer_resize <= '0';
            buffer_increasing <= '0';
            if working_depth_r /= working_depth then
                buffer_resize <= '1';
                if working_depth > working_depth_r then
                    buffer_increasing <= '1';
                end if;
            end if;
        end if;
    end process;
    
    
end architecture rtl;