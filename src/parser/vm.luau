const context = require("./context")

export type MrowVMFrame = (MrowVM) -> MrowVMCode

export type MrowVMInstCtx = { kind: "ctx", callee: (context.MrowContext) -> boolean }
export type MrowVMInstCall = { kind: "call", callee: MrowVMFrame }
export type MrowVMInstRet = { kind: "ret" }
export type MrowVMInstTry = { kind: "try", success: MrowVMPC, fail: MrowVMPC }
export type MrowVMInstSuccess = { kind: "success" }
export type MrowVMInstFail = { kind: "fail" }
export type MrowVMInst = MrowVMInstCall | MrowVMInstRet | MrowVMInstTry | MrowVMInstSuccess | MrowVMInstFail | MrowVMInstCtx
export type MrowVMCode = { [number]: MrowVMInst }
export type MrowVMPC = number

export type MrowVM = {
    code: MrowVMCode,
    context: context.MrowContext,

    pc: MrowVMPC,

    frame_cache: {
        [MrowVMFrame]: MrowVMCode
    },

    stack_frame: { [number]: MrowVMPC },
    stack_frame_code: { [number]: MrowVMCode },
    stack_frame_top: number,

    stack_try_success: { [number]: MrowVMPC },
    stack_try_fail: { [number]: MrowVMPC },
    stack_try_frame_top: { [number]: number },
    stack_try_offset: { [number]: number },
    stack_try_value_top: { [number]: number },
    stack_try_top: number,
}

const vm = {}

function vm.create(code: MrowVMCode, context: context.MrowContext): MrowVM
    return {
        code = code,
        context = context,
        pc = 1,

        frame_cache = {},

        stack_frame = {},
        stack_frame_code = {},
        stack_frame_top = 0,

        stack_try_success = {},
        stack_try_fail = {},
        stack_try_frame_top = {},
        stack_try_offset = {},
        stack_try_value_top = {},
        stack_try_top = 0,
    }
end

function vm.unsafe_try_pop(self: MrowVM)
    self.stack_try_success[self.stack_try_top] = nil
    self.stack_try_fail[self.stack_try_top] = nil
    self.stack_try_frame_top[self.stack_try_top] = nil
    self.stack_try_offset[self.stack_try_top] = nil
    self.stack_try_value_top[self.stack_try_top] = nil
    self.stack_try_top -= 1
end

function vm.backtrack(self: MrowVM): boolean
    if self.stack_try_top == 0 then
        return false
    end

    if self.stack_try_frame_top[self.stack_try_top] ~= self.stack_frame_top then
        return false
    end

    self.pc = self.stack_try_fail[self.stack_try_top]
    context.load(
        self.context,
        self.stack_try_offset[self.stack_try_top],
        self.stack_try_value_top[self.stack_try_top]
    )

    vm.unsafe_try_pop(self)

    return true
end

function vm.exec(self: MrowVM): boolean
    while self.pc <= #self.code do
        const code = self.code[self.pc]

        if code.kind == "ctx" then
            if code.callee(self.context) then
                self.pc += 1
            elseif not vm.backtrack(self) then
                return false
            end
        elseif code.kind == "call" then
            if not self.frame_cache[code.callee] then
                self.frame_cache[code.callee] = code.callee(self)
            end

            self.stack_frame_top += 1
            self.stack_frame[self.stack_frame_top] = self.pc
            self.stack_frame_code[self.stack_frame_top] = self.code

            self.pc = 1
            self.code = self.frame_cache[code.callee]
        elseif code.kind == "ret" then
            if self.stack_frame_top == 0 then
                return true
            end

            self.pc = self.stack_frame[self.stack_frame_top] + 1
            self.code = self.stack_frame_code[self.stack_frame_top]
            self.stack_frame[self.stack_frame_top] = nil
            self.stack_frame_code[self.stack_frame_top] = nil
            self.stack_frame_top -= 1
        elseif code.kind == "try" then
            self.stack_try_top += 1
            self.stack_try_success[self.stack_try_top] = code.success
            self.stack_try_fail[self.stack_try_top] = code.fail
            self.stack_try_frame_top[self.stack_try_top] = self.stack_frame_top
            self.stack_try_offset[self.stack_try_top], self.stack_try_value_top[self.stack_try_top] =
                context.store(self.context)

            self.pc += 1
        elseif code.kind == "success" then
            if self.stack_try_top == 0 then
                error("mrow vm: success without try")
            end

            self.pc = self.stack_try_success[self.stack_try_top]

            vm.unsafe_try_pop(self)
        elseif code.kind == "fail" then
            if not vm.backtrack(self) then
                return false
            end
        end
    end

    return true
end

return vm
