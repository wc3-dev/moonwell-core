using MirrorImaged.Lua;
using Mw.Code;
using Xunit;

namespace Mw.Tests;

/// <summary>Luau read by the tool and run in the Lua that the game has.</summary>
public sealed class LuauTests
{
    private const string Around = """
        said = {}
        function print(...)
          local t = table.pack(...)
          for i = 1, t.n do t[i] = tostring(t[i]) end
          said[#said + 1] = table.concat(t, " ")
        end
        turns = 0
        function LOOP() turns = turns + 1 end
        function S_(value) return tostring(value) end
        function ITER(t, s, k) if type(t) == "table" then return next, t, nil end return t, s, k end
        """;

    private static string Play(string luau, bool script = false)
    {
        using var lua = new LuaState();
        lua.Run(Around, "around");
        lua.Run(Luau.Read("test.luau", luau, script).Lua, "test.luau");
        return (string)lua.Run("return table.concat(said, '|')", "said")[0]!;
    }

    [Theory]
    // types go
    [InlineData("local x: number, y: string? = 1, nil print(x, y)", "1 nil")]
    [InlineData("local function f<T>(a: T, ...: number): (T, number) return a, select('#', ...) end print(f('a', 1, 2))", "a 2")]
    [InlineData("type A<T> = { x: number, [string]: never } & (B | { T })\nexport type B = 'a' | 'b'\nprint(1)", "1")]
    [InlineData("type F = <T>(name: string, more: ...T) -> (number, string)\ntype G = typeof(print(1))\nprint(2)", "2")]
    [InlineData("local a = (5 :: any) :: number print(a + 1 :: number)", "6")]
    [InlineData("local f: (number) -> () = function(n: number): () print(n) end f(3)", "3")]
    [InlineData("local type = 5 print(type)", "5")]
    [InlineData("local function id<T>(x: T): T return x end print(id<<number>>(5))", "5")]
    [InlineData("type function pass(t) return types.optional(t) end type A = pass<number> local a: A = 5 print(a)", "5")]
    [InlineData("function g(a: { read x: number }?): number return 1 end print(g())", "1")]
    // forms that Lua lacks
    [InlineData("const x = 5 print(x)", "5")]
    [InlineData("const function twice(n) return n * 2 end print(twice(2))", "4")]
    [InlineData("local x = 1 x += 2 x *= 3 x -= 1 x /= 2 x //= 3 x ^= 2 x %= 5 print(x)", "1.0")]
    [InlineData("local s = 'a' s ..= 'b' .. 'c' print(s)", "abc")]
    [InlineData("local t = { a = { b = 1 } } t.a.b += 1 t['a'].b += 1 print(t.a.b)", "3")]
    [InlineData("local n, t = 0, { 5, 5 } local function i() n += 1 return n end t[i()] += 1 print(n, t[1], t[2])", "1 6 5")]
    [InlineData("local t = { 1, 2 } local i = 1 t[i] += 10 print(t[1])", "11")]
    [InlineData("local x = 5 x += 1\n(print or error)(x)", "6")]
    [InlineData("for i = 1, 4 do if i % 2 == 0 then continue end print(i) end", "1|3")]
    [InlineData("local i = 0 while i < 4 do i += 1 local odd = i % 2 == 1 if odd then continue end print(i) end", "2|4")]
    [InlineData("for i = 1, 2 do for j = 1, 3 do if j == 2 then continue end if j == 3 then break end print(i, j) end end", "1 1|2 1")]
    [InlineData("for i = 1, 2 do local f = function() for j = 1, 2 do if j == 1 then continue end print(i, j) end end f() end", "1 2|2 2")]
    [InlineData("local continue = 3 continue = 4 print(continue)", "4")]
    [InlineData("for _, v in { 'a', 'b' } do print(v) end", "a|b")]
    [InlineData("for i, v in ipairs({ 7, 8 }) do print(i, v) end", "1 7|2 8")]
    [InlineData("for w in ('a b'):gmatch('%a') do print(w) end", "a|b")]
    [InlineData("for k in next, { 9 } do print(k) end", "1")]
    // an if that is a value
    [InlineData("print(if true then 1 else 2, if false then 1 else 2)", "1 2")]
    [InlineData("local a = nil print(if true then a else 2, if true then false else 3)", "nil false")]
    [InlineData("print(if true or false then 1 else 2, 2 * (if false or false then 1 else 2))", "1 4")]
    [InlineData("print(if false then 1 elseif false or true then 2 else 3 or 4)", "2")]
    [InlineData("for i = 1, 3 do print(if i == 1 then 'one' elseif i == 2 then nil else i) end", "one|nil|3")]
    [InlineData("local function two() return 1, 2 end print(if true then two() else 3)", "1")]
    [InlineData("local n = 1 n = if n > 0 then n else 2 n += 1 print(n)", "2")]
    [InlineData("print((if false then { 1 } else { 2, 3 })[1])", "2")]
    [InlineData("local x = if true then if false then nil else 5 else 6 print(x)", "5")]
    // texts with values
    [InlineData("local a, b = 1, 'x' print(`{a} and {b}`, `none`, ``)", "1 and x none ")]
    [InlineData("print(`{ ({ a = 'in' }).a } \\{ \\` \" \\\\ {`{1}{2}`}`)", "in { ` \" \\ 12")]
    [InlineData("print((`ab{1}`):upper(), #`abc`)", "AB1 3")]
    [InlineData("local function nothing() end local tostring = 5 print(`{tostring} {nothing()}`)", "5 nil")]
    // a statement that begins with a parenthesis, which is no call of what stands before it
    [InlineData("local n = 3 local text = `wave {n}`\n(print :: any)(text)", "wave 3")]
    [InlineData("local n = 3 local text = if n > 2 then 'late' else 'early'\n(print :: any)(text)", "late")]
    [InlineData("local show = print :: any\n(print :: any)('the best', 5)", "the best 5")]
    // numbers
    [InlineData("print(1_000, 0b101, 0xFF, 1e2, 7 // 2, 2 ^ 2, 1.5)", "1000 5 255 100.0 3 4.0 1.5")]
    [InlineData("print(0b10000000000000000000000000000001 == 0x80000001)", "true")]
    [InlineData("print(-2 ^ 2, not nil == true, 1 .. 2, 2 ^ 3 ^ 2, #'ab' + 1)", "-4.0 true 12 512.0 3")]
    // what a backslash begins, as far as Lua knows it, and with its line breaks
    [InlineData("print('50\\% \\\\% \\65\\x42', \"a\\-b\", `\\{no\\} \\u{41}\\' \\%`, 'say \"hi\"')", "50% \\% AB a-b {no} A' % say \"hi\"")]
    [InlineData("print('a\\z\n   b', `a\\z\n   b`, #'a\\\nb', #`a\\\nb`)", "ab ab 3 3")]
    // calls
    [InlineData("local function f() return 1, 2 end print(f() :: any) print(#{ f() :: any, }, (f()))", "1|1 1")]
    [InlineData("local function f(...) return ... :: number end print(f(1, 2))", "1")]
    [InlineData("local t = { f = function(self, x) return x end } print(t:f 'a', t:f { 1 }[1], t.f(t, 2))", "a 1 2")]
    [InlineData("local t = {} function t.a() return 1 end function t:b() return self == t end print(t.a(), t:b())", "1 true")]
    [InlineData("local t = { 1, 2; 3, x = 4, [5] = 6 } print(#{ 1, 2; 3 }, t.x, t[5])", "3 4 6")]
    [InlineData("print([[a\nb]], [==[ ]] ]==]) --[[ no\n ]] --[=[ ]] ]=]\nprint 'end' -- x", "a\nb  ]] |end")]
    [InlineData("repeat local x = 1 until x == 1 do local y = 2 print(y) end", "2")]
    [InlineData("local a, b, c = (function(...) return ... end)(1, 2, 3) print(a, b, c)", "1 2 3")]
    [InlineData("@native local function f() return 1 end print(f());;", "1")]
    [InlineData("local f = @native function(x) return x + 1 end print(f(1))", "2")]
    [InlineData("@[deprecated { use = 'new' }] local function old() return 7 end print(old())", "7")]
    public void MeansWhatLuauMeans(string luau, string said) => Assert.Equal(said, Play(luau));

