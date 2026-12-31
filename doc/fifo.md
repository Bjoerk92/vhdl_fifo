FIFO design document
====================
[TOC]

# 1. Overview

# 2. Fifo component
The following Component diagram, show case the Fifo component

![Component](images/Components.svg)

## 2.1. Components
### 2.1.1. Read Process
This process handles the read process for the Fifo, via the current signals:

* _**rd_en:**_ Read enable signal. On every rising edge the fifo will print out on rd_data.
* _**rd_data:**_ Read data is a vector signal, where the a memory chunk will be printed via the use of rd_en.
* _**read_pulse:**_ Internal read pulse that goes to the Item Counter process.
* _**n_rst:**_ Reset signal, which will reset the read process, and the internal read counter.
* _**Empty:**_ Empty flag, that indicate if the memory is empty or not. 

#### 2.1.1.1. Work flow

```mermaid
    flowchart LR
        start(((start))) --> reset{n_rst}
        reset -->|Falling edge| rst["Read Pinter = 0"]
        reset -->|else| accepted{Read Allowed}
        accepted -->|No| en(((END)))
        accepted -->|Yes| read["Perform Read"]
        rst --> en
        read --> inc["Increment Read pointer"]
        inc --> en
```

The work flows must first verify that we are not in a reset cycle, which is done by checking the falling edge on the n_rst. If the resets signal is falling the process must reset its read pointer, and don't perform anything else.
If the n_rst is on a rising edge or just stable, the process can move onto verify that we can read which is done with the following:

1. The memory is not empty, And
2. The n_rst level is high.

If the check is failing the process ends, but if the read is possible the read is performed and an internal read pointer is incremented.

### 2.1.2. Write Process
This process handles the write process for the fifo, via the current signals:

* _**wr_en:**_ Write enable signal. On every rising edge the fifo copy the values from wr_data into the memory.
* _**wr_data:**_ Write data signals, which indicate the value to be saved.
* _**wr_pulse:**_ Write pulse, which is generated each time a write is successfully performed.
* _**n_rst:**_ Reset signal which will reset the write process, and the internal write counter.
* _**Full:**_ Memory full flag, that indicate if the memory is full or not.
#### 2.1.2.1. Work flow
```mermaid
    flowchart LR
        start(((Start))) --> reset{n_rst}
        reset -->|Falling edge| rst["Write Pinter = 0"]
        reset -->|else| accepted{Write Allowed}
        accepted -->|No| en(((END)))
        accepted -->|Yes| write["Perform Write"]
        rst --> en
        write --> inc["Increment Write pointer"]
        inc --> en
```

The work flows must first verify that we are not in a reset cycle, which is done by checking the falling edge on the n_rst. If the resets signal is falling the process must reset its write pointer, and don't perform anything else.
If the n_rst is on a rising edge or just stable, the process can move onto verify that we can write which is done with the following:

1. The memory is not full, And
2. The n_rst level is high.

If the check is failing the process ends, but if the write is possible the write is performed and an internal write pointer is incremented.

### 2.1.3. Item Counter Process
This process counts the amount of items that goes in and out of memory, and will set the full and empty flag accordantly.

### 2.1.3.1. Work flow
```mermaid
    flowchart LR
        start(((Start))) --> reset{n_rst}
        reset -->|Falling edge| rst["Item counter = 0"]
        reset -->|else| Pulse["Detect Pulse"]
        Pulse --> inc["Item counter++/--"]
        inc --> en(((END)))
        rst --> en
```

The work flows must first verify that we are not in a reset cycle, which is done by checking the falling edge on the n_rst. If the resets signal is falling the process must reset the item counter to 0. 
If the n_rst is on a rising edge or just stable, the process can move onto checking the pulse signal.
If the there are change on the write pulse the item counter is incremented, and decremented if the read pulse is changing.


### 2.1.4. Memory Block
This block is the memory, and is defined as an array of data.
