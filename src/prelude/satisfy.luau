const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

return function(description: string, predicate: (string) -> boolean): vm.MrowVMFrame
    local function satisfy(ctx: context.MrowContext): boolean
        const char = context.peek(ctx)

        if not char or not predicate(char) then
            context.expected(ctx, description)

            return false
        end

        ctx.curr_byte_offset += #char
        context.push(ctx, char)

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, satisfy)
        assembler.ret(self)
    end)
end
