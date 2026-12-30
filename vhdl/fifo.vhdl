------------------------------------------------------------------------------------------------------------------------
-- @file fifo.vhdl
-- @brief Implementation of the fifo memory 
-- @date 29/12/2026
-- @author @Bjoerk92
------------------------------------------------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY fifo IS
    GENERIC(
        fifo_depth          : INTEGER := 16;                                        -- fifo depth 
        fifo_width          : INTEGER := 8                                          -- fifo width
    );                                                                              
    PORT (
        --- Signal ports                                                                          
        n_rst               : IN STD_LOGIC;                                         -- Reset signal
        wr_en               : IN STD_LOGIC;                                         -- enable write
        wr_data             : IN STD_LOGIC_VECTOR((fifo_width - 1) DOWNTO 0);       -- Write data
        rd_en               : IN STD_LOGIC;                                         -- enable read
        rd_data             : OUT STD_LOGIC_VECTOR((fifo_width - 1) DOWNTO 0);      -- Read data

        --- Output flag 
        full                : OUT STD_LOGIC;                                        -- Write fifo full flag
        empty               : OUT STD_LOGIC                                         -- Write fifo empty flag
    );
END ENTITY fifo;

ARCHITECTURE rtl OF fifo IS
    --- Constants
    CONSTANT BIT_DEPTHS     : INTEGER := (fifo_depth/4) - 1;


    --- Memory type definition.
    TYPE memory_type IS ARRAY (0 TO (fifo_depth - 1)) OF STD_LOGIC_VECTOR ((fifo_width - 1) DOWNTO 0);

    --- Signals
    SIGNAL memory           : memory_type;                                          -- Memory bank
    SIGNAL write_pointer    : UNSIGNED(BIT_DEPTHS DOWNTO 0) := (OTHERS => '0');     -- Write
    SIGNAL read_pointer     : UNSIGNED(BIT_DEPTHS DOWNTO 0) := (OTHERS => '0');     --
    SIGNAL read_pulse       : STD_LOGIC := '0';                                     --
    SIGNAL write_pulse      : STD_LOGIC := '0';                                     --
    SIGNAL item_count       : INTEGER RANGE 0 TO fifo_depth;                        --

BEGIN

    --- flags internal and external
    full <= '1' WHEN item_count = fifo_depth  ELSE '0';
    empty <= '1' WHEN item_count = 0 ELSE '0';

    -----------------------------------------------------------
    --- Item counter process
    --- If a change on the read or write pulse is detected
    --- we will perform a count action.
    -----------------------------------------------------------
    item_cnt_proc : PROCESS(write_pulse, read_pulse, n_rst)
    BEGIN
        IF FALLING_EDGE(n_rst) THEN
            item_count <= 0;
        ELSE
            IF RISING_EDGE(read_pulse) OR FALLING_EDGE(read_pulse) THEN
                item_count <= item_count - 1;
            END IF;

            IF RISING_EDGE(write_pulse) OR FALLING_EDGE(write_pulse) THEN
                item_count <= item_count + 1;
            END IF;
        END IF;
    END PROCESS item_cnt_proc;

    -----------------------------------------------------------
    --- Write process
    --- At every Wr_en pulse we copy the data from wr_data
    --- into the memory, if it is accepted to do so.
    -----------------------------------------------------------
    write_proc : PROCESS(wr_en, n_rst)
        VARIABLE Write_accepted : BOOLEAN;
    BEGIN
        IF FALLING_EDGE(n_rst) THEN
            write_pointer <= (OTHERS => '0');
            memory(TO_INTEGER(write_pointer)) <= (OTHERS => '0');
        ELSE
            IF RISING_EDGE(wr_en) THEN
                Write_accepted := full = '0' AND write_pointer < fifo_depth;


                IF Write_accepted THEN
                    memory(TO_INTEGER(write_pointer)) <= wr_data;
                    write_pointer <= write_pointer + 1;
                    write_pulse <= NOT write_pulse;
                END IF;
            END IF;
        END IF;
    END PROCESS write_proc;


    -----------------------------------------------------------
    --- Read process
    --- At every rd_en pulse we copy data from memory 
    --- out via rd_data, if it is accepted to do so.
    -----------------------------------------------------------
    read_proc : PROCESS(rd_en, n_rst)
        VARIABLE Read_accepted : BOOLEAN;
    BEGIN
        IF FALLING_EDGE(n_rst) THEN
            read_pointer <= (OTHERS => '0');
        ELSE
            IF RISING_EDGE(rd_en) THEN
                Read_accepted := empty = '0';

                IF Read_accepted THEN
                    rd_data <= memory(TO_INTEGER(read_pointer));
                    read_pointer <= read_pointer + 1;
                    read_pulse <= NOT read_pulse;
                END IF;
            END IF;
        END IF;
    END PROCESS read_proc;



END ARCHITECTURE rtl;

