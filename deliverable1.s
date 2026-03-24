.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:

	# BLOCK1: Write the prompt to the terminal (stdout)
	li a7, __NR_WRITE
	li a0, STDOUT
	la a1, prompt
	addi  a2, zero, prompt_end - prompt        
	ecall

	#  BLOCK2: Read up to 100 characters from the terminal (stdin)
	li a7, __NR_READ	// NR_READ code
	li a0, STDIN		// STDIN code
	la a1, buf		// Memory addr to store the read-in data
	addi a2, x0, buf_end - buf	// # of bytes to be read
	ecall

	# BLOCK3: Write the just read characters to the terminal (stdout)
	addi a2, a0, 0
	li a7, __NR_WRITE
	li a0, STDOUT
	la a1, buf
	ecall

	j halt

halt:
	ebreak
	j halt

.data
prompt:   .ascii  "Enter a message: "
prompt_end:

buf:
   .space 100
buf_end:
