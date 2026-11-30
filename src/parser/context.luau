export type Context = {
    source: string,
    source_length: number,
    source_byte_length: number,
    source_iter: (string, number) -> (number?, number?),

    curr_byte_offset: number,
    curr_codepoint: number?,
    curr_codepoint_size: number,
}

const context = {}

const function codepoint_size(codepoint: number): number
    if codepoint < 0x80 then
        return 1
    elseif codepoint < 0x800 then
        return 2
    elseif codepoint < 0x10000 then
        return 3
    else
        return 4
    end
end

function context.create(source: string): Context?
    const source_length = utf8.len(source)

    if not source_length then
        return
    end

    const ctx: Context = {
        source = source,
        source_length = source_length,
        source_byte_length = #source,
        source_iter = utf8.codes(source),

        curr_byte_offset = 1,
        curr_codepoint = nil,
        curr_codepoint_size = 0,
    }

    context.unsafe_iter_seek(ctx, 1)

    return ctx
end

function context.unsafe_iter_seek(ctx: Context, byte_offset: number)
    ctx.curr_byte_offset = byte_offset

    if byte_offset > ctx.source_byte_length then
        ctx.curr_codepoint = nil
        ctx.curr_codepoint_size = 0
        return
    end

    const _, codepoint = ctx.source_iter(ctx.source, byte_offset - 1)

    if not codepoint then
        return
    end

    ctx.curr_codepoint = codepoint
    ctx.curr_codepoint_size = codepoint_size(codepoint)
end

function context.iter_next(ctx: Context): (number?, number?)
    context.unsafe_iter_seek(ctx, ctx.curr_byte_offset + ctx.curr_codepoint_size)

    if not ctx.curr_codepoint then
        return nil, nil
    end

    return ctx.curr_byte_offset, ctx.curr_codepoint
end

function context.unsafe_token(ctx: Context): string
    return string.sub(ctx.source, ctx.curr_byte_offset, ctx.curr_byte_offset + ctx.curr_codepoint_size - 1)
end

function context.peek(ctx: Context): string?
    if not ctx.curr_codepoint then
        return
    end

    return context.unsafe_token(ctx)
end

function context.next(ctx: Context): string?
    const token = context.peek(ctx)

    if not token then
        return
    end

    context.iter_next(ctx)

    return token
end

function context.store(ctx: Context): number
    return ctx.curr_byte_offset
end

function context.load(ctx: Context, byte_offset: number)
    context.unsafe_iter_seek(ctx, byte_offset)
end

return context
