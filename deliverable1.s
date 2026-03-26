.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:

	# Call write_string(prompt, length)
	la a0, prompt
	addi a1, zero, prompt_end - prompt
	jal ra, write_string

	#  Call read_string(buf, size)
	la a0, buf
	addi a1, zero, buf_end - buf
	jal ra, read_string     

	# Call write_string(buf, bytes_read)
	mv a1, a0
	la a0, buf
	jal ra, write_string

	j halt

# write_string procedure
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

# read_string procedure
read_string:
	addi sp, sp, -4        # allocate stack
	sw ra, 0(sp)           # save return address

	mv t0, a0              # save buffer pointer
	mv t1, a1              # save max bytes

	li a7, __NR_READ       # read
	li a0, STDIN           # stdin
	mv a1, t0              # buffer
	mv a2, t1              # max bytes
	ecall                  # perform read

	lw ra, 0(sp)           # restore return address
	addi sp, sp, 4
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
