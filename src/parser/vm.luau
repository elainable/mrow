const context = require("./context")

export type MrowVMInstCtx = { kind: "ctx", callback: (context.MrowContext) -> boolean }
export type MrowVMInstCall = { kind: "call", callee: MrowVMFrame }
export type MrowVMInstRet = { kind: "ret" }
export type MrowVMInstTry = { kind: "try", success: MrowVMPC, fail: MrowVMPC }
export type MrowVMInstSuccess = { kind: "success" }
export type MrowVMInstFail = { kind: "fail" }
export type MrowVMInst = MrowVMInstCall | MrowVMInstRet | MrowVMInstTry | MrowVMInstSuccess | MrowVMInstFail | MrowVMInstCtx
export type MrowVMCode = { [number]: MrowVMInst }
export type MrowVMFrame = MrowVMCode
export type MrowVMPC = number

export type MrowVM = {
    code: MrowVMCode,
    context: context.MrowContext,

    pc: MrowVMPC,

    stack_frame: { [number]: MrowVMPC },
    stack_frame_code: { [number]: MrowVMCode },
    stack_frame_top: number,

    stack_try: { [number]: MrowVMInstTry },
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

        stack_frame = {},
        stack_frame_code = {},
        stack_frame_top = 0,

        stack_try = {},
        stack_try_frame_top = {},
        stack_try_offset = {},
        stack_try_value_top = {},
        stack_try_top = 0,
    }
end

function vm.exec(self: MrowVM): boolean
    const ctx = self.context

    const stack_frame = self.stack_frame
    const stack_frame_code = self.stack_frame_code
    local stack_frame_top = self.stack_frame_top

    const stack_try = self.stack_try
    const stack_try_frame_top = self.stack_try_frame_top
    const stack_try_offset = self.stack_try_offset
    const stack_try_value_top = self.stack_try_value_top
    local stack_try_top = self.stack_try_top

    local code = self.code
    local pc = self.pc

    while true do
        const inst = code[pc]

        if not inst then
            if stack_frame_top == 0 then
                return true
            end

            pc = stack_frame[stack_frame_top]
            code = stack_frame_code[stack_frame_top]
            stack_frame_top -= 1

            print("mrow vm: expect assembly ret instruction, but just NULL")

            continue
        elseif inst.kind == "ctx" then
            if inst.callback(ctx) then
                pc += 1

                continue
            end
        elseif inst.kind == "try" then
            stack_try_top += 1
            stack_try[stack_try_top] = inst
            stack_try_frame_top[stack_try_top] = stack_frame_top
            stack_try_offset[stack_try_top] = ctx.curr_byte_offset
            stack_try_value_top[stack_try_top] = ctx.stack_value_top

            pc += 1

            continue
        elseif inst.kind == "success" then
            if stack_try_top == 0 then
                print("mrow vm: success without try")
                return false
            end

            pc = stack_try[stack_try_top].success
            stack_try_top -= 1

            continue
        elseif inst.kind == "call" then
            stack_frame_top += 1
            stack_frame[stack_frame_top] = pc + 1
            stack_frame_code[stack_frame_top] = code

            code = inst.callee
            pc = 1

            continue
        elseif inst.kind == "ret" then
            if stack_frame_top == 0 then
                return true
            end

            pc = stack_frame[stack_frame_top]
            code = stack_frame_code[stack_frame_top]
            stack_frame_top -= 1

            continue
        end

        if stack_try_top == 0 then
            return false
        end

        const try_frame_top = stack_try_frame_top[stack_try_top]

        if try_frame_top ~= stack_frame_top then
            code = stack_frame_code[try_frame_top + 1]
            stack_frame_top = try_frame_top
        end

        pc = stack_try[stack_try_top].fail
        ctx.curr_byte_offset = stack_try_offset[stack_try_top]

        const try_value_top = stack_try_value_top[stack_try_top]

        if ctx.stack_value_top ~= try_value_top then
            const stack_value = ctx.stack_value

            for index = ctx.stack_value_top, try_value_top + 1, -1 do
                stack_value[index] = nil
            end

            ctx.stack_value_top = try_value_top
        end

        stack_try_top -= 1
    end
end

return vm
