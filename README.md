# Johnson Counter
A parameterizable Johnson Counter implemented in Verilog with verification using SystemVerilog Testbench.

Clone the Repo:
```
git clone https://github.com/pletnevAE/johnson_counter.git
```

## Overview
A Johnson Counter (switched ring counter or Möbius Counter) is a modified shift register in which the inverse output of the last flip-flop is connected to the input of the first. The key advantage of this architecture over binary counters is that it changes the state of only one bit per clock cycle (similar to Gray code), completely eliminating glitches during combinatorial state decoding.

Typical applications:
+ Generation of multiphase clock signals;
+ High-frequency even-number frequency dividers;
+ Fault-tolerant state machines (FSMs);
+ Stepper motor controllers.

## Architecture
The module is based on a shift register updated on the positive edge of `clk`. The main modification to the basic circuit is the implementation of the synthesized function `is_state_valid`. The protection circuit breaker operates as follows:
1. On each clock cycle, the current value of the `data_out` bus is checked.
2. If the current value matches one of the $2 \times \text{WIDTH}$ valid states, the counter performs a standard shift with inversion: `data_out <= {~data_out[0], data_out[WIDTH-1:1]}`.
3. If an invalid state is detected (e.g., due to a hardware failure), the module ignores the invalid step and forcibly resets the register to `0` on the next clock cycle, returning to the operating cycle.

Key implementation features:
+ Full parameterization;
+ Asynchronous Active-Low reset (`rst_n`) is used;
+ The `clk_enable` signal enables operation in burst mode or with a controlled clock signal;
+ Automatic Self-Correction.

![alt text](img/RTL.png)

## Interface
### Parameters:
| Parameter | Default Value | Description |
|:--:|:--:|:--:|
| `WIDTH` | 4 | Output data width |

### Signals:
| Port | Direction | Width | Description |
|:--:|:--:|:--:|:--:|
| `clk` | Input | 1 | Clock Signal |
| `rst_n` | Input | 1 | Asynchronous Active-Low Reset |
| `clk_enable` | Input | 1 | Input strobe signal |
| `data_out` | Output | `WIDTH` | Output data |

## Utilization
The project was synthesized for the 10M50DAF484C6GES FPGA on the DE10-Lite board using Quartus 22.1 Standard Edition.

For `WIDTH = 4`, without additional optimization modes, the following results were obtained:
| FPGA | LUT | FF |
|:--:|:--:|:--:|
| 10M50DAF484C6GES | 5 | 4 |

## Simulation
Simulation was performed in ModelSim 10.6d. The **testbench.sv** file is self-checking and performs 3 tests: 
1) Checking the correct operation of the Clock Enable; 
2) Checking the normal operation mode of the counter; 
3) Injection of a knowingly incorrect value.

The clock signal frequency is set by the `CLK_PERIOD` parameter. The number of cycles of the active reset signal is set by the `RESET_CYCLES` parameter. The number of normal operation mode cycles is specified by the `COUNT_CYCLES` parameter.

If errors are detected, the testbench prints the total number of errors at the end of simulation.

In case of successful verification, the following message is displayed in the console:
```
[PASS] JOHNSON COUNTER MODULE TESTS PASSED!
```
Waveforms window:
![alt text](img/waveforms.png)