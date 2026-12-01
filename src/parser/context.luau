export type MrowContext = {
    source: string,
    source_length: number,
    source_byte_length: number,
    source_iter: (string, number) -> (number?, number?),

    curr_byte_offset: number,

    stack_value: { [number]: any },
    stack_value_top: number,

    error_offset: number,
    error_expected: { string },
    error_expected_length: { number },
    error_expected_top: number,
}

const context = {}

function context.create(source: string): MrowContext?
    const source_length = utf8.len(source)

    if not source_length then
        return
    end

    return {
        source = source,
        source_length = source_length,
        source_byte_length = #source,
        source_iter = utf8.codes(source),

        curr_byte_offset = 1,

        stack_value = {},
        stack_value_top = 0,

        error_offset = 0,
        error_expected = {},
        error_expected_length = {},
        error_expected_top = 0,
    }
end

function context.unsafe_iter_seek(ctx: MrowContext, byte_offset: number)
    ctx.curr_byte_offset = byte_offset
end

function context.codepoint(ctx: MrowContext): number?
    const byte_offset = ctx.curr_byte_offset

    if byte_offset > ctx.source_byte_length then
        return nil
    end

    const _, codepoint = ctx.source_iter(ctx.source, byte_offset - 1)

    return codepoint
end

function context.iter_next(ctx: MrowContext): (number?, number?)
    const next_byte_offset, codepoint = ctx.source_iter(ctx.source, ctx.curr_byte_offset)

    if not next_byte_offset then
        ctx.curr_byte_offset = ctx.source_byte_length + 1
        return nil, nil
    end

    ctx.curr_byte_offset = next_byte_offset

    return next_byte_offset, codepoint
end

function context.byte(ctx: MrowContext): number?
    return string.byte(ctx.source, ctx.curr_byte_offset)
end

function context.unsafe_next(ctx: MrowContext, byte_size: number)
    ctx.curr_byte_offset += byte_size
end

function context.peek(ctx: MrowContext): string?
    const source = ctx.source
    const byte_offset = ctx.curr_byte_offset
    const lead_byte = string.byte(source, byte_offset)

    if not lead_byte then
        return
    elseif lead_byte < 0x80 then
        return string.sub(source, byte_offset, byte_offset)
    elseif lead_byte < 0xE0 then
        return string.sub(source, byte_offset, byte_offset + 1)
    elseif lead_byte < 0xF0 then
        return string.sub(source, byte_offset, byte_offset + 2)
    else
        return string.sub(source, byte_offset, byte_offset + 3)
    end
end

function context.next(ctx: MrowContext): string?
    const source = ctx.source
    const byte_offset = ctx.curr_byte_offset
    const lead_byte = string.byte(source, byte_offset)

    if not lead_byte then
        return
    end

    local next_byte_offset: number

    if lead_byte < 0x80 then
        next_byte_offset = byte_offset + 1
    elseif lead_byte < 0xE0 then
        next_byte_offset = byte_offset + 2
    elseif lead_byte < 0xF0 then
        next_byte_offset = byte_offset + 3
    else
        next_byte_offset = byte_offset + 4
    end

    ctx.curr_byte_offset = next_byte_offset

    return string.sub(source, byte_offset, next_byte_offset - 1)
end

function context.push(ctx: MrowContext, value: any)
    ctx.stack_value_top += 1
    ctx.stack_value[ctx.stack_value_top] = value
end

function context.pop<T>(ctx: MrowContext): T
    const value = ctx.stack_value[ctx.stack_value_top]

    ctx.stack_value[ctx.stack_value_top] = nil
    ctx.stack_value_top -= 1

    return value
end

function context.top<T>(ctx: MrowContext): T
    return ctx.stack_value[ctx.stack_value_top]
end

function context.expected(ctx: MrowContext, label: string, length: number?)
    const offset = ctx.curr_byte_offset

    if offset > ctx.error_offset then
        ctx.error_offset = offset
        ctx.error_expected_top = 1
        ctx.error_expected[1] = label
        ctx.error_expected_length[1] = length or 1
    elseif offset == ctx.error_offset then
        const top = ctx.error_expected_top + 1

        ctx.error_expected_top = top
        ctx.error_expected[top] = label
        ctx.error_expected_length[top] = length or 1
    end
end

return context
