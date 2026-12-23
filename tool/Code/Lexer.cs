using System.Text;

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
public static class Lexer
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

        // the part of a `text` from here to a value or its end
        void Part(bool first)
        {
            var from = at;
            var part = new StringBuilder("\"");
            while (at < text.Length && text[at] is not ('`' or '{' or '\n'))
            {
                var escaped = text[at] == '\\' && at + 1 < text.Length;
                if (escaped) at++;
                if (escaped ? text[at] is not ('`' or '{') : text[at] == '"') part.Append('\\');
                part.Append(text[at++]);
            }

            if (at >= text.Length || text[at] == '\n')
            {
                throw new CodeError(file, line, "a text that never ends");
            }

            part.Append('"');
            if (!first)
            {
                Add(Kind.Sign, ")", from);
                Add(Kind.Sign, "..", from);
            }

            Add(Kind.Text, part.ToString(), from);
            if (text[at++] == '{')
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
                Add(Kind.Number, binary ? $"{Convert.ToInt64(number[2..], 2)}" : number, from);
            }
            else if (c is '"' or '\'')
            {
                for (at++; at < text.Length && text[at] != c && text[at] != '\n'; at++)
                {
                    if (text[at] == '\\') at++;
                }

                if (at >= text.Length || text[at++] != c)
                {
                    throw new CodeError(file, line, "a text that never ends");
                }

                Add(Kind.Text, text[from..at], from);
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
