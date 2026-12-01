const vm = require("./vm")

export type MrowDisassemblerStyle = {
    label: ((text: string) -> string)?,
    callback: ((text: string) -> string)?,
}

const function plain(text: string): string
    return text
end

return function(root: vm.MrowVMFrame, style: MrowDisassemblerStyle?): string
    const style_label = style and style.label or plain
    const style_callback = style and style.callback or plain

    const defined_funcs: { [number]: string } = {}
    const defined_order: { number } = {}
    const labels: { [vm.MrowVMFrame]: number } = {}
    local label_next = 0

    local format_inst: (inst: vm.MrowVMInst) -> string

    const function define(frame: vm.MrowVMFrame): number
        const label = label_next
        label_next += 1
        labels[frame] = label

        defined_funcs[label] = ""
        table.insert(defined_order, label)

        const func_code = {}

        if label == 0 then
            table.insert(func_code, style_label("[0 (root)]"))
        else
            table.insert(func_code, style_label("[" .. label .. "]"))
        end

        for i = 1, #frame do
            const inst = frame[i]

            table.insert(func_code, "\n " .. i .. "\t" .. format_inst(inst))
        end

        defined_funcs[label] = table.concat(func_code, "")

        return label
    end

    function format_inst(inst: vm.MrowVMInst): string
        const result: { any } = { inst.kind }

        for k, v in inst :: { [string]: any } do
            if k == "kind" then
                continue
            end

            if k == "callback" then
                const source, line, name = debug.info(v :: () -> (), "sln")

                table.insert(result, style_callback(`{source}:{line} {name}`))
            elseif k == "callee" then
                table.insert(result, labels[v] or define(v))
            else
                table.insert(result, k .. "=" .. tostring(v))
            end
        end

        return table.concat(result, "\t")
    end

    define(root)

    const result: { string } = {}

    for _, label in defined_order do
        table.insert(result, defined_funcs[label])
    end

    return table.concat(result, "\n\n")
end
