local Stack = require("src.Stack")
local luaunit = require("lib.luaunit")

TestStack = {}

local assertEquals = luaunit.assertEquals
local assertTrue = luaunit.assertTrue
local assertFalse = luaunit.assertFalse
local assertIsNil = luaunit.assertIsNil
local assertNotNil = luaunit.assertNotNil

--- 初始化栈实例
function TestStack:setUp()
    self.stack = Stack:new()
end

--- 释放栈实例
function TestStack:tearDown()
    self.stack = nil
end

--- 新建栈默认为空
function TestStack:test_new_stack_initial_state()
    assertTrue(self.stack:isEmpty())
    assertEquals(#self.stack, 0)
    assertIsNil(self.stack:top())
end

--- push 会更新栈顶与长度
function TestStack:test_push_updates_top_and_length()
    self.stack:push(1)
    self.stack:push("foo")
    local marker = { 3 }
    self.stack:push(marker)

    assertEquals(#self.stack, 3)
    assertEquals(self.stack:top(), marker)

    -- push 再次验证栈顶更新
    self.stack:push(99)
    assertEquals(#self.stack, 4)
    assertEquals(self.stack:top(), 99)
end

--- 栈允许重复值
function TestStack:test_push_allows_duplicate_values()
    self.stack:push(5)
    self.stack:push(5)
    assertEquals(#self.stack, 2)
    assertEquals(self.stack:top(), 5)
end

--- 空栈 pop 返回 false
function TestStack:test_pop_on_empty_returns_false()
    assertTrue(self.stack:isEmpty())
    assertFalse(self.stack:pop())
    assertEquals(#self.stack, 0)
end

--- 非空栈 pop 成功并更新状态
function TestStack:test_pop_on_non_empty_updates_state()
    self.stack:push(1)
    self.stack:push(2)
    self.stack:push(3)

    assertTrue(self.stack:pop())
    assertEquals(#self.stack, 2)
    assertEquals(self.stack:top(), 2)
end

--- top 调用不会改变栈
function TestStack:test_top_does_not_modify_stack()
    self.stack:push(10)
    self.stack:push(11)

    local top1 = self.stack:top()
    local top2 = self.stack:top()

    assertEquals(top1, top2)
    assertEquals(#self.stack, 2)
end

--- isEmpty 实时反映状态
function TestStack:test_isEmpty_reflects_current_state()
    assertTrue(self.stack:isEmpty())
    self.stack:push(1)
    assertFalse(self.stack:isEmpty())
    self.stack:pop()
    assertTrue(self.stack:isEmpty())
end

--- clear 会重置内部存储
function TestStack:test_clear_resets_internal_storage()
    self.stack:push(1)
    self.stack:push(2)
    local oldData = self.stack._data

    self.stack:clear()

    assertTrue(self.stack:isEmpty())
    assertEquals(#self.stack, 0)
    assertIsNil(self.stack:top())
    assertNotNil(oldData)
    assertFalse(oldData == self.stack._data)
    assertEquals(#oldData, 2) -- 原数据未被就地清空
end

--- 混合操作保持栈一致性
function TestStack:test_mixed_operations_keep_consistency()
    self.stack:push("A")
    self.stack:push("B")
    self.stack:push("C")
    assertEquals(#self.stack, 3)

    self.stack:pop() -- 移除 C
    self.stack:push("D")
    assertEquals(self.stack:top(), "D")

    self.stack:pop()
    self.stack:pop()
    assertEquals(self.stack:top(), "A")
    assertEquals(#self.stack, 1)
end

if not ... then
    os.exit(luaunit.LuaUnit.run())
end

return TestStack