using System.Text;
using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>
/// What was read from a file: its Lua, the names and the files it uses, what it defines at its top,
/// and the fields that it sets in tables. For the checker: the text that it gets, the places of
/// values that it compares with a type it has guessed, and of functions that say what they give.
/// And the calls that are whole statements, so that what they give is lost.
/// </summary>
public sealed record LuaFile(
    string Lua, List<Use> Globals, List<string> Requires, List<string> Declares,
    HashSet<string> Fields, string Shown, HashSet<(int, int)> Guessed, HashSet<(int, int)> Typed,
    List<(string Called, int Line)> Lone)
{
    /// <summary>The names in a file that `event` makes.</summary>
    public HashSet<string> Events { get; } =
        [.. Regex.Matches(Shown, @"(\w+) = event\(").Select(m => m.Groups[1].Value)];

    /// <summary>
    /// What locals stand for: with <c>local units = require "@units"</c> it is <c>@units</c>, and
    /// with <c>local near = units.near</c> behind that <c>@units.near</c>.
    /// </summary>
    public Dictionary<string, string> Bound { get; } = Bind(Shown);

    private static Dictionary<string, string> Bind(string text)
    {
        var bound = new Dictionary<string, string>();
        const string Local = @"\blocal ([\w, ]+?) = ([^\n]+?)(?=\s+local\b|\n|$)";
        foreach (Match local in Regex.Matches(text, Local))
        {
            var names = local.Groups[1].Value.Split(',').Select(n => n.Trim());
            foreach (var (name, value) in names.Zip(local.Groups[2].Value.Split(',')))
            {
                var file = Regex.Match(value, @"^\s*require *\(?[""'](.+?)[""']").Groups[1].Value;
                var part = Regex.Match(value, @"^\s*(\w+)\.(\w+)\b(?![.(:\[])");
                if (file != "") bound[name] = file;
                else if (bound.TryGetValue(part.Groups[1].Value, out var of))
                {
                    bound[name] = $"{of}.{part.Groups[2].Value}";
                }
            }
        }

        return bound;
    }
}

/// <summary>A name that no local stands for, and whether the file sets it.</summary>
public readonly record struct Use(string Name, int Line, bool Written);

/// <summary>
/// Turns Luau into the Lua that the game runs, in one pass that writes as it reads. Every line
/// stays where it was. The types go, and so do the forms that Lua 5.3 lacks: <c>+=</c>,
/// <c>continue</c>, <c>if a then b else c</c> as a value, and a loop straight over a table.
/// <para>
/// Two things are added to a map's files. A loop calls <c>LOOP()</c> on each turn, which stops one
/// that never waits. And a local that a script shares with a function in it, and that changes, is
/// kept in a small table: the game saves each function with a copy of its own of such a local, so
/// that a loaded game would go on with two.
/// </para>
/// <para>
/// To the checker a field, or what a function gives, stays for ever what it is first. So where that
/// is nil or false it gets a value that can be anything, by a name with as many letters.
/// </para>
/// </summary>
public sealed class Luau
{
    // Module: the file's own code. More: it takes `...`. Typed: what it gives is written.
    // Returned: a return of it was read.
    private sealed class Function { public bool Module, More, Typed, Returned; }

    private sealed class Local(Function owner, int declared)
    {
        public readonly Function Owner = owner;
        public readonly int Declared = declared;
        public bool Shared, Changes, Boxed, Typed;
    }

    private sealed class Scope(Scope? up, Function function)
    {
        public readonly Scope? Up = up;
        public readonly Function Function = function;
        public readonly Dictionary<string, Local> Names = [];
    }

    // what is known of a value that was just written: where it begins, and how it can be used again
    private enum Value { Any, True, Path, Call }

