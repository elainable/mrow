const common = require("./common")

export type MrowContext = {
    source: string,
    source_length: number,
    source_byte_length: number,
    source_iter: (string, number) -> (number?, number?),

    curr_byte_offset: number,
    curr_codepoint: number?,
    curr_codepoint_size: number,
}

const context = {}

function context.create(source: string): MrowContext?
    const source_length = utf8.len(source)

    if not source_length then
        return
    end

    const ctx: MrowContext = {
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

function context.unsafe_iter_seek(ctx: MrowContext, byte_offset: number)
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
    ctx.curr_codepoint_size = common.utf8_codepoint_size(codepoint)
end

function context.iter_next(ctx: MrowContext): (number?, number?)
    context.unsafe_iter_seek(ctx, ctx.curr_byte_offset + ctx.curr_codepoint_size)

    if not ctx.curr_codepoint then
        return nil, nil
    end

    return ctx.curr_byte_offset, ctx.curr_codepoint
end

function context.unsafe_token(ctx: MrowContext): string
    return string.sub(ctx.source, ctx.curr_byte_offset, ctx.curr_byte_offset + ctx.curr_codepoint_size - 1)
end

function context.peek(ctx: MrowContext): string?
    if not ctx.curr_codepoint then
        return
    end

    return context.unsafe_token(ctx)
end

function context.next(ctx: MrowContext): string?
    const token = context.peek(ctx)

    if not token then
        return
    end

    context.iter_next(ctx)

    return token
end

function context.store(ctx: MrowContext): number
    return ctx.curr_byte_offset
end

function context.load(ctx: MrowContext, byte_offset: number)
    context.unsafe_iter_seek(ctx, byte_offset)
end

return context
