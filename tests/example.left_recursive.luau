const mrow = require("../src")

local difference: mrow.MrowVMFrame

difference = mrow.left_recursive(function()
    return mrow.choice(
        mrow.map(mrow.sequence(difference, mrow.string("-"), mrow.int), function(values: { any }): number
            return values[1] - values[3]
        end),
        mrow.int
    )
end)

const parser = mrow.create<<number>>(mrow.between(mrow.spaces, difference, mrow.eof))

const start_clock = os.clock()
const result = parser(("10-"):rep(1000000) .. "10")
const diff_clock = os.clock() - start_clock

if result.success then
    print(result.success, result.value)
else
    print(result.success, result.error)
end

print(diff_clock)