    private readonly string _file;
    private readonly List<Token> _tokens;
    private readonly string _source;
    private readonly HashSet<int> _boxes; // the locals to keep in a table, by their tokens
    private readonly HashSet<int> _wide; // the ifs as a value that need a function, by theirs
    private readonly List<Local> _locals = [];
    private readonly List<Use> _globals = [];
    private readonly List<(string, int)> _lone = [];
    private readonly List<string> _requires = [], _declares = [];
    private readonly HashSet<string> _fields = [];
    private readonly HashSet<(int, int)> _guessed = [], _typed = [];
    private readonly StringBuilder _out = new(), _shown;
    private readonly Function _whole;
    private Scope _scope;
    private readonly bool _bare;
    private readonly Stack<(int Label, bool Used)> _loops = new();
    private bool _head; // in the condition of an `if` or the list of a `for`
    private int _at, _labels;
    private int _call; // the token that the values begin with that the last call takes
    private (int From, int To) _cast; // the tokens of the last type after `::`

    private Luau(
        string file, string source, List<Token> tokens, bool script, HashSet<int> boxes,
        HashSet<int> wide)
    {
        (_file, _source, _tokens, _boxes, _wide) = (file, source, tokens, boxes, wide);
        _shown = new StringBuilder(source);
        _bare = file.StartsWith("core/") || file.StartsWith("tool/"); // these know what they do
        _whole = new Function { Module = !script, More = true };
        _scope = new Scope(null, _whole);
    }

    /// <summary>
    /// Turns one file into Lua. <paramref name="script"/> says that the file itself runs as a
    /// script, as <c>main.luau</c> does, so that its own locals can be shared with a waiting one.
    /// </summary>
    public static LuaFile Read(string file, string source, bool script = false)
    {
        var tokens = Lexer.Read(file, source);
        var (boxes, wide) = (new HashSet<int>(), new HashSet<int>());
        Luau Once()
        {
            var read = new Luau(file, source, tokens, script, boxes, wide);
            read.All();
            return read;
        }

        Once(); // which ifs need a function, and then what those share with the code around them
        boxes = [.. Once()._locals
            .Where(l => l is { Shared: true, Changes: true, Owner.Module: false })
            .Select(l => l.Declared)];
        var last = Once();
        return new LuaFile(last._out.ToString(), last._globals, last._requires, last._declares,
            last._fields, last._shown.ToString(), last._guessed, last._typed, last._lone);
    }

    /// <summary>What the checker sees for a nil and a false that something else follows.</summary>
    public const string Nil = "_n_", False = "_f_l_";

    private void Open()
    {
        var (token, alone) = (Now, Strength(Next.Text) == 0 && Next.Text != "::");
        if (!alone || !(Is("nil") || Is("false"))) return;
        _shown.Remove(token.At, token.Text.Length).Insert(token.At, Is("nil") ? Nil : False);
    }

    private Token Now => _tokens[_at];
    private Token Next => After(_at);
    private Token After(int at) => _tokens[Math.Min(at + 1, _tokens.Count - 1)];

    private bool Is(string text) => Now.Kind is Kind.Sign or Kind.Keyword && Now.Text == text;

    // whether a block ends here
    private bool Ends => Now.Kind == Kind.End
        || (Now.Kind == Kind.Keyword && Now.Text is "end" or "else" or "elseif" or "until");

    // += and the like
    private static bool Changes(Token token) => token.Kind == Kind.Sign
        && token.Text is [_, .., '='] and not ("==" or "~=" or "<=" or ">=");

    private CodeError Wrong(string message) => new(_file, Now.Line, message);

    private string Here => Now.Kind == Kind.End ? "the end of the file" : $"'{Now.Text}'";

    private void Write(string text) => _out.Append(text);

    private void Take() => Pass(Now.Before + Now.Text); // writes the token as it is

    // leaves the token out, but for its line breaks
    private void Drop() => Pass(Now.Before is " " ? "" : Now.Before);

    private void Pass(string written)
    {
        if (Now.Kind == Kind.End) throw Wrong($"{Here} was not expected");
        _out.Append(written);
        _at++;
    }

