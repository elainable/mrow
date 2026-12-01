const assembler = require("../parser/assembler")
const list = require("./internal/list")
const vm = require("../parser/vm")

return function(item: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, list.open)

        const try = assembler.try(self)

        try.success = assembler.pc(self) - 1

        assembler.call(self, item)
        assembler.ctx(self, list.append)
        assembler.success(self)

        try.fail = assembler.pc(self)

        assembler.ctx(self, list.close_some)
        assembler.ret(self)
    end)
end
