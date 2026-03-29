.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:
    # call puts (prompt)
    
    # call gets (buf)
    la a0, buf
    jal ra, gets	

	# call puts (buf)

	j halt

halt:
	ebreak
	j halt


# Read one character
getchar:
    addi sp, sp, -16        # allocate stack

    li a7, __NR_READ
    li a0, STDIN
    mv a1, sp               # buffer = stack
    li a2, 1
    ecall

    lb t0, 0(sp)            # load character
    mv a0, t0               # return char

    addi sp, sp, 16
    jalr x0, 0(ra) 

# Print one character
putchar:
    addi sp, sp, -16        # allocate stack space
    mv t0, a0               # save original char in t0
    sb a0, 0(sp)            # store lowest 8 bits at stack
    li a7, __NR_WRITE
    li a0, STDOUT            # file descriptor
    mv a1, sp                # pointer to char on stack
    li a2, 1                 # write 1 byte
    ecall
    mv a0, t0                # restore char for return
    addi sp, sp, 16          # deallocate stack
    jalr x0, 0(ra)

    # Restore stack
    addi sp, sp, 16
    jalr x0, 0(ra)

# Read string until newline
gets:
    mv t0, a0          # buffer pointer

    gets_loop:
        jal ra, getchar

        blt a0, zero, done

        sb a0, 0(t0)

        li t1, 10          # newline
        beq a0, t1, done

        addi t0, t0, 1
        j gets_loop

    done:
        sb zero, 0(t0)     # null terminate
        jalr x0, 0(ra)     

# Print string
puts:


.data
prompt:   .ascii  "Enter a message: "
prompt_end:

buf:
   .space 100
buf_end:
