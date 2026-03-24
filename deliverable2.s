.globl main 
.equ STDOUT, 1
.equ STDIN, 0
.equ __NR_READ, 63
.equ __NR_WRITE, 64
.equ __NR_EXIT, 93

.text
main:

	# call puts
	

	# call gets

	
	# call puts

	j halt

halt:
	ebreak
	j halt


# PROCEDURES GO HERE

getchar:


putchar:


gets:


puts:


.data
prompt:   .ascii  "Enter a message: "
prompt_end:

buf:
   .space 100
buf_end:
