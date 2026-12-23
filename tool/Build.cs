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

    /// <summary>The unit types and the like that were found when the map was last written.</summary>
    public List<Thing> Things { get; private set; } = [];

    /// <summary>Finds the object data that the code defines now.</summary>
    public List<Thing> Find()
    {
        const string load = "load(mw.files['tool/objects.luau'], '=tool/objects.luau')(mw, put)";
        return Objects.Find("local " + Table([]) + Load("loops") + Load("boot"), load, names);
    }

    /// <summary>Writes the finished map, or one in development that is joined to the tool.</summary>
    public void Write(string file, Kind kind)
    {
        var finished = kind == Kind.Finished;
        Things = Find();
        var spells = Spells(finished);
        var things = Things.Where(t => t.Kind != "spell").Concat(spells.Select(s => s.Ability)).ToList();
        var files = Objects.Write(project.Map, things, names);
        foreach (var (name, path) in Project.Files(project.Map)) files.TryAdd(name, File.ReadAllBytes(path));
        foreach (var (name, path) in Project.Files(Path.Combine(project.Folder, "files"))) files[name] = File.ReadAllBytes(path);
        var own = finished ? "" : Load("link") + Load("scenes") + Load("blanks") + Load("twin");
        if (kind == Kind.Played) own += "mw.first = true\n";
        own += Load("loops") + Load("boot");
        files["war3map.lua"] = Encoding.UTF8.GetBytes(
            $"{project.Script}\ndo -- from here on it is mw's\nlocal {Table(spells, finished)}{own}end\n");

        var builder = new MpqArchiveBuilder();
        foreach (var (name, bytes) in files.OrderBy(f => f.Key, StringComparer.Ordinal))
        {
            builder.AddFile(MpqFile.New(new MemoryStream(bytes), name.Replace('/', '\\')));
        }

        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        builder.SaveTo(file, new MpqArchiveCreateOptions
        {
            ListFileCreateMode = MpqFileCreateMode.Overwrite, AttributesCreateMode = MpqFileCreateMode.Prune, BlockSize = 3,
        });
    }

    private static string Load(string name) => $"load(mw.files['tool/{name}.luau'], '=tool/{name}.luau')(mw)\n";

    // The table that the files in lua/ share: all code, and what the tool knows of the game.
    private string Table(List<Spell> spells, bool finished = false)
    {
        var text = new StringBuilder("mw = { files = {}, frames = {}, natives = {}, spells = {} }\n");
        foreach (var kind in new[] { "changes", "own", "private" }) text.Append($"mw.natives.{kind} = '{names.Lists[kind]}'\n");
        foreach (var s in spells) text.Append($"mw.spells.{s.Id} = {{ target = '{s.Target}', ranks = {s.Ranks}, order = '{s.Order}' }}\n");
        foreach (var (file, lua) in sources.Lua)
        {
            if (finished && (file.StartsWith("scenes/") || (file.StartsWith("tool/") && file is not ("tool/loops.luau" or "tool/boot.luau")))) continue;
            text.Append($"mw.files['{file}'] = {Quote(lua)}\n");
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

    // A spell is a copy of Channel, which does nothing by itself. Two on one unit need an order each.
    private List<Spell> Spells(bool finished)
    {
        var spells = new List<Spell>();
        foreach (var target in Targets)
        {
            var orders = new Queue<string>(names.Orders);
            foreach (var thing in Things.Where(t => t.Kind == "spell" && t.Target == target).OrderBy(t => t.Id, StringComparer.Ordinal))
            {
                if (!orders.TryDequeue(out var order)) throw new Problem($"more than {names.Orders.Length} spells with the target \"{target}\"");
                spells.Add(new Spell(thing.Id, target, thing.Ranks, order, Ability(thing, order)));
            }

            for (var i = 0; i < Blanks && !finished; i++)
            {
                if (!orders.TryDequeue(out var order)) break;
                var blank = new Thing("spell", $"M{target[0]}0{i}", [("name", 0, "blank"), ("ranks", 0, BlankRanks), ("target", 0, target)]);
                spells.Add(new Spell(blank.Id, target, BlankRanks, order, Ability(blank, order)));
            }
        }

        return spells;
    }

    private static Thing Ability(Thing spell, string order)
    {
        var values = new List<(string Name, int Rank, object Value)>
        {
            ("from", 0, "ANcl"), ("name", 0, spell.Name), ("levels", 0, spell.Ranks), ("heroAbility", 0, false),
            ("targetType", 0, Array.IndexOf(Targets, spell.Target)), ("baseOrderID_Ncl6", 0, order),
            ("options", 0, spell.Target == "point" && spell.Values.Any(v => v.Name == "area") ? 3 : 1),
            ("followThroughTime", 0, 0f), ("artDuration", 0, 0f), ("disableOtherAbilities", 0, false),
        };
        void Each(string field, string name, object? otherwise)
        {
            var given = spell.Values.Where(v => v.Name == name).OrderBy(v => v.Rank).Select(v => v.Value).ToList();
            for (var rank = 1; rank <= spell.Ranks; rank++)
            {
                var value = given.Count == 0 ? otherwise : given[Math.Min(rank, given.Count) - 1];
                if (value != null) values.Add((field, rank, value));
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
            if (name == "button") values.Add((rank == 1 ? "buttonPositionNormalX" : "buttonPositionNormalY", 0, value));
        }

        foreach (var given in spell.Values.Where(v => v.Name.StartsWith("fields.")).ToList())
        {
            var name = given.Name["fields.".Length..];
            values.RemoveAll(v => v.Name == name && (v.Rank == 0 || given.Rank == 0 || v.Rank == given.Rank));
            values.Add((name, given.Rank, given.Value));
        }

        return new Thing("ability", spell.Id, values);
    }

    /// <summary>The path of an icon that is given by its name alone.</summary>
    private static string Icon(string name) =>
        name.IndexOfAny(['\\', '/', '.']) >= 0 ? name : $@"ReplaceableTextures\CommandButtons\{name}.blp";
}
