const context = require("./context")
const vm = require("./vm")

export type MrowAssembly = {
    code: vm.MrowVMCode,
    code_top: number,
}

const assembler = {}

function assembler.create(): MrowAssembly
    return {
        code = {},
        code_top = 0,
    }
end

function assembler.frame(build: (MrowAssembly) -> ()): vm.MrowVMFrame
    local code: vm.MrowVMCode?

    return function()
        if not code then
            const self = assembler.create()

            build(self)
            code = self.code

            return self.code
        else
            return code
        end
    end
end

function assembler.emit(self: MrowAssembly, inst: vm.MrowVMInst)
    self.code_top += 1
    self.code[self.code_top] = inst
end

function assembler.pc(self: MrowAssembly): vm.MrowVMPC
    return self.code_top + 1
end

function assembler.ctx(self: MrowAssembly, callee: (context.MrowContext) -> boolean)
    assembler.emit(self, { kind = "ctx", callee = callee })
end

function assembler.call(self: MrowAssembly, callee: vm.MrowVMFrame)
    assembler.emit(self, { kind = "call", callee = callee })
end

function assembler.ret(self: MrowAssembly)
    assembler.emit(self, { kind = "ret" })
end

function assembler.try(self: MrowAssembly, success: vm.MrowVMPC?, fail: vm.MrowVMPC?): vm.MrowVMInstTry
    const inst: vm.MrowVMInstTry = { kind = "try", success = success or 0, fail = fail or 0 }

    assembler.emit(self, inst)

    return inst
end

function assembler.success(self: MrowAssembly)
    assembler.emit(self, { kind = "success" })
end

function assembler.fail(self: MrowAssembly)
    assembler.emit(self, { kind = "fail" })
end

return assembler
