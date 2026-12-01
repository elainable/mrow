const mrow = {}

const context = require("@self/parser/context")
const vm = require("@self/parser/vm")
const assembler = require("@self/parser/assembler")
const create = require("@self/parser/create")
const disassembler = require("@self/parser/disassembler")

mrow.context = context
mrow.vm = vm
mrow.assembler = assembler
mrow.create = create
mrow.disassembler = disassembler

mrow.string = require("@self/prelude/string")
mrow.satisfy = require("@self/prelude/satisfy")
mrow.any = require("@self/prelude/any")
mrow.one_of = require("@self/prelude/one_of")
mrow.none_of = require("@self/prelude/none_of")
mrow.spaces = require("@self/prelude/spaces")
mrow.eof = require("@self/prelude/eof")

mrow.uint = require("@self/prelude/uint")
mrow.int = require("@self/prelude/int")

mrow.choice = require("@self/prelude/choice")
mrow.sequence = require("@self/prelude/sequence")
mrow.many = require("@self/prelude/many")
mrow.some = require("@self/prelude/some")
mrow.optional = require("@self/prelude/optional")
mrow.map = require("@self/prelude/map")
mrow.between = require("@self/prelude/between")
mrow.separated = require("@self/prelude/separated")
mrow.token = require("@self/prelude/token")
mrow.lazy = require("@self/prelude/lazy")
mrow.left_recursive = require("@self/prelude/left_recursive")
mrow.label = require("@self/prelude/label")

export type MrowContext = context.MrowContext
export type MrowVM = vm.MrowVM
export type MrowVMInst = vm.MrowVMInst
export type MrowVMCode = vm.MrowVMCode
export type MrowVMFrame = vm.MrowVMFrame
export type MrowVMPC = vm.MrowVMPC
export type MrowAssembly = assembler.MrowAssembly
export type MrowFailed = create.MrowFailed
export type MrowSuccess<T> = create.MrowSuccess<T>
export type MrowParser<T> = create.MrowParser<T>

return mrow
