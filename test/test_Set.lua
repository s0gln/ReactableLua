local Set = require("src.Set")
local luaunit = require("lib.luaunit")

TestSet = {}

local assertEquals = luaunit.assertEquals
local assertTrue = luaunit.assertTrue
local assertFalse = luaunit.assertFalse

--- 初始化集合实例
function TestSet:setUp()
    self.set = Set.new()
end

--- 释放集合实例
function TestSet:tearDown()
    self.set = nil
end

--- 验证添加 nil 时不会修改集合
function TestSet:test_add_nil_element()
    self.set:add(nil)
    assertEquals(#self.set, 0)
end

--- 添加新元素后应可查询且 size +1
function TestSet:test_add_new_element()
    self.set:add("foo")
    assertTrue(self.set:isContain("foo"))
    assertEquals(#self.set, 1)
end

--- 重复添加不会重复计入 size
function TestSet:test_add_existing_element()
    self.set:add("foo")
    self.set:add("foo")
    assertEquals(#self.set, 1)
end

--- # 运算符应反映实时数量
function TestSet:test_length_operator()
    self.set:add(1)
    self.set:add(2)
    self.set:remove(1)
    assertEquals(#self.set, 1)
    assertTrue(self.set:isContain(2))
end

--- values 迭代器可遍历全部元素
function TestSet:test_iterate_with_values()
    self.set:add("a")
    self.set:add("b")
    local visited = {}
    local count = 0
    for value in self.set:values() do
        visited[value] = true
        count = count + 1
    end
    assertEquals(count, 2)
    assertTrue(visited["a"])
    assertTrue(visited["b"])
end

--- pairs 应返回 value/value 组合
function TestSet:test_iterate_with_pairs()
    self.set:add("a")
    self.set:add("b")
    local visited = {}
    local count = 0
    for _, value in pairs(self.set) do
        visited[value] = true
        count = count + 1
    end
    assertEquals(count, 2)
    assertTrue(visited["a"])
    assertTrue(visited["b"])
end

--- 空集合遍历不会进入循环
function TestSet:test_iterate_empty_set()
    local countValues = 0
    for _ in self.set:values() do
        countValues = countValues + 1
    end
    assertEquals(countValues, 0)

    local countPairs = 0
    for _ in pairs(self.set) do
        countPairs = countPairs + 1
    end
    assertEquals(countPairs, 0)
end

--- 删除已存在元素后不可查询
function TestSet:test_remove_existing_element()
    self.set:add("foo")
    self.set:remove("foo")
    assertFalse(self.set:isContain("foo"))
    assertEquals(#self.set, 0)
end

--- 删除不存在元素不会破坏集合
function TestSet:test_remove_missing_element()
    self.set:add("bar")
    self.set:remove("baz")
    assertEquals(#self.set, 1)
    assertTrue(self.set:isContain("bar"))
end

--- clear 会移除所有元素
function TestSet:test_clear()
    self.set:add(1)
    self.set:add(2)
    self.set:clear()
    assertEquals(#self.set, 0)
    assertFalse(self.set:isContain(1))
    assertFalse(self.set:isContain(2))
end

if not ... then
    os.exit(luaunit.LuaUnit.run())
end

return TestSet

