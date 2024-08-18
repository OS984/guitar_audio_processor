library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

use work.processor_parameters_pkg.all;

entity processor_tb is
end entity processor_tb;

architecture rtl of processor_tb is
    CONSTANT PERIOD   : time := 50ns;

    signal mclk                   : std_logic := '0';
    signal sclk                   : std_logic := '0';
    signal lrck                   : std_logic := '0';
    signal serial_out             : std_logic := '0';
    signal final_out              : std_logic := '0';
    signal buffered_output        : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal buffered_output_valid  : std_logic := '0';
    signal test_buffer            : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
    signal test_valid             : std_logic;
    signal test_out               : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
    signal test_out_valid         : std_logic;
    signal wave_output            : natural range 0 to 15;
begin

    -- set stuff to test
    process(sclk)
        variable sclk_counter : integer := 0;
    begin
        if falling_edge(sclk) then
            sclk_counter := sclk_counter + 1;
            serial_out <= '0';
            if sclk_counter = 193 or sclk_counter = 195 or sclk_counter = 197 then
                serial_out <= '1';
            end if;
        end if;
    end process;
    clk_gen : process
    begin
        mclk <= not mclk;
        wait for PERIOD / 2;
    end process;
    
    gen_sclk: process(mclk)
        variable edge_counter : unsigned(SCLK_COUNTER_BITS - 1 downto 0) := (others => '0');
        begin
            if rising_edge(mclk) then
                edge_counter := edge_counter + 1;
                if edge_counter = 0 then
                    sclk <= not sclk;
                end if;
            end if;
        end process gen_sclk;

    gen_lrck: process(sclk)
        variable edge_counter : unsigned(LRCK_COUNTER_BITS - 1 downto 0) := (others => '0');
        begin
            if falling_edge(sclk) then
                edge_counter := edge_counter + 1;
                if edge_counter = 0 then
                    lrck <= not lrck;
                end if;
            end if;
    end process gen_lrck;

    audio_buffer_in : entity work.audio_buffer_input
    port map (
        serial_input  => serial_out,
        sclk          => sclk,
        lrck          => lrck,

        audio_buffer  => test_buffer,
        valid         => test_valid
    );

    triangle_gen_inst : entity work.triangle_generator
    generic map (
        UPDATE_PERIOD    => 12,
        UPDATE_INCREMENT => 1,
        MAX_DEPTH        => 4 
    )
    port map (
        sclk             => sclk,
        buffer_in_valid  => test_valid,
        wave_output      => wave_output
    );

    fancy_buffer_inst : entity work.fancy_circular_buffer
    generic map (
        MAX_BUFFER_RAM_DEPTH => 6
    )
    port map (
        sclk => sclk,
        depth_reduction => wave_output,
        buffer_in => test_buffer,
        buffer_in_valid => test_valid,
        buffer_out => test_out,
        buffer_out_valid => test_out_valid
    );

    audio_buffer_out : entity work.audio_buffer_output
    port map (
        audio_buffer  => test_out,
        buffer_valid  => test_out_valid,
        sclk          => sclk,
        lrck          => lrck,
        serial_output => final_out
    );


end architecture rtl;