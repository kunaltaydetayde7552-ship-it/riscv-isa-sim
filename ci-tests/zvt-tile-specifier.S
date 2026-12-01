# See LICENSE for license details.

.option norvc
.section .text.init
.globl rvtest_entry_point
rvtest_entry_point:
  csrw mie, zero
  la t0, trap
  csrw mtvec, t0
  # Enable vector and matrix state, then select e8 with a widening factor of 4.
  li t0, 0x60000600
  csrs mstatus, t0
  li t0, 3
  li t1, 0
  # msetmtype x0, t0, t1 (raw encoding; file advertises rv64i_zicsr)
  .4byte 0x8462f057

  # rd=9 encodes tile 4 (rd >> 1) with the Zvt tile specifier encoding.
  .globl vtmms_mt4
vtmms_mt4:
  .4byte 0xf20004f7
  # rd=13 encodes tile 6 (rd >> 1), which must be rejected for this instruction.
  .globl vtmms_mt6
vtmms_mt6:
  .4byte 0xf20006f7

  # Repeat the valid and invalid tile checks for vtmmu.tvv.
  .globl vtmmu_mt4
vtmmu_mt4:
  .4byte 0xf2000477
  .globl vtmmu_mt6
vtmmu_mt6:
  .4byte 0xf2000677

  li t0, 1
  la t1, tohost
  sd t0, 0(t1)
  fence rw, rw
1:
  j 1b

trap:
  csrr t0, mepc
  addi t0, t0, 4
  csrw mepc, t0
  mret

.section .tohost, "aw", @progbits
.balign 64
.globl tohost
tohost:
  .dword 0
.globl fromhost
fromhost:
  .dword 0
