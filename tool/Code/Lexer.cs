using System.Text;

namespace Mw.Code;

/// <summary>A mistake in a file, told as file:line: message.</summary>
public sealed class CodeError(string file, int line, string message)
    : Exception($"{file}:{line}: {message}");

public enum Kind { Name, Keyword, Number, Text, Sign, End }

/// <summary>A word or sign of the source. <c>Before</c> holds the line breaks and one blank.</summary>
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
            while (level < text.Length && text[level] == '=') level++;
            if (text[from] != '[' || level >= text.Length || text[level] != '[') return -1;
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
            if (c == '-' && at + 1 < text.Length && text[at + 1] == '-')
            {
                var end = at + 2 < text.Length ? LongEnd(at + 2) : -1;
                if (end < 0) end = text.IndexOf('\n', at) is var n and >= 0 ? n : text.Length;
                before.Append(Skip(end));
                spaced = true;
                continue;
            }

            if (spaced && before.Length == 0) before.Append(' ');
            spaced = false;
            if (char.IsAsciiLetter(c) || c == '_')
            {
                while (at < text.Length && (char.IsAsciiLetterOrDigit(text[at]) || text[at] == '_')) at++;
                var word = text[from..at];
                Add(Keywords.Contains(word) ? Kind.Keyword : Kind.Name, word, from);
            }
            else if (char.IsAsciiDigit(c) || (c == '.' && at + 1 < text.Length && char.IsAsciiDigit(text[at + 1])))
            {
                while (at < text.Length && (char.IsAsciiLetterOrDigit(text[at]) || text[at] is '_' or '.'
                    || (text[at] is '+' or '-' && text[at - 1] is 'e' or 'E' && text[from..at] is not ['0', 'x' or 'X', ..])))
                {
                    at++;
                }

                var number = text[from..at].Replace("_", "");
                if (number is ['0', 'b' or 'B', ..]) number = Convert.ToInt64(number[2..], 2).ToString();
                Add(Kind.Number, number, from);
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
                if (texts.Count > 0 && c is '{' or '}') texts.Push(texts.Pop() + (c == '{' ? 1 : -1));
                var sign = Signs.FirstOrDefault(s => string.CompareOrdinal(text, at, s, 0, s.Length) == 0) ?? c.ToString();
                at += sign.Length;
                Add(Kind.Sign, sign, from);
            }
        }

        Add(Kind.End, "", at);
        return tokens;
    }
}
