.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:
    # Temporary test character 'A' using putchar
    li a0, 65          # ASCII A
    jal ra, putchar    # call putchar

	# call puts
	

	# call gets

	
	# call puts

	j halt

halt:
	ebreak
	j halt


# PROCEDURES GO HERE
getchar:
    jalr x0, 0(ra) 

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

gets:
    jalr x0, 0(ra)

puts:


.data
prompt:   .ascii  "Enter a message: "
prompt_end:

buf:
   .space 100
buf_end:
