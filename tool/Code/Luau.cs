using System.Text;
using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>
/// What was read from a file: its text and its Lua, the names and the files it uses, what it
/// defines at its top, and the fields that it sets in tables. For the checker: the text that it
/// gets, and where in the file are values that it compares with a type it has guessed, fields that
/// are surely there, and tables with keys it can't know. And the calls that are whole statements,
/// so that what they give is lost.
/// </summary>
public sealed record LuaFile(
    string Text, string Lua, List<Use> Globals, List<string> Requires, List<string> Declares,
    HashSet<string> Fields, string Shown, HashSet<int> Guessed, HashSet<int> Sure,
    HashSet<string> Open, List<(string Called, int Line)> Lone)
{
    /// <summary>Where in the file a place of the checker's is, or -1 in what was added.</summary>
    public int Place(int line, int column)
    {
        var at = Shown.Split('\n').Take(line - 1).Sum(l => l.Length + 1) + column;
        var before = Regex.Replace(Shown[..Math.Max(at, 0)], "\v[^\v]*\v", "");
        return before.Contains('\v') ? -1 : before.Length;
    }

    /// <summary>The names in a file that `event` makes.</summary>
    public HashSet<string> Events { get; } =
        [.. Regex.Matches(Text, @"(\w+) = event\(").Select(m => m.Groups[1].Value)];

    /// <summary>
    /// What locals stand for: with <c>local units = require "@units"</c> it is <c>@units</c>, and
    /// with <c>local near = units.near</c> behind that <c>@units.near</c>.
    /// </summary>
    public Dictionary<string, string> Bound { get; } = Bind(Text);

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
/// The checker gets the file as it is, with a few words added that tell it what it would not see:
/// that a local without a type can become anything, or what holds after a loop.
/// </para>
/// </summary>
public sealed class Luau(
    string file, string source, List<Token> tokens, bool script, HashSet<int> boxes,
    HashSet<int> wide, HashSet<int> loose)
{
    // Module: the file's own code. More: it takes `...`. Typed: what it gives is written.
    // Gives: a return of it has a value.
    private sealed class Function
    {
        public bool Module, More, Typed, Gives;
        public int Begins, Last; // the tokens of its code, and behind the last return
    }

    // Loops: how many it was declared in. Plain: it begins as a number, a text or the like. Shared:
    // another function uses it. Changes: it is set again. Loose: to what may be of another kind.
    private sealed class Local(Function owner, int declared, string? type)
    {
        public readonly Function Owner = owner;
        public readonly int Declared = declared;
        public readonly string? Type = type;
        public bool Boxed, Plain, Shared, Changes, Set, Loose;
        public int Loops;
    }

    // Ends: what holds where a `break` leaves it, or null if that is not known.
    private sealed record Turning(int Label, int From, List<string?> Ends)
    {
        public bool Used;
    }

    private sealed record Scope(Scope? Up, Function Function)
    {
        public readonly Dictionary<string, Local> Names = [];
        public Local? Find(string name) => Names.GetValueOrDefault(name) ?? Up?.Find(name);
    }

    // what is known of a value that was just written: where it begins, and how it can be used again
    private enum Value { Any, True, Path, Call }

    private readonly List<Local> _locals = [];
    private readonly List<Use> _globals = [];
    private readonly List<(string, int)> _lone = [];
    private readonly List<string> _requires = [], _declares = [];
    private readonly HashSet<string> _fields = [], _open = [];
    private readonly HashSet<int> _guessed = [], _sure = [];
    private readonly HashSet<(int At, string Text)> _added = []; // to what the checker sees
    private readonly Dictionary<int, string> _types = []; // by the token before the colon
    private readonly StringBuilder _out = new();
    private readonly Function _whole = new() { Module = !script, More = true };
    private readonly bool _bare = file.StartsWith("core/") || file.StartsWith("tool/");
    private Scope _scope = null!;
    private Stack<Turning> _loops = new();
    private HashSet<(string Name, Local Local)> _set = []; // since the `if` that this is in began
    private HashSet<string> _held = []; // the fields that hold something, as `a.b` or `a[b]`
    private int _heads; // the conditions of an `if` and lists of a `for` that this is in
    private bool _guess; // whether the value that is read is compared with a guess
    private int _at, _labels;
    private int _call; // the token that the values begin with that the last call takes
    private int _given; // how many values the last list of them has
    private (int From, int To) _cast; // the tokens of the last type after `::`
    private (int From, int To) _if, _returned; // and of the condition around, and the last return

    /// <summary>
    /// Turns one file into Lua. <paramref name="script"/> says that the file itself runs as a
    /// script, as <c>main.luau</c> does, so that its own locals can be shared with a waiting one.
    /// </summary>
    public static LuaFile Read(string file, string source, bool script = false)
    {
        var tokens = Lexer.Read(file, source);
        HashSet<int> boxes = [], wide = [], loose = [];
        Luau Once() => new Luau(file, source, tokens, script, boxes, wide, loose).All();
        Once(); // which ifs need a function, and then what those share with the code around them
        var changed = Once()._locals.Where(l => l.Changes).ToList();
        boxes = [.. changed.Where(l => l.Shared && !l.Owner.Module).Select(l => l.Declared)];
        loose = [.. changed.Where(l => l.Loose || (l.Set && l.Shared)).Select(l => l.Declared)];
        var last = Once();
        // these two are not as Luau's own library has them: lua.d.luau tells the checker of others
        var shown = new StringBuilder(Regex.Replace(source,
            @"(?<![\w.])(table\.remove|string\.rep)\b", m => "_" + m.Value.Replace(".", "")));
        foreach (var (at, text) in last._added.Reverse().OrderByDescending(a => a.At))
        {
            shown.Insert(at, $"\v{text}\v"); // \v is a blank to the checker
        }

        return new LuaFile(source, last._out.ToString(), last._globals, last._requires,
            last._declares, last._fields, shown.ToString(), last._guessed, last._sure, last._open,
            last._lone);
    }

    // Shows the checker some words more, behind the token before this one.
    private void Show(int token, string text) => _added.Add((tokens[token - 1].EndsAt, text));

    // To the checker a field, or what a function gives, stays for ever what it is first.
    private void Open()
    {
        var alone = Strength(Next.Text) == 0 && Next.Text != "::";
        if (alone && (Is("nil") || Is("false"))) Show(_at + 1, " :: any");
    }

    private string Text(int from, int to) =>
        string.Join(' ', tokens[from..to].Select(t => t.Text)).Replace('\n', ' ');

    private Token Now => tokens[_at];
    private Token Next => After(_at);
    private Token After(int at) => tokens[Math.Min(at + 1, tokens.Count - 1)];

    private bool Is(string text) => Now.Kind is Kind.Sign or Kind.Keyword && Now.Text == text;

    // whether a block ends here
    private bool Ends => Now.Kind == Kind.End
        || (Now.Kind == Kind.Keyword && Now.Text is "end" or "else" or "elseif" or "until");

    // += and the like
    private static bool Changes(Token token) => token.Kind == Kind.Sign
        && token.Text is [_, .., '='] and not ("==" or "~=" or "<=" or ">=");

    private CodeError Wrong(string message) => new(file, Now.Line, message);

    private string Here => Now.Kind == Kind.End ? "the end of the file" : $"'{Now.Text}'";

    private void Write(string text) => _out.Append(text);

    private void Take() => Pass(Now.Before + Now.Text); // writes the token as it is

    // leaves the token out, but for its line breaks
    private void Drop() => Pass(Now.Before is " " ? "" : Now.Before);

    private void Pass(string written)
    {
        if (Now.Kind == Kind.End) throw Wrong($"{Here} was not expected");
        Write(written);
        _at++;
    }

    private bool Expect(string text) =>
        Accept(text) ? true : throw Wrong($"'{text}' expected, not {Here}");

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

    private Luau All()
    {
        Inside(Block, _whole);
        if (Now.Kind != Kind.End) throw Wrong($"{Here} was not expected");
        Write(Now.Before);
        return this;
    }

    // ---- names ----

    // any: whether it can be anything to the checker, if that is known already
    private Local Declare(string name, int token, bool? any = null)
    {
        var mine = !_bare && name is "LOOP" or "ITER" or "S_" or "T_" or "K_";
        if (mine) throw Wrong($"{name} is a name that mw uses itself: use another");
        var type = _types.GetValueOrDefault(token);
        // a pattern matches as a whole or not at all: with the result before it this is there too
        var more = token > 1 && tokens[token - 1].Text == "," && _call > token && _given == 1
            && (tokens[_call - 1].Text, tokens[token - 2].Text) is ("gmatch", _)
                or ("find" or "match", not "_");
        if (more) Show(_at, $" assert({name})");
        if (type == null && (any ?? loose.Contains(token))) Show(token + 1, ": any");
        var value = token > 0 && After(token).Text == "=" ? After(token + 1) : default;
        var local = new Local(_scope.Function, token, type)
        {
            Boxed = boxes.Contains(token), Loops = _loops.Count,
            Plain = value is { Kind: Kind.Number or Kind.Text } or { Text: "true" or "false" },
        };
        _locals.Add(local);
        return _scope.Names[name] = local;
    }

    private Local? Known(string name) => _scope.Find(name);

    private void Name(bool written) // writes a name that is used
    {
        var token = Now;
        Take();
        if (Known(token.Text) is { } local)
        {
            var (other, sets) = (local.Owner != _scope.Function, written && !Changes(Now));
            local.Shared |= other;
            local.Changes |= written;
            local.Set |= sets;
            local.Loose |= sets && local.Plain && _loops.Count > local.Loops;
            if (written) _set.Add((token.Text, local));
            // what a function sets the checker follows only in a local of its own
            var own = $" local {token.Text}: {local.Type} = {token.Text}";
            if (written && other && local.Type != null) Show(_scope.Function.Begins, own);
            if (local.Boxed) Write("[1]");
            return;
        }

        _globals.Add(new Use(token.Text, token.Line, written));
        if (Is(".")) Uses($"{token.Text}.{Next.Text}", token.Line);
        var file = Is("(") ? Next : Now;
        if (token.Text != "require" || file.Kind != Kind.Text) return;
        var name = file.Text[1..^1];
        if (name == "main") throw Wrong("main.luau plays the map: put this in a file of its own");
        if (name.StartsWith('.')) throw Wrong($"require {file.Text}: write its name from code/ on");
        _requires.Add(name);
    }

    private void Uses(string name, int line) => _globals.Add(new Use(name, line, false));

    // the new names of a `local` or a `for`, or what a function takes
    private List<(string Name, int Token)> Names(Function? function = null)
    {
        var names = new List<(string Name, int Token)>();
        do
        {
            var more = function != null && Is("...");
            if (more) function!.More = true;
            else if (Now.Kind == Kind.Name) names.Add((Now.Text, _at));
            else throw Wrong($"a name expected, not {Here}");
            Take();
            Annotation();
        }
        while (Accept(","));

        return names;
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
        for (var last = false; !last && !Ends; Accept(";"))
        {
            last = Is("return");
            Statement();
        }
    }

    private void Statement()
    {
        Attributes();
        var named = Next.Kind == Kind.Name;
        switch (Now.Text)
        {
            case "type" when Next.Text == "function": TypeFunction(); break;
            case "type" or "export" when named: TypeStatement(); break;
            case "const" when named || Next.Text == "function": LocalStatement(); break;
            case "continue" when !Continues(): Continue(); break;
            case "local": LocalStatement(); break;
            case "function": FunctionStatement(); break;
            case "if": If(); break;
            case "while":
                Take();
                var from = _at;
                Expression();
                var goes = Text(from, _at);
                Loop("do", "end", null, goes == "true" ? "" : $"not ({goes})");
                break;
            case "for": For(); break;
            case "repeat": Loop("repeat", "until", null); break;
            case "do": Take(); Inside(Block); Expect("end"); break;
            case "return": Return(); break;
            case "break" when _loops.Count == 0: throw Wrong("break is only for loops");
            case "break": _loops.Peek().Ends.Add(Holds(_if.From, _if.To)); Take(); break;
            case ";": Take(); break;
            case "(": Write(";"); Assignment(); break; // or Lua calls what stands before it
            default: Assignment(); break;
        }
    }

    private void Attributes() // @native, or @[deprecated { use = "b" }]
    {
        while (Is("@"))
        {
            Drop();
            if (!SkipPair("[]")) Drop();
        }
    }

    // A condition as text, if it is one and what it names was there before the loop.
    private string? Holds(int from, int to) =>
        from == to || tokens[from..to].Exists(t => Known(t.Text)?.Declared > _loops.Peek().From)
            ? null : $"({Text(from, to)})";

    // The checker takes the first return of a function for all where no type is written. And a
    // return in a function that lies in the head of a loop or an `if` it compares with the function
    // around it.
    private void Return()
    {
        var function = _scope.Function;
        var guessed = _heads > 0 || (function.Last > 0 && !function.Typed);
        if (guessed) _guessed.Add(Now.At);
        Take();
        var (from, start, name) = (_at, _out.Length, Now.Text);
        var gives = !Ends && !Is(";");
        function.Gives |= gives;
        if (gives) Expressions(guessed, !function.Typed);
        (function.Last, _returned) = (Is(";") ? _at + 1 : _at, (from, _at));
        // after `return wait(x)` Lua no longer knows the line, for an error in it
        var many = name is "assert" or "ipairs" or "pairs" or "pcall" or "select";
        var one = gives && _given == 1 && _call == from + 1 && !many && Known(name) == null;
        if (one && !_bare) Write($" ({Tail(start)})");
    }

    // whether `continue` is a name here, and no order
    private bool Continues() =>
        Next.Text is "=" or "." or "[" or "(" or ":" or "," or "{" || Next.Kind == Kind.Text;

    private void Continue()
    {
        if (!_loops.TryPeek(out var loop)) throw Wrong("continue is only for loops");
        if (loop.Label < 0) throw Wrong("continue can't be used in a repeat loop here: use while");
        loop.Used = true;
        Drop();
        Write($" goto next{loop.Label}");
    }

    // The body of a loop, from its first word to its last. `over` is what holds behind it.
    private void Loop(string first, string last, Action? begin, string? over = null)
    {
        var loop = new Turning(first == "repeat" ? -1 : ++_labels, _at, []);
        Expect(first);
        if (!_bare) Write(" LOOP();");
        var (from, outer) = (_out.Length, _if);
        _if = default;
        _loops.Push(loop);
        Inside(() =>
        {
            begin?.Invoke();
            Block();
            if (loop.Used) Write($" do{Tail(from)} end ::next{loop.Label}::");
            Expect(last);
            var until = _at;
            if (last == "until") Expression();
            if (last == "until") over = Holds(until, _at);
        });
        _loops.Pop();
        _if = outer;
        // the checker forgets what a loop has waited for
        var ends = loop.Ends.Prepend(over).Where(e => e != "").ToList();
        var held = ends.Contains(null) ? "" : string.Join(" or ", ends);
        if (held != "") Show(_at, $" assert({held})");
    }

    private void For()
    {
        Take();
        var names = Names();
        var numbers = Accept("=") || !Expect("in");
        var direct = Now.Text is "ipairs" or "pairs" && Known(Now.Text) == null;
        var from = _out.Length;
        _heads++;
        var one = Expressions() == 1;
        _heads--;
        if (one && !direct && !numbers && !_bare) Write($" ITER({Tail(from)})");
        Loop("do", "end", () => names.ForEach(n => Box(n.Name, n.Token, true)));
    }

    private void Box(string name, int token, bool local, bool? any = null)
    {
        var boxed = Declare(name, token, any).Boxed;
        if (boxed) Write($"; {(local ? "local " : "")}{name} = {{ {name} }}");
    }

    private void If()
    {
        var (set, outer, begins) = (_set, _if, new List<int>());
        _set = [];
        do
        {
            Take();
            var from = _at;
            _heads++;
            Expression();
            _heads--;
            _if = (from, _at);
            Expect("then");
            begins.Add(_at);
            Inside(Block);
        }
        while (Is("elseif"));

        _if = default;
        var least = Accept("else");
        if (least) begins.Add(_at);
        if (least) Inside(Block);
        // the checker forgets what the condition says of a local, but where that is set to itself
        var same = string.Concat(_set.Where(s => Known(s.Name) == s.Local)
            .Select(s => $" {s.Name} = {s.Name}"));
        if (same != "") begins.ForEach(b => Show(b, same));
        if (same != "" && !least) Show(_at, $" else{same}");
        Expect("end");
        set.UnionWith(_set);
        (_set, _if) = (set, outer);
    }

    private void LocalStatement()
    {
        Pass(Now.Before + "local"); // or it is a `const`
        if (Is("function"))
        {
            var (name, boxed) = (Next.Text, Declare(Next.Text, _at + 1, false).Boxed);
            for (var i = 0; i < 2; i++) if (boxed) Drop(); else Take();
            if (boxed) Write($" {name} = {{}}; {name}[1] = function");
            Body(false, true);
            return;
        }

        var names = Names();
        if (Accept("=")) Expressions(names.All(n => !_types.ContainsKey(n.Token)));
        names.ForEach(n => Box(n.Name, n.Token, false));
    }

    private void FunctionStatement()
    {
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
        var body = Body(self, true, self && path.Contains('['));
        if (top && alone) _declares.Add($"declare function {name}{Source(first + 1, body)}");
    }

    private string Source(int from, int to) => source[tokens[from].At..tokens[to - 1].EndsAt];

    // From the parameters of a function to its end. Gives the token its code begins with. `any`:
    // a parameter without a type can be anything, since nothing around it says what it is.
    private int Body(bool self, bool any, bool written = false)
    {
        var function = new Function();
        SkipPair("<>");
        Expect("(");
        if (written) Write(Is(")") ? "self" : "self,");
        Inside(() =>
        {
            List<(string Name, int Token)> names = Is(")") ? [] : Names(function);
            if (self) names.Insert(0, ("self", -_at)); // each method has its own
            Expect(")");
            function.Typed = Is(":");
            Annotation();
            function.Begins = _at;
            foreach (var (name, token) in names) Box(name, token, false, any && token > 0);
            var (loops, set, held, guess) = (_loops, _set, _held, _guess);
            (_loops, _set, _held, _guess) = (new(), [], [.. _held], false);
            Block();
            (_loops, _set, _held, _guess) = (loops, set, held, guess);
            // else the checker takes it for one that gives nothing
            var ends = function.Gives && !function.Typed && function.Last != _at;
            if (ends) Show(_at, " return nil");
            Expect("end");
        }, function);
        return function.Begins;
    }

    // x = 1, a.b, c[1] = f(), x += 1 and f(x)
    private void Assignment()
    {
        var (from, first, start) = (_out.Length, _at, _globals.Count);
        var kind = Suffixed(true, out var target);
        var end = _at;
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
            _held.Add(Text(first, end));
            return;
        }

        if (!Is("=") && !Is(","))
        {
            if (kind != Value.Call) throw Wrong($"{Here} was not expected");
            var called = Text(first, _call).Replace(" ", ""); // not what that gives in turn
            // no parameter, and no function of the map's own that is called like one of the core's
            var known = Known(tokens[first].Text) is not { } local
                || (local.Owner == _whole && called is not ("each" or "during"));
            known &= Regex.IsMatch(called, @"^\w+(\.\w+)?$");
            if (known) _lone.Add((called, tokens[first].Line));
            // waitUntil(function() return a end)
            var waits = called == "waitUntil" && _returned.From == first + 6
                && tokens[_returned.To].Text == "end";
            if (waits) Show(_at, $" assert({Text(_returned.From, _returned.To)})");
            return;
        }

        for (var other = target; ; Suffixed(true, out other))
        {
            if (other.Key is ['"', .. var key, '"']) _fields.Add(key);
            if (!Accept(",")) break;
        }

        Expect("=");
        _cast = default;
        var guessed = target.Key != null && Known(tokens[first].Text) is not { Type: not null };
        var none = Is("nil");
        Expressions(guessed, guessed);
        if (target.Key is { } to)
        {
            if (none) _held.Remove(Text(first, end));
            else _held.Add(Text(first, end));
            // `t[a] = b` where a is no number: the checker may know t only as a list
            var plain = Regex.IsMatch(to, "^ *(\"[^\"]*\"$|[#0-9])");
            if (!plain) _open.Add(Text(first, target.At).Replace(" ", ""));
        }

        var named = tokens[first + 1].Text == "=" && _globals.Count > start;
        if (_scope.Up == null && named && _globals[start].Written && _cast.To == _at)
        {
            _declares.Add($"declare {tokens[first].Text}: {Source(_cast.From, _cast.To)}");
        }
    }

    // ---- values ----

    private int Expressions(bool guessed = false, bool open = false)
    {
        var (count, guess) = (0, _guess);
        _guess = guessed;
        do
        {
            if (open) Open();
            Expression();
            count++;
        }
        while (Accept(","));

        _guess = guess;
        return _given = count;
    }

    private static int Strength(string sign) => sign switch
    {
        "or" => 1, "and" => 2, "<" or ">" or "<=" or ">=" or "~=" or "==" => 3,
        ".." => 9, "+" or "-" => 10, "*" or "/" or "//" or "%" => 11, "^" => 14, _ => 0,
    };

    private Value Expression(int least = 0) // `least`: weaker signs are left to the caller
    {
        if (_guess) _guessed.Add(Now.At);
        var value = Is("not") ? Value.Any : Value.True;
        var before = Is("not") || Is("-") || Is("#");
        if (before) Take();
        if (before) Expression(12);
        else value = Simple();
        while (Now.Kind is Kind.Sign or Kind.Keyword && Strength(Now.Text) > least)
        {
            var (sign, strength) = (Now.Text, Strength(Now.Text));
            Take();
            if (strength == 3) _guessed.Add(Now.At); // that two known ones differ is said else
            Expression(sign is ".." or "^" ? strength - 1 : strength);
            value = strength >= 9 ? Value.True : Value.Any;
        }

        return value;
    }

    private Value Simple()
    {
        Attributes();
        var (start, more, value) = (_out.Length, Is("..."), Value.True);
        if (more && !_scope.Function.More) throw Wrong("... is not known here: use a local");
        if (more || Is("nil") || Is("false")) value = Value.Any;
        if (value == Value.Any || Now.Kind is Kind.Number or Kind.Text || Is("true")) Take();
        else if (Is("{")) Table();
        else if (Is("if")) value = IfValue();
        else if (Accept("function")) Body(false, _guess);
        else value = Suffixed(false, out _);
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
        var function = wide.Contains(token);
        void Word(string word, string made, string plain)
        {
            if (!Is(word)) throw Wrong($"'{word}' expected, not {Here}");
            Drop();
            Write(function ? made : plain);
        }

        void Parts()
        {
            for (Word("if", " if", " ("); ; Word("elseif", " end if", " ("))
            {
                Expression();
                Word("then", " then return (", ") and");
                if (Expression() != Value.True) wide.Add(token);
                Write(function ? ")" : " or");
                if (!Is("elseif")) break;
            }

            Word("else", " else return (", "");
            Expression();
            Write(function ? ")" : "");
        }

        var more = _scope.Function.More ? "..." : "";
        Write(function ? $" (function({more})" : " (");
        if (function) Inside(Parts, new Function { More = more != "" });
        else Parts();
        Write(function ? $" end end)({more})" : ")");
        return Value.Any;
    }

    private void Table()
    {
        Expect("{");
        while (!Is("}"))
        {
            var named = Now.Kind == Kind.Name && Next.Text == "=";
            if (named) _fields.Add(Now.Text);
            if (named) Take();
            else if (Accept("["))
            {
                Expression();
                Expect("]");
            }

            Accept("=");
            Open();
            Expression();
            if (!Accept(",") && !Accept(";")) break;
        }

        Expect("}");
    }

    // A name or a value in parentheses, and what follows it: .name [key] (arguments) :method(...)
    private Value Suffixed(bool target, out (string? Owner, string? Key, int At) parts)
    {
        var (from, first) = (_out.Length, _at);
        parts = default;
        var kind = Value.Path;
        var guessed = Now.Kind == Kind.Name && Loose(Now);
        if (Is("("))
        {
            var text = source[Now.At] == '`'; // one with values in it: nothing follows that
            Take();
            Expression();
            Expect(")");
            kind = Value.Any;
            if (text) return Value.True;
        }
        else if (Now.Kind == Kind.Name) Name(target && (Next.Text is "=" or "," || Changes(Next)));
        else throw Wrong($"{Here} was not expected");
        while (true)
        {
            if (Is("<") && Next.Text == "<") SkipPair("<>"); // f<<number>>(5)
            // the checker does not follow what a field was given, nor one with a key like [a]
            var field = Text(first, _at);
            if (kind == Value.Path && _held.Contains(field)) _sure.Add(tokens[_at - 1].EndsAt);
            else if (kind == Value.Path && !target && field.EndsWith(']')) _held.Add(field);
            var (owner, at) = (_out.ToString(from, _out.Length - from), _at);
            if (Accept("."))
            {
                parts = (owner, $"\"{Now.Text}\"", at);
                Take();
                if (kind == Value.Call) kind = Value.Any;
            }
            else if (Accept("["))
            {
                var key = _out.Length;
                if (guessed) _guessed.Add(Now.At);
                var plain = Now.Kind is Kind.Name or Kind.Number or Kind.Text && Next.Text == "]";
                Expression();
                parts = (owner, _out.ToString(key, _out.Length - key), at);
                Expect("]");
                if (kind == Value.Call || !plain) kind = Value.Any;
            }
            else if (Is("(") || Is("{") || Is(":") || Now.Kind == Kind.Text)
            {
                var method = Accept(":");
                if (method && Now.Text == "split") Uses(":string.split", Now.Line);
                if (method) Take();
                var call = _at;
                if (Is("{")) Table();
                else if (Now.Kind == Kind.Text) Take();
                else
                {
                    // the %s of format takes anything, and so does a list that says nothing of it
                    var any = tokens[_at - 1].Text is var name && name == "format"
                        || (name == "insert" && Loose(Next));
                    var text = Next.Text + tokens[first + 1].Text; // ("%*"):format(x) too
                    var star = name == "format" && Regex.IsMatch(text, @"(?<!%)(%%)*%\*");
                    if (star) Uses("%*", Now.Line);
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
    private bool Loose(Token token) => Known(token.Text) is { Type: null };

    // ---- types: read, and left out ----

    private void Annotation()
    {
        if (!Is(":")) return;
        var name = _at - 1;
        Drop();
        SkipType();
        _types[name] = Text(name + 2, _at);
    }

    private void TypeFunction() // the checker runs it, and nobody else
    {
        var (start, uses) = (_out.Length, _globals.Count);
        for (var i = 0; i < 3; i++) Drop();
        Body(false, false);
        Write(new string('\n', Tail(start).Count(c => c == '\n')));
        _globals.RemoveRange(uses, _globals.Count - uses);
    }

    private void TypeStatement()
    {
        var exported = Now.Text == "export";
        var from = _at;
        if (exported) Drop();
        Drop();
        Drop();
        SkipPair("<>");
        if (!Is("=")) throw Wrong($"'=' expected, not {Here}");
        Drop();
        SkipType();
        _declares.Add((exported ? "" : "export ") + Source(from, _at));
    }

    // Leaves out all from the first sign of a pair to the last, if it begins here.
    private bool SkipPair(string pair)
    {
        if (!Is(pair[..1])) return false;
        var depth = 0;
        do
        {
            depth += Is(pair[..1]) ? 1 : Is(pair[1..]) ? -1 : 0;
            Drop();
        }
        while (depth > 0);

        return true;
    }

    // What joins two types is read as a part of the second, also the `->` of a function.
    private void SkipType()
    {
        bool Joins() => Is("|") || Is("&") || Is("->");
        do
        {
            if (Joins()) Drop();
            SkipPair("<>");
            if (Is("...")) Drop();
            if (!SkipPair("()") && !SkipPair("{}"))
            {
                var named = Now.Kind is Kind.Name or Kind.Text or Kind.Keyword;
                if (!named) throw Wrong($"a type expected, not {Here}");
                var made = Now.Text == "typeof";
                for (Drop(); Is("."); Drop()) Drop();
                if (made) SkipPair("()");
                SkipPair("<>");
                if (Is("...")) Drop();
            }

            while (Is("?")) Drop();
        }
        while (Joins());
    }
}