    private void Expect(string text)
    {
        if (!Is(text)) throw Wrong($"'{text}' expected, not {Here}");
        Take();
    }

    private bool Accept(string text)
    {
        if (!Is(text)) return false;
        Take();
        return true;
    }

    private string Tail(int from) // takes back what was written since
    {
        var tail = _out.ToString(from, _out.Length - from);
        _out.Length = from;
        return tail;
    }

    private void All()
    {
        Block();
        if (Now.Kind != Kind.End) throw Wrong($"{Here} was not expected");
        _out.Append(Now.Before);
    }

    // ---- names ----

    private Local Declare(string name, int token)
    {
        var mine = !_bare && name is "LOOP" or "ITER" or "T_" or "K_";
        if (mine) throw Wrong($"{name} is a name that mw uses itself: use another");
        var typed = token > 0 && After(token).Text == ":";
        var local = new Local(_scope.Function, token)
        {
            Boxed = _boxes.Contains(token), Typed = typed,
        };
        _locals.Add(local);
        return _scope.Names[name] = local;
    }

    private Local? Known(string name)
    {
        for (var s = _scope; s != null; s = s.Up)
        {
            if (s.Names.TryGetValue(name, out var local)) return local;
        }

        return null;
    }

    private void Name(bool written) // writes a name that is used
    {
        var token = Now;
        Take();
        if (Known(token.Text) is { } local)
        {
            local.Shared |= local.Owner != _scope.Function;
            local.Changes |= written;
            if (local.Boxed) Write("[1]");
            return;
        }

        _globals.Add(new Use(token.Text, token.Line, written));
        if (Is(".")) _globals.Add(new Use($"{token.Text}.{Next.Text}", token.Line, false));
        var file = Is("(") ? Next : Now;
        if (token.Text == "require" && file.Kind == Kind.Text) _requires.Add(file.Text[1..^1]);
    }

    private void Inside(Action act, Function? function = null)
    {
        _scope = new Scope(_scope, function ?? _scope.Function);
        act();
        _scope = _scope.Up!;
    }

    // ---- statements ----

    private void Block()
    {
        while (!Ends)
        {
            var last = Is("return");
            Statement();
            Accept(";");
            if (last) break;
        }
    }

    private void Statement()
    {
        while (Is("@"))
        {
            Drop();
            Drop();
        }

        if (Now.Kind == Kind.Name)
        {
            if (Now.Text is "type" or "export" && Next.Kind == Kind.Name) TypeStatement();
            else if (Now.Text == "continue" && !Continues()) Continue();
            else Assignment();
            return;
        }

        switch (Now.Text)
        {
            case "local": LocalStatement(); break;
            case "function": FunctionStatement(); break;
            case "if": If(); break;
            case "while":
                Take();
                Expression();
                Loop("do", "end", null);
                break;
            case "for": For(); break;
            case "repeat": Loop("repeat", "until", null); break;
            case "do":
                Take();
                Inside(Block);
                Expect("end");
                break;
            case "return": Return(); break;
            case "break" when _loops.Count == 0: throw Wrong("break is only for loops");
            case "break" or ";": Take(); break;
            default: Assignment(); break;
        }
    }

    // The checker takes the first return of a function for all where no type is written. And a
    // return in a function that lies in the head of a loop or an `if` it compares with the function
    // around it.
    private void Return()
    {
        var function = _scope.Function;
        var guessed = _head || (function.Returned && !function.Typed);
        function.Returned = true;
        if (guessed) _guessed.Add(Place(Now));
        Take();
        if (!Ends && !Is(";")) Expressions(guessed, !function.Typed);
    }

    private int Head(Func<int> read)
    {
        var before = _head;
        _head = true;
        var count = read();
        _head = before;
        return count;
    }

    private (int, int) Place(Token token) =>
        (token.Line, token.At - (_source.AsSpan(0, token.At).LastIndexOf('\n') + 1));

