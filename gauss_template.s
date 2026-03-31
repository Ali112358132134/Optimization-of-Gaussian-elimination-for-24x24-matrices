### Text segment
		.text
start:
		la		$a0, matrix_4x4		# a0 = A (base address of matrix)
		li		$a1, 4    		    # a1 = N (number of elements per row)
									# <debug>
		jal 	print_matrix	    # print matrix before elimination
		nop							# </debug>
		jal 	eliminate			# triangularize matrix!
		nop							# <debug>
		jal 	print_matrix		# print matrix after elimination
		nop							# </debug>
		jal 	exit

exit:
		li   	$v0, 10          	# specify exit system call
      	syscall						# exit program

################################################################################
# eliminate - Triangularize matrix.
#
# Args:		$a0  - base address of matrix (A)
#			$a1  - number of elements per row (N)

eliminate:
		# If necessary, create stack frame, and save return address from ra
		addiu	$sp, $sp, -4		# allocate stack frame
		sw		$ra, 0($sp)			# done saving registers
		#implement eliminate here
		
		lwc1	$f0, one #store the value 1 from memory to f0
		sll	$s0, $a1, 2 #n << 2
		addu	$s1, $zero, $a0 #base address to s1
		addiu	$s3, $a0, 92 #the finale address in the row A[k]
		addiu	$s6, $a0, 2208 #the row before the last
		addiu	$s2, $s6, -96 # the address for the first element in A[23]
		la	$t4, read_from_memory #the address that will be used for the jump to load the vlaues for A[k][j] from memory
		la	$t5, j_loop_2 #start address for j_loop_2
		addiu	$t1, $zero, 0xfffffffc #a constant that will be use to mask out the first two bits
		addiu	$t2, $zero, 4 # a constant that will be used to check if the third bit is set
		
k_loop:
		addu	$t3, $s1, $t6 #t6 will hold the value for k
		lwc1	$f1, 0($t3) #load A[k][k]
		swc1	$f0, 0($t3) #store 1 to A[k][k]
		div.s	$f1, $f0, $f1 #1/A[k][k]
		and	$t7, $t4, $t1 #to mask out the two least signinficant bits, it is used for the jump to load the some of the values instead of loading all the values
j_loop_1:
		lwc1	$f2, 4($t3) #load A[k][j] to f2
		addiu	$t3, $t3, 4 #increment the pointer
		mul.s	$f2, $f2, $f1 #A[k][j]/A[k][k]
		bne	$t3, $s3, j_loop_1
		swc1	$f2, 0($t3)
leaving_j_loop_1:
		jr	$t7 #to jump to read_from_memory
		addu	$s5, $s1, $s0 #to use the delay branching, A[k] + 96 -> A[i]
read_from_memory:
		ldc1	$f2, 0($s1)
		ldc1	$f4, 8($s1)
		ldc1	$f6, 16($s1)
		ldc1	$f8, 24($s1)
		ldc1	$f10, 32($s1)
		ldc1	$f12, 40($s1)
		ldc1	$f14, 48($s1)
		ldc1	$f16, 56($s1)
		ldc1	$f18, 64($s1)
		ldc1	$f20, 72($s1)
		ldc1	$f22, 80($s1)
		ldc1	$f24, 88($s1)
i_loop:
		addu	$s7, $s5, $t6 #A[i][k]
		jr	$t5 #the jump for j_loop_2, to which roll it will jump
		lwc1	$f1, 0($s7) #A[i][k] to f1
