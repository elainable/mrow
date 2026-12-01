const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

return function(target: vm.MrowVMFrame, transform: (any) -> any): vm.MrowVMFrame
    local function apply(ctx: context.MrowContext): boolean
        const stack_value = ctx.stack_value
        const top = ctx.stack_value_top

        stack_value[top] = transform(stack_value[top])

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.call(self, target)
        assembler.ctx(self, apply)
        assembler.ret(self)
    end)
end
