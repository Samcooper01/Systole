# Patch 0029: each scratchpad bank's response data from a register loaded on arrival

Flag `bank_resp_data_local` (GemminiConfigs, default off, needs `hr_mvin_bank_local`). Not enabled in the build
configs yet: it is margin insurance for the Scratchpad shell route. Check config `SystoleAccCheckRespDataConfig`
(patches 0011 to 0019 and 0021 to 0029). Chisel in `rtl/patches/chisel/gemmini.diff`, configs in
`rtl/patches/chisel/untracked/`.

## Why

The shell on the real accumulator macro (wp23, 2026-10-24) placed at -183 ps typical at 1 GHz, worst from bank 1's
response queue full register to the queue's own 1024 data bits (`spad_mems_1.q/ram[...]`): the queue (one entry,
pipe and flow) loads its entry on `enq.fire && !(empty && deq.ready)`, so the full register and the consumer's ready
reach the load enable of every data bit through a large buffer tree. Patch 0028's occupancy copy took the bank's
control off that register; the data enable stayed on it. The clock-tree stage recovered it (+37 ps typical, 0
failing, the tightest paths of this kind at +50 ps), so the patch waits.

## What changes (flag on)

`ScratchpadBank` (`resp_data_local`): the response's data leaves from a register (`resp_data_r`) loaded whenever a
read's data arrives (`q.io.enq.valid`, itself a register), and is selected with the occupancy copy: the register
when the queue holds an entry, the arriving data when it is empty (flow), as before. The queue keeps the handshake.

Exact because a read is issued only when the queue will be empty, so arriving data always finds the entry free:
`assert(!(q.io.enq.valid && !q.io.enq.ready))`. The register then holds what the entry would; with the queue empty and
the consumer ready the data flows through and the register's value is never selected.

## Evidence

- Proof (chain/verify_0029.sh, 2026-10-25 1:12 AM): both check programs identical to the stock words, scale_check
  3116 words and acc_accumulate_check 1548 words; no assertion fired.
