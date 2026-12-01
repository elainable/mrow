const assembler = require("../parser/assembler")
const context = require("../parser/context")
const vm = require("../parser/vm")

type Seed = { offset: number?, value: any }
type Seeds = { [number]: Seed }

return function(make_frame: () -> vm.MrowVMFrame): vm.MrowVMFrame
    const target: vm.MrowVMInstCall = { kind = "call", callee = {} }
    const seeds_of: { [context.MrowContext]: Seeds } = setmetatable({}, { __mode = "k" }) :: any
    local resolved = false

    local function running(ctx: context.MrowContext): boolean
        if not resolved then
            target.callee = make_frame()
            resolved = true
        end

        local seeds = seeds_of[ctx]

        if not seeds then
            seeds = {}
            seeds_of[ctx] = seeds
        end

        return seeds[ctx.curr_byte_offset] ~= nil
    end

    local function recall(ctx: context.MrowContext): boolean
        const seed = seeds_of[ctx][ctx.curr_byte_offset]
        const offset = seed.offset

        if not offset then
            return false
        end

        ctx.curr_byte_offset = offset
        context.push(ctx, seed.value)

        return true
    end

    local function begin(ctx: context.MrowContext): boolean
        const offset = ctx.curr_byte_offset

        seeds_of[ctx][offset] = { offset = nil, value = nil }
        context.push(ctx, offset)

        return true
    end

    local function grow(ctx: context.MrowContext): boolean
        const value = context.pop(ctx)
        const start = context.top(ctx) :: number
        const seed = seeds_of[ctx][start]
        const offset = ctx.curr_byte_offset

        if seed.offset and offset <= seed.offset then
            return false
        end

        seed.offset = offset
        seed.value = value
        ctx.curr_byte_offset = start

        return true
    end

    local function finish(ctx: context.MrowContext): boolean
        const start = context.pop(ctx) :: number
        const seeds = seeds_of[ctx]
        const seed = seeds[start]
        const offset = seed.offset

        seeds[start] = nil

        if not offset then
            return false
        end

        ctx.curr_byte_offset = offset
        context.push(ctx, seed.value)

        return true
    end

    return assembler.frame(function(self: assembler.MrowAssembly)
        const inner = assembler.try(self)

        assembler.ctx(self, running)
        assembler.success(self)

        inner.success = assembler.pc(self)

        assembler.ctx(self, recall)
        assembler.ret(self)

        inner.fail = assembler.pc(self)

        assembler.ctx(self, begin)

        const try = assembler.try(self)

        try.success = assembler.pc(self) - 1

        assembler.emit(self, target)
        assembler.ctx(self, grow)
        assembler.success(self)

        try.fail = assembler.pc(self)

        assembler.ctx(self, finish)
        assembler.ret(self)
    end)
end