    [Theory]
    [InlineData("local n = 0 local f = function() n += 1 return n end f() f() print(n)")]
    [InlineData("local n local function f() n = (n or 0) + 1 end f() f() print(n)")]
    [InlineData("local a, n = 1, 0 local f = function() n += a end f() f() print(n)")]
    [InlineData("local function g(n) local f = function() n += 1 end f() f() print(n) end g(0)")]
    [InlineData("for n = 0, 0 do local f = function() n += 1 end f() f() print(n) end")]
    [InlineData("local t = { x = 0 } local f = function() t = { x = t.x + 1 } end f() f() print(t.x)")]
    [InlineData("local n = 0 local f = function() n = if n == 0 then 1 else 2 end f() f() print(n)")]
    [InlineData("local f f = function(n) return if n == 0 then 2 else f(n - 1) end print(f(3))")]
    [InlineData("local function f() return 1 end local g = function() f = function() return 2 end end g() print(f())")]
    [InlineData("local f = nil function f() return 2 end local g = function() return f end g() print(f())")]
    [InlineData("local t = nil local g = function() t = {} end g() function t:f() return self end print(#{ t:f(), 1 })")]
    public void ASharedLocalThatChangesStaysOne(string luau)
    {
        Assert.Equal("2", Play(luau));
        Assert.Equal("2", Play(luau, script: true));
        Assert.Contains("[1]", Luau.Read("test.luau", luau, true).Lua);
    }

