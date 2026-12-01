const satisfy = require("./satisfy")
const vm = require("../parser/vm")

return function(chars: string): vm.MrowVMFrame
    const allowed: { [string]: true } = {}

    for _, code in utf8.codes(chars) do
        allowed[utf8.char(code)] = true
    end

    return satisfy(`one of '{chars}'`, function(char: string): boolean
        return allowed[char] ~= nil
    end)
end