j_loop_2:
#1
		ldc1	$f30, 0($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f2 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f3 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 0($s5) #store double to A[i][j] and A[i][j + 1]
#2
		ldc1	$f30, 8($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f4 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f5 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 8($s5) #store double to A[i][j] and A[i][j + 1]
#3
		ldc1	$f30, 16($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f6 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f7 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 16($s5) #store double to A[i][j] and A[i][j + 1]
#4
		ldc1	$f30, 24($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f8 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f9 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 24($s5) #store double to A[i][j] and A[i][j + 1]
#5
		ldc1	$f30, 32($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f10 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f11 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 32($s5) #store double to A[i][j] and A[i][j + 1]
#6
		ldc1	$f30, 40($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f12 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f13 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 40($s5) #store double to A[i][j] and A[i][j + 1]
#7
		ldc1	$f30, 48($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f14 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f15 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 48($s5) #store double to A[i][j] and A[i][j + 1]
#8
		ldc1	$f30, 56($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f16 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f17 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 56($s5) #store double to A[i][j] and A[i][j + 1]
#9
		ldc1	$f30, 64($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f18 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f19 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 64($s5) #store double to A[i][j] and A[i][j + 1]
#10
		ldc1	$f30, 72($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f20 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f21 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 72($s5) #store double to A[i][j] and A[i][j + 1]
#11
		ldc1	$f30, 80($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f26, $f1, $f22 #A[i][k]*A[k][j]
		sub.s	$f26, $f30, $f26 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f27, $f1, $f23 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f27, $f31, $f27 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f26, 80($s5) #store double to A[i][j] and A[i][j + 1]
#12
		ldc1	$f30, 88($s5) #load double to f30, and f31 from A[i][j]
		mul.s	$f28, $f1, $f24 #A[i][k]*A[k][j]
		sub.s	$f28, $f30, $f28 #A[i][j] - A[i][k]*A[k][j]
		mul.s	$f29, $f1, $f25 #A[i][k + 1]*A[k][j + 1]
		sub.s	$f29, $f31, $f29 #A[i][j + 1] - A[i][k + 1]*A[k][j + 1]
		sdc1	$f28, 88($s5) #store double to A[i][j] and A[i][j + 1]
leaving_j_loop_2:
		addiu	$s5, $s5, 96 #A[i] -> A[i + 1]
		bne	$s5, $s6, i_loop #check if we have reached A[23]
		nop
leaving_i_loop:
		addiu	$t6, $t6, 4 #k -> k + 1
		and	$t7, $t2, $t6 #check if the third bit is set in k, because this means that we are on an odd iteration, and we can't increment the value for the jump for j_loop_2
		addu	$s3, $s3, $s0 #A[k][last] -> A[k + 1][last]
		bne 	$t7, $zero, no_add
		addu	$s1, $s1, $s0 #A[k] -> A[k + 1]
		addiu	$t5, $t5, 24 #add 24 to the jump address for j_loop_2, this is done every other iteration
no_add:		bne	$s1, $s2, k_loop
		addiu	$t4, $t4, 2 # we add 2 to the jump address for read_from_memory, this makes add 4 on every other iteration as it is supposed to be so we can jump over an instruction.

leave:
		#write 1 to A[23][23] and write the correct value to A[23][24]
		lwc1	$f1, 88($s1)
		lwc1	$f2, 92($s1)
		swc1	$f0, 88($s1)
		div.s	$f2, $f2, $f1
		swc1	$f2, 92($s1)
		#load zeros to the last row
		sw	$zero, 2208($a0)
		sw	$zero, 2212($a0)
		sw	$zero, 2216($a0)
		sw	$zero, 2220($a0)
		sw	$zero, 2224($a0)
		sw	$zero, 2228($a0)
		sw	$zero, 2232($a0)
		sw	$zero, 2236($a0)
		sw	$zero, 2240($a0)
		sw	$zero, 2244($a0)
		sw	$zero, 2248($a0)
		sw	$zero, 2252($a0)
		sw	$zero, 2256($a0)
		sw	$zero, 2260($a0)
		sw	$zero, 2264($a0)
		sw	$zero, 2268($a0)
		sw	$zero, 2272($a0)
		sw	$zero, 2276($a0)
		sw	$zero, 2280($a0)
		sw	$zero, 2284($a0)
		sw	$zero, 2288($a0)
		sw	$zero, 2292($a0)
		sw	$zero, 2296($a0)
		swc1	$f0, 2300($a0)

		lw		$ra, 0($sp)			# done restoring registers
		addiu	$sp, $sp, 4			# remove stack frame

		jr		$ra					# return from subroutine
		nop							# this is the delay slot associated with all types of jumps

################################################################################
# getelem - Get address and content of matrix element A[a][b].
#
# Argument registers $a0..$a3 are preserved across calls
#
# Args:		$a0  - base address of matrix (A)
#			$a1  - number of elements per row (N)
#			$a2  - row number (a)
#			$a3  - column number (b)
#						
# Returns:	$v0  - Address to A[a][b]
#			$f0  - Contents of A[a][b] (single precision)
getelem:
		addiu	$sp, $sp, -12		# allocate stack frame
		sw		$s2, 8($sp)
		sw		$s1, 4($sp)
		sw		$s0, 0($sp)			# done saving registers
		
		sll		$s2, $a1, 2			# s2 = 4*N (number of bytes per row)
		multu	$a2, $s2			# result will be 32-bit unless the matrix is huge
		mflo	$s1					# s1 = a*s2
		addu	$s1, $s1, $a0		# Now s1 contains address to row a
		sll		$s0, $a3, 2			# s0 = 4*b (byte offset of column b)
		addu	$v0, $s1, $s0		# Now we have address to A[a][b] in v0...
		l.s		$f0, 0($v0)		    # ... and contents of A[a][b] in f0.
		
		lw		$s2, 8($sp)
		lw		$s1, 4($sp)
		lw		$s0, 0($sp)			# done restoring registers
		addiu	$sp, $sp, 12		# remove stack frame
		
		jr		$ra					# return from subroutine
		nop							# this is the delay slot associated with all types of jumps

################################################################################
# print_matrix
#
# This routine is for debugging purposes only. 
# Do not call this routine when timing your code!
#
# print_matrix uses floating point register $f12.
# the value of $f12 is _not_ preserved across calls.
#
# Args:		$a0  - base address of matrix (A)
#			$a1  - number of elements per row (N) 
print_matrix:
		addiu	$sp,  $sp, -20		# allocate stack frame
		sw		$ra,  16($sp)
		sw      $s2,  12($sp)
		sw		$s1,  8($sp)
		sw		$s0,  4($sp) 
		sw		$a0,  0($sp)		# done saving registers

		move	$s2,  $a0			# s2 = a0 (array pointer)
		move	$s1,  $zero			# s1 = 0  (row index)
loop_s1:
		move	$s0,  $zero			# s0 = 0  (column index)
loop_s0:
		l.s		$f12, 0($s2)        # $f12 = A[s1][s0]
		li		$v0,  2				# specify print float system call
 		syscall						# print A[s1][s0]
		la		$a0,  spaces
		li		$v0,  4				# specify print string system call
		syscall						# print spaces

		addiu	$s2,  $s2, 4		# increment pointer by 4

		addiu	$s0,  $s0, 1        # increment s0
		blt		$s0,  $a1, loop_s0  # loop while s0 < a1
		nop
		la		$a0,  newline
		syscall						# print newline
		addiu	$s1,  $s1, 1		# increment s1
		blt		$s1,  $a1, loop_s1  # loop while s1 < a1
		nop
		la		$a0,  newline
		syscall						# print newline

		lw		$ra,  16($sp)
		lw		$s2,  12($sp)
		lw		$s1,  8($sp)
		lw		$s0,  4($sp)
		lw		$a0,  0($sp)		# done restoring registers
		addiu	$sp,  $sp, 20		# remove stack frame

		jr		$ra					# return from subroutine
		nop							# this is the delay slot associated with all types of jumps

### End of text segment

### Data segment 
		.data
		
### String constants
spaces:
		.asciiz "   "   			# spaces to insert between numbers
newline:
		.asciiz "\n"  				# newline

## Input matrix: (4x4) ##
matrix_4x4:	
		.float 57.0
		.float 20.0
		.float 34.0
		.float 59.0
		
		.float 104.0
		.float 19.0
		.float 77.0
		.float 25.0
		
		.float 55.0
		.float 14.0
		.float 10.0
		.float 43.0
		
		.float 31.0
		.float 41.0
		.float 108.0
		.float 59.0
		
		# These make it easy to check if 
		# data outside the matrix is overwritten
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		#.word 0xdeadbeef
		#.word 0xdeadbeef
to_align:	
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
		.word 0xdeadbeef
## Input matrix: (24x24) ##
matrix_24x24:
		.float	 92.00 
		.float	 43.00 
		.float	 86.00 
		.float	 87.00 
		.float	100.00 
		.float	 21.00 
		.float	 36.00 
		.float	 84.00 
		.float	 30.00 
		.float	 60.00 
		.float	 52.00 
		.float	 69.00 
		.float	 40.00 
		.float	 56.00 
		.float	104.00 
		.float	100.00 
		.float	 69.00 
		.float	 78.00 
		.float	 15.00 
		.float	 66.00 
		.float	  1.00 
		.float	 26.00 
		.float	 15.00 
		.float	 88.00 

		.float	 17.00 
		.float	 44.00 
		.float	 14.00 
		.float	 11.00 
		.float	109.00 
		.float	 24.00 
		.float	 56.00 
		.float	 92.00 
		.float	 67.00 
		.float	 32.00 
		.float	 70.00 
		.float	 57.00 
		.float	 54.00 
		.float	107.00 
		.float	 32.00 
		.float	 84.00 
		.float	 57.00 
		.float	 84.00 
		.float	 44.00 
		.float	 98.00 
		.float	 31.00 
		.float	 38.00 
		.float	 88.00 
		.float	101.00 

		.float	  7.00 
		.float	104.00 
		.float	 57.00 
		.float	  9.00 
		.float	 21.00 
		.float	 72.00 
		.float	 97.00 
		.float	 38.00 
		.float	  7.00 
		.float	  2.00 
		.float	 50.00 
		.float	  6.00 
		.float	 26.00 
		.float	106.00 
		.float	 99.00 
		.float	 93.00 
		.float	 29.00 
		.float	 59.00 
		.float	 41.00 
		.float	 83.00 
		.float	 56.00 
		.float	 73.00 
		.float	 58.00 
		.float	  4.00 

		.float	 48.00 
		.float	102.00 
		.float	102.00 
		.float	 79.00 
		.float	 31.00 
		.float	 81.00 
		.float	 70.00 
		.float	 38.00 
		.float	 75.00 
		.float	 18.00 
		.float	 48.00 
		.float	 96.00 
		.float	 91.00 
		.float	 36.00 
		.float	 25.00 
		.float	 98.00 
		.float	 38.00 
		.float	 75.00 
		.float	105.00 
		.float	 64.00 
		.float	 72.00 
		.float	 94.00 
		.float	 48.00 
		.float	101.00 

		.float	 43.00 
		.float	 89.00 
		.float	 75.00 
		.float	100.00 
		.float	 53.00 
		.float	 23.00 
		.float	104.00 
		.float	101.00 
		.float	 16.00 
		.float	 96.00 
		.float	 70.00 
		.float	 47.00 
		.float	 68.00 
		.float	 30.00 
		.float	 86.00 
		.float	 33.00 
		.float	 49.00 
		.float	 24.00 
		.float	 20.00 
		.float	 30.00 
		.float	 61.00 
		.float	 45.00 
		.float	 18.00 
		.float	 99.00 

		.float	 11.00 
		.float	 13.00 
		.float	 54.00 
		.float	 83.00 
		.float	108.00 
		.float	102.00 
		.float	 75.00 
		.float	 42.00 
		.float	 82.00 
		.float	 40.00 
		.float	 32.00 
		.float	 25.00 
		.float	 64.00 
		.float	 26.00 
		.float	 16.00 
		.float	 80.00 
		.float	 13.00 
		.float	 87.00 
		.float	 18.00 
		.float	 81.00 
		.float	  8.00 
		.float	104.00 
		.float	  5.00 
		.float	 57.00 

		.float	 19.00 
		.float	 26.00 
		.float	 87.00 
		.float	 80.00 
		.float	 72.00 
		.float	106.00 
		.float	 70.00 
		.float	 83.00 
		.float	 10.00 
		.float	 14.00 
		.float	 57.00 
		.float	  8.00 
		.float	  7.00 
		.float	 22.00 
		.float	 50.00 
		.float	 90.00 
		.float	 63.00 
		.float	 83.00 
		.float	  5.00 
		.float	 17.00 
		.float	109.00 
		.float	 22.00 
		.float	 97.00 
		.float	 13.00 

		.float	109.00 
		.float	  5.00 
		.float	 95.00 
		.float	  7.00 
		.float	  0.00 
		.float	101.00 
		.float	 65.00 
		.float	 19.00 
		.float	 17.00 
		.float	 43.00 
		.float	100.00 
		.float	 90.00 
		.float	 39.00 
		.float	 60.00 
		.float	 63.00 
		.float	 49.00 
		.float	 75.00 
		.float	 10.00 
		.float	 58.00 
		.float	 83.00 
		.float	 33.00 
		.float	109.00 
		.float	 63.00 
		.float	 96.00 

		.float	 82.00 
		.float	 69.00 
		.float	  3.00 
		.float	 82.00 
		.float	 91.00 
		.float	101.00 
		.float	 96.00 
		.float	 91.00 
		.float	107.00 
		.float	 81.00 
		.float	 99.00 
		.float	108.00 
		.float	 73.00 
		.float	 54.00 
		.float	 18.00 
		.float	 91.00 
		.float	 97.00 
		.float	  8.00 
		.float	 71.00 
		.float	 27.00 
		.float	 69.00 
		.float	 25.00 
		.float	 77.00 
		.float	 34.00 

		.float	 36.00 
		.float	 25.00 
		.float	  8.00 
		.float	 69.00 
		.float	 24.00 
		.float	 71.00 
		.float	 56.00 
		.float	106.00 
		.float	 30.00 
		.float	 60.00 
		.float	 79.00 
		.float	 12.00 
		.float	 51.00 
		.float	 65.00 
		.float	103.00 
		.float	 49.00 
		.float	 36.00 
		.float	 93.00 
		.float	 47.00 
		.float	  0.00 
		.float	 37.00 
		.float	 65.00 
		.float	 91.00 
		.float	 25.00 

		.float	 74.00 
		.float	 53.00 
		.float	 53.00 
		.float	 33.00 
		.float	 78.00 
		.float	 20.00 
		.float	 68.00 
		.float	  4.00 
		.float	 45.00 
		.float	 76.00 
		.float	 74.00 
		.float	 70.00 
		.float	 38.00 
		.float	 20.00 
		.float	 67.00 
		.float	 68.00 
		.float	 80.00 
		.float	 36.00 
		.float	 81.00 
		.float	 22.00 
		.float	101.00 
		.float	 75.00 
		.float	 71.00 
		.float	 28.00 

		.float	 58.00 
		.float	  9.00 
		.float	 28.00 
		.float	 96.00 
		.float	 75.00 
		.float	 10.00 
		.float	 12.00 
		.float	 39.00 
		.float	 63.00 
		.float	 65.00 
		.float	 73.00 
		.float	 31.00 
		.float	 85.00 
		.float	 31.00 
		.float	 36.00 
		.float	 20.00 
		.float	108.00 
		.float	  0.00 
		.float	 91.00 
		.float	 36.00 
		.float	 20.00 
		.float	 48.00 
		.float	105.00 
		.float	101.00 

		.float	 84.00 
		.float	 76.00 
		.float	 13.00 
		.float	 75.00 
		.float	 42.00 
		.float	 85.00 
		.float	103.00 
		.float	100.00 
		.float	 94.00 
		.float	 22.00 
		.float	 87.00 
		.float	 60.00 
		.float	 32.00 
		.float	 99.00 
		.float	100.00 
		.float	 96.00 
		.float	 54.00 
		.float	 63.00 
		.float	 17.00 
		.float	 30.00 
		.float	 95.00 
		.float	 54.00 
		.float	 51.00 
		.float	 93.00 

		.float	 54.00 
		.float	 32.00 
		.float	 19.00 
		.float	 75.00 
		.float	 80.00 
		.float	 15.00 
		.float	 66.00 
		.float	 54.00 
		.float	 92.00 
		.float	 79.00 
		.float	 19.00 
		.float	 24.00 
		.float	 54.00 
		.float	 13.00 
		.float	 15.00 
		.float	 39.00 
		.float	 35.00 
		.float	102.00 
		.float	 99.00 
		.float	 68.00 
		.float	 92.00 
		.float	 89.00 
		.float	 54.00 
		.float	 36.00 

		.float	 43.00 
		.float	 72.00 
		.float	 66.00 
		.float	 28.00 
		.float	 16.00 
		.float	  7.00 
		.float	 11.00 
		.float	 71.00 
		.float	 39.00 
		.float	 31.00 
		.float	 36.00 
		.float	 10.00 
		.float	 47.00 
		.float	102.00 
		.float	 64.00 
		.float	 29.00 
		.float	 72.00 
		.float	 83.00 
		.float	 53.00 
		.float	 17.00 
		.float	 97.00 
		.float	 68.00 
		.float	 56.00 
		.float	 22.00 

		.float	 61.00 
		.float	 46.00 
		.float	 91.00 
		.float	 43.00 
		.float	 26.00 
		.float	 35.00 
		.float	 80.00 
		.float	 70.00 
		.float	108.00 
		.float	 37.00 
		.float	 98.00 
		.float	 14.00 
		.float	 45.00 
		.float	  0.00 
		.float	 86.00 
		.float	 85.00 
		.float	 32.00 
		.float	 12.00 
		.float	 95.00 
		.float	 79.00 
		.float	  5.00 
		.float	 49.00 
		.float	108.00 
		.float	 77.00 

		.float	 23.00 
		.float	 52.00 
		.float	 95.00 
		.float	 10.00 
		.float	 10.00 
		.float	 42.00 
		.float	 33.00 
		.float	 72.00 
		.float	 89.00 
		.float	 14.00 
		.float	  5.00 
		.float	  5.00 
		.float	 50.00 
		.float	 85.00 
		.float	 76.00 
		.float	 48.00 
		.float	 13.00 
		.float	 64.00 
		.float	 63.00 
		.float	 58.00 
		.float	 65.00 
		.float	 39.00 
		.float	 33.00 
		.float	 97.00 

		.float	 52.00 
		.float	 18.00 
		.float	 67.00 
		.float	 57.00 
		.float	 68.00 
		.float	 65.00 
		.float	 25.00 
		.float	 91.00 
		.float	  7.00 
		.float	 10.00 
		.float	101.00 
		.float	 18.00 
		.float	 52.00 
		.float	 24.00 
		.float	 90.00 
		.float	 31.00 
		.float	 39.00 
		.float	 96.00 
		.float	 37.00 
		.float	 89.00 
		.float	 72.00 
		.float	  3.00 
		.float	 28.00 
		.float	 85.00 

		.float	 68.00 
		.float	 91.00 
		.float	 33.00 
		.float	 24.00 
		.float	 21.00 
		.float	 67.00 
		.float	 12.00 
		.float	 74.00 
		.float	 86.00 
		.float	 79.00 
		.float	 22.00 
		.float	 44.00 
		.float	 34.00 
		.float	 47.00 
		.float	 25.00 
		.float	 42.00 
		.float	 58.00 
		.float	 17.00 
		.float	 61.00 
		.float	  1.00 
		.float	 41.00 
		.float	 42.00 
		.float	 33.00 
		.float	 81.00 

		.float	 28.00 
		.float	 71.00 
		.float	 60.00 
		.float	101.00 
		.float	 75.00 
		.float	 89.00 
		.float	 76.00 
		.float	 34.00 
		.float	 71.00 
		.float	  0.00 
		.float	 58.00 
		.float	 92.00 
		.float	 68.00 
		.float	 70.00 
		.float	 57.00 
		.float	 44.00 
		.float	 39.00 
		.float	 79.00 
		.float	 88.00 
		.float	 74.00 
		.float	 16.00 
		.float	  3.00 
		.float	  6.00 
		.float	 75.00 

		.float	 20.00 
		.float	 68.00 
		.float	 77.00 
		.float	 62.00 
		.float	  0.00 
		.float	  0.00 
		.float	 33.00 
		.float	 28.00 
		.float	 72.00 
		.float	 94.00 
		.float	 19.00 
		.float	 37.00 
		.float	 73.00 
		.float	 96.00 
		.float	 71.00 
		.float	 34.00 
		.float	 97.00 
		.float	 20.00 
		.float	 17.00 
		.float	 55.00 
		.float	 91.00 
		.float	 74.00 
		.float	 99.00 
		.float	 21.00 

		.float	 43.00 
		.float	 77.00 
		.float	 95.00 
		.float	 60.00 
		.float	 81.00 
		.float	102.00 
		.float	 25.00 
		.float	101.00 
		.float	 60.00 
		.float	102.00 
		.float	 54.00 
		.float	 60.00 
		.float	103.00 
		.float	 87.00 
		.float	 89.00 
		.float	 65.00 
		.float	 72.00 
		.float	109.00 
		.float	102.00 
		.float	 35.00 
		.float	 96.00 
		.float	 64.00 
		.float	 70.00 
		.float	 83.00 

		.float	 85.00 
		.float	 87.00 
		.float	 28.00 
		.float	 66.00 
		.float	 51.00 
		.float	 18.00 
		.float	 87.00 
		.float	 95.00 
		.float	 96.00 
		.float	 73.00 
		.float	 45.00 
		.float	 67.00 
		.float	 65.00 
		.float	 71.00 
		.float	 59.00 
		.float	 16.00 
		.float	 63.00 
		.float	  3.00 
		.float	 77.00 
		.float	 56.00 
		.float	 91.00 
		.float	 56.00 
		.float	 12.00 
		.float	 53.00 

		.float	 56.00 
		.float	  5.00 
		.float	 89.00 
		.float	 42.00 
		.float	 70.00 
		.float	 49.00 
		.float	 15.00 
		.float	 45.00 
		.float	 27.00 
		.float	 44.00 
		.float	  1.00 
		.float	 78.00 
		.float	 63.00 
		.float	 89.00 
		.float	 64.00 
		.float	 49.00 
		.float	 52.00 
		.float	109.00 
		.float	  6.00 
		.float	  8.00 
		.float	 70.00 
		.float	 65.00 
		.float	 24.00 
		.float	 24.00 
one:
		.float 1.0
### End of data segment
