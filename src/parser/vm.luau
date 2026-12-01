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

function vm.exec(self: MrowVM): boolean
    const ctx = self.context
    const frame_cache = self.frame_cache

    const stack_frame = self.stack_frame
    const stack_frame_code = self.stack_frame_code
    local stack_frame_top = self.stack_frame_top

    const stack_try_success = self.stack_try_success
    const stack_try_fail = self.stack_try_fail
    const stack_try_frame_top = self.stack_try_frame_top
    const stack_try_offset = self.stack_try_offset
    const stack_try_value_top = self.stack_try_value_top
    local stack_try_top = self.stack_try_top

    local code = self.code
    local pc = self.pc

    while pc <= #code do
        const inst = code[pc]
        local failed = false

        if inst.kind == "ctx" then
            if inst.callee(ctx) then
                pc += 1
            else
                failed = true
            end
        elseif inst.kind == "call" then
            if not frame_cache[inst.callee] then
                frame_cache[inst.callee] = inst.callee(self)
            end

            stack_frame_top += 1
            stack_frame[stack_frame_top] = pc
            stack_frame_code[stack_frame_top] = code

            pc = 1
            code = frame_cache[inst.callee]
        elseif inst.kind == "ret" then
            if stack_frame_top == 0 then
                return true
            end

            pc = stack_frame[stack_frame_top] + 1
            code = stack_frame_code[stack_frame_top]
            stack_frame[stack_frame_top] = nil
            stack_frame_code[stack_frame_top] = nil
            stack_frame_top -= 1
        elseif inst.kind == "try" then
            stack_try_top += 1
            stack_try_success[stack_try_top] = inst.success
            stack_try_fail[stack_try_top] = inst.fail
            stack_try_frame_top[stack_try_top] = stack_frame_top
            stack_try_offset[stack_try_top], stack_try_value_top[stack_try_top] = context.store(ctx)

            pc += 1
        elseif inst.kind == "success" then
            if stack_try_top == 0 then
                error("mrow vm: success without try")
            end

            pc = stack_try_success[stack_try_top]

            stack_try_success[stack_try_top] = nil
            stack_try_fail[stack_try_top] = nil
            stack_try_frame_top[stack_try_top] = nil
            stack_try_offset[stack_try_top] = nil
            stack_try_value_top[stack_try_top] = nil
            stack_try_top -= 1
        elseif inst.kind == "fail" then
            failed = true
        end

        if failed then
            if stack_try_top == 0 then
                return false
            end

            if stack_try_frame_top[stack_try_top] ~= stack_frame_top then
                return false
            end

            pc = stack_try_fail[stack_try_top]
            context.load(ctx, stack_try_offset[stack_try_top], stack_try_value_top[stack_try_top])

            stack_try_success[stack_try_top] = nil
            stack_try_fail[stack_try_top] = nil
            stack_try_frame_top[stack_try_top] = nil
            stack_try_offset[stack_try_top] = nil
            stack_try_value_top[stack_try_top] = nil
            stack_try_top -= 1
        end
    end

    return true
end

return vm
