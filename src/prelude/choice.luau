const assembler = require("../parser/assembler")
const vm = require("../parser/vm")

return function(...: vm.MrowVMFrame): vm.MrowVMFrame
    const frames = { ... }
    const frame_count = #frames

    return assembler.frame(function(self: assembler.MrowAssembly)
        if frame_count == 0 then
            assembler.fail(self)

            return
        end

        const tries: { vm.MrowVMInstTry } = {}

        for index = 1, frame_count - 1 do
            const try = assembler.try(self)

            assembler.call(self, frames[index])
            assembler.success(self)

            try.fail = assembler.pc(self)
            tries[index] = try
        end

        assembler.call(self, frames[frame_count])

        const done = assembler.pc(self)

        for _, try in tries do
            try.success = done
        end

        assembler.ret(self)
    end)
end
