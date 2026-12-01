const mrow = {}

const context = require("@self/parser/context")
const vm = require("@self/parser/vm")
const assembler = require("@self/parser/assembler")

mrow.context = context
mrow.vm = vm
mrow.assembler = assembler

mrow.uint = require("@self/prelude/uint")
mrow.choice = require("@self/prelude/choice")

export type MrowContext = context.MrowContext
export type MrowVM = vm.MrowVM
export type MrowVMInst = vm.MrowVMInst
export type MrowVMCode = vm.MrowVMCode
export type MrowVMFrame = vm.MrowVMFrame
export type MrowVMPC = vm.MrowVMPC
export type MrowAssembly = assembler.MrowAssembly

return mrow
