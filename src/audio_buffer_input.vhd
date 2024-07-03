library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

use work.processor_parameters_pkg.all;

entity audio_buffer_input is
    port (
        serial_input : in std_logic;
        sclk         : in std_logic;
        lrck         : in std_logic;

        audio_buffer : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        valid        : out std_logic
    );
end entity audio_buffer_input;

architecture rtl of audio_buffer_input is
    signal buffered_audio  : std_logic_vector(audio_buffer'range);
    signal sample_position : integer := 0;
    signal lrck_r          : std_logic := '0';
begin

    process(sclk)
    begin
        if rising_edge(sclk) then
            lrck_r <= lrck;
        end if;
    end process;
    
    process(sclk)
    begin
        if rising_edge(sclk) then
            valid <= '0';
            sample_position <= sample_position + 1;
            -- start from left channel because it makes buffer layout nice
            -- ( L[MSB -> LSB] & R[MSB -> LSB] )
            if lrck_r /= lrck and lrck = '0' then
                sample_position <= 0;
            end if;
            if sample_position = 0 then
                audio_buffer <= buffered_audio;
                valid        <= '1';
            end if;
            buffered_audio(audio_buffer'high - sample_position) <= serial_input;
        end if;
    end process;

    
    
    
end architecture rtl;