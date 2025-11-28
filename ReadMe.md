# 响应式Lua

**目标**：借鉴主流 Web 前端的响应式架构，在 Lua 中实现信号（`signal`）、副作用（`useEffect`）等能力，让状态更新自动驱动 UI 或业务逻辑。

下面的示例展示了一个含有嵌套表结构的用户数据信号，并通过多个 `useEffect` 订阅不同字段。任意字段发生变化时，与之相关的副作用都会被重新执行。

```lua
local userData = signal({
    name = "A",
    age = 18,
    grades = {
        math = { 18, 19, 40 },
        english = { 22, 21, 24, 25 },
    },
})

useEffect(function()
    print(userData.name)
end)

useEffect(function()
    print(userData.grades.math[1])
end)

useEffect(function()
    print(#userData.grades.math)
end)
```

通过这种写法，当 `userData` 内任意相关字段更新时，不需要手动调用回调，数据变化会自动触发对应的 `useEffect`，从而实现响应式体验。

## 设计思路

如何实现这样的“魔法”呢？

我们的目标可以概括为一句话：某个数据一旦被修改，就自动调用所有依赖它的副作用函数。

无论使用怎样的语法糖，本质上都需要为“读/写”插入钩子，因此最直接的方式就是通过代理来接管 `table.field` 的读写，在代理逻辑里注入我们需要的处理。

进入代理的 `set` 流程后，我们就拥有了“某个字段被写入”这一事件。接下来需要做的是找出所有依赖该字段的函数并执行，因此必须维护一张“依赖表”。

依赖表通常采用 “目标对象 -> key -> effect 集合” 的结构，例如：

- `deps[target][key] = { effect1, effect2, ... }`
- `target` 是原始数据表，`key` 是被访问的字段名
- `effect` 是包装过的回调（包含去重、调度等控制逻辑）

具体流程通常是这样展开的：

1. `effect(fn)` 被调用时，先把当前 effect 标记为 `activeEffect`，随后执行 `fn`，这一步会触发一系列 getter。
2. 每次 getter 命中代理字段时，调用 `track(target, key)`：以 `target` 和 `key` 为索引，把 `activeEffect` 塞进依赖表。这样我们就知道“这个字段依赖了哪些副作用”。
3. 当 setter 写入字段时，调用 `trigger(target, key)`：根据依赖表拿到所有 effect，逐个放入调度队列，再由调度器控制执行顺序（同步/异步/批量）。

为了防止依赖集合无限膨胀，需要在 effect 内维护 `deps` 引用，effect 重新运行或被停止时，遍历 `deps` 做一次清理，从旧的依赖集合中移除自己。对于高频写入的场景，可以结合一个简单的 scheduler：例如只在微任务中真正执行 effect，或对同一个 effect 在同一轮事件循环内进行去重，避免频繁抖动。

下面逐步拆解具体做法。






技术路线仿照 Vue3 使用 proxy store 的机制：即通过 signal 对原始数据进行代理，在 getter 里收集依赖，在 setter 里触发依赖执行。这样可以自动维护数据与副作用之间的映射关系，无需手动订阅和解绑。

### 1. 借助元方法 实现getter和setter的访问

proxy对象保持是个空表，这样每次对 `proxy.field`的访问都会走到`proxy.__index`, 每次写入都会使用`proxy.__newindex`。使用`metatable`带来的读写性能损失相比代理和收集依赖的逻辑相比可以忽略，而带来的好处是不必使用`proxy.field.get()`和`proxy.field.set()`这样啰嗦的写法。