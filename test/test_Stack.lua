local Stack = require("src.Stack")
local luaunit = require("lib.luaunit")
TestStack = {}
local assertEquals = luaunit.assertEquals
local assertIsTrue =  luaunit.assertIsTrue
local assertIsFalse =  luaunit.assertIsFalse
local assertIsNil =  luaunit.assertIsNil

function TestStack:setUp()
    self.stack = Stack:new()
end
function TestStack:tearDown()
    self.stack = nil
end

--- 测试压入栈顶
function TestStack:test_push()
    self.stack:push(1)
    self.stack:push(2)
    self.stack:push(3)
    assertEquals(self.stack:top(), 3)
    assertEquals(#self.stack, 3)
end

--- 测试弹出栈顶元素
function TestStack:test_pop()
    -- 测试空栈弹出
    assertIsTrue(self.stack:isEmpty())
    assertIsFalse(self.stack:pop())
    -- 测试非空栈弹出
    self.stack:push(1)
    self.stack:push(2)
    self.stack:push(3)
    assertIsTrue(self.stack:pop())
    assertEquals(#self.stack, 2)
    assertEquals(2, self.stack:top())
end

function TestStack:test_top()
    -- 测试空栈获取栈顶元素
    assertIsNil(self.stack:top())
    -- 测试非空栈获取栈顶元素
    self.stack:push(1)
    assertEquals(1, self.stack:top())
    self.stack:push(2)
    assertEquals(2, self.stack:top())
end

function TestStack:test_clear()
    -- 测试空栈清空
    self.stack:clear()
    assertIsTrue(self.stack:isEmpty())
    assertIsNil(self.stack:top())
    assertEquals(#self.stack, 0)
    -- 测试非空栈清空
    self.stack:push(1)
    self.stack:push(2)
    self.stack:push(3)
    self.stack:clear()
    assertIsTrue(self.stack:isEmpty())
    assertIsNil(self.stack:top())
    assertEquals(#self.stack, 0)
end

os.exit(luaunit.LuaUnit.run())