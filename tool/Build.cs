using System.Text;
using Mw.Code;
using War3Net.IO.Mpq;

namespace Mw;

/// <summary>
/// What a map is written for: one to play, one of its own that plays at once and is joined to the
/// tool, or one that waits for what the tool asks.
/// </summary>
public enum Kind { Finished, Played, Waiting }

/// <summary>
/// Puts a map together: the World Editor's files as they are, the code as Lua behind the World
/// Editor's script, the object data that the code defines, and the map's own files.
/// </summary>
public sealed class Build(Project project, Sources sources, Names names)
{
    // Blank spells of a map in development, for each kind of target. New spells take them.
    private const int Blanks = 4, BlankRanks = 5;

    private static readonly string[] Targets = ["none", "unit", "point"]; // the game counts them so

    /// <summary>The unit types and the like of the map that was last written.</summary>
    public List<Thing> Things { get; private set; } = [];

    /// <summary>Finds the object data that the code defines now.</summary>
    public List<Thing> Find() =>
        Objects.Find($"local {Table([], false)}{Load("loops", "boot", "objects")}", names);

    /// <summary>Writes the finished map, or one that is joined to the tool.</summary>
    public void Write(string file, Kind kind)
    {
        var finished = kind == Kind.Finished;
        Things = Find();
        var spells = Spells(finished);
        var things = Things.Where(t => t.Kind != "spell").Concat(spells.Select(s => s.Ability));
        var files = Objects.Write(project.Map, things.ToList(), names);
        foreach (var (name, path) in Project.Files(project.Map))
        {
            files.TryAdd(name, File.ReadAllBytes(path));
        }

        foreach (var (name, path) in Project.Files(Path.Combine(project.Folder, "files")))
        {
            files[name] = File.ReadAllBytes(path);
        }

        var own = Table(spells, finished);
        if (kind == Kind.Played) own += "mw.first = true\n";
        if (!finished) own += Load("link", "scenes", "blanks", "twin");
        own += Load("loops", "boot");
        files["war3map.lua"] = Encoding.UTF8.GetBytes(
            $"{project.Script}\ndo -- from here on it is mw's\nlocal {own}end\n");

        var builder = new MpqArchiveBuilder();
        foreach (var (name, bytes) in files.OrderBy(f => f.Key, StringComparer.Ordinal))
        {
            builder.AddFile(MpqFile.New(new MemoryStream(bytes), name.Replace('/', '\\')));
        }

        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        builder.SaveTo(file, new MpqArchiveCreateOptions
        {
            ListFileCreateMode = MpqFileCreateMode.Overwrite,
            AttributesCreateMode = MpqFileCreateMode.Prune,
            BlockSize = 3,
        });
    }

    private static string Load(params string[] files) => string.Concat(
        files.Select(f => $"load(mw.files['tool/{f}.luau'], '=tool/{f}.luau')(mw)\n"));

    // The table that the files in lua/ share: all code, and what the tool knows of the game.
    private string Table(List<Spell> spells, bool finished)
    {
        var text = new StringBuilder();
        text.Append("mw = { files = {}, frames = {}, natives = {}, spells = {} }\n");
        foreach (var kind in new[] { "changes", "own", "private" })
        {
            text.Append($"mw.natives.{kind} = '{names.Lists[kind]}'\n");
        }

        foreach (var s in spells)
        {
            text.Append($"mw.spells['{s.Id}'] = {{ target = '{s.Target}', ranks = {s.Ranks}, ");
            text.Append($"order = '{s.Order}' }}\n");
        }

        foreach (var (file, lua) in sources.Lua)
        {
            var stays = file.StartsWith("core/") || file.StartsWith("code/")
                || file is "tool/loops.luau" or "tool/boot.luau";
            if (stays || !finished) text.Append($"mw.files['{file}'] = {Quote(lua)}\n");
        }

        return text.ToString();
    }

    /// <summary>A text as Lua writes it, with its lines as they are.</summary>
    public static string Quote(string text)
    {
        var bar = "";
        while (text.Contains($"]{bar}]") || text.EndsWith($"]{bar}")) bar += "=";
        return $"[{bar}[\n{text}]{bar}]";
    }

