const mrow = require("../src")

const parser = mrow.create(mrow.many(mrow.string("H")))
const result = parser("HHHH")

if result.success then
    print(result.success, table.concat(result.value))
end
