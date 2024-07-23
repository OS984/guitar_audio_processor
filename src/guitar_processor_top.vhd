library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

use work.processor_parameters_pkg.all;
entity guitar_processor_top is
    port (
        clk          : in std_logic;
        board_switch : in std_logic;
        
        ad_sdout     : in std_logic;     
        da_sdin      : out std_logic;
        
        da_mclk      : out std_logic;
        ad_mclk      : out std_logic;
        da_sclk      : out std_logic;
        ad_sclk      : out std_logic;
        da_lrck      : out std_logic;
        ad_lrck      : out std_logic;
        led          : out std_logic_vector(15 downto 0)
    );
end entity guitar_processor_top;

architecture rtl of guitar_processor_top is
    
    signal reset_sig              : std_logic := '0';
    signal mclk                   : std_logic;
    signal mclk_good              : std_logic := '0';
    signal sclk                   : std_logic := '0';
    signal lrck                   : std_logic := '0';
    signal buffered_input         : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal buffered_input_valid   : std_logic := '0';
    signal buffered_output        : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal buffered_output_valid  : std_logic := '0';


    -- bitcrushing
    signal bitcrusher_input         : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal bitcrusher_input_valid   : std_logic := '0';
    signal bitcrusher_output        : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal bitcrusher_output_valid  : std_logic := '0';

    -- bitlimiting
    signal bitlimiter_input         : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal bitlimiter_input_valid   : std_logic := '0';
    signal bitlimiter_output        : std_logic_vector(2 * MONO_BITDEPTH - 1 downto 0) := (others => '0');
    signal bitlimiter_output_valid  : std_logic := '0';

    -- Clock wizard IP core
    component clk_wiz_0
    port (
        clk_in1           : in     std_logic;
        reset             : in     std_logic;
        clk_out1          : out    std_logic;
        locked            : out    std_logic
    );
    end component;

begin
    
    -- Clock generation and pinning --

    da_mclk <= mclk;
    ad_mclk <= mclk;
    da_sclk <= sclk;
    ad_sclk <= sclk;
    da_lrck <= lrck;
    ad_lrck <= lrck;

    gen_mclk : clk_wiz_0
    port map (
        clk_in1  => clk,
        reset    => reset_sig,
        clk_out1 => mclk,
        locked   => mclk_good
    );
    
    gen_sclk: process(mclk)
    variable edge_counter : unsigned(SCLK_COUNTER_BITS - 1 downto 0) := (others => '0');
    begin
        if rising_edge(mclk) then
            if mclk_good = '1' then
                edge_counter := edge_counter + 1;
                if edge_counter = 0 then
                    sclk <= not sclk;
                end if;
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

        serial_input => ad_sdout,
        sclk         => sclk,
        lrck         => lrck,

        audio_buffer => buffered_input,
        valid        => buffered_input_valid
    );

    ---------------------- PROCESSING -----------------------
    bitcrusher_input       <= buffered_input;
    bitcrusher_input_valid <= buffered_input_valid;

    bitcrusher : entity work.bitcrusher
    generic map (
        BINARY_REDUCTION => 1
    )
    port map (
        sclk => sclk,
        input_buffer    => bitcrusher_input,
        input_valid     => bitcrusher_input_valid,
        output_buffer   => bitcrusher_output,
        output_valid    => bitcrusher_output_valid
    ); 

    bitlimiter_input       <= bitcrusher_output;
    bitlimiter_input_valid <= bitcrusher_output_valid;

    bitlimiter : entity work.bitlimiter
    generic map (
        LOWER_BOUND_L   => 24,
        LOWER_BOUND_R   => 24,
        UPPER_BOUND_L   => 26,
        UPPER_BOUND_R   => 26
    )
    port map (
        sclk            => sclk,
        input_buffer    => bitlimiter_input, 
        input_valid     => bitlimiter_input_valid,
        output_buffer   => bitlimiter_output,
        output_valid    => bitlimiter_output_valid
    );

    bypass_mux : process
    begin

        -- always kill unused right channel
        buffered_output(31 downto 0)  <= (others => '0');
        
        if board_switch = '1' then
            buffered_output(63 downto 32) <= buffered_input(63 downto 32);
            buffered_output_valid <= buffered_input_valid;
        else
            buffered_output(63 downto 32) <= bitlimiter_output(63 downto 32);
            buffered_output_valid <= bitlimiter_output_valid;
        end if;
    end process;
    

    ---------------------------------------------------------

    -- trace packets - remember it's in 2's complement!
    process(buffered_output_valid)
    begin
        if rising_edge(buffered_output_valid) then
            if buffered_output(63) = '1' then
                led <= not buffered_output(62 downto 47);
            else
                led <= buffered_output(62 downto 47);
            end if;
        end if;
    end process;
   
    
    
    audio_buffer_out : entity work.audio_buffer_output
    port map (
        
        audio_buffer  => buffered_output,
        buffer_valid  => buffered_output_valid,
        sclk          => sclk,
        lrck          => lrck,

        serial_output => da_sdin
    );
    

end architecture rtl;