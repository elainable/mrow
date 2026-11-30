# mrow

A parser combinator library for Luau

```luau
const mrow = require(path to require)

const number = mrow.token(mrow.integer)
const list = mrow.between(
    mrow.token(mrow.string("[")),
    number,
    mrow.token(mrow.string("]"))
)

const parse = mrow.create(mrow.between(mrow.spaces, list, mrow.eof))

print(parse(" [1] ").value) --> 1
print(parse("[1").errors[1]) --> "expected ']', but got end of input"
```

## Install

pesde
```sh
pesde add yaeju1205/mrow
```

`mrow.create(frame)` returns a function that turns a source string into
`{ success = true, value = ... }` or `{ success = false, errors = { "...", ... } }`.
A failed parser may leave the position anywhere; the combinators that carry on after a
failure (`choice`, `optional`, `many`, `some`, `separated`) rewind it themselves. End
the grammar with `mrow.eof` when the whole input has to match.

## Custom frames

A frame is a `(ParserContext) -> ()` function. To succeed, it sets
`context.return_value` and advances `context.offset`. To fail, it calls
`mrow.parser.push_error(context, message)`, and does not need to rewind. A frame has
failed while `context.return_errors` is not empty, so a frame that carries on after a
failure has to `table.clear(context.return_errors)` and put `context.offset` back itself.

```luau
local function hex_digit(context: mrow.ParserContext)
    const char = mrow.parser.peek(context)

    if char and string.find(char, "^%x$") then
        mrow.parser.next(context)
        context.return_value = char
    else
        mrow.parser.push_error(context, "expected hex digit")
    end
end
```
