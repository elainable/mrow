const mrow = require("../src")
const chalk = require("./vendor/chalk-luau/src/lib")

local frame: mrow.MrowVMFrame

frame = mrow.lazy(function()
    return mrow.choice(mrow.between(mrow.string("("), frame, mrow.string(")")), mrow.int)
end)

mrow.create(frame)("(1)")

print(mrow.disassembler(frame, {
    label = function(text: string): string
        return chalk.yellow(text)
    end,
    callback = function(text: string): string
        return chalk.green(text)
    end,
}))
