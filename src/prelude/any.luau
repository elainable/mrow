const assembler = require("../parser/assembler")
const context = require("../parser/context")

local function any(ctx: context.MrowContext): boolean
    const char = context.next(ctx)

    if not char then
        context.expected(ctx, "any character")

        return false
    end

    context.push(ctx, char)

    return true
end

return assembler.frame(function(self: assembler.MrowAssembly)
    assembler.ctx(self, any)
    assembler.ret(self)
end)
