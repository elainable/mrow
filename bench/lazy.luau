const mrow = require("../src")

local nested: mrow.MrowVMFrame

nested = mrow.lazy(function()
    return mrow.choice(mrow.between(mrow.string("("), nested, mrow.string(")")), mrow.int)
end)

const parser = mrow.create<<{ number }>>(mrow.between(mrow.spaces, mrow.many(nested), mrow.eof))
const source = ("((((((((7))))))))"):rep(100000)

const start_clock = os.clock()
const result = parser(source)
const diff_clock = os.clock() - start_clock

assert(result.success, "lazy bench failed")

print(`lazy: {#source} bytes, {diff_clock * 1000} ms`)
