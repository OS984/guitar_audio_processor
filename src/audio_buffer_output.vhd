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
    signal buffered_audio_r  : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal pin_out           : std_logic := '0';
begin
    
    serial_output <= pin_out;

    process(sclk)
    begin
        if rising_edge(sclk) then
            lrck_r <= lrck;
        end if;
    end process;

    proc_name: process(sclk)
    begin
        if rising_edge(sclk) then
            if buffer_valid = '1' then
                buffered_audio    <= audio_buffer;
                -- breathing room to output previous buffer
                buffered_audio_r  <= buffered_audio;
            end if;        
        end if;
    end process;

    process(sclk)
        variable sample_position : integer := 0;
    begin
        if rising_edge(sclk) then
            sample_position := sample_position + 1;
            if lrck_r /= lrck and lrck = '0' then
                sample_position := 0;
            end if;
            pin_out <= buffered_audio_r(audio_buffer'high - sample_position);
        end if;
    end process;
    
    
end architecture rtl;