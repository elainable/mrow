const assembler = require("../parser/assembler")
const context = require("../parser/context")

local function uint(ctx: context.MrowContext): boolean
    const source = ctx.source
    const start_offset = ctx.curr_byte_offset
    local offset = start_offset

    while true do
        const byte = string.byte(source, offset)

        if not byte or byte < 48 or byte > 57 then
            break
        end

        offset += 1
    end

    if offset == start_offset then
        context.expected(ctx, "unsigned integer")

        return false
    end

    ctx.curr_byte_offset = offset
    context.push(ctx, tonumber(string.sub(source, start_offset, offset - 1)))

    return true
end

return assembler.frame(function(self: assembler.MrowAssembly)
    assembler.ctx(self, uint)
    assembler.ret(self)
end)
