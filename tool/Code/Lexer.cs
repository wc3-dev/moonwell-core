using System.Text;
using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>A mistake in a file, told as file:line: message.</summary>
public sealed class CodeError(string file, int line, string message)
    : Problem($"{file}:{line}: {message}");

public enum Kind { Name, Keyword, Number, Text, Sign, End }

/// <summary>A word or sign. <c>Before</c> holds the line breaks before it, or one blank.</summary>
public readonly record struct Token(Kind Kind, string Text, string Before, int At, int Line)
{
    public int EndsAt => At + Length;
    public int Length { get; init; }
}

/// <summary>
/// Reads Luau into tokens. Comments are left out but for their line breaks. A text with values in
/// it, `a {b} c`, becomes the tokens of <c>("a " .. tostring(b) .. " c")</c>, and a number that Lua
/// can't read is written as one it can.
/// </summary>
public static partial class Lexer
{
    private static readonly HashSet<string> Keywords =
    [
        "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in",
        "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
    ];

    private static readonly string[] Signs =
    [
        "...", "//=", "..=", "==", "~=", "<=", ">=", "//", "::", "..", "->", "+=", "-=", "*=",
        "/=", "%=", "^=",
    ];

    // Letters of a text, or what a backslash begins. Before others than these, Lua takes none.
    [GeneratedRegex("""
        \G(?:([^\\"'`{\n]+|[^\\]|\\(?:u\{\w*\}|z\s*|[abfnrtvx\d\\"'\n]))|\\(.?))
        """, RegexOptions.Singleline | RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Letters();

    public static List<Token> Read(string file, string text)
    {
        var tokens = new List<Token>();
        var texts = new Stack<int>(); // open braces inside each `text` that is not yet closed
        var at = 0;
        var line = 1;
        var spaced = false;
        var before = new StringBuilder();

        char Char(int place) => place < text.Length ? text[place] : '\0';
        static bool InName(char c) => char.IsAsciiLetterOrDigit(c) || c == '_';

        void Add(Kind kind, string value, int from)
        {
            var token = new Token(kind, value, before.ToString(), from, line);
            tokens.Add(token with { Length = at - from });
            before.Clear();
        }

        string Skip(int to) // moves on and gives the line breaks passed
        {
            var breaks = text.AsSpan(at, to - at).Count('\n');
            line += breaks;
            at = to;
            return new string('\n', breaks);
        }

        // [[...]] and [==[...]==]: where it ends, or -1 if none begins here
        int LongEnd(int from)
        {
            var level = from + 1;
            while (Char(level) == '=') level++;
            if (Char(from) != '[' || Char(level) != '[') return -1;
            var close = "]" + new string('=', level - from - 1) + "]";
            var end = text.IndexOf(close, level + 1, StringComparison.Ordinal);
            if (end < 0) throw new CodeError(file, line, "a text that never ends");
            return end + close.Length;
        }

        // a text from here to one of these letters, as the game's Lua takes it
        string Until(string ends)
        {
            var read = new StringBuilder("\"");
            while (at < text.Length && text[at] != '\n' && !ends.Contains(text[at]))
            {
                var some = Letters().Match(text, at);
                read.Append(some.Value == "\"" ? "\\\"" : some.Result("$1$2"));
                at += some.Length;
            }

            var ended = Char(at++) is not ('\0' or '\n');
            if (!ended) throw new CodeError(file, line, "a text that never ends");
            return read.Append('"').ToString();
        }

        // the part of a `text` from here to a value or its end
        void Part(bool first)
        {
            var from = at;
            var part = Until("`{");
            if (!first)
            {
                Add(Kind.Sign, ")", from);
                Add(Kind.Sign, "..", from);
            }

            Add(Kind.Text, part, from);
            line += part.Count(c => c == '\n');
            if (text[at - 1] == '{')
            {
                Add(Kind.Sign, "..", from);
                Add(Kind.Name, "tostring", from);
                Add(Kind.Sign, "(", from);
                texts.Push(0);
            }
            else
            {
                Add(Kind.Sign, ")", from);
            }
        }

        while (true)
        {
            for (; at < text.Length && char.IsWhiteSpace(text[at]); spaced = true)
            {
                if (text[at] == '\n') before.Append(Skip(at + 1)); else at++;
            }

            if (at >= text.Length) break;
            var c = text[at];
            var from = at;
            if (c == '-' && Char(at + 1) == '-')
            {
                var end = LongEnd(at + 2);
                if (end < 0) end = text.IndexOf('\n', at) is var n and >= 0 ? n : text.Length;
                before.Append(Skip(end));
                spaced = true;
                continue;
            }

            if (spaced && before.Length == 0) before.Append(' ');
            spaced = false;
            if (char.IsAsciiLetter(c) || c == '_')
            {
                while (InName(Char(at))) at++;
                var word = text[from..at];
                var lua = word == "goto"; // no name there, and nothing here
                if (lua) throw new CodeError(file, line, "goto is a word of Lua: use another");
                Add(Keywords.Contains(word) ? Kind.Keyword : Kind.Name, word, from);
            }
            else if (char.IsAsciiDigit(c) || (c == '.' && char.IsAsciiDigit(Char(at + 1))))
            {
                var hex = c == '0' && Char(at + 1) is 'x' or 'X'; // where 1e-2 is a difference
                while (InName(Char(at)) || Char(at) == '.'
                    || (Char(at) is '+' or '-' && !hex && Char(at - 1) is 'e' or 'E'))
                {
                    at++;
                }

                var number = text[from..at].Replace("_", "");
                var binary = number is ['0', 'b' or 'B', ..];
                if (Regex.IsMatch(number, "^0[bB](?![01]{1,63}$)"))
                {
                    throw new CodeError(file, line, $"{number} is not a number");
                }

                Add(Kind.Number, binary ? $"{Convert.ToInt64(number[2..], 2)}" : number, from);
            }
            else if (c is '"' or '\'')
            {
                at++;
                Add(Kind.Text, Until(c.ToString()), from);
                line += text.AsSpan(from, at - from).Count('\n');
            }
            else if (c == '[' && LongEnd(at) is var end and >= 0)
            {
                at = end;
                Add(Kind.Text, text[from..at], from);
                line += text.AsSpan(from, at - from).Count('\n');
            }
            else if (c == '`')
            {
                at++;
                Add(Kind.Sign, "(", from);
                Part(true);
            }
            else if (c == '}' && texts.Count > 0 && texts.Peek() == 0)
            {
                texts.Pop();
                at++;
                Part(false);
            }
            else
            {
                var brace = c == '{' ? 1 : c == '}' ? -1 : 0;
                if (texts.Count > 0) texts.Push(texts.Pop() + brace);
                bool Here(string s) => string.CompareOrdinal(text, at, s, 0, s.Length) == 0;
                var sign = Signs.FirstOrDefault(Here) ?? c.ToString();
                at += sign.Length;
                Add(Kind.Sign, sign, from);
            }
        }

        Add(Kind.End, "", at);
        return tokens;
    }
}
