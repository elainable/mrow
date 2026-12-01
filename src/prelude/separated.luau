const assembler = require("../parser/assembler")
const list = require("./internal/list")
const vm = require("../parser/vm")

return function(item: vm.MrowVMFrame, separator: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, list.open)

        const first = assembler.try(self)

        assembler.call(self, item)
        assembler.ctx(self, list.append_first)
        assembler.success(self)

        const rest = assembler.try(self)

        first.success = assembler.pc(self) - 1
        rest.success = assembler.pc(self) - 1

        assembler.call(self, separator)
        assembler.call(self, item)
        assembler.ctx(self, list.append_separated)
        assembler.success(self)

        first.fail = assembler.pc(self)
        rest.fail = assembler.pc(self)

        assembler.ctx(self, list.close)
        assembler.ret(self)
    end)
end
