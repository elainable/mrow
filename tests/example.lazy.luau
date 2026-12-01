const mrow = require("../src")

local nested: mrow.MrowVMFrame

nested = mrow.lazy(function()
    return mrow.choice(mrow.between(mrow.string("("), nested, mrow.string(")")), mrow.int)
end)

const parser = mrow.create<<number>>(nested)


const start_clock = os.clock()
const result = parser(("("):rep(1000000) .. "0" .. (")"):rep(1000000))
const diff_clock = os.clock() - start_clock

if result.success then
    print(result.success, result.value)
end

print(diff_clock)
