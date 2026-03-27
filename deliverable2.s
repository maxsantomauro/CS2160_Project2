.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:
    # Temporary test
    li a0, STDOUT                 # a0 = stdout
    la a1, prompt                # a1 = address of string
    addi a2, zero, prompt_end - prompt      # a2 = length
    li a7, __NR_WRITE            # system call write
    ecall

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
