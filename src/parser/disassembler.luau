const vm = require("./vm")

const function format_inst(inst: vm.MrowVMInst): string
    const result: { any } = { inst.kind }

    for k, v in inst :: {} do
        if k == "kind" then
            continue
        end

        if k == "callback" then
            table.insert(result, tostring(v))
        elseif k == "callee" then
            const ptr = tostring(v):sub(8)

            table.insert(result, ptr)

            table.insert(result, "\n")

            table.insert(result, "\n" .. "[" .. ptr .. "]")

            local frame = v :: vm.MrowVMFrame

            for i=1, #frame do
                const inst = frame[i]

                table.insert(result, "\n\t" .. format_inst(inst))
            end

            table.insert(result, "\n")
        else
            table.insert(result, v)
        end
    end

    return table.concat(result, "\t")
end

for i=1, #frame do
    const inst = frame[i]

    print(format_inst(inst))
end
