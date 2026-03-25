.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:

	# write_string(prompt, length)
	la a0, prompt
	addi a1, zero, prompt_end - prompt
	jal ra, write_string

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

	# write_string(buf, bytes_read)
	mv a1, a0
	la a0, buf
	jal ra, write_string

	j halt

# write_string(buf=a1, bytes=a2)
write_string:
	addi sp, sp, -4        # allocate stack space
	sw ra, 0(sp)           # save return address

	mv t0, a0              # save buffer pointer (a0)
	mv t1, a1              # save byte count (a1)

	li a7, __NR_WRITE      # write
	li a0, STDOUT          # stdout
	mv a1, t0              # buffer
	mv a2, t1              # length
	ecall                  # perform write

	lw ra, 0(sp)           # restore return address
	addi sp, sp, 4         # deallocate stack
	jalr x0, 0(ra)         # return

halt:
	ebreak
	j halt

.data
prompt:   .ascii  "Enter a message: "
prompt_end:

buf:
   .space 100
buf_end:
