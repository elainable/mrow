const mrow = require("../src")
const chalk = require("./vendor/chalk-luau/src/lib")

local frame: mrow.MrowVMFrame

frame = mrow.lazy(function()
    return mrow.choice(mrow.between(mrow.string("("), frame, mrow.string(")")), mrow.int)
end)

mrow.create(frame)("(1)")

const defined_funcs: { [number]: string } = {}
const defined_order: { number } = {}
const labels: { [mrow.MrowVMFrame]: number } = {}
local label_next = 0

const function format_inst(inst: mrow.MrowVMInst): string
    const result: { any } = { inst.kind }

    for k, v in inst :: { [string]: any } do
        if k == "kind" then
            continue
        end

        if k == "callback" then
            const source, line, name = debug.info(v, "sln")

            table.insert(result, chalk.green(`{source}:{line} {name}`))
        elseif k == "callee" then
            const label: number = labels[v]

            if label then
                table.insert(result, label)

                continue
            end

            const label = label_next
            label_next += 1
            labels[v] = label

            table.insert(result, label)

            defined_funcs[label] = ""
            table.insert(defined_order, label)

            const func_code = {}

            table.insert(func_code, chalk.yellow("[" .. label .. "]"))

            local frame = v :: mrow.MrowVMFrame

            for i=1, #frame do
                const inst = frame[i]

                table.insert(func_code, "\n " .. i .. "\t" .. format_inst(inst))
            end

            defined_funcs[label] = table.concat(func_code, "")
        else
            table.insert(result, k .. "=" .. tostring(v))
        end
    end

    return table.concat(result, "\t")
end

print(chalk.yellow("[root]"))

for i=1, #frame do
    const inst = frame[i]

    print(" " .. i .. "\t" .. format_inst(inst))
end

for _, ptr in defined_order do
    print("\n" .. defined_funcs[ptr])
end
