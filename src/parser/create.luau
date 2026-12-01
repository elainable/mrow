const context = require("./context")
const vm = require("./vm")

export type MrowFailed = {
    success: false,
    error: string,
}

export type MrowSuccess<T> = {
    success: true,
    value: T,
}

export type MrowParser<T> = (string) -> MrowSuccess<T> | MrowFailed

local function format_error(ctx: context.MrowContext): string
    const source = ctx.source
    const top = ctx.error_expected_top
    const expected = {}
    const seen = {}

    for index = 1, top do
        const label = ctx.error_expected[index]

        if not seen[label] then
            seen[label] = true
            table.insert(expected, label)
        end
    end

    const start_offset = math.max(ctx.error_offset, 1)
    const length = if top > 0 then ctx.error_expected_length[top] else 1
    local offset = start_offset

    while offset < start_offset + length do
        const lead_byte = string.byte(source, offset)

        if not lead_byte then
            break
        elseif lead_byte < 0x80 then
            offset += 1
        elseif lead_byte < 0xE0 then
            offset += 2
        elseif lead_byte < 0xF0 then
            offset += 3
        else
            offset += 4
        end
    end

    const got = if offset > start_offset then `'{string.sub(source, start_offset, offset - 1)}'` else "end of input"

    if #expected == 0 then
        return `unexpected {got}`
    end

    return `expected {table.concat(expected, " or ")}, but got {got}`
end

return function<T>(frame: vm.MrowVMFrame): MrowParser<T>
    return function(source: string): MrowSuccess<T> | MrowFailed
        const ctx = context.create(source)

        if not ctx then
            return {
                success = false,
                error = "expected valid utf-8 source",
            }
        end

        if not vm.exec(vm.create(frame, ctx)) then
            return {
                success = false,
                error = format_error(ctx),
            }
        end

        return {
            success = true,
            value = ctx.stack_value[1],
        }
    end
end
