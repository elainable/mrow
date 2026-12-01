const assembler = require("../parser/assembler")
const context = require("../parser/context")

local function spaces(ctx: context.MrowContext): boolean
    const source = ctx.source
    const start_offset = ctx.curr_byte_offset
    local offset = start_offset

    while true do
        const byte = string.byte(source, offset)

        if byte ~= 32 and byte ~= 9 and byte ~= 10 and byte ~= 13 then
            break
        end

        offset += 1
    end

    ctx.curr_byte_offset = offset
    context.push(ctx, string.sub(source, start_offset, offset - 1))

    return true
end

return assembler.frame(function(self: assembler.MrowAssembly)
    assembler.ctx(self, spaces)
    assembler.ret(self)
end)
