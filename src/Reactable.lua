local Stack = require("src.Stack")
local Set = require("src.Set")

---@type Stack<fun()>
local activeEffect = Stack.new()
---<fn, <depTable, Set<depKey>>>
---@type table<fun(), table<Reactable, Set>>
local effectDepTablesMap = {}

---@class Reactable
---@field _cleanEffect fun(self: Reactable, Key, fn: fun())

---@generic T
---@param data T 调用后 data 的所有权转移到了返回的reactable对象上，请不要直接修改 data
---@return T:Reactable
local function reactable(data)
    local proxy = {}

    local raw_data = data
    ---@type table<any, Set<fun()>>
    local effectSetMap = {}
    
    local get = function(self, key)
        if not raw_data[key] then
            return nil
        end
        if activeEffect:top() then
            --- 建立正向索引，用来触发依赖
            if not effectSetMap[key] then
                effectSetMap[key] = Set.new()
            end
            effectSetMap[key]:add(activeEffect:top())
            --- 建立反向索引，用来清理
            if not effectDepTablesMap[activeEffect:top()] then
                effectDepTablesMap[activeEffect:top()] = {}
            end
            if not effectDepTablesMap[activeEffect:top()][self] then
                effectDepTablesMap[activeEffect:top()][self] = Set.new()
            end
            effectDepTablesMap[activeEffect:top()][self]:add(key)
        end
        return raw_data[key]
    end

    local set = function(self, key, value)
        if not raw_data[key] then
            ---新增字段 不会存在依赖情况，直接修改并返回
            raw_data[key] = value
            return
        end
        raw_data[key] = value
        for effectFn in effectSetMap[key]:values() do
            effectFn()
        end
    end

    proxy._cleanEffect = function (self, key, fn)
        effectSetMap[key]:remove(fn)
    end

    return setmetatable(proxy, {
        __index = get,
        __newindex = set
    })
end



---@nodiscard
---@param fn fun()
---@return fun() unUse
local function useEffect(fn)
    if fn == nil then 
        error("fn is nil")
    end
    effectDepTablesMap[fn] = {}
    activeEffect:push(fn)
    fn()
    activeEffect:pop()
    local unUse = function()
        local depTables = effectDepTablesMap[fn]
        for depTable, depKeys in pairs(depTables) do
            for depKey in depKeys:values() do
                depTable:_cleanEffect(depKey, fn)
            end
        end
        effectDepTablesMap[fn] = nil
    end

    return unUse
end



local data = reactable({a=1,b=2,c=3})
local unUseA = useEffect(function()
    print("a:", data.a)
end)
local unUseB = useEffect(function()
    print("b:", data.b)
end)
data.a = 2
data.b = data.a

unUseA()
data.a = 3
data.b = 2


data.d = 4

local unUseD = useEffect(function()
    print("d:", data.d)
end)
data.d = 2