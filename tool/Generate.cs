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
    // These only read, so that a view may use them. All others change the game, but for the next
    // two lists, and so do those that make a place or a rect of what they read.
    [GeneratedRegex("""
        ^(?!GetRandom|\w*Get\w*(Loc|WorldBounds|RallyPoint|MousePosition)$)
        (Blz)?(Get|Is(?!sue)|Ha(s|ve)|Count|Convert|StringH|StringL|StringC|SubString|AbilityId
        |OrderId|Frame(Get|Is)|Group(Get|Unit)|FirstOfGroup|Bit(Or|And|Xor)|ForceHas|HeroGlowIs
        |Unit(Id|Has|Alive|Is|Can(?!cel)|Count|InventorySize|ExtendedInventorySize|ItemIn)|TriggerIs
        |Waygate(Get|Is)|Load(?!Game|TOC)|Leaderboard(Get|Has)|PlayerGet|Multiboard(Is|Get(?!Item))
        |CameraSetupGet|VersionGet)
        |^(Player|I2S|I2R|R2S|R2I|R2SW|S2I|S2R|Deg2Rad|Rad2Deg|Sin|Cos|Tan|Asin|Acos|Atan|Atan2
        |SquareRoot|Pow|MathRound)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Reads();

    // These differ from computer to computer.
    [GeneratedRegex("""
        ^(GetLocalPlayer|GetCamera(BoundMin|BoundMax|Field|TargetPosition|EyePosition|Margin)\w*
        |BlzGetLocal\w+|BlzIsLocalClientActive|BlzGetMouse(FocusUnit|ScreenPos.)|BlzGetHUDScale
        |BlzIs(Key|MetaKey|MouseButton)Pressed|BlzPixelToFrame.|BlzFrameToPixel.|SaveGameExists
        |GetSound(IsPlaying|IsLoading|Duration|FileDuration)|SkinManagerGetLocalPath|GetHandleId
        |Is(CineFilter|TimerDialog|Leaderboard|Multiboard)(Displayed|Minimized)|GetLocationZ
        |BlzCameraGetCameraType|BlzGetCameraAllows\w+|(Blz)?GetUnitZ|BlzGetAbility\w*Tooltip
        |BlzFrame(IsVisible|Get(Text|TextSizeLimit|Value|Enable|Alpha|Height|Width))
        |Get(AllyColor|CreepCamp)FilterState)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Private();

    // These act on the computer they run on and nowhere else, and make nothing.
    [GeneratedRegex("""
        ^(SetCamera\w+|PanCamera\w+|ResetToGameCamera|StopCamera|CameraSetSmoothingFactor
        |CameraSet(Source|Target)Noise\w*|CameraSetupApply\w*|BlzCameraSetup\w*Apply\w*
        |SetCinematic(Camera|Scene)|EndCinematicScene|ForceCinematicSubtitles|SetCineFilter\w+
        |DisplayCineFilter|ShowInterface|ClearTextMessages|DisplayText\w+|DisplayTimedText\w+
        |PingMinimap\w*|StartSound\w*|StopSound|SetSound\w+|PlayMusic\w*|StopMusic|ResumeMusic
        |SetMusic\w+|SetMapMusic|ClearMapMusic|PlayThematicMusic\w*|EndThematicMusic
        |SetThematicMusic\w+|VolumeGroup\w+|Preload\w*|BlzFrame(Set|Clear|Click|Cage|AddText)\w*
        |BlzSetAbility(\w*Tooltip|(Activated)?(Icon|Pos[XY]))|(Unit)?AddIndicator|ForceUI\w+
        |(TimerDialog|Leaderboard|Multiboard)Display|MultiboardMinimize|FlashQuestDialogButton
        |Enable(UserControl|UserUI|Occlusion|DragSelect|WorldFogBoundary|MinimapFilterButtons)
        |Set(AllyColor|CreepCamp)FilterState|EnableCameraBlocker|AdjustCameraField
        |BlzSetHUDScale|BlzCameraSetCameraType|BlzSetCameraAllows\w+
        |BlzEnableCursor|BlzSetMousePos|BlzShowTerrain|BlzShowSkyBox|BlzHideOriginFrames
        |BlzEnableUIAutoPosition|SelectUnit|ClearSelection|GroupEnum\w+|GroupClear|SetTextTag\w+)$
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Own();

    public static string All(string game, string folder)
    {
        var storage = new Storage(game);
        var common = storage.Text(@"scripts\common.j");
        Write(folder, "natives.d.luau", Types(common));
        Write(folder, "natives.txt", Lists(common, storage.Text(@"scripts\blizzard.j")));
        Write(folder, "fields.txt", Fields(storage));
        Write(folder, "version.txt", [storage.Version]);
        return storage.Version;
    }

    private static void Write(string folder, string name, IEnumerable<string> lines) =>
        File.WriteAllText(Path.Combine(folder, name), string.Join('\n', lines) + "\n");

    [GeneratedRegex("""
        ^\s*(constant\s+)?(native|function)\s+(?<name>\w+)
        \s+takes\s+(?<takes>.*?)\s+returns\s+(?<gives>\w+)
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Function();

    private static IEnumerable<string> Names(string script) => script.Split('\n')
        .Select(l => Function().Match(l).Groups["name"].Value).Where(n => n != "");

    private static IEnumerable<string> Types(string common)
    {
        static string Type(string type) => type switch
        {
            "integer" or "real" => "number", "code" => "(() -> ())?", "nothing" => "()", _ => type,
        };

        static string Argument(string argument)
        {
            var (type, name) = (argument.Split(' ')[0], argument.Split(' ')[^1]);
            if (name is "end" or "function" or "type") name += "_";
            var plain = type is "integer" or "real" or "string" or "boolean" or "code";
            return $"{name}: {(plain ? Type(type) : type + "?")}";
        }

        yield return "declare extern type handle with end";
        foreach (Match m in Regex.Matches(common, @"(?m)^type\s+(\w+)\s+extends\s+(\w+)"))
        {
            yield return $"declare extern type {m.Groups[1]} extends {m.Groups[2]} with end";
        }

        yield return "declare function FourCC(id: string): number";
        foreach (var line in common.Split('\n'))
        {
            if (Function().Match(line) is { Success: true } f)
            {
                var (name, takes) = (f.Groups["name"].Value, f.Groups["takes"].Value);
                var each = takes == "nothing" ? [] : takes.Split(',');
                var all = each.Select(a => Argument(a.Trim()));
                var gives = Type(f.Groups["gives"].Value);
                yield return $"declare function {name}({string.Join(", ", all)}): {gives}";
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
        var changes = names.Except(differ).Except(own).Where(n => !Reads().IsMatch(n));
        yield return "changes " + string.Join(' ', changes);
        yield return "own " + string.Join(' ', own);
        yield return "private " + string.Join(' ', differ);
        yield return "blizzard " + string.Join(' ', Names(blizzard));
    }

    // Each field on a line: its kind, code, type, whether it has levels, its number, its name.
    private static IEnumerable<string> Fields(Storage storage)
    {
        var labels = new Dictionary<string, string>();
        foreach (var file in new[] { @"ui\worldeditstrings.txt", @"ui\worldeditgamestrings.txt" })
        {
            foreach (var line in storage.Text(file).Split('\n').Select(l => l.Split('=', 2)))
            {
                if (line.Length == 2) labels.TryAdd(line[0], line[1].Trim().Trim('"'));
            }
        }

        var used = new HashSet<string>();
        foreach (var (kind, file, uses) in new[]
        {
            ("unit", "units/unitmetadata.slk", "useUnit useHero useBuilding"),
            ("item", "units/unitmetadata.slk", "useItem"),
            ("ability", "units/abilitymetadata.slk", ""),
            ("buff", "units/abilitybuffmetadata.slk", ""),
            ("upgrade", "units/upgrademetadata.slk", ""),
            ("destructable", "units/destructablemetadata.slk", ""),
            ("doodad", "doodads/doodadmetadata.slk", ""),
        })
        {
            foreach (var row in Table(storage.Text(file)))
            {
                string Cell(string name) => row.GetValueOrDefault(name, "");
                if (uses != "" && uses.Split(' ').All(u => Cell(u) != "1")) continue;
                var (id, shown) = (Cell("ID"), Cell("displayName"));
                var label = Name(labels.GetValueOrDefault(shown, shown));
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
        "attackBits" or "channelType" or "deathType" or "defenseTypeInt" => "int",
        "detectionType" or "spellDetail" or "teamColor" or "techAvail" => "int",
        _ => type.EndsWith("Flags") ? "int" : "string",
    };

    // "Hit Points Maximum (Base)" becomes hitPointsMaximumBase
    private static string Name(string label)
    {
        var words = label.Replace("&", " and ").Replace("%", " percent ");
        var name = Regex.Replace(words, "[^A-Za-z0-9]+(.)?", m => m.Groups[1].Value.ToUpper());
        return Regex.Replace(name, @"^[A-Z]+(?=[A-Z][a-z]|$|\d)|^[A-Z]", m => m.Value.ToLower());
    }

    // An SLK table: cells with a column X and a row Y. One that is left out is as before.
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
        return rows.Where(r => r.Key > 1).Select(r => r.Value.Where(c => head.ContainsKey(c.Key))
            .ToDictionary(c => head[c.Key], c => c.Value)).ToList();
    }
}