    private sealed record Spell(string Id, string Target, int Ranks, string Order, Thing Ability);

    // A spell is a copy of Channel, which does nothing by itself, with an order of its own. A unit
    // with two of one order casts the wrong one, and when they have different targets, the game
    // soon refuses that order to all units. So when every order is taken, spells with the same
    // target use theirs again, and the open map tells if one unit gets two that are the same.
    private List<Spell> Spells(bool finished)
    {
        IEnumerable<Thing> With(string target) => Things
            .Where(t => t.Kind == "spell" && t.Target == target)
            .OrderBy(t => t.Id, StringComparer.Ordinal)
            .Concat(Enumerable.Range(0, finished ? 0 : Blanks).Select(i =>
                new Thing("spell", $"M{target[0]}0{i}",
                    [("name", 0, "blank"), ("ranks", 0, BlankRanks), ("target", 0, target)])));
        var all = Targets.SelectMany(t => With(t).Index()).OrderBy(t => t.Index).ToList();
        var taken = Targets.ToDictionary(t => t, _ => new List<string>());
        var spells = new List<Spell>();
        foreach (var (index, thing) in all)
        {
            var (count, theirs) = (spells.Count, taken[thing.Target]);
            var free = count < names.Orders.Length;
            theirs.Add(free ? names.Orders[count] : theirs[index % theirs.Distinct().Count()]);
            spells.Add(new Spell(
                thing.Id, thing.Target, thing.Ranks, theirs[^1], Ability(thing, theirs[^1])));
        }

        return spells;
    }

    private static Thing Ability(Thing spell, string order)
    {
        var circle = spell.Target == "point" && spell.Values.Any(v => v.Name == "area");
        var values = new List<(string Name, int Rank, object Value)>
        {
            ("from", 0, "ANcl"), ("name", 0, spell.Name), ("levels", 0, spell.Ranks),
            ("heroAbility", 0, false), ("baseOrderID_Ncl6", 0, order),
            ("targetType", 0, Array.IndexOf(Targets, spell.Target)),
            ("options", 0, circle ? 3 : 1), // it shows on the card, and its circle on the ground
            ("followThroughTime", 0, 0f), ("artDuration", 0, 0f),
            ("disableOtherAbilities", 0, false),
        };
        void Each(string field, string name, object otherwise)
        {
            var given = spell.Values.Where(v => v.Name == name).OrderBy(v => v.Rank).ToList();
            for (var rank = 1; rank <= spell.Ranks; rank++)
            {
                var last = Math.Min(rank, given.Count) - 1;
                values.Add((field, rank, last < 0 ? otherwise : given[last].Value));
            }
        }

        Each("tooltipNormal", "name", spell.Name);
        Each("tooltipNormalExtended", "tip", " ");
        Each("castRange", "range", 700);
        Each("areaOfEffect", "area", 0);
        Each("manaCost", "mana", 0);
        Each("cooldown", "cooldown", 0);
        foreach (var (name, rank, value) in spell.Values)
        {
            if (name == "icon") values.Add(("iconNormal", 0, Icon((string)value)));
            if (name == "hotkey") values.Add(("hotkeyNormal", 0, value));
            if (name == "button") values.Add(($"buttonPositionNormal{"XY"[rank - 1]}", 0, value));
        }

        foreach (var given in spell.Values.Where(v => v.Name.StartsWith("fields.")))
        {
            var name = given.Name["fields.".Length..];
            values.RemoveAll(v => v.Name == name
                && (v.Rank == 0 || given.Rank == 0 || v.Rank == given.Rank));
            values.Add((name, given.Rank, given.Value));
        }

        return new Thing("ability", spell.Id, values);
    }

    /// <summary>The path of an icon that is given by its name alone.</summary>
    private static string Icon(string name) => name.IndexOfAny(['\\', '/', '.']) >= 0 ? name
        : $@"ReplaceableTextures\CommandButtons\{name}.blp";
}