    // whether `continue` is a name here, and no order
    private bool Continues() =>
        Next.Text is "=" or "." or "[" or "(" or ":" or "," or "{" || Next.Kind == Kind.Text;

    private void Continue()
    {
        if (!_loops.TryPop(out var loop)) throw Wrong("continue is only for loops");
        if (loop.Label < 0) throw Wrong("continue can't be used in a repeat loop here: use while");
        _loops.Push(loop with { Used = true });
        Drop();
        Write($" goto next{loop.Label}");
    }

    // The body of a loop, from its first word to its last.
    private void Loop(string first, string last, Action? begin)
    {
        Expect(first);
        if (!_bare) Write(" LOOP();");
        var from = _out.Length;
        _loops.Push((first == "repeat" ? -1 : ++_labels, false));
        Inside(() =>
        {
            begin?.Invoke();
            Block();
            if (_loops.Pop() is { Used: true } loop)
            {
                var body = Tail(from);
                Write($" do{body} end ::next{loop.Label}::");
            }

            Expect(last);
            if (last == "until") Expression();
        });
    }

    private void For()
    {
        Take();
        var names = new List<(string Name, int Token)>();
        do
        {
            names.Add((Now.Text, _at));
            Take();
            Annotation();
        }
        while (Accept(","));

        if (Accept("="))
        {
            Expressions();
        }
        else
        {
            Expect("in");
            var from = _out.Length;
            var direct = Now.Text is "ipairs" or "pairs";
            if (Head(() => Expressions()) == 1 && !direct && !_bare)
            {
                var list = Tail(from);
                Write($" ITER({list})");
            }
        }

        Loop("do", "end", () => names.ForEach(n => Box(n.Name, n.Token, true)));
    }

    private void Box(string name, int token, bool local)
    {
        if (Declare(name, token).Boxed) Write($" {(local ? "local " : "")}{name} = {{ {name} }};");
    }

    private void If()
    {
        do
        {
            Take();
            Head(() => (int)Expression());
            Expect("then");
            Inside(Block);
        }
        while (Is("elseif"));

        if (Accept("else")) Inside(Block);
        Expect("end");
    }

    private void LocalStatement()
    {
        var place = Place(Now);
        Take();
        if (Is("function"))
        {
            var (name, token) = (Next.Text, _at + 1);
            if (Declare(name, token).Boxed)
            {
                Drop();
                Drop();
                Write($" {name} = {{}}; {name}[1] = function");
            }
            else
            {
                Take();
                Take();
            }

            Body(false, place);
            return;
        }

        var names = new List<(string Name, int Token)>();
        do
        {
            names.Add((Now.Text, _at));
            if (Now.Kind != Kind.Name) throw Wrong($"a name expected, not {Here}");
            Take();
            Annotation();
        }
        while (Accept(","));

        var from = _out.Length;
        var given = Accept("=") ? Expressions() : 0;
        if (names.Count == 1 && Declare(names[0].Name, names[0].Token).Boxed)
        {
            var value = Tail(from);
            Write(given > 0 ? $" = {{{value[(value.IndexOf('=') + 1)..]} }}" : " = {}");
        }
        else if (names.Count > 1)
        {
            var kinds = names.ToLookup(n => _boxes.Contains(n.Token));
            foreach (var (name, token) in kinds[false]) Declare(name, token);
            if (kinds[true].Any()) Write(";");
            foreach (var (name, token) in kinds[true]) Box(name, token, false);
        }
    }

