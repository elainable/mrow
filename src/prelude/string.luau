const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

return function(expected: string): vm.MrowVMFrame
    const expected_bytes = { string.byte(expected, 1, -1) }
    const expected_length = #expected_bytes
    const label = `'{expected}'`

    local function match(ctx: context.MrowContext): boolean
        const source = ctx.source
        const start_offset = ctx.curr_byte_offset

        for index = 1, expected_length do
            if string.byte(source, start_offset + index - 1) ~= expected_bytes[index] then
                context.expected(ctx, label, expected_length)

                return false
            end
        end

        ctx.curr_byte_offset = start_offset + expected_length
        context.push(ctx, expected)

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, match)
        assembler.ret(self)
    end)
end
