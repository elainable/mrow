const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

local function push_nil(ctx: context.MrowContext): boolean
    context.push(ctx, nil)

    return true
end

return function(item: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        const try = assembler.try(self)

        assembler.call(self, item)
        assembler.success(self)

        try.fail = assembler.pc(self)

        assembler.ctx(self, push_nil)

        try.success = assembler.pc(self)

        assembler.ret(self)
    end)
end
