const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

local function keep_inner(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top - 2] = stack_value[top - 1]
    stack_value[top - 1] = nil
    stack_value[top] = nil
    ctx.stack_value_top = top - 2

    return true
end

return function(open: vm.MrowVMFrame, inner: vm.MrowVMFrame, close: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.call(self, open)
        assembler.call(self, inner)
        assembler.call(self, close)
        assembler.ctx(self, keep_inner)
        assembler.ret(self)
    end)
end
