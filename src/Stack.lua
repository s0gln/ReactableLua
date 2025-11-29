---@class Stack
---@field _data any[]
local Stack = {}
Stack.__index = Stack
Stack.__len = function(self)
    return #self._data
end

function Stack.new()
    local newStack = setmetatable({}, Stack)
    newStack._data = {}
    return newStack
end

--- 压入栈顶
---@param value any
function Stack:push(value)
    table.insert(self._data, value)
end

--- 获取栈顶元素
---@return any?
function Stack:top()
    return self._data[#self._data]
end

--- 弹出栈顶元素
--- @return boolean
function Stack:pop()
    if self:isEmpty() then
        return false
    end
    table.remove(self._data)
    return true
end

--- 判断栈是否为空
---@return boolean
function Stack:isEmpty()
    return #self._data == 0
end

function Stack:clear()
    self._data = {}
end

return Stack