const satisfy = require("./satisfy")
const vm = require("../parser/vm")

return function(chars: string): vm.MrowVMFrame
    const forbidden: { [string]: true } = {}

    for _, code in utf8.codes(chars) do
        forbidden[utf8.char(code)] = true
    end

    return satisfy(`none of '{chars}'`, function(char: string): boolean
        return forbidden[char] == nil
    end)
end