    [Fact]
    public void EachMethodHasASelfOfItsOwn()
    {
        const string Code = """
            local T = { name = "T" }
            function T:go() self = self or T local f = function() print(self.name) end f() end
            function T:say() local f = function() print(self.name) end f() end
            T.go(nil) T:go() T.say({ name = "U" }) print(#T)
            """;
        Assert.Equal("T|T|U|0", Play(Code));
    }

    [Fact]
    public void WhatIsNotSharedOrDoesNotChangeStaysPlain()
    {
        const string Code = "local a, b = 1, 0 b += 1 local f = function() return a end print(f())";
        Assert.DoesNotContain("[1]", Luau.Read("test.luau", Code, true).Lua);
        const string Module = "local n = 0 function up() n += 1 end";
        Assert.DoesNotContain("[1]", Luau.Read("test.luau", Module).Lua);
        Assert.Contains("[1]", Luau.Read("test.luau", Module, true).Lua);
    }

    [Fact]
    public void EveryLineStaysWhereItWas()
    {
        const string Code = """
            --!strict
            type A = {
              x: number, -- a comment
            }
            local a: {
              number
            } = { 1,
              2 }
            --[[ two
            lines ]]
            local s = if a
              then nil
              else "x"
            for _, v in
              a do
              if v == 1 then continue end
              a[1]
                += 1
            end
            local n = 0
            local f = function()
              n = n +
                1
            end
            f(
            )
            local text = `a {n} \
              b \z
              c`
            error("here")
            """;
        var lua = Luau.Read("test.luau", Code, true).Lua;
        Assert.Equal(Code.Split('\n').Length, lua.Split('\n').Length);
        var problem = Assert.Throws<MirrorImaged.LuaException>(() => Play(Code));
        Assert.StartsWith("test.luau:30: here", problem.Message);
    }

    [Fact]
    public void ALoopSaysThatItTurns()
    {
        using var lua = new LuaState();
        lua.Run(Around, "around");
        const string Three = "for _ = 1, 3 do end ", Two = "while i < 2 do i += 1 end ";
        const string Code = "local i = 0 " + Three + Two + "repeat i += 1 until i > 4";
        lua.Run(Luau.Read("test.luau", Code).Lua, "test.luau");
        Assert.Equal(8, Convert.ToInt32(lua["turns"]));
    }

    [Theory]
    [InlineData("local x = = 1", "test.luau:1: '=' was not expected")]
    [InlineData("print(1)\nif x then", "test.luau:2: 'end' expected, not the end of the file")]
    [InlineData("local s = `a {1", "test.luau:1: ')' expected, not the end of the file")]
    [InlineData("local s = 'a", "test.luau:1: a text that never ends")]
    [InlineData("repeat continue until true", "test.luau:1: continue can't be used in a repeat loop here: use while")]
    [InlineData("f() += 1", "test.luau:1: nothing to change here")]
    [InlineData("if a then break end", "test.luau:1: break is only for loops")]
    [InlineData("while a do f(function() break end) end", "test.luau:1: break is only for loops")]
    [InlineData("local function f(a) return ... end", "test.luau:1: ... is not known here: use a local")]
    [InlineData("function T.goto() end", "test.luau:1: goto is a word of Lua: use another")]
    [InlineData("local x = 0b12", "test.luau:1: 0b12 is not a number")]
    [InlineData("local x = 0b", "test.luau:1: 0b is not a number")]
    [InlineData("local K_ = 3", "test.luau:1: K_ is a name that mw uses itself: use another")]
    public void AMistakeIsToldWithItsLine(string luau, string told) =>
        Assert.Equal(told, Assert.Throws<CodeError>(() => Luau.Read("test.luau", luau)).Message);

    // A file may be saved at any moment, and nothing but a mistake with its line may come of it.
    [Fact]
    public void AFileThatIsCutOffAnywhereIsReadOrToldOf()
    {
        const string Code = """
            export type T = { x: number, [string]: (a: T?, ...any) -> <U>(U) } & typeof(f(1))
            local a: Map<string, T>, b = { x = 1, [2] = 3; f() } :: any, 0b101
            function T.go<U>(self: T, ...: U): (number, ...U) t.hp = `a {b} \{ \u{41}` return 1 end
            function T:go() self.x += if a then 1 elseif b then 2 else 3 return end
            local function f(n) for i = 1, n do if i > 2 then continue else break end end end
            for k, v in pairs(t) do repeat t[k] ..= "\z  x" until not v t:f 'a' (f)[1] = nil end
            @native while #a > 1e3 do local s = [==[ a ]==] --[[ b ]] a, b.c = -1 ^ 2, 0xFF end
            """;
        var words = Code.Split(' ');
        var cut = Enumerable.Range(0, Code.Length).Select(n => Code[..n])
            .Concat(Enumerable.Range(0, Code.Length).Select(n => Code[n..]))
            .Concat(words.Select((_, i) => string.Join(' ', words.Where((_, at) => at != i))));
        foreach (var code in cut)
        {
            try
            {
                Luau.Read("test.luau", code, true);
            }
            catch (CodeError)
            {
                // it is told
            }
        }
    }

