const mrow = require("../src")

const parser = mrow.create<<string>>(mrow.string("Hello"))
const result = parser("Hellaa")

if not result.success then
    print(result.success, result.error)
end
