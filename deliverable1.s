.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:

	# BLOCK1: Write the prompt to the terminal (stdout)
	#a0 = STDOUT (1) --> output stream
	# a1 = address of prompt --> base address of string
	# a2 = prompt_end - prompt --> length of string in bytes
	# a7 = __NR_WRITE (64) --> system call number for write
	# a0 = number of bytes written -- > This is Returned
	li a7, __NR_WRITE
	li a0, STDOUT
	la a1, prompt
	addi  a2, zero, prompt_end - prompt        
	ecall
	# PROCEDURE PLAN FOR BLOCK 1
	# write_string(buf=a1, bytes=a2) --> returns a0 bytes written
	# la a0, prompt
    # addi a1, zero, prompt_end - prompt
    # jal ra, write_string

	#  BLOCK2: Read up to 100 characters from the terminal (stdin)
	# a0 = STDIN (0) --> input stream
    # a1 = buf --> memory address to store input
    # a2 = buf_end - buf --> max number of bytes to read
    # a7 = __NR_READ (63) --> system call number for read
    # a0 = number of bytes read --> This is Returned
	li a7, __NR_READ	// NR_READ code
	li a0, STDIN		// STDIN code
	la a1, buf		// Memory addr to store the read-in data
	addi a2, x0, buf_end - buf	// # of bytes to be read
	ecall
	# PROCEDURE PLAN FOR BLOCK 2
	# read_string(buf=a1, bytes=a2) → returns a0 bytes read
	# la a0, buf
    # addi a1, zero, buf_end - buf
    # jal ra, read_string

	# BLOCK3: Write the just read characters to the terminal (stdout)
	# a0 = STDOUT (1) --> output stream
    # a1 = buf --> base address of string to print
    # a2 = bytes read from BLOCK2 (stored in a0 after read_string) --> length to write
    # a7 = __NR_WRITE (64)
	addi a2, a0, 0
	li a7, __NR_WRITE
	li a0, STDOUT
	la a1, buf
	ecall
	# PROCEDURE PLAN FOR BLOCK 3
	# write_string(buf=a1, bytes=a2) → returns a0 bytes written
	# mv a1, a0
    # la a0, buf
    # jal ra, write_string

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
