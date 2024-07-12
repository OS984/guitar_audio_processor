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
    signal buffered_audio    : std_logic_vector(audio_buffer'range) := (others => '0');
    signal buffer_valid      : std_logic := '0';
    signal buffer_valid_r    : std_logic := '0';
    signal lrck_r            : std_logic := '0';
    signal out_sync          : std_logic := '0';
    signal sample_position   : integer   := 0;
    signal sample_position_r : integer   := 0;
begin

    process(sclk)
    begin
        if rising_edge(sclk) then
            lrck_r <= lrck;
        end if;
    end process;

    sync_channel : process(sclk)
    begin
        if rising_edge(sclk) then
            if lrck_r /= lrck and lrck = '0' then
                out_sync <= '1';
            end if;
        end if;
    end process;

    process(sclk)
    begin
        if falling_edge(sclk) then
            valid <= '0';
            if out_sync = '1' then
                sample_position   <= sample_position + 1;
                sample_position_r <= sample_position;
                if sample_position = 2 * MONO_BITDEPTH - 1 then
                    sample_position <= 0;
                elsif sample_position = 1 then
                    valid        <= '1';
                    audio_buffer <= buffered_audio;   
                end if;
                buffered_audio(2 * MONO_BITDEPTH - 1 - sample_position_r) <= serial_input;
            end if;
        end if;
    end process;
    
    
    
end architecture rtl;