const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

const function open(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top + 1] = {}
    stack_value[top + 2] = 0
    stack_value[top + 3] = ctx.curr_byte_offset
    ctx.stack_value_top = top + 3

    return true
end

const function append(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top
    const count = stack_value[top - 2] + 1
    const offset = ctx.curr_byte_offset
    const moved = offset ~= stack_value[top - 1]

    stack_value[top - 3][count] = stack_value[top]
    stack_value[top - 2] = count
    stack_value[top - 1] = offset
    stack_value[top] = nil
    ctx.stack_value_top = top - 1

    return moved
end

const function append_first(ctx: context.MrowContext): boolean
    append(ctx)

    return true
end

const function append_separated(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top - 1] = stack_value[top]
    stack_value[top] = nil
    ctx.stack_value_top = top - 1

    return append(ctx)
end

const function close(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top] = nil
    stack_value[top - 1] = nil
    ctx.stack_value_top = top - 2

    return true
end

return function(item: vm.MrowVMFrame, separator: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, open)

        const first = assembler.try(self)

        assembler.call(self, item)
        assembler.ctx(self, append_first)
        assembler.success(self)

        const rest = assembler.try(self)

        first.success = assembler.pc(self) - 1
        rest.success = assembler.pc(self) - 1

        assembler.call(self, separator)
        assembler.call(self, item)
        assembler.ctx(self, append_separated)
        assembler.success(self)

        first.fail = assembler.pc(self)
        rest.fail = assembler.pc(self)

        assembler.ctx(self, close)
        assembler.ret(self)
    end)
end