    [Fact]
    public void WhatAFileDefinesIsDeclared()
    {
        var read = Luau.Read("core.luau", """
            export type P = { x: number }
            type Own<T> = T?
            function run(name: string,
              body: () -> ()): P return { x = 1 } end
            armor = { base = 0 } :: Stat<unit, number>
            function own<T>(a: T, ...: any): (T, number) return a, 1 end
            local function hidden() end
            x.y = 1 :: any
            """);
        Assert.Equal(
            [
                "export type P = { x: number }",
                "export type Own<T> = T?",
                "declare function run(name: string,\n  body: () -> ()): P",
                "declare armor: Stat<unit, number>",
                "declare function own<T>(a: T, ...: any): (T, number)",
            ],
            read.Declares);
        Assert.Contains(new Use("run", 3, true), read.Globals);
    }

    [Theory]
    [InlineData("a(b(1), (2))", "a")]
    [InlineData("a()", "a")]
    [InlineData("a.b()", "a.b")]
    [InlineData("local a = b a()", "a")]
    [InlineData("a():b()", "")]
    [InlineData("a()()", "")]
    [InlineData("a.b.c()", "")]
    [InlineData("a:b()", "")]
    [InlineData("print(a())", "print")]
    [InlineData("local a = b local function f(a) a() end", "")]
    [InlineData("local function each(l) end each(1)", "")]
    [InlineData("each(f)", "each")]
    public void ACallThatIsAWholeStatementIsKnown(string code, string called)
    {
        var lone = Luau.Read("test.luau", code).Lone;
        Assert.Equal(called, string.Concat(lone.Select(l => l.Called)));
    }

    [Fact]
    public void WhatLocalsStandForIsKnown()
    {
        var read = Luau.Read("test.luau", """
            local Units, rules = require "@units", require("rules")
            local near, died = Units.near, Units.died
            local far, one = near, Units.near(1)
            Units.born = event("born")
            """);
        Assert.Equal(
            ["Units=@units", "died=@units.died", "near=@units.near", "rules=rules"],
            read.Bound.Select(b => $"{b.Key}={b.Value}").Order(StringComparer.Ordinal));
        Assert.Equal(["born"], read.Events);
    }

    // These the checker compares with a type that it has guessed. ^ shows the places.
    [Theory]
    [InlineData("for _ in a(function() return 1 end) do f(function() return 2 end) end",
        "                      ^      ^")]
    [InlineData("if a(function() return 1 end) then f(function() return 2 end) end",
        "                ^      ^")]
    [InlineData("local function f() if a then return 1 end return 2, 3 end",
        "                                          ^      ^  ^")]
    [InlineData("local function f(): number if a then return 1 end return 2 end", "")]
    [InlineData("local t: T = { a = 1 } local s = {} s.a, s.b = 'x', 2 s[1] = 3",
        "                                 ^             ^    ^   ^    ^")]
    [InlineData("local l, t: T = {}, {} table.insert(l, 1) table.insert(t, 1) print(l[1], t[1])",
        "                                    ^  ^                             ^")]
    [InlineData("local t: T, u = { a = 1 }, 5 t.a = 2 u = 6", "")]
    [InlineData("local function f(a: T, b) a.x = 1 b.x = 1 end", "                                        ^")]
    public void WhatTheCheckerComparesWithAGuessIsKnown(string code, string places) =>
        Assert.Equal(places.Index().Where(c => c.Item == '^').Select(c => c.Index),
            Luau.Read("test.luau", code).Guessed.Order());

    [Theory]
    [InlineData("t = { a = nil, false, [2] = nil }", "t = { a = nil :: any, false :: any, [2] = nil :: any }")]
    [InlineData("t.a = nil t[1] = false a = nil", "t.a = nil :: any t[1] = false :: any a = nil")]
    [InlineData("t = { a = nil or 5, b = nil == c, c = nil :: T? }", null)]
    [InlineData("function f() return nil, false end", "function f() return nil :: any, false :: any end")]
    [InlineData("function f(): T? return nil end f(nil, false)", null)]
    [InlineData("local t: T = {} t.a = nil", null)]
    public void NilAndFalseCanBeAnythingToTheChecker(string code, string? shown) =>
        Assert.Equal(shown ?? code, Luau.Read("test.luau", code).Shown.Replace("\v", ""));
}
