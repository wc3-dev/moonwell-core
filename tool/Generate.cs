using System.Text;
using System.Text.RegularExpressions;
using Mw.Game;

namespace Mw;

/// <summary>
/// Writes what the tool knows of the game from the game's own files, for a new version of it: the
/// types of its functions, who may call them, and the fields of its object data. The answers are
/// kept in <c>tool/data</c>, so that a map needs none of this.
/// </summary>
public static partial class Generate
{
    // These only read, so that a view may use them. All others change the game, but for the next two.
    [GeneratedRegex("""
        ^(Blz)?(Get|Is|Has|Count|Convert|StringH|StringL|StringC|SubString|AbilityId|UnitId|UnitHas|UnitAlive|OrderId
        |Frame(Get|Is)|GroupGet|GroupUnit|Unit(InventorySize|ItemInSlot)|Bitwise)
        |^(Player|I2S|I2R|R2S|R2I|R2SW|S2I|S2R|Deg2Rad|Rad2Deg|Sin|Cos|Tan|Asin|Acos|Atan|Atan2|SquareRoot|Pow|MathRound)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Reads();

    // These differ from computer to computer.
    [GeneratedRegex("""
        ^(GetLocalPlayer|GetCamera(BoundMin|BoundMax|Field|TargetPosition|EyePosition)\w*|BlzGetLocale
        |BlzGetLocalClient\w+|BlzIsLocalClientActive|BlzGetMouseFocusUnit|BlzGetLocal\w+|BlzFrameGet(Text|Value)
        |GetLocationZ|BlzGetUnitZ|GetUnitZ|GetHandleId)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Private();

    // These act on the computer they run on and nowhere else, and make nothing.
    [GeneratedRegex("""
        ^(SetCamera\w+|PanCamera\w+|ResetToGameCamera|StopCamera|CameraSetSmoothingFactor
        |CameraSet(Source|Target)Noise\w*|CameraSetupApply\w*|BlzCameraSetup\w*Apply\w*|SetCinematic(Camera|Scene)
        |EndCinematicScene|ForceCinematicSubtitles|SetCineFilter\w+|DisplayCineFilter|ShowInterface|ClearTextMessages
        |DisplayText\w+|DisplayTimedText\w+|PingMinimap\w*|StartSound\w*|StopSound|SetSound\w+|PlayMusic\w*|StopMusic
        |ResumeMusic|SetMusic\w+|SetMapMusic|ClearMapMusic|PlayThematicMusic\w*|EndThematicMusic|SetThematicMusic\w+
        |VolumeGroup\w+|Preload\w*|BlzFrame(Set|Clear|Click|Cage)\w+|BlzSetAbility(Tooltip|ExtendedTooltip|Icon
        |ActivatedTooltip|ActivatedExtendedTooltip|ActivatedIcon|ResearchTooltip|ResearchExtendedTooltip|PosX|PosY)
        |BlzEnableCursor|BlzSetMousePos|BlzShowTerrain|BlzShowSkyBox|BlzHideOriginFrames|BlzEnableUIAutoPosition
        |SelectUnit|ClearSelection)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Own();

    public static string All(string game, string folder)
    {
        var storage = new Storage(game);
        var (common, blizzard) = (storage.Text(@"scripts\common.j"), storage.Text(@"scripts\blizzard.j"));
        Write(folder, "natives.d.luau", Types(common));
        Write(folder, "natives.txt", Lists(common, blizzard));
        Write(folder, "fields.txt", Fields(storage));
        Write(folder, "version.txt", [storage.Version]);
        return storage.Version;
    }

    private static void Write(string folder, string name, IEnumerable<string> lines) =>
        File.WriteAllText(Path.Combine(folder, name), string.Join('\n', lines) + "\n");

    [GeneratedRegex(@"^\s*(?:constant\s+)?(?:native|function)\s+(\w+)\s+takes\s+(.*?)\s+returns\s+(\w+)")]
    private static partial Regex Function();

    private static IEnumerable<string> Names(string script) =>
        script.Split('\n').Select(l => Function().Match(l)).Where(m => m.Success).Select(m => m.Groups[1].Value);

    private static IEnumerable<string> Types(string common)
    {
        static string Type(string type) => type switch
        {
            "integer" or "real" => "number",
            "code" => "(() -> ())?",
            "nothing" => "()",
            _ => type,
        };

        static string Argument(string argument)
        {
            var (type, name) = (argument.Split(' ')[0], argument.Split(' ')[^1]);
            var plain = type is "integer" or "real" or "string" or "boolean" or "code";
            return $"{(name is "end" or "function" or "type" ? name + "_" : name)}: {(plain ? Type(type) : $"{type}?")}";
        }

        yield return "declare extern type handle with end";
        foreach (Match m in Regex.Matches(common, @"^type\s+(\w+)\s+extends\s+(\w+)", RegexOptions.Multiline))
        {
            yield return $"declare extern type {m.Groups[1]} extends {m.Groups[2]} with end";
        }

        yield return "declare function FourCC(id: string): number";
        foreach (var line in common.Split('\n'))
        {
            if (Function().Match(line) is { Success: true } f)
            {
                var takes = f.Groups[2].Value;
                var arguments = takes == "nothing" ? [] : takes.Split(',').Select(a => Argument(a.Trim()));
                yield return $"declare function {f.Groups[1]}({string.Join(", ", arguments)}): {Type(f.Groups[3].Value)}";
            }
            else if (Regex.Match(line, @"^\s*constant\s+(\w+)\s+(\w+)\s*=") is { Success: true } c)
            {
                yield return $"declare {c.Groups[2]}: {Type(c.Groups[1].Value)}";
            }
        }
    }

    private static IEnumerable<string> Lists(string common, string blizzard)
    {
        var names = Names(common).ToList();
        var differ = names.Where(n => Private().IsMatch(n)).ToList();
        var own = names.Where(n => Own().IsMatch(n)).ToList();
        var changes = names.Except(differ).Except(own).Where(n => n.StartsWith("GetRandom") || !Reads().IsMatch(n));
        yield return "changes " + string.Join(' ', changes);
        yield return "own " + string.Join(' ', own);
        yield return "private " + string.Join(' ', differ);
        yield return "blizzard " + string.Join(' ', Names(blizzard));
    }

    // One line for each field: its kind, code, type, whether it has levels, its number, and its name.
    private static IEnumerable<string> Fields(Storage storage)
    {
        var labels = new Dictionary<string, string>();
        foreach (var file in new[] { @"ui\worldeditstrings.txt", @"ui\worldeditgamestrings.txt" })
        {
            foreach (var line in storage.Text(file).Split('\n'))
            {
                if (line.IndexOf('=') is var at and > 0) labels.TryAdd(line[..at], line[(at + 1)..].Trim().Trim('"'));
            }
        }

        var used = new HashSet<string>();
        foreach (var (kind, file, uses) in new[]
        {
            ("unit", "units/unitmetadata.slk", "useUnit useHero useBuilding"), ("item", "units/unitmetadata.slk", "useItem"),
            ("ability", "units/abilitymetadata.slk", ""), ("buff", "units/abilitybuffmetadata.slk", ""),
            ("upgrade", "units/upgrademetadata.slk", ""), ("destructable", "units/destructablemetadata.slk", ""),
            ("doodad", "doodads/doodadmetadata.slk", ""),
        })
        {
            foreach (var row in Table(storage.Text(file)))
            {
                string Cell(string name) => row.GetValueOrDefault(name, "");
                if (uses != "" && uses.Split(' ').All(u => Cell(u) != "1")) continue;
                var label = Name(labels.GetValueOrDefault(Cell("displayName"), Cell("displayName")));
                var id = Cell("ID");
                if (label == "" || !char.IsAsciiLetter(label[0])) label = id;
                if (!used.Add(kind + label)) label += "_" + id;
                used.Add(kind + label);
                var levels = int.TryParse(Cell("repeat"), out var repeat) && repeat > 0 ? 1 : 0;
                var data = Cell("data") is "" ? "0" : Cell("data");
                yield return $"{kind} {id} {Stored(Cell("type"))} {levels} {data} {label}";
            }
        }
    }

    // What an object file holds: numbers also for most of the game's own kinds of choices.
    private static string Stored(string type) => type switch
    {
        "int" or "real" or "unreal" or "bool" => type,
        "attackBits" or "channelType" or "deathType" or "defenseTypeInt" or "detectionType" => "int",
        "spellDetail" or "teamColor" or "techAvail" => "int",
        _ => type.EndsWith("Flags") ? "int" : "string",
    };

    // "Hit Points Maximum (Base)" becomes hitPointsMaximumBase
    private static string Name(string label)
    {
        label = label.Replace("&", " and ").Replace("%", " percent ");
        label = Regex.Replace(label, "[^A-Za-z0-9]+(.)?", m => m.Groups[1].Value.ToUpperInvariant());
        return Regex.Replace(label, @"^[A-Z]+(?=[A-Z][a-z]|$|\d)|^[A-Z]", m => m.Value.ToLowerInvariant());
    }

    // An SLK table: cells with a column X and a row Y, each kept from the cell before when left out.
    private static List<Dictionary<string, string>> Table(string slk)
    {
        var rows = new SortedDictionary<int, Dictionary<int, string>>();
        var (x, y) = (0, 0);
        foreach (var line in slk.Split('\n').Where(l => l.StartsWith("C;")))
        {
            var value = line.IndexOf(";K", StringComparison.Ordinal);
            foreach (var part in (value < 0 ? line : line[..value]).Split(';'))
            {
                if (part.StartsWith('X')) x = int.Parse(part[1..]);
                if (part.StartsWith('Y')) y = int.Parse(part[1..]);
            }

            if (value < 0) continue;
            if (!rows.TryGetValue(y, out var row)) rows[y] = row = [];
            row[x] = line[(value + 2)..].Trim('"');
        }

        var head = rows[1];
        return rows.Where(r => r.Key > 1)
            .Select(r => r.Value.Where(c => head.ContainsKey(c.Key)).ToDictionary(c => head[c.Key], c => c.Value)).ToList();
    }
}
