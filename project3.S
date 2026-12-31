
.text
main:

# Code for testing here

    # Testing: 0x80000000 - 1
    # expect: a0=0x7FFFFFFF, a1=1 (overflow)
    li a0, 0x80000000
    li a1, 1
    jal ra, my_sub

j halt

## Procedures

halt:
    ebreak
    j halt

########### Deliverable 1: Half Adder (HA) ############
# Implements: (s, c) = HA(x, y)
# Inputs:
#   a0 = x (LSB has bit x, all other bits = 0)
#   a1 = y (LSB has bit y, all other bits = 0)
# Outputs:
#   a0 = s (sum bit)
#   a1 = c (carry bit)
# Constraints:
#   Leaf procedure (NO stack usage)
#   Logical operations only
# Logic:
#   s = x XOR y
#   c = x AND y
HA:
    # Temporarily store SUM within t0
    xor t0, a0, a1      # t0 = x ^ y <-- s = x XOR y

    # Store the carry within t1
    and a1, a0, a1      # a1 = x & y <-- c = x AND y
    
    # move SUM into return register a0
    addi a0, t0, 0       # a0 = t0 (sum)
    
    jalr x0, 0(ra)    # return

########### Deliverable 2: Full Adder (FA) ############
# Implements: (s, c) = FA(x, y, cin)
#
# Inputs:
#   a0 = x (LSB)
#   a1 = y (LSB)
#   a2 = cin (LSB) <-- cin = carry in (carrying from previous bit)
#
# Outputs:
#   a0 = s (sum bit)
#   a1 = c (carry-out)
#
# Requirements:
#   - MUST call HA twice
#   - NOT a leaf procedure
#
# Logic:
#   (s1, c1) = HA(x, y)
#   (s,  c2) = HA(s1, cin)
#   c = c1 OR c2
FA:
    # save return address (non-leaf)
    addi sp, sp, -4
    sw ra, 0(sp)
    
    #First HA: HA(x, y)
    jal ra, HA 
    # a0 = s1, a1 = c1
    
    # save intermediate results
    addi t0, a0, 0      # t0 = s1 (x XOR y)
    addi t1, a1, 0      # t1 = c1 (carry from x,y)
    
    # Second HA: HA(s1, cin)
    addi a0, t0, 0      # a0 = s1
    addi a1, a2, 0      # a1 = cin
    jal ra, HA
    # a0 = final sum (s), a1 = c2
    
    # final carry: c = c1 OR c2
    or a1, a1, t1     # a1 = c
    
    # restore return address
    lw ra, 0(sp)
    addi sp, sp, 4
    
    jalr x0, 0(ra)      #return

########### Deliverable 3: Ripple-Carry Adder (RCA) ############
# Implements: (s, ou, os) = RCA(x, y)
#
# Inputs:
#   a0 = x (32-bit unsigned)
#   a1 = y (32-bit unsigned)
#
# Outputs:
#   a0 = s  (32-bit result)
#   a1 = ou (unsigned overflow)
#   a2 = os (signed overflow)
#
# Requirements:
#   - NOT a leaf procedure
#   - MUST call FA 32 times
#
# Logic:
#   carry ripples from LSB to MSB

RCA:
    addi sp, sp, -28      # allocate stack frame (ra + s0-s5)
    sw ra,  24(sp)        # save return address
    sw s0,  20(sp)        # s0 = will hold original x
    sw s1,  16(sp)        # s1 = will hold original y
    sw s2,  12(sp)        # s2 = loop counter i
    sw s3,   8(sp)        # s3 = running carry
    sw s4,   4(sp)        # s4 = result accumulator
    sw s5,   0(sp)        # s5 = carry into current bit (for signed overflow)

   # Initialize
    add  s0, a0, x0       # s0 = x
    add  s1, a1, x0       # s1 = y
    addi s2, x0, 0        # i = 0
    addi s3, x0, 0        # carry = 0
    addi s4, x0, 0        # result = 0

    RCA_loop:
        # Extract bit i of x
        srl  t3, s0, s2       # t3 = x >> i
        andi t3, t3, 1        # t3 = x_i (single bit)

        # Extract bit i of y
        srl  t4, s1, s2       # t4 = y >> i
        andi t4, t4, 1        # t4 = y_i (single bit)
        
        # Save carry-in for this iteration (needed for signed overflow after loop)
         add  s5, s3, x0       # s5 = carry into bit i

         # Set up FA arguments and call
         add  a0, t3, x0       # a0 = x_i
         add  a1, t4, x0       # a1 = y_i
         add  a2, s3, x0       # a2 = carry-in
         jal  ra, FA           # FA(x_i, y_i, carry_in) -> a0=sum_bit, a1=carry_out
       
        # Place the returned sum bit into the correct position in result
        sll  t3, a0, s2       # shift sum bit into position i  (reuse t3)
        or   s4, s4, t3       # accumulate into result

        # Update carry for next iteration
        add  s3, a1, x0       # s3 = carry out of bit i
        
        # Increment loop counter and check
        addi s2, s2, 1        # i++
        addi t3, x0, 32       # loop limit
        blt  s2, t3, RCA_loop # if i < 32, continue loop
        
        # Loop complete, compute outputs
        add  a0, s4, x0       # a0 = 32-bit sum
        add  a1, s3, x0       # a1 = unsigned overflow (carry out of bit 31)

        # Signed overflow
        # After loop: s5 = carry into bit 31, s3 = carry out of bit 31
        xor  a2, s5, s3       # a2 = signed overflow bit
        andi a2, a2, 1        # mask to single bit just in case
        
        # Restore saved registers
        lw s5,   0(sp)
        lw s4,   4(sp)
        lw s3,   8(sp)
        lw s2,  12(sp)
        lw s1,  16(sp)
        lw s0,  20(sp)
        lw ra,  24(sp)
        addi sp, sp, 28       # deallocate stack frame
        
        jalr x0, 0(ra)      # Return

########### Deliverable 4: Subtraction (my_sub) ############
# Implements: (d, o) = my_sub(x, y)
#
# Inputs:
#   a0 = x (32-bit signed, two's complement)
#   a1 = y (32-bit signed, two's complement)
#
# Outputs:
#   a0 = d (difference: x - y)
#   a1 = o (overflow bit: 1 if signed overflow, else 0)
#
# Requirements:
#   - Not a leaf procedure
#   - Must call RCA
#
# Logic (two's complement subtraction):
#   x - y = x + (-y) = x + (~y + 1)
#   Compute ~y + 1 to get -y, then call RCA(x, -y)
#   RCA's carry-in starts at 0 as normal
#   Signed overflow result comes back in a2 from RCA, move to a1
my_sub:
    addi sp, sp, -8
    sw   ra, 4(sp)        # save return address (non-leaf: ra overwritten by jal)
    sw   s0, 0(sp)        # save s0 (used to preserve x across RCA call)
    
    add  s0, a0, x0       # s0 = x (preserve across RCA call since a0 gets overwritten)
    
    # Compute two's complement negation of y: -y = ~y + 1
    not  a1, a1           # a1 = ~y
    addi a1, a1, 1        # a1 = ~y + 1 = -y 
    add  a0, s0, x0       # a0 = x
    
    jal  ra, RCA          # RCA(x, -y) -> a0=sum, a1=unsigned overflow, a2=signed overflow
    
    # a0 already holds the difference (x - y)
    # Signed overflow is in a2 from RCA
    add  a1, a2, x0       # a1 = signed overflow bit
    
    lw   s0, 0(sp)        # restore s0
    lw   ra, 4(sp)        # restore return address
    addi sp, sp, 8

    jalr x0, 0(ra)       #return