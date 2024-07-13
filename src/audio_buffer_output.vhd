library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

use work.processor_parameters_pkg.all;

entity audio_buffer_output is
    port (
        
        audio_buffer  : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        buffer_valid  : in std_logic;
        sclk          : in std_logic;
        lrck          : in std_logic;

        serial_output : out std_logic
    );
end entity audio_buffer_output;

architecture rtl of audio_buffer_output is
    signal lrck_r            : std_logic := '0';
    signal buffered_audio    : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal to_output         : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal pin_out           : std_logic := '0';
    signal sample_position   : integer := 0;
    signal out_sync          : std_logic := '0';
    signal outputting        : std_logic := '0'; --debug
begin
    
    serial_output <= pin_out;

    process(buffer_valid)
    begin
        if rising_edge(buffer_valid) then
            buffered_audio <= audio_buffer;
        end if;
    end process;

    -- queue up incoming buffer
    process(sclk)
    begin
        if rising_edge(sclk) then
            if sample_position = 2 * MONO_BITDEPTH - 1 then
                to_output <= buffered_audio;
            end if;
        end if;
    end process;

    process(sclk)
    begin
        if rising_edge(sclk) then
            lrck_r <= lrck;
        end if;
    end process;

    sync_frame : process(sclk)
    begin
        if rising_edge(sclk) then
            if lrck_r /= lrck and lrck = '0' then
                out_sync <= '1';
            end if;
        end if;
    end process;

    mark_buffer_data : process(sclk)
    begin
        outputting <= '0';
        if falling_edge(sclk) then
            if out_sync = '1' then
                sample_position   <= sample_position + 1;
                if sample_position = 2 * MONO_BITDEPTH - 1 then
                    sample_position <= 0;
                end if;
                pin_out <= to_output(2 * MONO_BITDEPTH - 1 - sample_position);
                outputting <= '1';
            end if;
        end if;
    end process;
    
    
end architecture rtl;