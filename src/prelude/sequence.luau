const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

return function(...: vm.MrowVMFrame): vm.MrowVMFrame
    const frames = { ... }
    const frame_count = #frames

    const function collect(ctx: context.MrowContext): boolean
        const stack_value = ctx.stack_value
        const top = ctx.stack_value_top
        const base = top - frame_count
        const values = table.create(frame_count)

        for index = 1, frame_count do
            values[index] = stack_value[base + index]
        end

        for index = top, base + 2, -1 do
            stack_value[index] = nil
        end

        stack_value[base + 1] = values
        ctx.stack_value_top = base + 1

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        for _, frame in frames do
            assembler.call(self, frame)
        end

        assembler.ctx(self, collect)
        assembler.ret(self)
    end)
end
