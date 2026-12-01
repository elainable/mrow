const context = require("./context")

export type MrowVMFrameDecide = (MrowVM) -> boolean
export type MrowVMFrame = {
    build: MrowVMCode,
    decide: MrowVMFrameDecide,
}

export type MrowVMInstCall = { kind: "call", callee: MrowVMFrame }
export type MrowVMInstRet = { kind: "ret" }
export type MrowVMInstTry = { kind: "try", success: MrowVMPC, fail: MrowVMPC }
export type MrowVMInstSuccess = { kind: "success" }
export type MrowVMInstFail = { kind: "fail" }
export type MrowVMInst = MrowVMInstCall | MrowVMInstRet | MrowVMInstTry | MrowVMInstSuccess | MrowVMInstFail
export type MrowVMCode = { [number]: MrowVMInst }
export type MrowVMPC = number

export type MrowVM = {
    code: MrowVMCode,
    context: context.MrowContext,

    pc: MrowVMPC,

    frame_registry: {
        [MrowVMFrame]: any
    },
    frame_cache: {
        [MrowVMFrame]: MrowVMCode
    },

    stack_frame: { [number]: MrowVMPC },
    stack_frame_code: { [number]: MrowVMCode },
    stack_frame_top: number,

    stack_try_success: { [number]: MrowVMPC },
    stack_try_fail: { [number]: MrowVMPC},
    stack_try_top: number,
}

const vm = {}

function vm.create(code: MrowVMCode, context: context.MrowContext): MrowVM
    return {
        code = code,
        context = context,
        pc = 1,

        frame_registry = {},
        frame_cache = {},

        stack_frame = {},
        stack_frame_code = {},
        stack_frame_top = 0,

        stack_try_success = {},
        stack_try_fail = {},
        stack_try_top = 0,
    }
end

function vm.exec(self: MrowVM): boolean
    while self.pc <= #self.code do
        const code = self.code[self.pc]

        if code.kind == "call" then
            self.stack_frame_top += 1
            self.stack_frame[self.stack_frame_top] = self.pc
            self.stack_frame_code[self.stack_try_top] = self.code

            const decide_success = code.callee.decide(self)

            if not self.frame_cache[code.callee] then
                self.frame_cache[code.callee] = code.callee.build
            end

            if not decide_success then
                if self.stack_try_top == 0 then
                    return false
                end

                self.pc = self.stack_try_fail[self.stack_try_top]
                self.stack_try_success[self.stack_try_top] = nil
                self.stack_try_fail[self.stack_try_top] = nil
                self.stack_try_top -= 1

                continue
            end

            self.pc = 0
            self.code = self.frame_cache[code.callee.build]
        elseif code.kind == "ret" then
            self.pc = self.stack_frame[self.stack_frame_top] + 1
            self.code = self.stack_frame_code[self.stack_frame_top]
            self.stack_frame_top -= 1
        elseif code.kind == "try" then
            self.stack_try_top += 1
            self.stack_try_success[self.stack_try_top] = code.success
            self.stack_try_fail[self.stack_try_top] = code.fail
        elseif code.kind == "success" then
            self.pc = self.stack_try_success[self.stack_try_top]
            self.stack_try_success[self.stack_try_top] = nil
            self.stack_try_fail[self.stack_try_top] = nil
            self.stack_try_top -= 1
        elseif code.kind == "fail" then
            if self.stack_try_top == 0 then
                return false
            end

            self.pc = self.stack_try_fail[self.stack_try_top]
            self.stack_try_success[self.stack_try_top] = nil
            self.stack_try_fail[self.stack_try_top] = nil
            self.stack_try_top -= 1
        end
    end

    return true
end

return vm

