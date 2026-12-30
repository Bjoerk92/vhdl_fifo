------------------------------------------------------------------------------------------------------------------------
-- @file fifo.vhdl
-- @brief Test bench of the fifo implementation
-- @date 29/12/2026
-- @author @Bjoerk92
------------------------------------------------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;
USE std.env.all;

ENTITY fifo_tb IS
END ENTITY fifo_tb;

ARCHITECTURE test OF fifo_tb is

    SIGNAL clk              : STD_LOGIC := '0';                                     -- Clock
    SIGNAL n_rst            : STD_LOGIC := '0';                                     -- reset
    SIGNAL wr_en            : STD_LOGIC := '0';                                     -- write enable
    SIGNAL wr_data          : STD_LOGIC_VECTOR(7 DOWNTO 0) := (OTHERS => '0');      -- Write data signal
    SIGNAL rd_en            : STD_LOGIC := '0';                                     -- read enable
    SIGNAL rd_data          : STD_LOGIC_VECTOR(7 DOWNTO 0) := (OTHERS => '0');      -- read data signal
    SIGNAL full             : STD_LOGIC := '0';                                     -- full flag
    SIGNAL empty            : STD_LOGIC := '0';                                     -- empty flag

    COMPONENT FIFO IS
        PORT (
        n_rst    : IN  STD_LOGIC;
        wr_en    : IN  STD_LOGIC;
        wr_data  : IN  STD_LOGIC_VECTOR(7 DOWNTO 0);
        full     : OUT STD_LOGIC;
        rd_en    : IN  STD_LOGIC;
        rd_data  : OUT STD_LOGIC_VECTOR(7 DOWNTO 0);
        empty    : OUT STD_LOGIC
        );
    END COMPONENT;

BEGIN
    --- Set clock to 100MHz
    --- The clock is just for references and is not used directly for test.
    clk <= NOT clk AFTER 5 ns;                                                    

    uut : FIFO
        PORT MAP (
            n_rst   => n_rst,
            wr_en   => wr_en,
            wr_data => wr_data,
            full    => full,
            rd_en   => rd_en,
            rd_data => rd_data,
            empty   => empty
        );
        
    test_proc : PROCESS
    BEGIN
        --- Wait for the first clock
        WAIT UNTIL RISING_EDGE(clk);

        --- Simulate a n_reset pulse to trigger reset
        WAIT FOR 1 ns;
        n_rst <= '1';
        WAIT FOR 1 ns;
        n_rst <= '0';
        WAIT FOR 1 ns;
        n_rst <= '1';
        --- Assert that the reset sets the flag correct
        ASSERT empty = '1' AND full = '0'
            REPORT "reset failed" SEVERITY failure;

        WAIT UNTIL RISING_EDGE(clk);
        WAIT FOR 1 ns;
        wr_data <= x"A5";
        wr_en <= '1';
        WAIT FOR 1 ns;
        wr_en <= '0';
        rd_en <= '1';
        WAIT FOR 1 ns;
        ASSERT rd_data = x"A5" 
            REPORT "data is bad" SEVERITY failure;
        rd_en <= '0';

        --- Check that we can Fill the buffer.
        FOR i IN 0 TO 15 LOOP
            wr_data <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, wr_data'length));
            wr_en <= '1';
            WAIT FOR 1 ns;
            wr_en <= '0';
            WAIT FOR 1 ns;
        END LOOP;
        
        ASSERT full = '1' AND empty = '0' 
            REPORT "Flag error" SEVERITY failure;

        WAIT UNTIL RISING_EDGE(clk);        
        
        --- Check that we can empty the buffer again
        FOR i IN 0 TO 15 LOOP
            rd_en <= '1';
            WAIT FOR 1 ns;
            ASSERT rd_data = STD_LOGIC_VECTOR(TO_UNSIGNED(i, rd_data'length));
            rd_en <= '0';
            WAIT FOR 1 ns;
        END LOOP;

        ASSERT full = '0' AND empty = '1' 
            REPORT "Flag error" SEVERITY failure;


        -- wait for some time to show case on the simulation
        WAIT UNTIL RISING_EDGE(clk);
        
        REPORT "FIFO tests passed" SEVERITY note;
        STOP;
    END PROCESS test_proc;
END ARCHITECTURE test;