    private void FunctionStatement()
    {
        var place = Place(Now);
        Take();
        var (first, name, top, from) = (_at, Now.Text, _scope.Up == null, _out.Length);
        var alone = Next.Text is not ("." or ":");
        Name(alone);
        var self = false;
        while (Is(".") || Is(":"))
        {
            self = Is(":");
            Take();
            _fields.Add(Now.Text);
            Take();
        }

        var path = Tail(from);
        if (path.Contains('[')) // a local in a table: function a[1].b() is not Lua
        {
            _out.Length -= "function".Length;
            path = $"{path.TrimStart().Replace(':', '.')} = function";
        }

        Write(path);
        var body = Body(self, place, self && path.Contains('['));
        if (top && alone) _declares.Add($"declare function {name}{Source(first + 1, body)}");
    }

    private string Source(int from, int to) => _source[_tokens[from].At.._tokens[to - 1].EndsAt];

    // From the parameters of a function to its end. Gives the token its code begins with.
    private int Body(bool self, (int, int) place, bool written = false)
    {
        var (begins, function) = (0, new Function());
        if (Is("<")) SkipPair("<", ">");
        Expect("(");
        if (written) Write(Is(")") ? "self" : "self,");
        Inside(() =>
        {
            var names = new List<(string Name, int Token)>();
            if (self) names.Add(("self", -_at)); // each method has its own
            while (!Is(")"))
            {
                function.More = Is("...");
                if (Now.Kind == Kind.Name) names.Add((Now.Text, _at));
                else if (!function.More) throw Wrong($"a parameter expected, not {Here}");
                Take();
                Annotation();
                if (!Accept(",")) break;
            }

            Expect(")");
            function.Typed = Is(":");
            if (function.Typed) _typed.Add(place);
            Annotation();
            begins = _at;
            foreach (var (name, token) in names) Box(name, token, false);
            var loops = _loops.ToArray();
            _loops.Clear();
            Block();
            foreach (var loop in loops.Reverse()) _loops.Push(loop);
            Expect("end");
        }, function);
        return begins;
    }

    // x = 1, a.b, c[1] = f(), x += 1 and f(x)
    private void Assignment()
    {
        var (from, first, start) = (_out.Length, _at, _globals.Count);
        var kind = Suffixed(true, out var target);
        if (Changes(Now))
        {
            if (kind != Value.Path && target.Key == null) throw Wrong("nothing to change here");
            var sign = Now.Text[..^1];
            var place = Tail(from);
            var gap = place[..(place.Length - place.TrimStart().Length)];
            Drop();
            var (before, after) = ($"{place} = {place.Replace("\n", "").Trim()}", ");");
            if (kind != Value.Path) // what comes before the last part is worked out only once
            {
                before = $"{gap}do local T_, K_ = {target.Owner!.TrimStart()}, {target.Key}; ";
                (before, after) = (before + "T_[K_] = T_[K_]", ") end");
            }

            Write($"{before} {sign} (");
            Expression();
            Write(after);
            return;
        }

        if (!Is("=") && !Is(","))
        {
            if (kind != Value.Call) throw Wrong($"{Here} was not expected");
            var part = _tokens[first + 1].Text == "." ? $".{_tokens[first + 2].Text}" : "";
            var called = _tokens[first].Text + part;
            // no parameter, and no function of the map's own that is called like one of the core's
            var known = Known(called.Split('.')[0]) is not { } local
                || (local.Owner == _whole && called is not ("each" or "during"));
            var once = _call == first + (part == "" ? 1 : 3); // and none of what it gives
            if (known && once) _lone.Add((called, _tokens[first].Line));
            return;
        }

        if (target.Key is ['"', .. var field, '"']) _fields.Add(field);
        while (Accept(",")) Suffixed(true, out _);
        Expect("=");
        _cast = default;
        var guessed = target.Key != null && Known(_tokens[first].Text) is not { Typed: true };
        Expressions(guessed, guessed);
        var named = _tokens[first + 1].Text == "=" && _globals.Count > start;
        if (_scope.Up == null && named && _globals[start].Written && _cast.To == _at)
        {
            _declares.Add($"declare {_tokens[first].Text}: {Source(_cast.From, _cast.To)}");
        }
    }

    // ---- values ----

