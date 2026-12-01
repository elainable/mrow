const assembler = require("../parser/assembler")
const context = require("../parser/context")

local function int(ctx: context.MrowContext): boolean
    const source = ctx.source
    const start_offset = ctx.curr_byte_offset
    const sign_byte = string.byte(source, start_offset)
    local digit_offset = start_offset

    if sign_byte == 45 or sign_byte == 43 then
        digit_offset += 1
    end

    local offset = digit_offset

    while true do
        const byte = string.byte(source, offset)

        if not byte or byte < 48 or byte > 57 then
            break
        end

        offset += 1
    end

    if offset == digit_offset then
        context.expected(ctx, "integer")

        return false
    end

    ctx.curr_byte_offset = offset
    context.push(ctx, tonumber(string.sub(source, start_offset, offset - 1)))

    return true
end

return assembler.frame(function(self: assembler.MrowAssembly)
    assembler.ctx(self, int)
    assembler.ret(self)
end)
