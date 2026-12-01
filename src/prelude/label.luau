const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

local function enter(ctx: context.MrowContext): boolean
    if ctx.error_offset == ctx.curr_byte_offset then
        context.push(ctx, ctx.error_expected_top)
    else
        context.push(ctx, 0)
    end

    return true
end

local function leave(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top - 1] = stack_value[top]
    stack_value[top] = nil
    ctx.stack_value_top = top - 1

    return true
end

return function(description: string, target: vm.MrowVMFrame): vm.MrowVMFrame
    local function relabel(ctx: context.MrowContext): boolean
        const expected_top = context.pop(ctx) :: number
        const offset = ctx.curr_byte_offset

        if ctx.error_offset > offset then
            return false
        end

        if ctx.error_offset == offset then
            ctx.error_expected_top = expected_top
        end

        context.expected(ctx, description)

        return false
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, enter)

        const try = assembler.try(self)

        assembler.call(self, target)
        assembler.success(self)

        try.success = assembler.pc(self)

        assembler.ctx(self, leave)
        assembler.ret(self)

        try.fail = assembler.pc(self)

        assembler.ctx(self, relabel)
    end)
end