    private int Expressions(bool guessed = false, bool open = false)
    {
        var count = 0;
        do
        {
            if (guessed) _guessed.Add(Place(Now));
            if (open) Open();
            Expression();
            count++;
        }
        while (Accept(","));

        return count;
    }

    private static int Strength(string sign) => sign switch
    {
        "or" => 1,
        "and" => 2,
        "<" or ">" or "<=" or ">=" or "~=" or "==" => 3,
        ".." => 9,
        "+" or "-" => 10,
        "*" or "/" or "//" or "%" => 11,
        "^" => 14,
        _ => 0,
    };

    private Value Expression(int least = 0) // `least`: weaker signs are left to the caller
    {
        Value value;
        if (Is("not") || Is("-") || Is("#"))
        {
            var not = Is("not");
            Take();
            Expression(12);
            value = not ? Value.Any : Value.True;
        }
        else
        {
            value = Simple();
        }

        while (Now.Kind is Kind.Sign or Kind.Keyword && Strength(Now.Text) > least)
        {
            var (sign, strength) = (Now.Text, Strength(Now.Text));
            Take();
            if (strength == 3) _guessed.Add(Place(Now)); // that two known ones differ is said else
            Expression(sign is ".." or "^" ? strength - 1 : strength);
            value = strength >= 9 ? Value.True : Value.Any;
        }

        return value;
    }

    private Value Simple()
    {
        Value value;
        var (start, more) = (_out.Length, Is("..."));
        if (Now.Kind is Kind.Number or Kind.Text || Is("true"))
        {
            Take();
            value = Value.True;
        }
        else if (Is("nil") || Is("false") || Is("..."))
        {
            if (more && !_scope.Function.More) throw Wrong("... is not known here: use a local");
            Take();
            value = Value.Any;
        }
        else if (Is("{"))
        {
            Table();
            value = Value.True;
        }
        else if (Is("function"))
        {
            var place = Place(Now);
            Take();
            Body(false, place);
            value = Value.True;
        }
        else if (Is("if"))
        {
            value = IfValue();
        }
        else
        {
            value = Suffixed(false, out _);
        }

        var one = Is("::") && (more || value == Value.Call); // of all that it gives
        if (one) Write($" ({Tail(start)})");
        while (Is("::"))
        {
            Drop();
            var from = _at;
            SkipType();
            _cast = (from, _at);
        }

        return value;
    }

    // if a then b else c: `(a) and b or c` when b is surely something, else a function that is
    // called. Which of them need one is known when the file is read again.
    private Value IfValue()
    {
        var token = _at;
        var function = _wide.Contains(token);
        void Parts()
        {
            Drop();
            while (true)
            {
                Write(function ? " if" : " (");
                Expression();
                if (!Is("then")) throw Wrong($"'then' expected, not {Here}");
                Drop();
                Write(function ? " then return (" : ") and");
                if (Expression() != Value.True) _wide.Add(token);
                Write(function ? ")" : " or");
                if (Is("else")) break;
                if (!Is("elseif")) throw Wrong($"'else' expected, not {Here}");
                Drop();
                Write(function ? " end" : "");
            }

            Drop();
            Write(function ? " else return (" : "");
            Expression();
            Write(function ? ")" : "");
        }

        Write(function ? " (function()" : " (");
        if (function) Inside(Parts, new Function());
        else Parts();
        Write(function ? " end end)()" : ")");
        return Value.Any;
    }

    private void Table()
    {
        Expect("{");
        while (!Is("}"))
        {
            if (Is("["))
            {
                Take();
                Expression();
                Expect("]");
                Expect("=");
            }
            else if (Now.Kind == Kind.Name && Next.Text == "=")
            {
                _fields.Add(Now.Text);
                Take();
                Take();
            }

            Open();
            Expression();
            if (!Accept(",") && !Accept(";")) break;
        }

        Expect("}");
    }

