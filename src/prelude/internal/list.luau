const context = require("../../parser/context")

const list = {}

function list.open(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top + 1] = {}
    stack_value[top + 2] = 0
    stack_value[top + 3] = ctx.curr_byte_offset
    ctx.stack_value_top = top + 3

    return true
end

function list.append(ctx: context.MrowContext): boolean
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

function list.append_first(ctx: context.MrowContext): boolean
    list.append(ctx)

    return true
end

function list.append_separated(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top - 1] = stack_value[top]
    stack_value[top] = nil
    ctx.stack_value_top = top - 1

    return list.append(ctx)
end

function list.close(ctx: context.MrowContext): boolean
    const stack_value = ctx.stack_value
    const top = ctx.stack_value_top

    stack_value[top] = nil
    stack_value[top - 1] = nil
    ctx.stack_value_top = top - 2

    return true
end

function list.close_some(ctx: context.MrowContext): boolean
    if ctx.stack_value[ctx.stack_value_top - 1] == 0 then
        return false
    end

    return list.close(ctx)
end

return list
