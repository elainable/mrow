const common = {}

function common.utf8_codepoint_size(codepoint: number): number
    if codepoint < 0x80 then
        return 1
    elseif codepoint < 0x800 then
        return 2
    elseif codepoint < 0x10000 then
        return 3
    else
        return 4
    end
end

return common