    // A name or a value in parentheses, and what follows it: .name [key] (arguments) :method(...)
    private Value Suffixed(bool target, out (string? Owner, string? Key) parts)
    {
        var from = _out.Length;
        parts = default;
        var kind = Value.Path;
        var guessed = Now.Kind == Kind.Name && Loose(Now);
        if (Is("("))
        {
            Take();
            Expression();
            Expect(")");
            kind = Value.Any;
        }
        else if (Now.Kind == Kind.Name)
        {
            var set = Next.Kind == Kind.Sign && Next.Text is "=" or "," || Changes(Next);
            Name(target && set);
        }
        else
        {
            throw Wrong($"{Here} was not expected");
        }

        while (true)
        {
            if (Is("."))
            {
                var owner = target ? _out.ToString(from, _out.Length - from) : null;
                Take();
                parts = (owner, $"\"{Now.Text}\"");
                Take();
                if (kind == Value.Call) kind = Value.Any;
            }
            else if (Is("["))
            {
                var owner = target ? _out.ToString(from, _out.Length - from) : null;
                Take();
                var key = _out.Length;
                if (guessed) _guessed.Add(Place(Now));
                var plain = Now.Kind is Kind.Name or Kind.Number or Kind.Text && Next.Text == "]";
                Expression();
                parts = (owner, target ? _out.ToString(key, _out.Length - key) : "");
                Expect("]");
                if (kind == Value.Call || !plain) kind = Value.Any;
            }
            else if (Is("(") || Is("{") || Is(":") || Now.Kind == Kind.Text)
            {
                if (Accept(":")) Take();
                var call = _at;
                if (Is("{")) Table();
                else if (Now.Kind == Kind.Text) Take();
                else
                {
                    // the %s of format takes anything, and so does a list that says nothing of it
                    var any = _tokens[_at - 1].Text is var name && name == "format"
                        || (name == "insert" && Loose(Next));
                    Expect("(");
                    if (!Is(")")) Expressions(any);
                    Expect(")");
                }

                (kind, parts, _call) = (Value.Call, default, call);
            }
            else
            {
                return kind;
            }
        }
    }

    // whether it is a local without a type
    private bool Loose(Token token) => Known(token.Text) is { Typed: false };

    // ---- types: read, and left out ----

    private void Annotation()
    {
        if (!Is(":")) return;
        Drop();
        SkipType();
    }

    private void TypeStatement()
    {
        var exported = Now.Text == "export";
        var from = _at;
        if (exported) Drop();
        Drop();
        Drop();
        if (Is("<")) SkipPair("<", ">");
        if (!Is("=")) throw Wrong($"'=' expected, not {Here}");
        Drop();
        SkipType();
        _declares.Add((exported ? "" : "export ") + Source(from, _at));
    }

    private void SkipPair(string open, string close)
    {
        var depth = 0;
        do
        {
            depth += Is(open) ? 1 : Is(close) ? -1 : 0;
            Drop();
        }
        while (depth > 0);
    }

    // What joins two types is read as a part of the second, also the `->` of a function.
    private void SkipType()
    {
        bool Joins() => Is("|") || Is("&") || Is("->");
        do
        {
            if (Joins()) Drop();
            if (Is("<")) SkipPair("<", ">");
            if (Is("...")) Drop();
            var named = Now.Kind is Kind.Name or Kind.Text or Kind.Keyword;
            if (Is("(")) SkipPair("(", ")");
            else if (Is("{")) SkipPair("{", "}");
            else if (!named) throw Wrong($"a type expected, not {Here}");
            if (named)
            {
                var made = Now.Text == "typeof";
                for (Drop(); Is("."); Drop()) Drop();
                if (made && Is("(")) SkipPair("(", ")");
                if (Is("<")) SkipPair("<", ">");
                if (Is("...")) Drop();
            }

            while (Is("?")) Drop();
        }
        while (Joins());
    }
}
