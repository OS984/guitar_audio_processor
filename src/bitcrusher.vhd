library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.processor_parameters_pkg.all;

entity bitcrusher is
    generic (
        BINARY_REDUCTION : natural := 1
    );
    port (
        sclk            : in std_logic;
        input_buffer    : in std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        input_valid     : in std_logic;
        output_buffer   : out std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0);
        output_valid    : out std_logic
    );
end entity bitcrusher;

architecture rtl of bitcrusher is
    signal working_buffer_L    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_L          : std_logic := '0';
    signal working_buffer_R    : std_logic_vector(MONO_BITDEPTH - 2 downto 0) := (others => '0');
    signal sign_bit_R          : std_logic := '0';
    signal operation_completed : std_logic := '0';
    signal crushing_done_L     : std_logic := '0';
    signal crushing_done_R     : std_logic := '0';

begin
    
    process(sclk)
    begin
    if rising_edge(sclk) then
        
        -- don't latch output_valid
        output_valid <= '0';
        
        if input_valid = '1' then
            -- format new buffer
            working_buffer_L <= input_buffer(2 * MONO_BITDEPTH - 2 downto MONO_BITDEPTH);
            sign_bit_L       <= input_buffer(2 * MONO_BITDEPTH - 1);
            working_buffer_R <= input_buffer(MONO_BITDEPTH - 2 downto 0);
            sign_bit_R       <= input_buffer(MONO_BITDEPTH - 1);

            -- output completed buffer
            output_valid     <= '1';
            output_buffer    <= sign_bit_L & working_buffer_L & sign_bit_R & working_buffer_R;

            -- operate on buffer
            operation_completed <= '0';
            crushing_done_L <= '0';
            crushing_done_R <= '0';
        
        elsif operation_completed /= '1' then
            
            case BINARY_REDUCTION is
                
                when 1 =>
                    crushing_loop : for i in 0 to to_integer(shift_right(to_unsigned((MONO_BITDEPTH - 4), MONO_BITDEPTH), 1)) loop
                        
                        -- Left channel
                        if crushing_done_L /= '1' then
                            case sign_bit_L is
                                when '1' => 
                                    working_buffer_L(2 * i) <= working_buffer_L(2 * i) and working_buffer_L(2 * i + 1);
                                when others =>
                                    working_buffer_L(2 * i) <= working_buffer_L(2 * i) or working_buffer_L(2 * i + 1);
                            end case;
                            crushing_done_L <= '1';
                        else
                            case sign_bit_L is
                                when '1' => 
                                    working_buffer_L(2 * i + 1) <= '1';
                                when others =>
                                    working_buffer_L(2 * i + 1) <= '0';
                            end case;
                            operation_completed <= '1';
                        end if;
                        
                        -- Right channel
                        if crushing_done_R /= '1' then
                            case sign_bit_R is
                                when '1' => 
                                    working_buffer_R(2 * i) <= working_buffer_R(2 * i) and working_buffer_R(2 * i + 1);
                                when others =>
                                    working_buffer_R(2 * i) <= working_buffer_R(2 * i) or working_buffer_R(2 * i + 1);
                            end case;
                            crushing_done_R <= '1';
                        else
                            case sign_bit_R is
                                when '1' => 
                                    working_buffer_R(2 * i + 1) <= '1';
                                when others =>
                                    working_buffer_R(2 * i + 1) <= '0';
                            end case;
                        end if;
                        
                    end loop;
                
                when others =>
                    
                    -- Bypass
                    working_buffer_L <= working_buffer_L;
                    working_buffer_R <= working_buffer_R;
                    operation_completed <= '1';

            end case;

        
        end if;
    end if;
    end process;
    
    
end architecture rtl;