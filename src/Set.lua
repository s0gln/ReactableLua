---集合
---可以使用 for value in set:values() do end 遍历
---也可以使用原生的 for k,v in pairs(set) do end 遍历 此时 k,v 都是 value
---@class Set
---@field _data table<any, boolean>
---@field _size number
local Set = {}
Set.__index = Set
Set.__len = function(self)
    return self._size
end

Set.__pairs = function(self)
    local data = self._data
    local function iter(_, lastKey)
        local nextKey = next(data, lastKey)
        if nextKey ~= nil then
            return nextKey, nextKey
        end
    end
    return iter, nil, nil
end
--- 创建一个空集合
function Set.new()
    local newSet = setmetatable({}, Set)
    newSet._data = {}
    newSet._size = 0
    return newSet
end

---添加元素
---@param value any
function Set:add(value)
    if value == nil then
        return
    end
    if not self._data[value] then
        self._data[value] = true
        self._size = self._size + 1
    end
end

---删除元素
---不管元素存不存在
---@param value any
function Set:remove(value)
    if value == nil then
        return
    end
    if self._data[value] then
        self._data[value] = nil
        self._size = self._size - 1
    end
end

---判断元素是否存在
---@param value any
---@return boolean
function Set:isContain(value)
    if value == nil then
        return false
    end
    return self._data[value] ~= nil
end

---遍历元素
---@return fun():any iterator
function Set:values()
    local data, k = self._data, nil
    return function()
        k = next(data, k)
        return k
    end
end

---清空集合
function Set:clear()
    self._data = {}
    self._size = 0
end

return Set