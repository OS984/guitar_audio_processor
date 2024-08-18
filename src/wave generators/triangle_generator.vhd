library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity triangle_generator is
    generic (
        UPDATE_PERIOD    : natural;
        UPDATE_INCREMENT : natural;
        MAX_DEPTH        : natural
    );
    port (
        sclk            : in std_logic;
        buffer_in_valid : in std_logic;
        wave_output     : out natural range 0 to MAX_DEPTH - 1
    );
end entity triangle_generator;

architecture rtl of triangle_generator is
    signal buffer_count : natural range 0 to UPDATE_PERIOD - 1 := 0;
    signal amplitude    : natural range 0 to MAX_DEPTH - 1 := 0;
    signal increment_d  : std_logic := '0';
begin
    
    buffer_counting_proc : process(sclk)
    begin
        if rising_edge(sclk) then
            if buffer_in_valid = '1' then
                if buffer_count = UPDATE_PERIOD - 1 then
                    buffer_count <= 0;
                else
                    buffer_count <= buffer_count + 1;
                end if;
            end if;
        end if;
    end process;
    
    wave_forming_proc : process(sclk)
    begin
        if rising_edge(sclk) then
            if buffer_in_valid = '1' then
                if buffer_count = UPDATE_PERIOD - 1 then

                    case increment_d is

                        -- upwards section
                        when '0'    =>
                            amplitude <= amplitude + UPDATE_INCREMENT;
                            if amplitude = MAX_DEPTH - UPDATE_INCREMENT then
                                increment_d <= '1';
                            end if; 

                        -- downwards section
                        when '1'    =>
                            amplitude <= amplitude - UPDATE_INCREMENT;
                            if amplitude = UPDATE_INCREMENT then
                                increment_d <= '0';
                            end if; 

                        -- shouldn't happen but let's pander to VHDL's sadistic needs
                        when others =>
                            increment_d <= '0';

                    end case;


                end if;
            end if;
        end if;
    end process;

    wave_output <= amplitude;
    
end architecture rtl;