const assembler = require("../parser/assembler")
const context = require("../parser/context")

local function eof(ctx: context.MrowContext): boolean
    if ctx.curr_byte_offset <= ctx.source_byte_length then
        context.expected(ctx, "end of input")

        return false
    end

    context.push(ctx, nil)

    return true
end

return assembler.frame(function(self: assembler.MrowAssembly)
    assembler.ctx(self, eof)
    assembler.ret(self)
end)
