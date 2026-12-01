const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

local function skip_spaces(ctx: context.MrowContext): boolean
    const source = ctx.source
    local offset = ctx.curr_byte_offset

    while true do
        const byte = string.byte(source, offset)

        if byte ~= 32 and byte ~= 9 and byte ~= 10 and byte ~= 13 then
            break
        end

        offset += 1
    end

    ctx.curr_byte_offset = offset

    return true
end

return function(target: vm.MrowVMFrame): vm.MrowVMFrame
    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.call(self, target)
        assembler.ctx(self, skip_spaces)
        assembler.ret(self)
    end)
end
