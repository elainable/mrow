const assembler = require("../parser/assembler")
const vm = require("../parser/vm")

return function(make_frame: () -> vm.MrowVMFrame): vm.MrowVMFrame
    const target: vm.MrowVMInstCall = { kind = "call", callee = {} }
    local resolved = false

    local function resolve(): boolean
        if not resolved then
            target.callee = make_frame()
            resolved = true
        end

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        assembler.ctx(self, resolve)
        assembler.emit(self, target)
        assembler.ret(self)
    end)
end
